import CoreAudioPrivate
import Foundation

/// A function or a block of the program that a device calls for each cycle.
final class CycleClient: @unchecked Sendable {
    enum Action {
        case function(AudioDeviceIOProc, UnsafeMutableRawPointer?)
        case block(AudioDeviceIOBlock, DispatchQueue?)
    }
    let id: UInt, action: Action
    /// These are the engine's, under its lock.
    var isStarted = false, startSample = -Double.infinity, calls = 0

    init(id: UInt, _ action: Action) { (self.id, self.action) = (id, action) }

    func isSame(as other: CycleClient) -> Bool {
        guard case .function(let function, let context) = action, case .function(let otherFunction, let otherContext) = other.action else { return false }
        return unsafeBitCast(function, to: UInt.self) == unsafeBitCast(otherFunction, to: UInt.self) && context == otherContext
    }
    /// Whether the program wants to be called on a queue. Nobody waits for it then: who stops it may be on that queue.
    var hasQueue: Bool {
        if case .block(_, .some) = action { return true }
        return false
    }
    func run(_ device: AudioObjectID, _ now: UnsafePointer<AudioTimeStamp>, _ input: UnsafePointer<AudioBufferList>, _ inputTime: UnsafePointer<AudioTimeStamp>,
             _ output: UnsafeMutablePointer<AudioBufferList>, _ outputTime: UnsafePointer<AudioTimeStamp>) {
        switch action {
        case .function(let function, let context): _ = function(device, now, input, inputTime, output, outputTime, context)
        case .block(let block, nil): block(now, input, inputTime, output, outputTime)
        case .block(let block, let queue?): queue.sync { block(now, input, inputTime, output, outputTime) }
        }
    }
}

extension AudioTimeStamp {
    init(_ moment: Moment?) {
        self.init()
        guard let moment else { return }
        (mSampleTime, mHostTime, mRateScalar) = (moment.sample, moment.host, 1)
        mFlags = [.sampleTimeValid, .hostTimeValid, .rateScalarValid]
    }
}

/// Runs the cycles of one device: its clients make or take the samples of its stream.
final class DeviceEngine: @unchecked Sendable {
    let device: UInt32, isInput: Bool
    /// Guards what follows. It is never held while the program or the platform is called.
    private let lock = NSCondition()
    private var clients: [CycleClient] = []
    /// How often the device was started without a client.
    private var bareStarts = 0
    private var stream: DeviceStream?, timeline: Timeline?
    /// Frames that went through the device, and frames that the clients made or took, since it started.
    private var passed = 0, cycled = 0
    private var ioThread: pthread_t?

    init(device: UInt32, isInput: Bool) { (self.device, self.isInput) = (device, isInput) }

    // MARK: Clients

    /// Adds a client that isn't there yet.
    ///
    /// QUIRK: a function with the same context is the same client, whatever ID it would get, and adding it is an illegal operation. Seen with the
    /// system's library on macOS 27.0; `Tests/main.m` tries it.
    func add(_ client: CycleClient) throws {
        try lock.withLock {
            guard !clients.contains(where: { $0.id == client.id || $0.isSame(as: client) }) else { throw HardwareError.illegalOperation }
            clients.append(client)
        }
    }
    /// Removes a client, after its last call. It is no error if there is none.
    func remove(_ id: UInt) {
        stop(id)
        lock.withLock { clients.removeAll { $0.id == id } }
    }

    /// Starts a client, and the device with the first one. An ID of zero starts the device alone.
    func start(_ id: UInt, at wanted: Moment? = nil) throws {
        let starts = try lock.withLock { () -> Bool in
            if id == 0 {
                bareStarts += 1
            } else {
                guard let client = clients.first(where: { $0.id == id }) else { throw HardwareError.illegalOperation }
                client.isStarted = true
                client.startSample = wanted?.sample ?? -.infinity
            }
            return stream == nil
        }
        if starts { open() }
    }

    /// Stops a client, and the device with the last one. When it is back the client isn't called any more, unless it is the client who asks.
    func stop(_ id: UInt) {
        let ended = lock.withLock { () -> DeviceStream? in
            if id == 0 {
                bareStarts = max(bareStarts - 1, 0)
            } else if let client = clients.first(where: { $0.id == id }) {
                client.isStarted = false
                let isInside = ioThread.map { pthread_equal($0, pthread_self()) != 0 } ?? false
                while client.calls > 0, !isInside, !client.hasQueue { lock.wait() }
            }
            guard bareStarts == 0, !clients.contains(where: \.isStarted) else { return nil }
            defer { (stream, timeline) = (nil, nil) }
            return stream
        }
        guard let ended else { return }
        ended.stop()
        Machine.shared.setRunning(device, false)
    }

    // MARK: The stream

    private func open() {
        let state = Machine.shared.state(device)
        final class Holder { weak var stream: DeviceStream?; var buffer: CycleBuffer; init(_ buffer: CycleBuffer) { self.buffer = buffer } }
        let holder = Holder(CycleBuffer(channels: state.format.channels, capacity: 4096))
        let made = DeviceStream(state.format, isInput: isInput) { [weak self] samples in
            guard let self, let stream = holder.stream else { return samples.update(repeating: 0) }
            self.exchange(samples, state, stream, &holder.buffer)
        }
        holder.stream = made
        let isNew = lock.withLock { () -> Bool in
            guard stream == nil else { return false }
            stream = made
            (passed, cycled) = (0, 0)
            timeline = Timeline(anchor: Moment(sample: 0, host: HostClock.now), rate: state.format.rate, frequency: HostClock.ratio.frequency)
            return true
        }
        guard isNew else { return }
        made.start()
        Machine.shared.setRunning(device, true)
    }
    /// Opens the stream anew if the device runs, for a format or a size of cycles that changed.
    func reopen() {
        let old = lock.withLock { () -> DeviceStream? in
            defer { stream = nil }
            return stream
        }
        guard let old else { return }
        old.stop()
        open()
    }

    /// The device's own thread asks for samples, or has some.
    private func exchange(_ samples: UnsafeMutableBufferPointer<Float>, _ state: DeviceState, _ stream: DeviceStream, _ buffer: inout CycleBuffer) {
        let isCurrent = lock.withLock { () -> Bool in
            guard self.stream === stream else { return false }
            timeline?.anchor = Moment(sample: Double(passed), host: HostClock.now)
            passed += samples.count / state.format.channels
            ioThread = pthread_self()
            return true
        }
        guard isCurrent else { return isInput ? () : samples.update(repeating: 0) }
        if isInput {
            buffer.record(UnsafeBufferPointer(samples), frames: state.frames) { cycle($0, state) }
        } else {
            buffer.play(samples, frames: state.frames) { cycle($0, state) }
        }
        lock.withLock { ioThread = nil }
    }

    private func cycle(_ samples: UnsafeMutableBufferPointer<Float>, _ state: DeviceState) {
        let frames = samples.count / state.format.channels
        let (running, first, now) = lock.withLock { () -> ([CycleClient], Moment?, Moment?) in
            let running = clients.filter { $0.isStarted && $0.startSample < Double(cycled + frames) }
            for client in running { client.calls += 1 }
            defer { cycled += frames }
            return (running, timeline?.moment(sample: Double(cycled)), timeline?.moment(host: HostClock.now))
        }
        var nowTime = AudioTimeStamp(now), time = AudioTimeStamp(first), noTime = AudioTimeStamp()
        var none = AudioBufferList()
        none.mNumberBuffers = 0
        func list(_ samples: UnsafeMutableBufferPointer<Float>) -> AudioBufferList {
            AudioBufferList(mNumberBuffers: 1, mBuffers: AudioBuffer(mNumberChannels: UInt32(state.format.channels), mDataByteSize: UInt32(samples.count * 4),
                                                                     mData: UnsafeMutableRawPointer(samples.baseAddress)))
        }
        func call(_ client: CycleClient, _ body: () -> Void) {
            body()
            lock.withLock {
                client.calls -= 1
                lock.broadcast()
            }
        }
        if isInput {
            for client in running {
                var input = list(samples), output = none
                call(client) { client.run(device, &nowTime, &input, &time, &output, &noTime) }
            }
            return
        }
        // The first client writes where the samples are wanted. What the others make is added to that.
        for (index, client) in running.enumerated() {
            if index == 0 {
                var output = list(samples)
                call(client) { client.run(device, &nowTime, &none, &noTime, &output, &time) }
                continue
            }
            withUnsafeTemporaryAllocation(of: Float.self, capacity: samples.count) { more in
                more.initialize(repeating: 0)
                var output = list(more)
                call(client) { client.run(device, &nowTime, &none, &noTime, &output, &time) }
                for index in samples.indices { samples[index] += more[index] }
            }
        }
    }

    // MARK: Time

    /// The time line of the device while it runs.
    func running() throws -> Timeline {
        guard let timeline = lock.withLock({ timeline }) else { throw HardwareError.notRunning }
        return timeline
    }
}

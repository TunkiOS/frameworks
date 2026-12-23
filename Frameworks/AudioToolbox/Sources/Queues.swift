import AudioToolboxPrivate
import Foundation

private enum QueueError {
    static let invalidBuffer = AudioError(-66687), emptyBuffer = AudioError(-66686), property = AudioError(-66684), size = AudioError(-66683)
    static let cannotStart = AudioError(-66681), device = AudioError(-66680), inQueue = AudioError(-66679), runState = AudioError(-66678), type = AudioError(-66677)
    static let value = AudioError(-66675), tooManyTaps = AudioError(-66670), tapContext = AudioError(-66669), tapType = AudioError(-66667), offline = AudioError(-66626)
    static let algorithm = AudioError(-66629), bypass = AudioError(-66630), stopped = AudioError("stop"), readOnly = AudioError("prop")
}

/// Where a program wants to be called.
private enum CallbackPlace {
    case runLoop(CFRunLoop, CFRunLoopMode), queue(DispatchQueue), own
    static let ownKey = DispatchSpecificKey<Bool>()
    static let ownQueue: DispatchQueue = {
        let queue = DispatchQueue(label: "AudioQueue")
        queue.setSpecific(key: ownKey, value: true)
        return queue
    }()

    func later(_ body: @escaping () -> Void) {
        switch self {
        case .runLoop(let loop, let mode):
            CFRunLoopPerformBlock(loop, mode.rawValue, body)
            CFRunLoopWakeUp(loop)
        case .queue(let queue): queue.async(execute: body)
        case .own: Self.ownQueue.async(execute: body)
        }
    }
    /// Before the caller goes on, if that can't block anybody.
    func now(_ body: @escaping () -> Void) {
        switch self {
        case .runLoop(let loop, _) where loop === CFRunLoopGetCurrent(): body()
        case .own where DispatchQueue.getSpecific(key: Self.ownKey) == true: body()
        case .own: Self.ownQueue.sync(execute: body)
        default: later(body)
        }
    }
}

/// What the time of a device was, and how to go on from there.
private struct DeviceMoment {
    var sample = 0.0, host: UInt64 = 0, rate = 44100.0
    func stamp(host now: UInt64) -> AudioTimeStamp { stamp(sample: sample + (now >= host ? HostClock.seconds(now - host) : -HostClock.seconds(host - now)) * rate, host: now) }
    func stamp(sample now: Double) -> AudioTimeStamp {
        let ticks = HostClock.ticks(abs(now - sample) / rate)
        return stamp(sample: now, host: now >= sample ? host &+ ticks : host &- min(host, ticks))
    }
    private func stamp(sample: Double, host: UInt64) -> AudioTimeStamp {
        var out = AudioTimeStamp()
        (out.mSampleTime, out.mHostTime, out.mRateScalar, out.mFlags) = (sample, host, 1, [.sampleTimeValid, .hostTimeValid, .rateScalarValid])
        return out
    }
    func stamp(_ time: AudioTimeStamp) throws -> AudioTimeStamp {
        if time.mFlags.contains(.sampleTimeValid) { return stamp(sample: time.mSampleTime) }
        guard time.mFlags.contains(.hostTimeValid) else { throw AudioError.parameter }
        return stamp(host: time.mHostTime)
    }
}

/// What an `AudioQueueRef` stands for.
final class QueueObject: @unchecked Sendable {
    typealias Listener = (id: UInt32, function: AudioQueuePropertyListenerProc, context: UnsafeMutableRawPointer?)
    typealias Buffer = UnsafeMutablePointer<AudioQueueBuffer>
    enum Callback {
        case output((AudioQueueRef, Buffer) -> Void)
        case input((AudioQueueRef, Buffer, UnsafePointer<AudioTimeStamp>, UInt32, UnsafePointer<AudioStreamPacketDescription>?) -> Void)
    }

    let format: StreamFormat
    private let callback: Callback, place: CallbackPlace, lock = NSRecursiveLock()
    private var handle: AudioQueueRef { AudioQueueRef(Unmanaged.passUnretained(self).toOpaque()) }

    /// The buffers, and how often each is enqueued.
    private var buffers: [Buffer: Int] = [:], tokens: [Int: Buffer] = [:], nextToken = 0
    private var isRunning = false, isPaused = false, isStopping = false, hasSaidRunning = false
    private var link: DeviceLink?, chosen: SoundDevice?, moment: DeviceMoment?, startTime: AudioTimeStamp?
    private var sliceStart = 0, listeners: [Listener] = []

    // For what is played.
    let sound: SoundQueue
    private let processing: StreamFormat
    private var decoder: Converter?, matcher: Converter?, offline: StreamFormat?, tap: TapObject?
    // For what is recorded.
    private var recorder: Converter?, waiting: [Buffer] = [], recorded = 0

    private var cookie: [UInt8] = [], layout: [UInt8]?, words: [UInt32: UInt32] = [code("aqme"): 0, code("dcbf"): 0, code("q_tp"): 0, code("qcve"): 0]
    private var algorithm = code("spec"), isBypassed = false

    fileprivate init(_ format: StreamFormat, _ callback: Callback, _ place: CallbackPlace) throws {
        guard FormatCatalog.isKnown(format.formatID), format.channels > 0, format.sampleRate > 0 else { throw AudioError.format }
        (self.format, self.callback, self.place) = (format, callback, place)
        processing = .standard(format.sampleRate, channels: format.channels)
        sound = SoundQueue(channels: Int(format.channels), sampleRate: format.sampleRate)
        if isInput { _ = try Converter(from: processing, to: format) } else { decoder = try Converter(from: format, to: processing) }
    }
    deinit {
        link?.stop()
        for buffer in buffers.keys { Self.free(buffer) }
    }
    private var isInput: Bool { if case .input = callback { true } else { false } }
    private func locked<Result>(_ body: () throws -> Result) rethrows -> Result { try lock.withLock(body) }

    // MARK: Buffers

    func makeBuffer(_ size: UInt32, descriptions: UInt32) -> Buffer {
        let raw = UnsafeMutableRawPointer.allocate(byteCount: MemoryLayout<AudioQueueBuffer>.size, alignment: 8)
        let data = UnsafeMutableRawPointer.allocate(byteCount: max(16, Int(size)), alignment: 16)
        data.initializeMemory(as: UInt8.self, repeating: 0, count: max(16, Int(size)))
        var table: UnsafeMutablePointer<AudioStreamPacketDescription>?
        if descriptions > 0 {
            table = .allocate(capacity: Int(descriptions))
            table!.initialize(repeating: AudioStreamPacketDescription(), count: Int(descriptions))
        }
        let buffer = raw.bindMemory(to: AudioQueueBuffer.self, capacity: 1)
        buffer.initialize(to: AudioQueueBuffer(mAudioDataBytesCapacity: size, mAudioData: data, mAudioDataByteSize: 0, mUserData: nil, mPacketDescriptionCapacity: descriptions,
                                               mPacketDescriptions: table, mPacketDescriptionCount: 0))
        locked { buffers[buffer] = 0 }
        return buffer
    }
    private static func free(_ buffer: Buffer) {
        buffer.pointee.mAudioData.deallocate()
        buffer.pointee.mPacketDescriptions?.deallocate()
        UnsafeMutableRawPointer(buffer).deallocate()
    }
    func freeBuffer(_ buffer: Buffer) throws {
        try locked {
            guard let uses = buffers[buffer] else { return }
            guard uses == 0 else { throw QueueError.inQueue }
            buffers[buffer] = nil
            Self.free(buffer)
        }
    }

    /// Takes what a buffer holds, or the buffer itself to record into. Gives the time at which it starts.
    func enqueue(_ buffer: Buffer, _ count: UInt32, _ given: UnsafePointer<AudioStreamPacketDescription>?, trim: (UInt32, UInt32) = (0, 0), _ changes: [(UInt32, Float)] = [],
                 at time: AudioTimeStamp? = nil) throws -> Int {
        try locked {
            guard buffers[buffer] != nil else { throw AudioError.parameter }
            guard !isInput else {
                waiting.append(buffer)
                buffers[buffer]! += 1
                return 0
            }
            let size = Int(buffer.pointee.mAudioDataByteSize)
            guard size > 0 else { throw QueueError.emptyBuffer }
            guard size <= buffer.pointee.mAudioDataBytesCapacity else { throw AudioError.parameter }
            let (table, number) = given != nil && count > 0 ? (given, Int(count))
                : (UnsafePointer(buffer.pointee.mPacketDescriptions), Int(buffer.pointee.mPacketDescriptionCount))
            var samples = try decode(buffer.pointee.mAudioData, size, number > 0 ? table : nil, number)
            for channel in samples.indices { samples[channel] = Array(samples[channel].dropFirst(Int(trim.0)).dropLast(Int(trim.1))) }
            var start: Int?
            if let time {
                if time.mFlags.contains(.sampleTimeValid) {
                    start = Int(max(0, min(time.mSampleTime, 1e15)))
                } else if time.mFlags.contains(.hostTimeValid), let moment, time.mHostTime > moment.host {
                    start = sliceStart + Int(HostClock.seconds(time.mHostTime - moment.host) * format.sampleRate)
                }
            }
            nextToken += 1
            tokens[nextToken] = buffer
            buffers[buffer]! += 1
            return sound.add(samples, token: nextToken, start: start, changes: changes)
        }
    }
    private func decode(_ data: UnsafeRawPointer, _ size: Int, _ table: UnsafePointer<AudioStreamPacketDescription>?, _ count: Int) throws -> [[Double]] {
        guard let decoder else { throw AudioError.format }
        var input: Converter.Input
        if format.hasPlainSamples {
            guard let layout = SampleLayout(format) else { throw AudioError.format }
            let whole = size / Int(format.bytesPerFrame) * Int(format.bytesPerFrame)
            input = .samples(layout.read(Array(UnsafeRawBufferPointer(start: data, count: whole))))
        } else {
            let isEven = format.bytesPerPacket > 0
            // Without a word about where the packets are, it's all one.
            guard table != nil || isEven else { return try decode(data, size, [AudioStreamPacketDescription(mStartOffset: 0, mVariableFramesInPacket: 0, mDataByteSize: UInt32(size))], 1) }
            guard let list = try? packets(data, bytes: size, count: table == nil ? size / Int(format.bytesPerPacket) : count, format, table) else { throw AudioError.parameter }
            input = .packets(list)
        }
        // The decoder is asked for all that it can make of this, and left as it is for what comes next.
        let end = AudioError(1)
        let (made, failure) = decoder.fill(.max / 4) { _ in
            defer { input = .end }
            if case .end = input { throw end }
            return input
        }
        if let failure = failure as? AudioError, failure != end { throw failure }
        guard case .samples(let samples) = made else { return silence(sound.channels, 0) }
        return samples
    }

    // MARK: Calls back

    /// Gives buffers back to the program.
    private func giveBack(_ finished: [Int], isNow: Bool, isDirect: Bool = false) {
        guard !finished.isEmpty, case .output(let function) = callback else { return }
        let done = locked { finished.compactMap { tokens.removeValue(forKey: $0) } }
        for buffer in done {
            let body = { [self] in
                locked { if let uses = buffers[buffer] { buffers[buffer] = max(0, uses - 1) } }
                function(handle, buffer)
            }
            if isDirect { body() } else if isNow { place.now(body) } else { place.later(body) }
        }
    }
    private func tell(_ id: UInt32) {
        for listener in locked({ listeners.filter { $0.id == id } }) {
            place.later { [self] in listener.function(listener.context, handle, id) }
        }
    }
    func addListener(_ listener: Listener) { locked { listeners.append(listener) } }
    func removeListener(_ listener: Listener) {
        locked { listeners.removeAll { $0.id == listener.id && $0.context == listener.context && unsafeBitCast($0.function, to: Int.self) == unsafeBitCast(listener.function, to: Int.self) } }
    }

    // MARK: Starting and stopping

    func start(at time: AudioTimeStamp?) throws {
        let isNew = try locked { () -> Bool in
            guard !isRunning || isPaused else { return false }
            (startTime, isStopping) = (time, false)
            if offline == nil { try open() }
            defer { (isRunning, isPaused) = (true, false) }
            return !isRunning
        }
        if isNew { tell(code("aqrn")) }
    }
    private func open() throws {
        guard let device = chosen ?? SoundDevice.usual(isInput: isInput), let format = device.format(isInput: isInput) else { throw QueueError.device }
        if isInput {
            recorder = try recorder ?? Converter(from: StreamFormat.standard(format.sampleRate, channels: format.channels), to: self.format, cookie: [], bitRate: nil)
        } else { matcher = try Converter(from: processing, to: format) }
        link = try DeviceLink(device, isInput: isInput, format) { [weak self] list, time in
            guard let self else { return }
            if isInput { hear(list, format, time) } else { play(list, format, time) }
        }
    }
    func pause() {
        let link = locked { () -> DeviceLink? in
            guard isRunning, !isPaused else { return nil }
            isPaused = true
            defer { self.link = nil }
            return self.link
        }
        link?.stop()
    }
    func stop(isImmediate: Bool) {
        if !isImmediate, !isInput {
            let isDone = locked { () -> Bool in
                isStopping = isRunning
                return !isRunning || sound.isEmpty
            }
            guard isDone, locked({ isRunning }) else { return }
        }
        let (link, wasRunning) = locked { () -> (DeviceLink?, Bool) in
            defer { (self.link, isRunning, isPaused, isStopping, moment, sliceStart) = (nil, false, false, false, nil, 0) }
            return (self.link, isRunning)
        }
        link?.stop()
        if isInput { finishRecording() } else { giveBack(locked { sound.removeAll(restarts: true) }, isNow: true) }
        if wasRunning { tell(code("aqrn")) }
    }
    func reset() throws {
        giveBack(locked { sound.removeAll() }, isNow: true)
        try locked { try decoder?.reset() }
    }
    /// Ends all of it. Without haste, what is enqueued is played first.
    func close(isImmediate: Bool) {
        guard !isImmediate, locked({ isRunning && !isPaused && offline == nil && !sound.isEmpty }) else { return stop(isImmediate: true) }
        stop(isImmediate: false)
        // It may have come to its end meanwhile.
        locked { if isStopping { lastBreath = self } }
    }
    /// Keeps the queue alive until it has played what is left.
    private var lastBreath: QueueObject?

    // MARK: Playing

    /// The next frames in some format. Fewer when there is no more, unless the sound goes on by itself.
    private func make(_ frames: Int, _ converter: Converter, isLive: Bool) -> [[Double]] {
        sliceStart = sound.position
        let made = converter.fill(frames) { [sound] needed in
            let samples = sound.render(needed, isLive: isLive)
            return samples[0].isEmpty ? .end : .samples(samples)
        }
        guard case .samples(let samples) = made.output else { return [] }
        return samples
    }
    private func play(_ list: UnsafeMutablePointer<AudioBufferList>, _ format: StreamFormat, _ time: UnsafePointer<AudioTimeStamp>) {
        let buffers = Buffers(list), frames = buffers.frames(of: format)
        var isOver = false
        let finished = locked { () -> [Int] in
            guard isRunning, !isPaused, let matcher else { return [] }
            let host = time.pointee.mFlags.contains(.hostTimeValid) ? time.pointee.mHostTime : HostClock.now
            let moment = DeviceMoment(sample: time.pointee.mSampleTime, host: host, rate: format.sampleRate)
            self.moment = moment
            var wait = 0
            if let startTime {
                if let start = try? moment.stamp(startTime) { wait = Int(max(0, min(Double(frames), start.mSampleTime - moment.sample))) }
                if wait < frames { self.startTime = nil }
            }
            var samples = silence(Int(format.channels), wait)
            if wait < frames { for (channel, made) in make(frames - wait, matcher, isLive: true).enumerated() { samples[channel] += made } }
            buffers.write(samples, format)
            isOver = isStopping && sound.isEmpty
            return sound.takeFinished()
        }
        giveBack(finished, isNow: false)
        // A device can't be stopped from within.
        if isOver {
            DispatchQueue.global().async { [self] in
                guard locked({ isStopping && sound.isEmpty }) else { return }
                stop(isImmediate: true)
                locked { lastBreath = nil }
            }
        }
    }
    func prepare(_ frames: Int) -> Int { locked { frames == 0 ? sound.available : min(frames, sound.available) } }

    func setOffline(_ format: StreamFormat?) throws {
        let link = try locked { () -> DeviceLink? in
            guard !isInput else { throw QueueError.type }
            guard format == nil || format!.isPCM else { throw AudioError.format }
            matcher = try format.map { try Converter(from: processing, to: $0) }
            offline = format
            defer { self.link = nil }
            return self.link
        }
        link?.stop()
        if format == nil, locked({ isRunning && !isPaused }) { try locked { try open() } }
    }
    func renderOffline(_ time: AudioTimeStamp, _ buffer: Buffer, _ frames: Int) throws {
        var isOver = false
        let finished = try locked { () -> [Int] in
            guard let offline, var converter = matcher else { throw QueueError.offline }
            let room = Int(buffer.pointee.mAudioDataBytesCapacity) / Int(offline.bytesPerFrame) / offline.blocks
            guard frames <= room else { throw AudioError.parameter }
            guard frames > 0, !isPaused else {
                buffer.pointee.mAudioDataByteSize = 0
                return []
            }
            if converter.isDone, !sound.isEmpty { converter = try Converter(from: processing, to: offline) }
            matcher = converter
            let samples = isRunning ? make(frames, converter, isLive: false) : silence(Int(offline.channels), frames)
            moment = DeviceMoment(sample: time.mSampleTime, host: HostClock.now, rate: offline.sampleRate)
            let bytes = SampleLayout(offline)?.bytes(samples) ?? []
            bytes.withUnsafeBytes { if !$0.isEmpty { buffer.pointee.mAudioData.copyMemory(from: $0.baseAddress!, byteCount: $0.count) } }
            buffer.pointee.mAudioDataByteSize = UInt32(bytes.count)
            isOver = isStopping && sound.isEmpty
            return sound.takeFinished()
        }
        // Whoever renders by hand waits for the buffers: they come back before this ends, whatever thread it is.
        giveBack(finished, isNow: true, isDirect: true)
        if isOver { stop(isImmediate: true) }
    }

    // MARK: Recording

    private func hear(_ list: UnsafeMutablePointer<AudioBufferList>, _ format: StreamFormat, _ time: UnsafePointer<AudioTimeStamp>) {
        let buffers = Buffers(list)
        guard let samples = buffers.samples(format, frames: buffers.frames(of: format)), !samples[0].isEmpty else { return }
        locked {
            guard isRunning, !isPaused else { return }
            let host = time.pointee.mFlags.contains(.hostTimeValid) ? time.pointee.mHostTime : HostClock.now
            moment = DeviceMoment(sample: time.pointee.mSampleTime, host: host, rate: format.sampleRate)
            level = samples
            sliceStart = recorded
            record(.samples(samples))
        }
    }
    private var level: [[Double]] = []
    /// Puts what the converter makes of a sound into the buffers that wait.
    private func record(_ input: Converter.Input) {
        guard let recorder else { return }
        var input: Converter.Input? = input
        let pause = AudioError(1)
        while let buffer = waiting.first {
            let start = Int(buffer.pointee.mAudioDataByteSize), room = Int(buffer.pointee.mAudioDataBytesCapacity) - start
            // The first piece of a buffer empties it.
            let used = filling == nil ? 0 : start, left = filling == nil ? Int(buffer.pointee.mAudioDataBytesCapacity) : room
            let units: Int = format.hasPlainSamples ? left / Int(format.bytesPerFrame) : format.bytesPerPacket > 0 ? left / Int(format.bytesPerPacket)
                : max(0, Int(buffer.pointee.mPacketDescriptionCapacity) - (filling?.packets ?? 0))
            guard units > 0 else {
                if filling == nil { return }
                finishBuffer()
                continue
            }
            let (made, _) = recorder.fill(units, bytes: left) { _ in
                guard let some = input else { throw pause }
                input = nil
                return some
            }
            if made.count == 0 {
                // A packet that has no room goes into the next buffer.
                guard format.bytesPerPacket == 0, filling != nil, left < recorder.maximumPacketSize(format) else { return }
                finishBuffer()
                continue
            }
            if filling == nil {
                filling = (recorded, 0)
                buffer.pointee.mPacketDescriptionCount = 0
            }
            let bytes: [UInt8]
            switch made {
            case .samples(let samples):
                bytes = SampleLayout(format)?.bytes(samples) ?? []
                recorded += samples[0].count
            case .packets(let packets):
                var at = used
                for (index, packet) in packets.enumerated() where format.bytesPerPacket == 0 {
                    buffer.pointee.mPacketDescriptions?[filling!.packets + index] = AudioStreamPacketDescription(mStartOffset: Int64(at), mVariableFramesInPacket: 0, mDataByteSize: UInt32(packet.count))
                    at += packet.count
                }
                if format.bytesPerPacket == 0 { buffer.pointee.mPacketDescriptionCount = UInt32(filling!.packets + packets.count) }
                bytes = packets.flatMap { $0 }
                recorded += packets.count * Int(max(1, format.framesPerPacket))
            }
            filling!.packets += made.count
            bytes.withUnsafeBytes { if !$0.isEmpty { (buffer.pointee.mAudioData + used).copyMemory(from: $0.baseAddress!, byteCount: $0.count) } }
            buffer.pointee.mAudioDataByteSize = UInt32(used + bytes.count)
            guard made.count >= units else { return }
            finishBuffer()
        }
    }
    /// Where the buffer that is being filled began, and how many packets it has.
    private var filling: (start: Int, packets: Int)?
    private func finishBuffer() {
        guard let filling, !waiting.isEmpty, case .input(let function) = callback else { return }
        self.filling = nil
        let buffer = waiting.removeFirst()
        var time = AudioTimeStamp()
        (time.mSampleTime, time.mFlags) = (Double(filling.start), .sampleTimeValid)
        if let moment {
            (time.mHostTime, time.mFlags) = (moment.host, [.sampleTimeValid, .hostTimeValid])
        }
        place.later { [self] in
            locked { if let uses = buffers[buffer] { buffers[buffer] = max(0, uses - 1) } }
            function(handle, buffer, &time, UInt32(filling.packets), buffer.pointee.mPacketDescriptionCount > 0 ? UnsafePointer(buffer.pointee.mPacketDescriptions) : nil)
        }
    }
    /// The last buffer comes with what it has, and the others empty.
    private func finishRecording() {
        locked {
            record(.end)
            while !waiting.isEmpty {
                if filling == nil {
                    waiting[0].pointee.mAudioDataByteSize = 0
                    filling = (recorded, 0)
                }
                finishBuffer()
            }
            (recorder, recorded) = (nil, 0)
        }
    }

    // MARK: Time

    func currentTime() throws -> AudioTimeStamp {
        try locked {
            guard isRunning else { throw QueueError.runState }
            let passed = offline == nil && !isPaused ? moment.map { min(0.5, HostClock.seconds(HostClock.now &- min($0.host, HostClock.now))) } ?? 0 : 0
            return DeviceMoment(sample: Double(sliceStart) + passed * format.sampleRate, host: HostClock.now, rate: format.sampleRate).stamp(host: HostClock.now)
        }
    }
    func deviceTime(_ time: AudioTimeStamp? = nil) throws -> AudioTimeStamp {
        try locked {
            guard isRunning, !isPaused, let moment else { throw QueueError.stopped }
            return try time.map { try moment.stamp($0) } ?? moment.stamp(host: HostClock.now)
        }
    }

    // MARK: Taps

    func addTap(_ function: AudioQueueProcessingTapCallback, _ context: UnsafeMutableRawPointer?, _ flags: AudioQueueProcessingTapFlags) throws -> (TapObject, StreamFormat) {
        try locked {
            guard tap == nil else { throw QueueError.tooManyTaps }
            let isEarly = flags.contains(.preEffects)
            guard isEarly != flags.contains(.postEffects), !isInput else { throw QueueError.tapType }
            let made = TapObject(self, processing, function, context, flags)
            tap = made
            if isEarly { sound.earlyTap = made.run } else { sound.lateTap = made.run }
            return (made, processing)
        }
    }
    func removeTap(_ old: TapObject) { locked { if tap === old { (tap, sound.earlyTap, sound.lateTap) = (nil, nil, nil) } } }

    // MARK: Properties

    func parameter(_ id: UInt32) throws -> Float {
        guard let value = locked({ sound.parameters[id] }) else { throw AudioError(-66682) }
        return value
    }
    func setParameter(_ id: UInt32, _ value: Float) throws { try locked { try sound.setParameter(id, value) } }

    private var device: SoundDevice? { chosen ?? SoundDevice.usual(isInput: isInput) }
    private func levels() throws -> [Level] {
        guard words[code("aqme")] != 0 else { throw QueueError.value }
        let sound = isInput ? level : isRunning ? self.sound.lastSound : []
        return (0..<Int(format.channels)).map { channel in
            guard channel < sound.count, !sound[channel].isEmpty else { return Level(average: -120, peak: -120) }
            return Level(sound[channel])
        }
    }
    func value(_ id: UInt32) throws -> PropertyValue {
        try locked {
            if text(of: id) != "q_tp", let word = words[id] { return .word(word) }
            switch text(of: id) {
            case "aqrn": return .word(isRunning ? 1 : 0)
            case "aqsr": return .bytes(raw(offline?.sampleRate ?? device?.format(isInput: isInput)?.sampleRate ?? format.sampleRate))
            case "aqdc": return .word(offline?.channels ?? device?.format(isInput: isInput)?.channels ?? format.channels)
            case "aqcd":
                #if os(macOS) || targetEnvironment(macCatalyst)
                guard let device else { throw QueueError.device }
                let name: Unmanaged<CFString>? = device.value("uid ", or: nil)
                guard let name = name?.takeRetainedValue() else { throw QueueError.device }
                return .object(name)
                #else
                return .object("Default" as CFString)
                #endif
            case "aqmc":
                let bytes = isInput ? recorder?.encoderCookie ?? (try? Converter(from: processing, to: format).encoderCookie) ?? [] : cookie
                guard !bytes.isEmpty else { throw QueueError.property }
                return .bytes(bytes)
            case "xops" where !format.isPCM || isInput: return .word(isInput ? UInt32(try Converter(from: processing, to: format).maximumPacketSize(format)) : 0)
            case "aqft": return .bytes(raw(format.description))
            case "aqcl":
                guard let layout else { throw QueueError.property }
                return .bytes(layout)
            case "aqmv":
                func amplitude(_ decibels: Float) -> Float { decibels <= -120 ? 0 : pow(10, decibels / 20) }
                return .bytes(try levels().flatMap { raw(AudioQueueLevelMeterState(mAveragePower: amplitude($0.average), mPeakPower: amplitude($0.peak))) })
            case "aqmd": return .bytes(try levels().flatMap { raw(AudioQueueLevelMeterState(mAveragePower: max(-120, $0.average), mPeakPower: max(-120, $0.peak))) })
            case "q_tp": return .word(words[id]!)
            case "qtpa" where sound.speedMode != .off: return .word(algorithm)
            case "qtpb" where sound.speedMode != .off || isBypassed: return .word(isBypassed ? 1 : 0)
            default: throw QueueError.property
            }
        }
    }
    func setValue(_ id: UInt32, _ data: UnsafeRawPointer?, _ size: UInt32) throws {
        try locked {
            let bytes = AudioToolbox.bytes(data, size)
            func word() throws -> UInt32 {
                guard size == 4 else { throw QueueError.size }
                return try plain(bytes)
            }
            switch text(of: id) {
            case "aqme", "dcbf": words[id] = try word()
            case "q_tp":
                words[id] = try word()
                updateSpeed()
            case "qtpa":
                let value = try word()
                guard ["spec", "tido", "vspd", "lqtp"].contains(text(of: value)) else { throw QueueError.algorithm }
                algorithm = value
                updateSpeed()
            case "qtpb":
                let value = try word()
                guard words[code("q_tp")] != 0 else { throw QueueError.bypass }
                isBypassed = value != 0
                updateSpeed()
            case "aqmc":
                cookie = bytes
                if decoder?.isDecoding == true { decoder = try Converter(from: format, to: processing, cookie: bytes) }
            case "aqcl":
                guard let new = try? ChannelLayout(bytes, or: QueueError.size) else { throw QueueError.size }
                guard new.channels == format.channels else { throw QueueError.value }
                layout = bytes
            case "aqcd":
                guard size == 8, let data else { throw QueueError.size }
                guard !isRunning else { throw QueueError.runState }
                #if os(macOS) || targetEnvironment(macCatalyst)
                guard let name = data.loadUnaligned(as: Unmanaged<CFString>?.self)?.takeUnretainedValue() else {
                    chosen = nil
                    return
                }
                guard let device = SoundDevice.named(name) else { throw QueueError.device }
                chosen = device
                #else
                chosen = nil
                #endif
            case "aqrn", "aqdc", "qcve":
                _ = try word()
                throw QueueError.readOnly
            case "aqsr": throw size == 8 ? QueueError.readOnly : QueueError.size
            case "aqft": throw size == 40 ? QueueError.readOnly : QueueError.size
            case "aqmv", "aqmd": throw QueueError.readOnly
            default: throw QueueError.property
            }
        }
    }
    private func updateSpeed() {
        sound.speedMode = words[code("q_tp")] == 0 || isBypassed ? .off : text(of: algorithm) == "vspd" ? .changesPitch : .keepsPitch
    }
}

/// What an `AudioQueueProcessingTapRef` stands for: a function that sees or makes what a queue plays.
final class TapObject: @unchecked Sendable {
    private weak var queue: QueueObject?
    private let format: StreamFormat, function: AudioQueueProcessingTapCallback, context: UnsafeMutableRawPointer?, isSiphon: Bool
    private var source: ((Int) -> [[Double]])?, isFirst = true, start = 0, wanted = 0

    init(_ queue: QueueObject, _ format: StreamFormat, _ function: AudioQueueProcessingTapCallback, _ context: UnsafeMutableRawPointer?, _ flags: AudioQueueProcessingTapFlags) {
        (self.queue, self.format, self.function, self.context, isSiphon) = (queue, format, function, context, flags.contains(.siphon))
        mode = flags.subtracting(.siphon)
    }
    private let mode: AudioQueueProcessingTapFlags

    func run(_ frames: Int, _ source: (Int) -> [[Double]]) -> [[Double]] {
        start = queue?.sound.position ?? 0
        let given = isSiphon ? source(frames) : nil, count = given?[0].count ?? frames
        guard count > 0 else { return given! }
        let buffers = SoundBuffers(format, frames: count)
        if let given { buffers.buffers.write(given, format) }
        var time = AudioTimeStamp(), flags = isSiphon ? [] : mode, made = UInt32(isSiphon ? count : 0)
        (time.mSampleTime, time.mFlags) = (Double(start), .sampleTimeValid)
        wanted = count
        typealias Function = @convention(c) (UnsafeMutableRawPointer?, AudioQueueProcessingTapRef, UInt32, UnsafeMutablePointer<AudioTimeStamp>, UnsafeMutablePointer<AudioQueueProcessingTapFlags>,
                                             UnsafeMutablePointer<UInt32>, UnsafeMutablePointer<AudioBufferList>) -> Void
        let reference = OpaquePointer(Unmanaged.passUnretained(self).toOpaque())
        withoutActuallyEscaping(source) { source in
            self.source = source
            unsafeBitCast(function, to: Function.self)(context, reference, UInt32(count), &time, &flags, &made, buffers.buffers.list)
            self.source = nil
        }
        // A siphon only looks. What the others leave out is silent.
        let left = min(count, Int(made))
        buffers.buffers.setSize(count * Int(format.bytesPerFrame))
        guard var samples = buffers.buffers.samples(format, frames: count) else { return given ?? silence(Int(format.channels), count) }
        if left < count { for channel in samples.indices { samples[channel].replaceSubrange(left..., with: repeatElement(0, count: count - left)) } }
        return samples
    }
    /// The sound that the function is to work on.
    func take(_ frames: Int, _ time: UnsafeMutablePointer<AudioTimeStamp>?, _ flags: UnsafeMutablePointer<AudioQueueProcessingTapFlags>?, _ count: Size?, _ list: Buffers) throws {
        guard let source else { throw QueueError.tapContext }
        let samples = source(frames)
        guard list.count >= format.blocks else { throw AudioError.parameter }
        if list.blocks(of: format) == nil { throw AudioError.parameter }
        list.write(samples, format)
        flags?.pointee = isFirst ? .startOfStream : samples[0].count < frames ? .endOfStream : []
        isFirst = false
        count?.pointee = UInt32(samples[0].count)
        if let time {
            time.pointee.mSampleTime = Double(start)
            time.pointee.mHostTime = HostClock.now
            time.pointee.mRateScalar = 1
            time.pointee.mFlags = [.sampleTimeValid, .hostTimeValid, .rateScalarValid]
        }
    }
    func queueTime() throws -> (Double, UInt32) {
        guard source != nil else { throw QueueError.tapContext }
        return (Double(start), UInt32(wanted))
    }
    func close() { queue?.removeTap(self) }
}
/// A timeline doesn't say more than that nothing was interrupted.
private final class TimelineObject {}

// MARK: The functions

private func queue(_ reference: AudioQueueRef?) throws -> QueueObject { try object(reference) }
private func give<Value>(_ target: UnsafeMutablePointer<Value>?, _ value: @autoclosure () throws -> Value) throws {
    guard let target else { throw AudioError.parameter }
    target.pointee = try value()
}
private func place(_ loop: CFRunLoop?, _ mode: CFString?) -> CallbackPlace { loop.map { .runLoop($0, mode.map { CFRunLoopMode($0) } ?? .commonModes) } ?? .own }

@_cdecl("AudioQueueNewOutput")
public func newOutput(_ format: UnsafePointer<AudioStreamBasicDescription>?, _ function: AudioQueueOutputCallback?, _ context: UnsafeMutableRawPointer?, _ loop: CFRunLoop?, _ mode: CFString?,
                      _ flags: UInt32, _ result: UnsafeMutablePointer<AudioQueueRef?>?) -> OSStatus {
    status {
        guard let function, result != nil else { throw AudioError.parameter }
        try give(result, reference(try QueueObject(StreamFormat(format), .output { function(context, $0, $1) }, place(loop, mode))))
    }
}
@_cdecl("AudioQueueNewInput")
public func newInput(_ format: UnsafePointer<AudioStreamBasicDescription>?, _ function: AudioQueueInputCallback?, _ context: UnsafeMutableRawPointer?, _ loop: CFRunLoop?, _ mode: CFString?,
                     _ flags: UInt32, _ result: UnsafeMutablePointer<AudioQueueRef?>?) -> OSStatus {
    status {
        guard let function, result != nil else { throw AudioError.parameter }
        try give(result, reference(try QueueObject(StreamFormat(format), .input { function(context, $0, $1, $2, $3, $4) }, place(loop, mode))))
    }
}
@_cdecl("AudioQueueNewOutputWithDispatchQueue")
public func newOutput(_ result: UnsafeMutablePointer<AudioQueueRef?>?, _ format: UnsafePointer<AudioStreamBasicDescription>?, _ flags: UInt32, _ queue: DispatchQueue,
                      _ block: @escaping AudioQueueOutputCallbackBlock) -> OSStatus {
    status { try give(result, reference(try QueueObject(StreamFormat(format), .output { block($0, $1) }, .queue(queue)))) }
}
@_cdecl("AudioQueueNewInputWithDispatchQueue")
public func newInput(_ result: UnsafeMutablePointer<AudioQueueRef?>?, _ format: UnsafePointer<AudioStreamBasicDescription>?, _ flags: UInt32, _ queue: DispatchQueue,
                     _ block: @escaping AudioQueueInputCallbackBlock) -> OSStatus {
    status { try give(result, reference(try QueueObject(StreamFormat(format), .input { block($0, $1, $2, $3, $4) }, .queue(queue)))) }
}
@_cdecl("AudioQueueDispose")
public func disposeQueue(_ queue: AudioQueueRef?, _ isImmediate: DarwinBoolean) -> OSStatus {
    status {
        try AudioToolbox.queue(queue).close(isImmediate: isImmediate.boolValue)
        try dispose(queue, QueueObject.self)
    }
}
@_cdecl("AudioQueueAllocateBuffer")
public func allocateBuffer(_ queue: AudioQueueRef?, _ size: UInt32, _ result: UnsafeMutablePointer<AudioQueueBufferRef?>?) -> OSStatus { allocateBuffer(queue, size, 0, result) }
@_cdecl("AudioQueueAllocateBufferWithPacketDescriptions")
public func allocateBuffer(_ queue: AudioQueueRef?, _ size: UInt32, _ descriptions: UInt32, _ result: UnsafeMutablePointer<AudioQueueBufferRef?>?) -> OSStatus {
    status { try give(result, try AudioToolbox.queue(queue).makeBuffer(size, descriptions: descriptions)) }
}
@_cdecl("AudioQueueFreeBuffer")
public func freeBuffer(_ queue: AudioQueueRef?, _ buffer: AudioQueueBufferRef?) -> OSStatus {
    status {
        guard let buffer else { throw AudioError.parameter }
        try AudioToolbox.queue(queue).freeBuffer(buffer)
    }
}
@_cdecl("AudioQueueEnqueueBuffer")
public func enqueue(_ queue: AudioQueueRef?, _ buffer: AudioQueueBufferRef?, _ count: UInt32, _ descriptions: UnsafePointer<AudioStreamPacketDescription>?) -> OSStatus {
    status {
        guard let buffer else { throw AudioError.parameter }
        _ = try AudioToolbox.queue(queue).enqueue(buffer, count, descriptions)
    }
}
@_cdecl("AudioQueueEnqueueBufferWithParameters")
public func enqueue(_ queue: AudioQueueRef?, _ buffer: AudioQueueBufferRef?, _ count: UInt32, _ descriptions: UnsafePointer<AudioStreamPacketDescription>?, _ trimStart: UInt32, _ trimEnd: UInt32,
                    _ changeCount: UInt32, _ changes: UnsafePointer<AudioQueueParameterEvent>?, _ start: UnsafePointer<AudioTimeStamp>?, _ actual: UnsafeMutablePointer<AudioTimeStamp>?) -> OSStatus {
    status {
        guard let buffer else { throw AudioError.parameter }
        let list = (0..<Int(changes == nil ? 0 : changeCount)).map { (changes![$0].mID, changes![$0].mValue) }
        let time = try AudioToolbox.queue(queue).enqueue(buffer, count, descriptions, trim: (trimStart, trimEnd), list, at: start?.pointee)
        var stamp = AudioTimeStamp()
        (stamp.mSampleTime, stamp.mFlags) = (Double(time), .sampleTimeValid)
        actual?.pointee = stamp
    }
}
@_cdecl("AudioQueueStart") public func startQueue(_ queue: AudioQueueRef?, _ time: UnsafePointer<AudioTimeStamp>?) -> OSStatus { status { try AudioToolbox.queue(queue).start(at: time?.pointee) } }
@_cdecl("AudioQueuePrime")
public func prime(_ queue: AudioQueueRef?, _ frames: UInt32, _ prepared: UnsafeMutablePointer<UInt32>?) -> OSStatus {
    status {
        let count = try AudioToolbox.queue(queue).prepare(Int(frames))
        prepared?.pointee = UInt32(clamping: count)
    }
}
@_cdecl("AudioQueueStop") public func stopQueue(_ queue: AudioQueueRef?, _ isImmediate: DarwinBoolean) -> OSStatus { status { try AudioToolbox.queue(queue).stop(isImmediate: isImmediate.boolValue) } }
@_cdecl("AudioQueuePause") public func pauseQueue(_ queue: AudioQueueRef?) -> OSStatus { status { try AudioToolbox.queue(queue).pause() } }
// What was enqueued is decoded already.
@_cdecl("AudioQueueFlush") public func flushQueue(_ queue: AudioQueueRef?) -> OSStatus { status { _ = try AudioToolbox.queue(queue) } }
@_cdecl("AudioQueueReset") public func resetQueue(_ queue: AudioQueueRef?) -> OSStatus { status { try AudioToolbox.queue(queue).reset() } }
@_cdecl("AudioQueueGetParameter")
public func queueParameter(_ queue: AudioQueueRef?, _ id: UInt32, _ value: UnsafeMutablePointer<Float>?) -> OSStatus { status { try give(value, try AudioToolbox.queue(queue).parameter(id)) } }
@_cdecl("AudioQueueSetParameter")
public func setQueueParameter(_ queue: AudioQueueRef?, _ id: UInt32, _ value: Float) -> OSStatus { status { try AudioToolbox.queue(queue).setParameter(id, value) } }
@_cdecl("AudioQueueGetProperty")
public func queueProperty(_ queue: AudioQueueRef?, _ id: UInt32, _ data: UnsafeMutableRawPointer?, _ size: UnsafeMutablePointer<UInt32>?) -> OSStatus {
    status {
        guard let size, let data else { throw AudioError.parameter }
        let value = try AudioToolbox.queue(queue).value(id)
        // The levels and a cookie come as far as there is room; anything else has to have the size that it has.
        if case .bytes(let bytes) = value, ["aqmv", "aqmd"].contains(text(of: id)) {
            let count = min(bytes.count, Int(size.pointee) / 8 * 8)
            bytes.withUnsafeBytes { if count > 0 { data.copyMemory(from: $0.baseAddress!, byteCount: count) } }
            size.pointee = UInt32(count)
        } else { try value.give(size, data, isExact: !["aqmc", "aqcl"].contains(text(of: id)), error: QueueError.size) }
    }
}
@_cdecl("AudioQueueSetProperty")
public func setQueueProperty(_ queue: AudioQueueRef?, _ id: UInt32, _ data: UnsafeRawPointer?, _ size: UInt32) -> OSStatus { status { try AudioToolbox.queue(queue).setValue(id, data, size) } }
@_cdecl("AudioQueueGetPropertySize")
public func queuePropertySize(_ queue: AudioQueueRef?, _ id: UInt32, _ size: UnsafeMutablePointer<UInt32>?) -> OSStatus {
    status { try give(size, text(of: id) == "aqca" ? 0 : ["qtpa", "qtpb"].contains(text(of: id)) ? 4 : ["aqmv", "aqmd"].contains(text(of: id)) ? 8 * (try AudioToolbox.queue(queue).format.channels)
        : UInt32(try AudioToolbox.queue(queue).value(id).size)) }
}
@_cdecl("AudioQueueAddPropertyListener")
public func addListener(_ queue: AudioQueueRef?, _ id: UInt32, _ function: AudioQueuePropertyListenerProc?, _ context: UnsafeMutableRawPointer?) -> OSStatus {
    status {
        guard let function else { throw AudioError.parameter }
        try AudioToolbox.queue(queue).addListener((id, function, context))
    }
}
@_cdecl("AudioQueueRemovePropertyListener")
public func removeListener(_ queue: AudioQueueRef?, _ id: UInt32, _ function: AudioQueuePropertyListenerProc?, _ context: UnsafeMutableRawPointer?) -> OSStatus {
    status {
        guard let function else { throw AudioError.parameter }
        try AudioToolbox.queue(queue).removeListener((id, function, context))
    }
}
@_cdecl("AudioQueueCreateTimeline")
public func newTimeline(_ queue: AudioQueueRef?, _ result: UnsafeMutablePointer<AudioQueueTimelineRef?>?) -> OSStatus {
    status {
        _ = try AudioToolbox.queue(queue)
        guard result != nil else { throw AudioError.parameter }
        try give(result, reference(TimelineObject()))
    }
}
@_cdecl("AudioQueueDisposeTimeline") public func disposeTimeline(_ queue: AudioQueueRef?, _ timeline: AudioQueueTimelineRef?) -> OSStatus { status { try dispose(timeline, TimelineObject.self) } }
@_cdecl("AudioQueueGetCurrentTime")
public func currentTime(_ queue: AudioQueueRef?, _ timeline: AudioQueueTimelineRef?, _ time: UnsafeMutablePointer<AudioTimeStamp>?, _ isBroken: UnsafeMutablePointer<DarwinBoolean>?) -> OSStatus {
    status {
        let now = try AudioToolbox.queue(queue).currentTime()
        time?.pointee = now
        isBroken?.pointee = false
    }
}
@_cdecl("AudioQueueDeviceGetCurrentTime")
public func deviceTime(_ queue: AudioQueueRef?, _ time: UnsafeMutablePointer<AudioTimeStamp>?) -> OSStatus { status { try give(time, try AudioToolbox.queue(queue).deviceTime()) } }
@_cdecl("AudioQueueDeviceTranslateTime")
public func translateTime(_ queue: AudioQueueRef?, _ time: UnsafePointer<AudioTimeStamp>?, _ result: UnsafeMutablePointer<AudioTimeStamp>?) -> OSStatus {
    status {
        guard let time else { throw AudioError.parameter }
        try give(result, try AudioToolbox.queue(queue).deviceTime(time.pointee))
    }
}
@_cdecl("AudioQueueDeviceGetNearestStartTime")
public func nearestStart(_ queue: AudioQueueRef?, _ time: UnsafeMutablePointer<AudioTimeStamp>?, _ flags: UInt32) -> OSStatus {
    status {
        guard let time else { throw AudioError.parameter }
        let now = try AudioToolbox.queue(queue).deviceTime(), wanted = try AudioToolbox.queue(queue).deviceTime(time.pointee)
        // It can't be before now.
        time.pointee = wanted.mSampleTime < now.mSampleTime ? now : wanted
    }
}
@_cdecl("AudioQueueSetOfflineRenderFormat")
public func setOfflineFormat(_ queue: AudioQueueRef?, _ format: UnsafePointer<AudioStreamBasicDescription>?, _ layout: UnsafePointer<AudioChannelLayout>?) -> OSStatus {
    status { try AudioToolbox.queue(queue).setOffline(format.map { StreamFormat($0.pointee) }) }
}
@_cdecl("AudioQueueOfflineRender")
public func renderOffline(_ queue: AudioQueueRef?, _ time: UnsafePointer<AudioTimeStamp>?, _ buffer: AudioQueueBufferRef?, _ frames: UInt32) -> OSStatus {
    status {
        guard let time, let buffer else { throw AudioError.parameter }
        try AudioToolbox.queue(queue).renderOffline(time.pointee, buffer, Int(frames))
    }
}
@_cdecl("AudioQueueProcessingTapNew")
public func newTap(_ queue: AudioQueueRef?, _ function: AudioQueueProcessingTapCallback?, _ context: UnsafeMutableRawPointer?, _ flags: AudioQueueProcessingTapFlags,
                   _ maximum: UnsafeMutablePointer<UInt32>?, _ format: UnsafeMutablePointer<AudioStreamBasicDescription>?, _ result: UnsafeMutablePointer<AudioQueueProcessingTapRef?>?) -> OSStatus {
    status {
        guard let function, let result else { throw AudioError.parameter }
        let (tap, made) = try AudioToolbox.queue(queue).addTap(function, context, flags)
        maximum?.pointee = 4096
        format?.pointee = made.description
        result.pointee = reference(tap)
    }
}
@_cdecl("AudioQueueProcessingTapDispose")
public func disposeTap(_ tap: AudioQueueProcessingTapRef?) -> OSStatus {
    status {
        try object(tap, TapObject.self).close()
        try dispose(tap, TapObject.self)
    }
}
@_cdecl("AudioQueueProcessingTapGetSourceAudio")
public func tapSource(_ tap: AudioQueueProcessingTapRef?, _ frames: UInt32, _ time: UnsafeMutablePointer<AudioTimeStamp>?, _ flags: UnsafeMutablePointer<AudioQueueProcessingTapFlags>?,
                      _ count: UnsafeMutablePointer<UInt32>?, _ list: UnsafeMutablePointer<AudioBufferList>?) -> OSStatus {
    status {
        guard let list else { throw AudioError.parameter }
        try object(tap, TapObject.self).take(Int(frames), time, flags, count, Buffers(list))
    }
}
@_cdecl("AudioQueueProcessingTapGetQueueTime")
public func tapQueueTime(_ tap: AudioQueueProcessingTapRef?, _ time: UnsafeMutablePointer<Double>?, _ frames: UnsafeMutablePointer<UInt32>?) -> OSStatus {
    status {
        let (start, count) = try object(tap, TapObject.self).queueTime()
        time?.pointee = start
        frames?.pointee = count
    }
}

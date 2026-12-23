import AudioToolboxPrivate
import Foundation
#if !(os(macOS) || targetEnvironment(macCatalyst))
internal import CTKP

// Where a program can't reach the devices through Core Audio, the units and the queues use the platform library's.

/// Stores a value for as long as the program runs, as the platform keeps the tables it is given.
private func kept<Value>(_ value: Value) -> UnsafePointer<Value> {
    let pointer = UnsafeMutablePointer<Value>.allocate(capacity: 1)
    pointer.initialize(to: value)
    return UnsafePointer(pointer)
}

/// The device that plays, or the one that records.
struct SoundDevice: Equatable {
    let id: UInt32
    private static let output = SoundDevice(id: 1), input = SoundDevice(id: 2)
    private static let lock = NSLock()
    nonisolated(unsafe) private static var found: (output: StreamFormat, input: StreamFormat?)?
    @MainActor fileprivate static var audio: UnsafePointer<TKPAudioInterface>?

    static func usual(isInput: Bool, isAlert: Bool = false) -> SoundDevice? { isInput ? formats.input == nil ? nil : input : output }
    static func find(_ id: UInt32) -> SoundDevice? { id == 1 ? output : id == 2 ? input : nil }
    func format(isInput: Bool) -> StreamFormat? { isInput == (id == 2) ? isInput ? Self.formats.input : Self.formats.output : nil }
    var bufferFrames: UInt32 { 1024 }
    func bytes(_ property: UInt32, isInput: Bool?) throws -> [UInt8] { throw UnitError.invalidProperty }
    func set(_ property: UInt32, isInput: Bool?, _ bytes: [UInt8]) throws { throw UnitError.invalidProperty }

    /// Runs something on the main thread and waits for it.
    private static func onMain(_ body: @MainActor @Sendable () -> Void) {
        if Thread.isMainThread { MainActor.assumeIsolated(body) } else { DispatchQueue.main.sync { body() } }
    }
    private static var formats: (output: StreamFormat, input: StreamFormat?) {
        if let found = lock.withLock({ found }) { return found }
        onMain { open() }
        return lock.withLock { found } ?? (silentFormat, nil)
    }
    // Without a device sound is played all the same, and nobody hears it.
    private static let silentFormat = StreamFormat(pcm: 32, isFloat: true, sampleRate: 44100, channels: 2)

    /// Opens the platform library: the one TKP_PLATFORM_LIBRARY names, or the default.
    @MainActor private static func open() {
        guard lock.withLock({ found }) == nil else { return }
        var formats: (output: StreamFormat, input: StreamFormat?) = (silentFormat, nil)
        defer { lock.withLock { found = formats } }
        let path = ProcessInfo.processInfo.environment["TKP_PLATFORM_LIBRARY"] ?? "libTunkiPlatform.dylib"
        guard let library = dlopen(path, RTLD_NOW | RTLD_LOCAL), let symbol = dlsym(library, "TKPGetInterface") else { return }
        guard let table = unsafeBitCast(symbol, to: TKPGetInterfaceFunction.self)(UInt32(kTKPVersion)) else { return }
        let host = kept(TKPHost(size: UInt32(MemoryLayout<TKPHost>.size), context: nil, deliverEvent: { _, _ in }))
        guard table.pointee.initialize(host) == .success, let extended = table.pointee.extension?(kTKPAudioExtension, UInt32(kTKPAudioVersion)) else { return }
        let audio = extended.assumingMemoryBound(to: TKPAudioInterface.self)
        guard audio.pointee.streamCreate != nil, audio.pointee.streamStart != nil else { return }
        func format(_ direction: TKPAudioDirection) -> StreamFormat? {
            var format = TKPAudioFormat()
            format.size = UInt32(MemoryLayout<TKPAudioFormat>.size)
            guard audio.pointee.preferredFormat?(direction, &format) == .success, format.sampleRate > 0, format.channels > 0 else { return nil }
            return StreamFormat(pcm: 32, isFloat: true, sampleRate: format.sampleRate, channels: UInt32(format.channels))
        }
        formats.input = format(.input)
        guard let output = format(.output) else { return }
        (self.audio, formats.output) = (audio, output)
    }
}

/// The use of a device by a unit or a queue, from a start to a stop.
final class DeviceLink: @unchecked Sendable {
    private let format: StreamFormat, isInput: Bool, exchange: DeviceExchange, lock = NSLock()
    private var stream: TKPAudioStreamRef?, clock: DispatchSourceTimer?, isStopped = false, frame = 0.0

    init(_ device: SoundDevice, isInput: Bool, _ format: StreamFormat, _ exchange: @escaping DeviceExchange) throws {
        (self.format, self.isInput, self.exchange) = (format, isInput, exchange)
        if Thread.isMainThread { MainActor.assumeIsolated { open() } } else { DispatchQueue.main.async { self.open() } }
    }
    @MainActor private func open() {
        guard !lock.withLock({ isStopped }) else { return }
        guard let audio = SoundDevice.audio?.pointee else { return runSilently() }
        var config = TKPAudioStreamConfig()
        config.size = UInt32(MemoryLayout<TKPAudioStreamConfig>.size)
        config.direction = isInput ? .input : .output
        config.format = TKPAudioFormat(size: UInt32(MemoryLayout<TKPAudioFormat>.size), sampleFormat: .float32, sampleRate: format.sampleRate, channels: format.channels)
        config.mode = .callback
        // The platform holds on to the stream until it is destroyed.
        config.context = Unmanaged.passRetained(self).toOpaque()
        config.render = { context, buffer, frames in
            guard let context, let buffer else { return }
            Unmanaged<DeviceLink>.fromOpaque(context).takeUnretainedValue().run(buffer, Int(frames))
        }
        var made: TKPAudioStreamRef?
        guard audio.streamCreate(&config, &made) == .success, let made else {
            Unmanaged.passUnretained(self).release()
            return runSilently()
        }
        stream = made
        _ = audio.streamStart(made)
    }
    /// Asks for sound at the pace a device would, and drops it.
    private func runSilently() {
        guard !isInput else { return }
        let frames = 512, timer = DispatchSource.makeTimerSource(queue: DispatchQueue(label: "AudioToolbox.silence", qos: .userInteractive))
        let sound = SoundBuffers(format, frames: frames)
        timer.schedule(deadline: .now(), repeating: Double(frames) / max(format.sampleRate, 8000), leeway: .milliseconds(1))
        nonisolated(unsafe) let buffers = sound
        timer.setEventHandler { [weak self] in
            buffers.restore(frames)
            if let memory = buffers.buffers[0].mData { self?.run(memory, frames) }
        }
        lock.withLock { clock = timer }
        timer.resume()
    }
    private func run(_ memory: UnsafeMutableRawPointer, _ frames: Int) {
        guard !lock.withLock({ isStopped }) else { return }
        let size = frames * Int(format.bytesPerFrame)
        if !isInput { memset(memory, 0, size) }
        var list = AudioBufferList(mNumberBuffers: 1, mBuffers: AudioBuffer(mNumberChannels: format.channels, mDataByteSize: UInt32(size), mData: memory)), time = AudioTimeStamp()
        (time.mSampleTime, time.mHostTime, time.mRateScalar, time.mFlags) = (frame, mach_absolute_time(), 1, [.sampleTimeValid, .hostTimeValid, .rateScalarValid])
        exchange(&list, &time)
        frame += Double(frames)
    }
    func stop() {
        lock.withLock {
            isStopped = true
            clock?.cancel()
            clock = nil
        }
        let close: @MainActor @Sendable () -> Void = { [self] in
            guard let audio = SoundDevice.audio?.pointee, let stream else { return }
            self.stream = nil
            audio.streamStop?(stream)
            audio.streamDestroy?(stream)
            Unmanaged.passUnretained(self).release()
        }
        if Thread.isMainThread { MainActor.assumeIsolated(close) } else { DispatchQueue.main.async(execute: close) }
    }
}
#endif

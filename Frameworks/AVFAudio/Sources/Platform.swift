internal import CTKP
import AVFAudioPrivate
import Foundation

/// Stores a value for as long as the program runs, as the platform keeps the tables it is given.
private func kept<Value>(_ value: Value) -> UnsafePointer<Value> {
    let pointer = UnsafeMutablePointer<Value>.allocate(capacity: 1)
    pointer.initialize(to: value)
    return UnsafePointer(pointer)
}

/// The audio devices of the platform library. The library is called on the main thread.
@MainActor enum AudioDevices {
    private nonisolated static let lock = NSLock()
    nonisolated(unsafe) private static var found: (output: BusShape?, input: BusShape?)?
    fileprivate static var audio: UnsafePointer<TKPAudioInterface>?

    /// Runs something on the main thread and waits for it.
    private nonisolated static func onMain(_ body: @MainActor @Sendable () -> Void) {
        if Thread.isMainThread { MainActor.assumeIsolated(body) } else { DispatchQueue.main.sync { body() } }
    }
    private nonisolated static var shapes: (output: BusShape?, input: BusShape?) {
        if let found = lock.withLock({ found }) { return found }
        onMain { open() }
        return lock.withLock { found } ?? (nil, nil)
    }
    /// What the device for playing wants to be given, and what the one for recording gives. Nil without one.
    nonisolated static var output: BusShape? { shapes.output }
    nonisolated static var input: BusShape? { shapes.input }

    /// Opens the platform library: the one TKP_PLATFORM_LIBRARY names, or the default.
    private static func open() {
        guard lock.withLock({ found }) == nil else { return }
        var shapes: (output: BusShape?, input: BusShape?) = (nil, nil)
        defer { lock.withLock { found = shapes } }
        let path = ProcessInfo.processInfo.environment["TKP_PLATFORM_LIBRARY"] ?? "libTunkiPlatform.dylib"
        guard let library = dlopen(path, RTLD_NOW | RTLD_LOCAL), let symbol = dlsym(library, "TKPGetInterface") else { return }
        guard let table = unsafeBitCast(symbol, to: TKPGetInterfaceFunction.self)(UInt32(kTKPVersion)) else { return }
        let host = kept(TKPHost(size: UInt32(MemoryLayout<TKPHost>.size), context: nil, deliverEvent: { _, _ in }))
        guard table.pointee.initialize(host) == .success, let extended = table.pointee.extension?(kTKPAudioExtension, UInt32(kTKPAudioVersion)) else { return }
        let audio = extended.assumingMemoryBound(to: TKPAudioInterface.self)
        guard audio.pointee.streamCreate != nil, audio.pointee.streamStart != nil else { return }
        self.audio = audio
        func shape(_ direction: TKPAudioDirection) -> BusShape? {
            var format = TKPAudioFormat()
            format.size = UInt32(MemoryLayout<TKPAudioFormat>.size)
            guard audio.pointee.preferredFormat?(direction, &format) == .success, format.sampleRate > 0, format.channels > 0 else { return nil }
            return BusShape(rate: format.sampleRate, channels: Int(format.channels))
        }
        shapes = (shape(.output), shape(.input))
    }
}

/// A device that asks for sound or hands it over, on a thread of its own, until it is stopped.
final class AudioStream: @unchecked Sendable {
    let shape: BusShape
    private let isInput: Bool, exchange: (Planes?, Int) -> Planes
    private var stream: TKPAudioStreamRef?, silent: SilentOutput?, isStopped = false
    private let lock = NSLock()

    /// Plays what a function makes. Without a device it is asked for sound at the same pace, and nobody hears it.
    static func output(_ shape: BusShape, render: @escaping (Int) -> Planes) -> AudioStream {
        AudioStream(shape, isInput: false) { _, frames in render(frames) }
    }
    /// Hands over what a device hears.
    static func input(_ shape: BusShape, receive: @escaping (Planes) -> Void) -> AudioStream {
        AudioStream(shape, isInput: true) { samples, _ in
            if let samples { receive(samples) }
            return []
        }
    }

    private init(_ shape: BusShape, isInput: Bool, exchange: @escaping (Planes?, Int) -> Planes) {
        (self.shape, self.isInput, self.exchange) = (shape, isInput, exchange)
        let hasDevice = isInput ? AudioDevices.input != nil : AudioDevices.output != nil
        guard hasDevice else {
            if !isInput { silent = SilentOutput(rate: shape.rate) { _ = exchange(nil, $0) } }
            return
        }
        if Thread.isMainThread { MainActor.assumeIsolated { open() } } else { DispatchQueue.main.async { self.open() } }
    }

    @MainActor private func open() {
        guard let audio = AudioDevices.audio?.pointee, !lock.withLock({ isStopped }) else { return }
        var config = TKPAudioStreamConfig()
        config.size = UInt32(MemoryLayout<TKPAudioStreamConfig>.size)
        config.direction = isInput ? .input : .output
        config.format = TKPAudioFormat(size: UInt32(MemoryLayout<TKPAudioFormat>.size), sampleFormat: .float32, sampleRate: shape.rate, channels: UInt32(shape.channels))
        config.mode = .callback
        // The platform holds on to the stream until it is destroyed.
        config.context = Unmanaged.passRetained(self).toOpaque()
        config.render = { context, buffer, frames in
            guard let context, let buffer else { return }
            Unmanaged<AudioStream>.fromOpaque(context).takeUnretainedValue().run(buffer.assumingMemoryBound(to: Float.self), Int(frames))
        }
        var made: TKPAudioStreamRef?
        guard audio.streamCreate(&config, &made) == .success, let made else {
            Unmanaged.passUnretained(self).release()
            return
        }
        stream = made
        _ = audio.streamStart(made)
    }

    private func run(_ samples: UnsafeMutablePointer<Float>, _ frames: Int) {
        let channels = shape.channels
        if isInput {
            _ = exchange((0..<channels).map { channel in (0..<frames).map { samples[$0 * channels + channel] } }, frames)
            return
        }
        let planes = exchange(nil, frames)
        for channel in 0..<channels {
            for frame in 0..<frames { samples[frame * channels + channel] = channel < planes.count ? planes[channel][frame] : 0 }
        }
    }

    func stop() {
        lock.withLock { isStopped = true }
        silent?.stop()
        silent = nil
        let close: @MainActor @Sendable () -> Void = { [self] in
            guard let audio = AudioDevices.audio?.pointee, let stream else { return }
            self.stream = nil
            audio.streamStop?(stream)
            audio.streamDestroy?(stream)
            Unmanaged.passUnretained(self).release()
        }
        if Thread.isMainThread { MainActor.assumeIsolated(close) } else { DispatchQueue.main.async(execute: close) }
    }
}

/// What a device heard and nobody took yet: at most a second of it.
final class HeardSound: @unchecked Sendable {
    let shape: BusShape
    private let lock = NSLock()
    private var held: Planes

    init(_ shape: BusShape) { (self.shape, held) = (shape, silence(shape.channels, 0)) }
    func add(_ samples: Planes) {
        lock.withLock {
            for channel in held.indices { held[channel] = Array((held[channel] + samples[channel]).suffix(Int(shape.rate))) }
        }
    }
    /// The next frames. What didn't come yet is silent.
    func take(_ frames: Int) -> Planes {
        lock.withLock {
            let count = min(frames, held[0].count), taken = held.map { Array($0.prefix(count)) + [Float](repeating: 0, count: frames - count) }
            for channel in held.indices { held[channel].removeFirst(count) }
            return taken
        }
    }
}

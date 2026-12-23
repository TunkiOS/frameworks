internal import CTKP
import CoreAudioPrivate
import Foundation

/// Stores a value for as long as the program runs, as the platform keeps the tables it is given.
private func kept<Value>(_ value: Value) -> UnsafePointer<Value> {
    let pointer = UnsafeMutablePointer<Value>.allocate(capacity: 1)
    pointer.initialize(to: value)
    return UnsafePointer(pointer)
}

/// The audio devices of the platform library. The library is called on the main thread.
@MainActor enum PlatformAudio {
    private(set) static var audio: UnsafePointer<TKPAudioInterface>?
    private static var isOpen = false
    private static var formats: (output: SoundFormat?, input: SoundFormat?) = (nil, nil)

    /// What the devices for playing and recording want. Nil without one, or if the main thread is too busy to say.
    ///
    /// A program may ask while its main thread waits for the thread that asks, which so can't wait for good.
    nonisolated static func findFormats() -> (output: SoundFormat?, input: SoundFormat?) {
        if Thread.isMainThread { return MainActor.assumeIsolated { open() } }
        final class Answer: @unchecked Sendable { var formats: (output: SoundFormat?, input: SoundFormat?) = (nil, nil) }
        let answer = Answer(), done = DispatchSemaphore(value: 0)
        DispatchQueue.main.async {
            answer.formats = open()
            done.signal()
        }
        return done.wait(timeout: .now() + 1) == .success ? answer.formats : (nil, nil)
    }

    /// Opens the platform library: the one TKP_PLATFORM_LIBRARY names, or the default.
    @discardableResult static func open() -> (output: SoundFormat?, input: SoundFormat?) {
        guard !isOpen else { return formats }
        isOpen = true
        let path = ProcessInfo.processInfo.environment["TKP_PLATFORM_LIBRARY"] ?? "libTunkiPlatform.dylib"
        guard let library = dlopen(path, RTLD_NOW | RTLD_LOCAL), let symbol = dlsym(library, "TKPGetInterface") else { return formats }
        guard let table = unsafeBitCast(symbol, to: TKPGetInterfaceFunction.self)(UInt32(kTKPVersion)) else { return formats }
        let host = kept(TKPHost(size: UInt32(MemoryLayout<TKPHost>.size), context: nil, deliverEvent: { _, _ in }))
        guard table.pointee.initialize(host) == .success,
              let extended = table.pointee.extension?(kTKPAudioExtension, UInt32(kTKPAudioVersion)) else { return formats }
        let found = extended.assumingMemoryBound(to: TKPAudioInterface.self)
        guard found.pointee.streamCreate != nil, found.pointee.streamStart != nil else { return formats }
        audio = found
        func format(_ direction: TKPAudioDirection) -> SoundFormat? {
            var format = TKPAudioFormat()
            format.size = UInt32(MemoryLayout<TKPAudioFormat>.size)
            guard found.pointee.preferredFormat?(direction, &format) == .success, format.sampleRate > 0, format.channels > 0 else { return nil }
            return SoundFormat(rate: format.sampleRate, channels: Int(format.channels))
        }
        formats = (format(.output), format(.input))
        return formats
    }
}

/// Runs something on the main thread: now if this is it, or as soon as it gets to it.
private func onMain(_ body: @escaping @MainActor @Sendable () -> Void) {
    if Thread.isMainThread { MainActor.assumeIsolated(body) } else { DispatchQueue.main.async { body() } }
}

/// A device's stream of samples, which asks for sound or hands it over on a thread of its own until it is stopped.
///
/// One for playing starts out with a thread that asks at the pace of a device, and nobody hears what it gets. The platform's device takes
/// over once it is open. Without one it stays that way, so that a program that waits for its sound to be played goes on.
final class DeviceStream: @unchecked Sendable {
    private let format: SoundFormat, isInput: Bool, exchange: (UnsafeMutableBufferPointer<Float>) -> Void
    /// Held while samples are exchanged, so that both threads never do it at once.
    private let exchanging = NSLock()
    private let lock = NSLock()
    private var isStopped = false, isLive = false
    @MainActor private var stream: TKPAudioStreamRef?

    init(_ format: SoundFormat, isInput: Bool, exchange: @escaping (UnsafeMutableBufferPointer<Float>) -> Void) {
        (self.format, self.isInput, self.exchange) = (format, isInput, exchange)
    }

    func start() {
        onMain { self.open() }
        guard !isInput, lock.withLock({ !isLive }) else { return }
        let thread = Thread { self.keepPace() }
        thread.name = "org.tunki.CoreAudio.pace"
        thread.qualityOfService = .userInteractive
        thread.start()
    }

    /// Asks for a hundredth of a second's sound a hundred times a second.
    private func keepPace() {
        let frames = max(Int(format.rate / 100), 1)
        let samples = UnsafeMutableBufferPointer<Float>.allocate(capacity: frames * format.channels)
        defer { samples.deallocate() }
        let start = DispatchTime.now().uptimeNanoseconds
        var played = 0
        while lock.withLock({ !isStopped && !isLive }) {
            exchanging.withLock { exchange(samples) }
            played += frames
            let due = start + UInt64(Double(played) / format.rate * 1e9), now = DispatchTime.now().uptimeNanoseconds
            if due > now { usleep(UInt32((due - now) / 1000)) }
        }
    }

    @MainActor private func open() {
        PlatformAudio.open()
        guard let audio = PlatformAudio.audio?.pointee, !lock.withLock({ isStopped }) else { return }
        var config = TKPAudioStreamConfig()
        config.size = UInt32(MemoryLayout<TKPAudioStreamConfig>.size)
        config.direction = isInput ? .input : .output
        config.format = TKPAudioFormat(size: UInt32(MemoryLayout<TKPAudioFormat>.size), sampleFormat: .float32, sampleRate: format.rate,
                                       channels: UInt32(format.channels))
        config.mode = .callback
        // The platform holds on to the stream until it is destroyed.
        config.context = Unmanaged.passRetained(self).toOpaque()
        config.render = { context, buffer, frames in
            guard let context, let buffer else { return }
            let stream = Unmanaged<DeviceStream>.fromOpaque(context).takeUnretainedValue()
            let samples = UnsafeMutableBufferPointer(start: buffer.assumingMemoryBound(to: Float.self), count: Int(frames) * stream.format.channels)
            stream.exchanging.withLock { stream.exchange(samples) }
        }
        var made: TKPAudioStreamRef?
        guard audio.streamCreate(&config, &made) == .success, let made else {
            Unmanaged.passUnretained(self).release()
            return
        }
        guard audio.streamStart(made) == .success else {
            audio.streamDestroy?(made)
            Unmanaged.passUnretained(self).release()
            return
        }
        stream = made
        lock.withLock { isLive = true }
    }

    func stop() {
        lock.withLock { isStopped = true }
        onMain {
            guard let audio = PlatformAudio.audio?.pointee, let stream = self.stream else { return }
            self.stream = nil
            audio.streamStop?(stream)
            audio.streamDestroy?(stream)
            Unmanaged.passUnretained(self).release()
        }
    }
}

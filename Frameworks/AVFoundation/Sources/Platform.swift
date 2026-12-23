internal import CTKP
import Foundation

/// The rate and the channels a device wants to be given.
struct SoundShape: Equatable, Sendable {
    let rate: Double, channels: Int
}

/// The loudspeaker of the platform library. The library is called on the main thread.
@MainActor enum Loudspeaker {
    private nonisolated static let lock = NSLock()
    /// What was found. The outer value is nil until the library was looked for.
    nonisolated(unsafe) private static var found: SoundShape??
    fileprivate static var audio: UnsafePointer<TKPAudioInterface>?

    /// Nil without a device. The first time, other threads wait for the main one.
    nonisolated static var shape: SoundShape? {
        if let found = lock.withLock({ found }) { return found }
        if Thread.isMainThread { MainActor.assumeIsolated { open() } } else { DispatchQueue.main.sync { open() } }
        return lock.withLock { found } ?? nil
    }

    /// Opens the platform library: the one TKP_PLATFORM_LIBRARY names, or the default.
    private static func open() {
        guard lock.withLock({ found }) == nil else { return }
        let shape = look()
        lock.withLock { found = .some(shape) }
    }
    private static func look() -> SoundShape? {
        let path = ProcessInfo.processInfo.environment["TKP_PLATFORM_LIBRARY"] ?? "libTunkiPlatform.dylib"
        guard let library = dlopen(path, RTLD_NOW | RTLD_LOCAL), let symbol = dlsym(library, "TKPGetInterface"),
              let table = unsafeBitCast(symbol, to: TKPGetInterfaceFunction.self)(UInt32(kTKPVersion)) else { return nil }
        // The platform keeps the table it is given.
        let host = UnsafeMutablePointer<TKPHost>.allocate(capacity: 1)
        host.initialize(to: TKPHost(size: UInt32(MemoryLayout<TKPHost>.size), context: nil, deliverEvent: { _, _ in }))
        guard table.pointee.initialize(host) == .success, let extended = table.pointee.extension?(kTKPAudioExtension, UInt32(kTKPAudioVersion)) else { return nil }
        let audio = extended.assumingMemoryBound(to: TKPAudioInterface.self)
        var format = TKPAudioFormat()
        format.size = UInt32(MemoryLayout<TKPAudioFormat>.size)
        guard audio.pointee.streamCreate != nil, audio.pointee.streamStart != nil, audio.pointee.preferredFormat?(.output, &format) == .success,
              format.sampleRate > 0, format.channels > 0 else { return nil }
        self.audio = audio
        return SoundShape(rate: format.sampleRate, channels: Int(format.channels))
    }
}

/// Plays what a function makes, which the device calls on a thread of its own until it is stopped.
final class SoundStream: @unchecked Sendable {
    private let shape: SoundShape, render: (Int) -> [[Float]]
    private var stream: TKPAudioStreamRef?, isStopped = false
    private let lock = NSLock()

    init(_ shape: SoundShape, render: @escaping (Int) -> [[Float]]) {
        (self.shape, self.render) = (shape, render)
        onMain { $0.open() }
    }
    private func onMain(_ body: @escaping @MainActor @Sendable (SoundStream) -> Void) {
        if Thread.isMainThread { MainActor.assumeIsolated { body(self) } } else { DispatchQueue.main.async { body(self) } }
    }
    @MainActor private func open() {
        guard let audio = Loudspeaker.audio?.pointee, !lock.withLock({ isStopped }) else { return }
        var config = TKPAudioStreamConfig()
        config.size = UInt32(MemoryLayout<TKPAudioStreamConfig>.size)
        config.direction = .output
        config.format = TKPAudioFormat(size: UInt32(MemoryLayout<TKPAudioFormat>.size), sampleFormat: .float32, sampleRate: shape.rate, channels: UInt32(shape.channels))
        config.mode = .callback
        // The platform holds on to the stream until it is destroyed.
        config.context = Unmanaged.passRetained(self).toOpaque()
        config.render = { context, buffer, frames in
            guard let context, let buffer else { return }
            let stream = Unmanaged<SoundStream>.fromOpaque(context).takeUnretainedValue(), channels = stream.shape.channels
            let samples = buffer.assumingMemoryBound(to: Float.self), planes = stream.render(Int(frames))
            for (channel, plane) in planes.enumerated() where channel < channels { for frame in 0..<Int(frames) { samples[frame * channels + channel] = plane[frame] } }
        }
        var made: TKPAudioStreamRef?
        guard audio.streamCreate(&config, &made) == .success, let made else { return Unmanaged.passUnretained(self).release() }
        stream = made
        _ = audio.streamStart(made)
    }
    func stop() {
        lock.withLock { isStopped = true }
        onMain { this in
            guard let audio = Loudspeaker.audio?.pointee, let stream = this.stream else { return }
            this.stream = nil
            audio.streamStop?(stream)
            audio.streamDestroy?(stream)
            Unmanaged.passUnretained(this).release()
        }
    }
}

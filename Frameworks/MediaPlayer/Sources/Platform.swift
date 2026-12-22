internal import CTKP
import Foundation
import MediaPlayerPrivate

/// Stores a value for as long as the program runs, as the platform keeps the tables it is given.
private func kept<Value>(_ value: Value) -> UnsafePointer<Value> {
    let pointer = UnsafeMutablePointer<Value>.allocate(capacity: 1)
    pointer.initialize(to: value)
    return UnsafePointer(pointer)
}

/// The media controls and media keys of the platform library's desktop extension. The library is called on the main thread,
/// and calls back there.
@MainActor final class PlatformMedia {
    static let shared = PlatformMedia()

    private var core: UnsafePointer<TKPInterface>?
    private var desktop: UnsafePointer<TKPDesktopInterface>?
    private var timer: (any DispatchSourceTimer)?
    private var isLoaded = false
    private var press: ((MediaKey) -> Void)?

    /// Opens the platform library the first time it is needed: the one TKP_PLATFORM_LIBRARY names, or the default.
    private func load() {
        guard !isLoaded else { return }
        isLoaded = true
        let path = ProcessInfo.processInfo.environment["TKP_PLATFORM_LIBRARY"] ?? "libTunkiPlatform.dylib"
        guard let library = dlopen(path, RTLD_NOW | RTLD_LOCAL), let symbol = dlsym(library, "TKPGetInterface") else { return }
        guard let table = unsafeBitCast(symbol, to: TKPGetInterfaceFunction.self)(UInt32(kTKPVersion)) else { return }
        let host = kept(TKPHost(size: UInt32(MemoryLayout<TKPHost>.size), context: nil, deliverEvent: { _, _ in }))
        guard table.pointee.initialize(host) == .success, let found = table.pointee.extension?(kTKPDesktopExtension, UInt32(kTKPDesktopVersion)) else { return }
        core = table
        desktop = found.assumingMemoryBound(to: TKPDesktopInterface.self)
    }

    /// Shows what is playing, or nothing.
    func show(_ playing: NowPlaying?) {
        // A program that has nothing to show needs no platform for it.
        guard playing != nil || isLoaded else { return }
        load()
        guard let playing else { return desktop?.pointee.clearNowPlaying?() ?? () }
        _ = desktop?.pointee.setNowPlaying?(playing.title, playing.artist, playing.duration, playing.position, playing.isPlaying)
    }

    /// Reports the media keys from now on.
    func listen(_ press: @escaping (MediaKey) -> Void) {
        load()
        guard self.press == nil, let core, let start = desktop?.pointee.start else { return }
        self.press = press
        var handler = TKPDesktopHandler()
        handler.size = UInt32(MemoryLayout<TKPDesktopHandler>.size)
        handler.mediaKeyPressed = { _, key in
            let key: MediaKey? = switch key {
            case .playPause: .playPause
            case .next: .next
            case .previous: .previous
            case .stop: .stop
            default: nil
            }
            guard let key else { return }
            MainActor.assumeIsolated { PlatformMedia.shared.press?(key) }
        }
        guard start(kept(handler)) == .success else { return }
        let timer = DispatchSource.makeTimerSource(queue: .main)
        timer.schedule(deadline: .now(), repeating: .milliseconds(50), leeway: .milliseconds(10))
        timer.setEventHandler { _ = core.pointee.pumpEvents(0) }
        self.timer = timer
        timer.resume()
    }
}

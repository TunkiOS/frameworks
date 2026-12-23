// The MusicKit provider: C functions that some library loaded in the process
// may export to answer for Apple Music. They are looked up by name in every
// image of the process; each one that is missing makes its question answer
// "no" (denied, stopped, refused). README.md lists the contract.
import Foundation

enum Provider {
    /// The callback handed to the authorization request: the resulting status
    /// and the context pointer the request was given.
    typealias Completion = @convention(c) (Int32, UnsafeMutableRawPointer?) -> Void

    /// Finds a provider function's address by name. Tests replace it to stand
    /// in for a provider; the default searches the whole process.
    nonisolated(unsafe) static var lookup: (String) -> UnsafeMutableRawPointer? = { name in
        // RTLD_DEFAULT: every image loaded in the process.
        dlsym(UnsafeMutableRawPointer(bitPattern: -2), name)
    }

    private static func function<F>(_ name: String, _ type: F.Type) -> F? {
        guard let address = lookup(name) else { return nil }
        return unsafeBitCast(address, to: type)
    }

    // MARK: Authorization

    /// The provider's status number, or nil with no provider.
    static var authorizationStatus: Int32? {
        function("musickit_provider_authorization_status", (@convention(c) () -> Int32).self)?()
    }

    /// Whether the signed-in user's subscription can play the catalog.
    static var canPlayCatalog: Bool {
        function("musickit_provider_can_play_catalog", (@convention(c) () -> Bool).self)?() ?? false
    }

    /// Holds the waiting task across the C callback.
    private final class Pending {
        let continuation: CheckedContinuation<Int32, Never>
        init(_ continuation: CheckedContinuation<Int32, Never>) { self.continuation = continuation }
    }

    /// Asks the provider for access and waits for its answer. Without a
    /// provider the answer is 1, denied.
    static func requestAuthorization() async -> Int32 {
        typealias Request = @convention(c) (Completion?, UnsafeMutableRawPointer?) -> Void
        guard let request = function("musickit_provider_request_authorization", Request.self) else { return 1 }
        return await withCheckedContinuation { continuation in
            let context = Unmanaged.passRetained(Pending(continuation)).toOpaque()
            request({ status, context in
                guard let context else { return }
                Unmanaged<Pending>.fromOpaque(context).takeRetainedValue().continuation.resume(returning: status)
            }, context)
        }
    }

    // MARK: Playback

    /// The kinds of catalog container the provider plays, by number.
    enum ContainerKind: Int32 {
        case album = 1
        case playlist = 2
        case station = 3
    }

    /// Starts playing a container of the catalog; false when the provider
    /// refuses it or there is none.
    static func play(_ kind: ContainerKind, identifier: String) -> Bool {
        typealias Play = @convention(c) (Int32, UnsafePointer<CChar>) -> Bool
        guard let play = function("musickit_provider_play_container", Play.self) else { return false }
        return identifier.withCString { play(kind.rawValue, $0) }
    }

    /// The provider's playback state: 0 stopped, 1 playing, 2 paused.
    static var playbackState: Int32 {
        function("musickit_provider_playback_state", (@convention(c) () -> Int32).self)?() ?? 0
    }

    /// The position in the current item, in milliseconds.
    static var position: Int64 {
        function("musickit_provider_position", (@convention(c) () -> Int64).self)?() ?? 0
    }

    /// The commands without arguments or answer.
    enum Command: String {
        case play = "musickit_provider_play"
        case pause = "musickit_provider_pause"
        case stop = "musickit_provider_stop"
        case skipToNext = "musickit_provider_skip_to_next"
        case skipToPrevious = "musickit_provider_skip_to_previous"
    }

    static func send(_ command: Command) {
        function(command.rawValue, (@convention(c) () -> Void).self)?()
    }
}

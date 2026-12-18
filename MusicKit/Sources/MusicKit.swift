// MusicKit: the app's authorization to use Apple Music. This overlay has no
// music service behind it, so access is always reported as denied. The
// declarations are the framework's own, which programs bind to by Swift
// symbol, so library evolution is on and the types are resilient.
import Foundation

/// Gates an app's access to the Apple Music catalog and the user's library.
@available(iOS 15.0, macOS 12.0, tvOS 15.0, watchOS 8.0, visionOS 1.0, *)
public struct MusicAuthorization {
    /// The current authorization state; always `.denied` here.
    public static var currentStatus: MusicAuthorization.Status { .denied }

    /// Asks for access and returns the resulting state; always `.denied` here.
    public static func request() async -> MusicAuthorization.Status { .denied }
}

@available(iOS 15.0, macOS 12.0, tvOS 15.0, watchOS 8.0, visionOS 1.0, *)
extension MusicAuthorization {
    /// The states an app's access to Apple Music can be in.
    public enum Status: String, Sendable {
        /// The user has not been asked yet.
        case notDetermined
        /// The user, or the system, refused access.
        case denied
        /// Access is blocked by restrictions the user cannot change.
        case restricted
        /// Access was granted.
        case authorized
    }
}

@available(iOS 15.0, macOS 12.0, tvOS 15.0, watchOS 8.0, visionOS 1.0, *)
extension MusicAuthorization.Status: CustomStringConvertible {
    /// The case name as text.
    public var description: String { rawValue }
}

#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif

/// Registration state on a host without a push service.
public final class PushRegistration {
    /// Creates an empty registration.
    public init() {}
    /// Push types selected by the client.
    public var desiredTypes: Set<String>?
    /// Returns the token for a requested type, when a service provides one.
    public func token(forType type: String) -> Data? { nil }
}

/// Empty values used by placeholder credentials and payloads.
public enum UnavailablePush {
    /// Default push type.
    public static let type = "PKPushTypeVoIP"
    /// Whether an unavailable notification requires reporting a call.
    public static let mustReport = false
    /// Empty token bytes.
    public static var token: Data { Data() }
    /// Empty payload.
    public static var payload: [AnyHashable: Any] { [:] }
}

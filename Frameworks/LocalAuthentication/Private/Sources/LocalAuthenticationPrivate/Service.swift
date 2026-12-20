#if canImport(FoundationEssentials)
import FoundationEssentials
import class Foundation.NSError
#else
import Foundation
#endif

/// Authenticates on a system with neither passcode nor biometric credentials.
public final class AuthenticationContext {
    /// Creates a context with default configuration.
    public init() {}
    /// Title of the fallback action.
    public var fallbackTitle: String?
    /// Title of the cancellation action.
    public var cancelTitle: String?
    /// Explanation supplied by the caller.
    public var reason = ""
    /// Interval during which authentication may be reused.
    public var reuseDuration: TimeInterval = 0
    /// Whether interaction may be used for authentication.
    public var interactionNotAllowed = false
    /// The failure for an unevaluable authentication policy.
    public var failure: NSError {
        NSError(domain: "com.apple.LocalAuthentication", code: -5)
    }
    /// Reports whether a policy can be evaluated.
    public func canEvaluate(policy: Int) -> Bool { false }
    /// Completes an attempt with the unavailable passcode error.
    public func evaluate(policy: Int, reply: (Bool, NSError?) -> Void) { reply(false, failure) }
    /// Invalidates the context.
    public func invalidate() {}
    /// Reports whether a credential was installed.
    public func setCredential(_ credential: Data?, type: Int) -> Bool { false }
    /// Reports whether a credential is present.
    public func isCredentialSet(type: Int) -> Bool { false }
}

#if canImport(FoundationEssentials)
import FoundationEssentials
import class Foundation.NSError
#else
import Foundation
#endif

/// Numeric values of the evaluation policies.
public enum AuthenticationPolicy: Int, Sendable {
    /// Biometry only.
    case biometrics = 1
    /// Biometry or passcode.
    case deviceOwner = 2
    /// A companion device or passcode.
    case companion = 3
    /// Biometry, a companion device or passcode.
    case biometricsOrCompanion = 4
    /// Wrist detection on a watch.
    case wristDetection = 5

    /// The failure a device with no passcode and no biometric or companion hardware gives.
    var unavailableFailure: AuthenticationFailure {
        switch self {
        case .biometrics: .biometryNotAvailable
        case .deviceOwner: .passcodeNotSet
        case .companion, .biometricsOrCompanion: .companionNotAvailable
        case .wristDetection: .passcodeNotSet
        }
    }
}

/// Authenticates on a system with neither passcode nor biometric credentials.
public final class AuthenticationContext {
    private var invalidated = false
    private var credentials = Set<Int>()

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
    /// Legacy limit on biometric failures; stored and otherwise ignored.
    public var maxBiometryFailures: Int?
    /// The failure for an unevaluable device-owner policy.
    public var failure: NSError { AuthenticationFailure.passcodeNotSet.error }

    /// The failure to report for a policy value, or nil when the policy can be evaluated.
    public func failure(forPolicy policy: Int) -> NSError? {
        if invalidated { return AuthenticationFailure.invalidContext.error }
        guard let known = AuthenticationPolicy(rawValue: policy) else {
            return AuthenticationFailure.authenticationFailed.error
        }
        return known.unavailableFailure.error
    }
    /// Reports whether a policy can be evaluated.
    public func canEvaluate(policy: Int) -> Bool { failure(forPolicy: policy) == nil }
    /// Completes an attempt with the failure the policy gives on this system.
    public func evaluate(policy: Int, reply: (Bool, NSError?) -> Void) {
        if interactionNotAllowed, !invalidated {
            reply(false, AuthenticationFailure.notInteractive.error)
            return
        }
        reply(false, failure(forPolicy: policy) ?? AuthenticationFailure.authenticationFailed.error)
    }
    /// Completes an access control evaluation, which cannot succeed on this system.
    public func evaluateAccessControl(reply: (Bool, NSError?) -> Void) {
        reply(false, invalidated ? AuthenticationFailure.invalidContext.error : AuthenticationFailure.passcodeNotSet.error)
    }
    /// Invalidates the context.
    public func invalidate() { invalidated = true }
    /// Installs a credential, or removes it when nil; only known kinds are accepted.
    public func setCredential(_ credential: Data?, type: Int) -> Bool {
        guard !invalidated, type == 0 || type == -3 else { return false }
        if credential == nil {
            credentials.remove(type)
            return true
        }
        credentials.insert(type)
        return true
    }
    /// Reports whether a credential is present.
    public func isCredentialSet(type: Int) -> Bool { credentials.contains(type) }
}

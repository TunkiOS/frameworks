/// An authentication error: the domain it belongs to and its code.
public struct Failure: Error, Sendable, Equatable {
    /// The error domain.
    public var domain: String
    /// The error code.
    public var code: Int

    /// Creates a failure from a domain and code.
    public init(domain: String, code: Int) {
        self.domain = domain
        self.code = code
    }
}

/// The ways authentication fails, numbered as the error domain numbers them.
public enum AuthenticationFailure: Int, Sendable {
    /// The user could not be verified.
    case authenticationFailed = -1
    /// The user dismissed the request.
    case userCancel = -2
    /// The user chose the fallback method.
    case userFallback = -3
    /// The system ended the request.
    case systemCancel = -4
    /// The device has no passcode.
    case passcodeNotSet = -5
    /// No biometric sensor can be used.
    case biometryNotAvailable = -6
    /// No biometric identity is enrolled.
    case biometryNotEnrolled = -7
    /// Biometry is locked after failed attempts.
    case biometryLockout = -8
    /// The app invalidated the context.
    case appCancel = -9
    /// The context is invalidated.
    case invalidContext = -10
    /// No companion device can be used.
    case companionNotAvailable = -11
    /// The external biometric device is not paired.
    case biometryNotPaired = -12
    /// The external biometric device is not connected.
    case biometryDisconnected = -13
    /// The supplied dimensions are not valid.
    case invalidDimensions = -14
    /// Interaction was needed but is not allowed.
    case notInteractive = -1004

    /// The domain that all of these errors share.
    public static let domain = "com.apple.LocalAuthentication"

    /// This failure as an error value in the shared domain.
    public var error: Failure { Failure(domain: Self.domain, code: rawValue) }
}

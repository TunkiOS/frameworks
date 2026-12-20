import class Foundation.NSError

/// Device-attestation behavior when no attestation backend is available.
public enum DeviceAttestation {
    /// The error domain shared by the device check adapters.
    public static let errorDomain = "com.apple.devicecheck.error"

    /// Reports that tokens and keys cannot be generated.
    public static var isSupported: Bool { false }
    /// Invokes the completion with the feature-unavailable error.
    public static func completeUnavailable<Value>(_ completion: (Value?, NSError?) -> Void) {
        completion(nil, NSError(domain: errorDomain, code: 1))
    }
}

import Foundation
import LocalAuthenticationPrivate

@objc @implementation
extension LAContext {
    @nonobjc private let context = AuthenticationContext()
    @nonobjc private var cachedDomainState: LADomainState?

    var localizedFallbackTitle: String? {
        get { context.fallbackTitle }
        set { context.fallbackTitle = newValue }
    }
    var maxBiometryFailures: NSNumber? {
        get { context.maxBiometryFailures.map { NSNumber(value: $0) } }
        set { context.maxBiometryFailures = newValue?.intValue }
    }
    var localizedCancelTitle: String? {
        get { context.cancelTitle }
        set { context.cancelTitle = newValue }
    }
    var localizedReason: String {
        get { context.reason }
        set { context.reason = newValue }
    }
    var touchIDAuthenticationAllowableReuseDuration: TimeInterval {
        get { context.reuseDuration }
        set { context.reuseDuration = newValue }
    }
    var interactionNotAllowed: Bool {
        get { context.interactionNotAllowed }
        set { context.interactionNotAllowed = newValue }
    }
    var biometryType: LABiometryType { LABiometryType(rawValue: sharedEnvironment.snapshot.biometryType) ?? .none }
    var evaluatedPolicyDomainState: Data? { nil }
    var domainState: LADomainState {
        if let cachedDomainState { return cachedDomainState }
        let made = LADomainState.make(from: sharedEnvironment.snapshot)
        cachedDomainState = made
        return made
    }

    func canEvaluatePolicy(_ policy: LAPolicy, error: AutoreleasingUnsafeMutablePointer<NSError?>?) -> Bool {
        let failure = context.failure(forPolicy: policy.rawValue)
        error?.pointee = failure?.nsError
        return failure == nil
    }

    func evaluatePolicy(_ policy: LAPolicy, localizedReason: String, reply: @escaping (Bool, Error?) -> Void) {
        context.evaluate(policy: policy.rawValue) { reply($0, $1?.nsError) }
    }
    func invalidate() { context.invalidate() }
    func setCredential(_ credential: Data?, type: LACredentialType) -> Bool {
        context.setCredential(credential.map { [UInt8]($0) }, type: type.rawValue)
    }
    func isCredentialSet(_ type: LACredentialType) -> Bool { context.isCredentialSet(type: type.rawValue) }

    @objc(evaluateAccessControl:operation:localizedReason:reply:)
    func evaluateAccessControl(_ accessControl: SecAccessControl, operation: LAAccessControlOperation, localizedReason: String, reply: @escaping (Bool, Error?) -> Void) {
        context.evaluateAccessControl { reply($0, $1?.nsError) }
    }
}

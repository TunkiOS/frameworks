import Foundation
import LocalAuthenticationPrivate


@objc @implementation
extension LAContext {
    @nonobjc private let context = AuthenticationContext()

    var localizedFallbackTitle: String? {
        get { context.fallbackTitle }
        set { context.fallbackTitle = newValue }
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
    var biometryType: LABiometryType { .none }
    var evaluatedPolicyDomainState: Data? { nil }

    func canEvaluatePolicy(_ policy: LAPolicy, error: AutoreleasingUnsafeMutablePointer<NSError?>?) -> Bool {
        let available = context.canEvaluate(policy: policy.rawValue)
        error?.pointee = available ? nil : context.failure
        return available
    }

    func evaluatePolicy(_ policy: LAPolicy, localizedReason: String, reply: @escaping (Bool, Error?) -> Void) {
        context.evaluate(policy: policy.rawValue) { reply($0, $1) }
    }
    func invalidate() { context.invalidate() }
    func setCredential(_ credential: Data?, type: LACredentialType) -> Bool {
        context.setCredential(credential, type: type.rawValue)
    }
    func isCredentialSet(_ type: LACredentialType) -> Bool { context.isCredentialSet(type: type.rawValue) }
}

import Foundation
import LocalAuthenticationPrivate

private let unauthorized = AuthenticationFailure.authenticationFailed.error.nsError

@objc @implementation
extension LAPrivateKey {
    @nonobjc fileprivate final var counterpart: LAPublicKey?

    var publicKey: LAPublicKey { counterpart! }

    @objc(signData:secKeyAlgorithm:completion:)
    func sign(_ data: Data, algorithm: SecKeyAlgorithm, completion handler: @escaping (Data?, Error?) -> Void) {
        handler(nil, unauthorized)
    }
    @objc(canSignUsingSecKeyAlgorithm:)
    func canSign(using algorithm: SecKeyAlgorithm) -> Bool { false }
    @objc(decryptData:secKeyAlgorithm:completion:)
    func decrypt(_ data: Data, algorithm: SecKeyAlgorithm, completion handler: @escaping (Data?, Error?) -> Void) {
        handler(nil, unauthorized)
    }
    @objc(canDecryptUsingSecKeyAlgorithm:)
    func canDecrypt(using algorithm: SecKeyAlgorithm) -> Bool { false }
    @objc(exchangeKeysWithPublicKey:secKeyAlgorithm:secKeyParameters:completion:)
    func exchangeKeys(publicKey: Data, algorithm: SecKeyAlgorithm, parameters: [AnyHashable: Any], completion handler: @escaping (Data?, Error?) -> Void) {
        handler(nil, unauthorized)
    }
    @objc(canExchangeKeysUsingSecKeyAlgorithm:)
    func canExchangeKeys(using algorithm: SecKeyAlgorithm) -> Bool { false }

    @nonobjc static func make(for saved: PersistedRightModel) -> LAPrivateKey {
        let made = LocalAuthentication.make(LAPrivateKey.self)
        made.counterpart = LocalAuthentication.make(LAPublicKey.self)
        return made
    }
}

@objc @implementation
extension LAPublicKey {
    @objc(exportBytesWithCompletion:)
    func exportBytes(completion handler: @escaping (Data?, Error?) -> Void) {
        handler(nil, unauthorized)
    }
    @objc(encryptData:secKeyAlgorithm:completion:)
    func encrypt(_ data: Data, algorithm: SecKeyAlgorithm, completion handler: @escaping (Data?, Error?) -> Void) {
        handler(nil, unauthorized)
    }
    @objc(canEncryptUsingSecKeyAlgorithm:)
    func canEncrypt(using algorithm: SecKeyAlgorithm) -> Bool { false }
    @objc(verifyData:signature:secKeyAlgorithm:completion:)
    func verify(_ signedData: Data, signature: Data, algorithm: SecKeyAlgorithm, completion handler: @escaping (Error?) -> Void) {
        handler(unauthorized)
    }
    @objc(canVerifyUsingSecKeyAlgorithm:)
    func canVerify(using algorithm: SecKeyAlgorithm) -> Bool { false }
}

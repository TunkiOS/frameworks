import Foundation
import LocalAuthenticationPrivate

private let sharedModel = RightStoreModel()
private let sharedStoreObject: LARightStore = make(LARightStore.self)

@objc @implementation
extension LARightStore {
    @objc(sharedStore)
    class var shared: LARightStore { sharedStoreObject }

    @objc(rightForIdentifier:completion:)
    func right(forIdentifier identifier: String, completion handler: @escaping (LAPersistedRight?, Error?) -> Void) {
        guard let found = sharedModel.right(forIdentifier: identifier) else {
            handler(nil, AuthenticationFailure.authenticationFailed.error.nsError)
            return
        }
        handler(LAPersistedRight.make(from: found), nil)
    }

    @objc(saveRight:identifier:completion:)
    func saveRight(_ right: LARight, identifier: String, completion handler: @escaping (LAPersistedRight?, Error?) -> Void) {
        let saved = sharedModel.save(right.rightModel, identifier: identifier)
        handler(LAPersistedRight.make(from: saved), nil)
    }

    @objc(saveRight:identifier:secret:completion:)
    func saveRight(_ right: LARight, identifier: String, secret: Data, completion handler: @escaping (LAPersistedRight?, Error?) -> Void) {
        let saved = sharedModel.save(right.rightModel, identifier: identifier, secret: [UInt8](secret))
        handler(LAPersistedRight.make(from: saved), nil)
    }

    @objc(removeRight:completion:)
    func removeRight(_ right: LAPersistedRight, completion handler: @escaping (Error?) -> Void) {
        handler(sharedModel.remove(identifier: right.identifierValue) ? nil : AuthenticationFailure.authenticationFailed.error.nsError)
    }

    @objc(removeRightForIdentifier:completion:)
    func removeRight(forIdentifier identifier: String, completion handler: @escaping (Error?) -> Void) {
        handler(sharedModel.remove(identifier: identifier) ? nil : AuthenticationFailure.authenticationFailed.error.nsError)
    }

    @objc(removeAllRightsWithCompletion:)
    func removeAllRights(completion handler: @escaping (Error?) -> Void) {
        sharedModel.removeAll()
        handler(nil)
    }
}

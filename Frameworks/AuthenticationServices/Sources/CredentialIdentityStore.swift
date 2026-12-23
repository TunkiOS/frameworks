import Foundation

// Nothing fills in passwords here, so the store is as one whose program the person hasn't turned on: it is empty and stays so.
@objc @implementation
extension ASCredentialIdentityStore {
    @nonobjc private static let theStore = ASCredentialIdentityStore()

    @objc(sharedStore)
    class var shared: ASCredentialIdentityStore { theStore }

    /// Calls a block with the error of a store that is off.
    @nonobjc final private func refuse(_ completion: ((Bool, (any Error)?) -> Void)?) {
        guard let completion else { return }
        DispatchQueue.global().async { completion(false, ASCredentialIdentityStoreError(.storeDisabled)) }
    }

    @objc(getCredentialIdentityStoreStateWithCompletion:)
    func getState(_ completion: @escaping (ASCredentialIdentityStoreState) -> Void) {
        DispatchQueue.global().async { completion(ASCredentialIdentityStoreState()) }
    }

    @objc(getCredentialIdentitiesForService:credentialIdentityTypes:completionHandler:)
    func __getCredentialIdentities(forService serviceIdentifier: ASCredentialServiceIdentifier?, credentialIdentityTypes: ASCredentialIdentityStore.IdentityTypes, completionHandler: @escaping ([any ASCredentialIdentity]) -> Void) {
        DispatchQueue.global().async { completionHandler([]) }
    }

    @objc(saveCredentialIdentities:completion:)
    func saveCredentialIdentities(_ credentialIdentities: [ASPasswordCredentialIdentity], completion: ((Bool, (any Error)?) -> Void)? = nil) { refuse(completion) }

    @objc(saveCredentialIdentityEntries:completion:)
    func saveCredentialIdentities(_ credentialIdentities: [any ASCredentialIdentity], completion: ((Bool, (any Error)?) -> Void)? = nil) { refuse(completion) }

    @objc(removeCredentialIdentities:completion:)
    func removeCredentialIdentities(_ credentialIdentities: [ASPasswordCredentialIdentity], completion: ((Bool, (any Error)?) -> Void)? = nil) { refuse(completion) }

    @objc(removeCredentialIdentityEntries:completion:)
    func removeCredentialIdentities(_ credentialIdentities: [any ASCredentialIdentity], completion: ((Bool, (any Error)?) -> Void)? = nil) { refuse(completion) }

    @objc(removeAllCredentialIdentitiesWithCompletion:)
    func removeAllCredentialIdentities(_ completion: ((Bool, (any Error)?) -> Void)? = nil) { refuse(completion) }

    @objc(replaceCredentialIdentitiesWithIdentities:completion:)
    func replaceCredentialIdentities(with newCredentialIdentities: [ASPasswordCredentialIdentity], completion: ((Bool, (any Error)?) -> Void)? = nil) { refuse(completion) }

    @objc(replaceCredentialIdentityEntries:completion:)
    func replaceCredentialIdentities(_ newCredentialIdentities: [any ASCredentialIdentity], completion: ((Bool, (any Error)?) -> Void)? = nil) { refuse(completion) }
}

@objc @implementation
extension ASCredentialIdentityStoreState {
    @objc(enabled)
    var isEnabled: Bool { @objc(isEnabled) get { false } }
    var supportsIncrementalUpdates: Bool { false }
}

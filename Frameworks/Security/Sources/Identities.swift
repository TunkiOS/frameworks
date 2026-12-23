import Foundation
import SecurityPrivate

/// What is behind a SecIdentityRef: a certificate and its private key.
final class Identity: SecurityObject {
    override class var type: CFTypeID { ObjectType.identity }
    let certificate: CertificateReference
    let key: Key
    init(_ certificate: CertificateReference, _ key: Key) { (self.certificate, self.key) = (certificate, key) }
    override func isEqual(_ object: Any?) -> Bool { (object as? Identity)?.certificate == certificate }
    override var hash: Int { certificate.hash }
}

@_cdecl("SecIdentityCopyCertificate") public func copyIdentityCertificate(_ identity: AnyObject?, _ result: Output) -> OSStatus {
    guard let identity = identity as? Identity else { return errSecParam }
    result.give(identity.certificate)
    return errSecSuccess
}

@_cdecl("SecIdentityCopyPrivateKey") public func copyIdentityKey(_ identity: AnyObject?, _ result: Output) -> OSStatus {
    guard let identity = identity as? Identity else { return errSecParam }
    result.give(identity.key)
    return errSecSuccess
}

@_cdecl("SecIdentityCreate") public func createIdentity(_ allocator: AnyObject?, _ certificate: AnyObject?, _ key: AnyObject?) -> Unmanaged<AnyObject>? {
    guard let certificate = certificate as? CertificateReference, let key = key as? Key, key.material.isPrivate,
          key.material.publicKey.external == certificate.certificate.key?.external else { return nil }
    return owned(Identity(certificate, key))
}

@_cdecl("SecIdentityCreateWithCertificate") public func findIdentity(_ keychains: AnyObject?, _ certificate: AnyObject?, _ result: Output) -> OSStatus {
    status {
        guard let certificate = certificate as? CertificateReference else { throw Failure(errSecParam) }
        guard let external = certificate.certificate.key?.external else { throw Failure(errSecItemNotFound) }
        let items = try withItems { list in
            list.items.first { item in item.keyMaterial.map { $0.isPrivate && $0.publicKey.external == external } ?? false }
        }
        guard let key = items.map(makeReference) as? Key else { throw Failure(errSecItemNotFound) }
        result.give(Identity(certificate, key))
    }
}

/// Nobody can have said which identity to use for what.
@_cdecl("SecIdentityCopyPreference")
public func copyIdentityPreference(_ name: AnyObject?, _ usage: UInt32, _ issuers: AnyObject?, _ result: Output) -> OSStatus { errSecItemNotFound }
@_cdecl("SecIdentityCopyPreferred")
public func copyPreferredIdentity(_ name: AnyObject?, _ usage: AnyObject?, _ issuers: AnyObject?) -> Unmanaged<AnyObject>? { nil }

/// Goes through the identities in the keychain.
final class IdentitySearch: SecurityObject {
    override class var type: CFTypeID { ObjectType.identitySearch }
    var rest: ArraySlice<Identity>
    init(_ identities: [Identity]) { rest = identities[...] }
}

private func createSearch(_ result: Output) -> OSStatus {
    status {
        result.give(IdentitySearch(try withItems { list in
            var query = ItemQuery(itemClass: ItemKey.identity, attributes: [:])
            query.synchronizing = .any
            return list.identities(query).compactMap(identity)
        }))
    }
}

@_cdecl("SecIdentitySearchCreate") public func createIdentitySearch(_ keychains: AnyObject?, _ usage: UInt32, _ result: Output) -> OSStatus { createSearch(result) }

@_cdecl("SecIdentitySearchCopyNext") public func nextIdentity(_ search: AnyObject?, _ result: Output) -> OSStatus {
    status {
        guard let search = search as? IdentitySearch else { throw Failure(errSecInvalidSearchReference) }
        guard let next = search.rest.popFirst() else { throw Failure(errSecItemNotFound) }
        result.give(next)
    }
}

// MARK: PKCS #12

@_cdecl("SecPKCS12Import") public func importPKCS12(_ data: AnyObject?, _ options: AnyObject?, _ result: Output) -> OSStatus {
    status {
        guard let data = data as? Data, let options = options as? [String: Any] else { throw Failure(errSecParam) }
        guard let password = options[kSecImportExportPassphrase as String] as? String else { throw Failure(-25260) }
        let file: PKCS12
        do throws(PKCS12.Failure) { file = try PKCS12(data, password: password) } catch { throw Failure(error == .wrongPassword ? errSecAuthFailed : errSecDecode) }
        var items: [[String: Any]] = []
        for (material, name, certificates) in file.identities {
            let key = Key(material), chain = certificates.map(CertificateReference.init), identity = Identity(chain[0], key)
            var item: [String: Any] = [kSecImportItemIdentity as String: identity, kSecImportItemCertChain as String: chain,
                                       kSecImportItemTrust as String: Trust(chain, [Policy(.basic)])]
            item[kSecImportItemLabel as String] = name
            items.append(item)
            #if os(macOS)
            // Here the items also go to the keychain, unless the program says otherwise. That key's constant is only for new versions.
            if options["memory"] as? Bool != true {
                if let name { key.attributes[ItemKey.label] = .string(name) }
                for object in [key, chain[0]] { do { try keep(object) } catch let failure as Failure where failure.status == errSecDuplicateItem {} }
            }
            #endif
        }
        result.give(items as NSArray)
    }
}

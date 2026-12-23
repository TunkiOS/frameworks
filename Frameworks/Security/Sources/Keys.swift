import Foundation
import SecurityPrivate

/// What is behind a SecKeyRef.
final class Key: SecurityObject {
    override class var type: CFTypeID { ObjectType.key }
    let material: KeyMaterial
    /// The attributes the program made it with, for when it goes to the keychain.
    var attributes: [String: ItemValue] = [:]

    init(_ material: KeyMaterial) { self.material = material }

    override func isEqual(_ object: Any?) -> Bool {
        guard let other = (object as? Key)?.material else { return false }
        return other.isPrivate == material.isPrivate && other.isRSA == material.isRSA && other.external == material.external
    }
    override var hash: Int { material.label.hashValue }
    override var description: String {
        "<SecKeyRef \(material.isRSA ? "RSA" : "EC") \(material.isPrivate ? "private" : "public"), \(material.bits) bits>"
    }

    /// Whether the key was made here, not from data.
    var isGenerated = false

    /// The size of a block of an RSA key, and of a number of a curve.
    ///
    /// QUIRK: a key for a curve that was generated on a Mac says how long its signatures can be, and so does its public key. Observed on macOS
    /// 27.0; Tests/main.m, "keys".
    var blockSize: Int {
        guard !material.isRSA else { return material.blockSize }
        let number = (material.bits + 7) / 8
#if os(macOS)
        guard isGenerated else { return number }
        let content = 2 * (number + 3)
        return content + (content < 128 ? 2 : 3)
#else
        return number
#endif
    }
}

/// The number of an error of a key's operation.
///
/// QUIRK: these were observed on macOS 27.0; Tests/main.m, "failures of keys".
private func failure(_ error: any Error, _ algorithm: KeyAlgorithm, _ data: Data, _ key: KeyMaterial, isDecrypting: Bool) -> Failure {
    guard error as? KeyFailure != .unsupported, isDecrypting else { return Failure(errSecParam) }
    switch algorithm {
    case .encrypt(.pkcs1, _): return Failure(errSecInvalidData)
    case .ecies: return Failure(data.count < key.publicKey.external.count + 16 ? errSecParam : errSecMismatch)
    default: return Failure(errSecParam)
    }
}
private let errSecInvalidData: OSStatus = -67673, errSecMismatch: OSStatus = -67712, errSecBadSignature: OSStatus = -67808, errSecNoSignature: OSStatus = -67688

private func algorithm(_ name: AnyObject?, _ key: Key, _ operation: KeyOperation) throws -> KeyAlgorithm {
    guard let name = name as? String, let algorithm = KeyAlgorithm(name: name), key.material.supports(operation, algorithm) else {
        throw Failure(errSecParam, "The key can't be used with this algorithm.")
    }
    return algorithm
}

private func isRSA(_ type: Any?) throws -> Bool {
    // The types are numbers in text, which some programs give as numbers.
    switch (type as? String) ?? (type as? NSNumber)?.stringValue {
    case let text? where text == kSecAttrKeyTypeRSA as String: true
    case let text? where text == kSecAttrKeyTypeECSECPrimeRandom as String: false
    case nil: throw Failure(errSecParam, "The attributes have no type of key.")
    default: throw Failure(errSecUnimplemented, "Keys of this type aren't implemented.")
    }
}

/// Makes a private key, and stores it and its public one if their attributes say so.
private func generate(_ parameters: [String: Any]) throws -> (Key, Key) {
    let isRSA = try isRSA(parameters[kSecAttrKeyType as String])
    guard parameters[kSecAttrTokenID as String] == nil else { throw Failure(errSecUnimplemented, "Keys on tokens aren't implemented.") }
    let size = parameters[kSecAttrKeySizeInBits as String]
    guard let bits = (size as? NSNumber)?.intValue ?? (size as? String).flatMap({ Int($0) }) else { throw Failure(errSecParam, "The attributes have no size of key.") }
    let material: KeyMaterial
    if isRSA {
        guard (1024...8192).contains(bits), bits % 8 == 0, let key = try? RSAKey.generate(bits: bits) else { throw Failure(errSecParam, "The size isn't one of RSA keys.") }
        material = KeyMaterial(key)
    } else {
        guard let curve = Curve(rawValue: bits) else { throw Failure(errSecParam, "There is no curve of this size.") }
        material = KeyMaterial(try ECKey.generate(curve))
    }
    let keys = (Key(material.publicKey), Key(material))
    (keys.0.isGenerated, keys.1.isGenerated) = (true, true)
    for (key, name) in [(keys.1, kSecPrivateKeyAttrs), (keys.0, kSecPublicKeyAttrs)] {
        let own = parameters[name as String] as? [String: Any] ?? [:]
        var all = parameters.merging(own) { $1 }
        all[kSecPrivateKeyAttrs as String] = nil
        all[kSecPublicKeyAttrs as String] = nil
        key.attributes = try itemAttributes(all).filter { $0.key != ItemKey.keySize && $0.key != ItemKey.keyType }
        // The public key is only kept if its own attributes say so.
        let isPermanent = (own[kSecAttrIsPermanent as String] ?? (key.material.isPrivate ? parameters[kSecAttrIsPermanent as String] : nil)) as? Bool ?? false
        if isPermanent { try keep(key) }
    }
    return keys
}

@_cdecl("SecKeyCreateRandomKey") public func createRandomKey(_ parameters: AnyObject?, _ error: Output) -> Unmanaged<AnyObject>? {
    object(error) { try generate(parameters as? [String: Any] ?? [:]).1 }
}

@_cdecl("SecKeyGeneratePair") public func generateKeyPair(_ parameters: AnyObject?, _ publicKey: Output, _ privateKey: Output) -> OSStatus {
    status {
        let keys = try generate(parameters as? [String: Any] ?? [:])
        publicKey.give(keys.0)
        privateKey.give(keys.1)
    }
}

@_cdecl("SecKeyCreateWithData") public func createKey(_ data: AnyObject?, _ attributes: AnyObject?, _ error: Output) -> Unmanaged<AnyObject>? {
    object(error) {
        let attributes = attributes as? [String: Any] ?? [:]
        guard let data = data as? Data else { throw Failure(errSecParam) }
        let isPrivate: Bool
        let isRSA = try isRSA(attributes[kSecAttrKeyType as String])
        switch (attributes[kSecAttrKeyClass as String] as? String) ?? (attributes[kSecAttrKeyClass as String] as? NSNumber)?.stringValue {
        case let text? where text == kSecAttrKeyClassPublic as String: isPrivate = false
        case let text? where text == kSecAttrKeyClassPrivate as String: isPrivate = true
        case nil: throw Failure(errSecParam, "The attributes have no class of key.")
        default: throw Failure(errSecUnimplemented, "Keys of this class aren't implemented.")
        }
        guard let material = try? KeyMaterial(external: data, isRSA: isRSA, isPrivate: isPrivate) else { throw Failure(errSecParam, "The data isn't such a key.") }
        let key = Key(material)
        key.attributes = try itemAttributes(attributes).filter { ![ItemKey.keySize, ItemKey.keyType, ItemKey.keyClass].contains($0.key) }
        return key
    }
}

@_cdecl("SecKeyCreateFromData") public func createOldKey(_ parameters: AnyObject?, _ data: AnyObject?, _ error: Output) -> Unmanaged<AnyObject>? {
    createKey(data, parameters, error)
}

@_cdecl("SecKeyCopyPublicKey") public func copyPublicKey(_ key: AnyObject?) -> Unmanaged<AnyObject>? {
    guard let key = key as? Key else { return nil }
    let publicKey = Key(key.material.publicKey)
    publicKey.isGenerated = key.isGenerated
    return owned(publicKey)
}

@_cdecl("SecKeyCopyExternalRepresentation") public func copyExternalKey(_ key: AnyObject?, _ error: Output) -> Unmanaged<AnyObject>? {
    object(error) {
        guard let key = key as? Key else { throw Failure(errSecParam) }
        return key.material.external as NSData
    }
}

@_cdecl("SecKeyGetBlockSize") public func keyBlockSize(_ key: AnyObject?) -> Int { (key as? Key)?.blockSize ?? 0 }

/// The attributes of a key.
///
/// QUIRK: the names without a constant are what macOS 27.0 has for keys that aren't in a keychain; Tests/main.m, "attributes of keys".
@_cdecl("SecKeyCopyAttributes") public func copyKeyAttributes(_ key: AnyObject?) -> Unmanaged<AnyObject>? {
    guard let material = (key as? Key)?.material else { return nil }
    let isPrivate = material.isPrivate
    let result: [String: Any] = [
        kSecClass as String: kSecClassKey, kSecAttrKeyClass as String: isPrivate ? kSecAttrKeyClassPrivate : kSecAttrKeyClassPublic,
        kSecAttrKeyType as String: material.isRSA ? kSecAttrKeyTypeRSA : kSecAttrKeyTypeECSECPrimeRandom,
        kSecAttrKeySizeInBits as String: material.bits, kSecAttrEffectiveKeySize as String: material.bits,
        kSecAttrApplicationLabel as String: material.label, kSecValueData as String: material.external,
        kSecAttrCanEncrypt as String: !isPrivate, kSecAttrCanVerify as String: !isPrivate, kSecAttrCanWrap as String: false,
        kSecAttrCanDecrypt as String: isPrivate, kSecAttrCanSign as String: isPrivate, kSecAttrCanUnwrap as String: isPrivate, kSecAttrCanDerive as String: true,
        kSecAttrIsPermanent as String: false, "priv": false, "modi": false, "sens": false, "asen": false, "extr": true, "next": false, "vyrc": false, "snrc": false,
    ]
    return owned(result as NSDictionary)
}

@_cdecl("SecKeyIsAlgorithmSupported") public func isAlgorithmSupported(_ key: AnyObject?, _ operation: Int, _ algorithm: AnyObject?) -> DarwinBoolean {
    guard let key = key as? Key, let operation = KeyOperation(rawValue: operation), let name = algorithm as? String,
          let algorithm = KeyAlgorithm(name: name) else { return false }
    return DarwinBoolean(key.material.supports(operation, algorithm))
}

@_cdecl("SecKeyCreateSignature")
public func createSignature(_ key: AnyObject?, _ name: AnyObject?, _ data: AnyObject?, _ error: Output) -> Unmanaged<AnyObject>? {
    object(error) {
        guard let key = key as? Key, let data = data as? Data else { throw Failure(errSecParam) }
        let algorithm = try algorithm(name, key, .sign)
        do { return try key.material.sign(data, algorithm) as NSData } catch { throw failure(error, algorithm, data, key.material, isDecrypting: false) }
    }
}

@_cdecl("SecKeyVerifySignature")
public func verifySignature(_ key: AnyObject?, _ name: AnyObject?, _ data: AnyObject?, _ signature: AnyObject?, _ error: Output) -> DarwinBoolean {
    do {
        guard let key = key as? Key, let data = data as? Data, let signature = signature as? Data else { throw Failure(errSecParam) }
        let algorithm = try algorithm(name, key, .verify)
        guard case .sign(let scheme, let hash, let hashesMessage) = algorithm else { throw Failure(errSecParam) }
        if let hash, !hashesMessage, data.count != hash.length { throw Failure(errSecParam, "The digest hasn't the length of the algorithm's.") }
        if key.material.verify(data, signature: signature, algorithm) { return true }
        // One that isn't even written as a signature is another error.
        throw Failure(scheme == .x962 && !isSignature(signature) ? errSecNoSignature : errSecBadSignature)
    } catch let failure {
        report(failure as? Failure ?? Failure(errSecInternalError), to: error)
        return false
    }
}

/// Whether data is a sequence of two numbers.
private func isSignature(_ data: Data) -> Bool { ECDSASignature.isWellFormed(data) }

@_cdecl("SecKeyCreateEncryptedData")
public func encrypt(_ key: AnyObject?, _ name: AnyObject?, _ data: AnyObject?, _ error: Output) -> Unmanaged<AnyObject>? {
    object(error) {
        guard let key = key as? Key, let data = data as? Data else { throw Failure(errSecParam) }
        let algorithm = try algorithm(name, key, .encrypt)
        do { return try key.material.encrypt(data, algorithm) as NSData } catch { throw failure(error, algorithm, data, key.material, isDecrypting: false) }
    }
}

@_cdecl("SecKeyCreateDecryptedData")
public func decrypt(_ key: AnyObject?, _ name: AnyObject?, _ data: AnyObject?, _ error: Output) -> Unmanaged<AnyObject>? {
    object(error) {
        guard let key = key as? Key, let data = data as? Data else { throw Failure(errSecParam) }
        let algorithm = try algorithm(name, key, .decrypt)
        do { return try key.material.decrypt(data, algorithm) as NSData } catch { throw failure(error, algorithm, data, key.material, isDecrypting: true) }
    }
}

@_cdecl("SecKeyCopyKeyExchangeResult")
public func exchangeKeys(_ key: AnyObject?, _ name: AnyObject?, _ other: AnyObject?, _ parameters: AnyObject?, _ error: Output) -> Unmanaged<AnyObject>? {
    object(error) {
        guard let key = key as? Key, let other = other as? Key else { throw Failure(errSecParam) }
        let algorithm = try algorithm(name, key, .exchange), parameters = parameters as? [String: Any] ?? [:]
        let size = (parameters[SecKeyKeyExchangeParameter.requestedSize.rawValue as String] as? NSNumber)?.intValue
        let info = parameters[SecKeyKeyExchangeParameter.sharedInfo.rawValue as String] as? Data ?? Data()
        guard !other.material.isRSA, other.material.bits == key.material.bits else { throw Failure(errSecMismatch, "The keys aren't of the same curve.") }
        do {
            return try key.material.exchange(with: other.material, algorithm, size: size, info: info) as NSData
        } catch { throw Failure(errSecParam) }
    }
}

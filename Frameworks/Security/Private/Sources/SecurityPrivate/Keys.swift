#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif

/// The SubjectPublicKeyInfo of X.509 (RFC 5280, 4.1.2.7).
public struct PublicKeyInfo: Sendable {
    static let rsa = "1.2.840.113549.1.1.1", ec = "1.2.840.10045.2.1"

    /// The object identifier of the key's type.
    public var algorithm: String
    /// That of the curve, or nil if there are other parameters or none.
    public var curve: String?
    /// The key as its type has it.
    public var key: Data

    public init?(_ der: Data) {
        guard let parts = DERElement(der)?.elements(DERElement.sequence), parts.count == 2,
              let names = parts[0].elements(DERElement.sequence), let algorithm = names.first?.identifier, let key = parts[1].bits else { return nil }
        (self.algorithm, curve, self.key) = (algorithm, names.count > 1 ? names[1].identifier : nil, key)
    }
}

/// What a key can be used for, with the numbers of the interface.
public enum KeyOperation: Int, Sendable {
    case sign = 0, verify, encrypt, decrypt, exchange
}

/// What an algorithm does, read from its name, such as "algid:sign:RSA:message-PSS:SHA256:SHA256:32".
public enum KeyAlgorithm: Equatable, Sendable {
    public enum Signature: Sendable { case pkcs1, pss, rsaRaw, x962, rfc4754 }
    public enum Encryption: Sendable { case pkcs1, oaep, raw }

    /// Signs a message that it hashes, or a digest. Without a hash the digest can be of any.
    case sign(Signature, HashKind?, hashesMessage: Bool)
    case encrypt(Encryption, HashKind?)
    case ecies(HashKind, derivesVector: Bool)
    /// Gives the shared secret, or what is derived from it.
    case exchange(HashKind?)

    public init?(name: String) {
        let parts = name.split(separator: ":", omittingEmptySubsequences: false)
        guard parts.count >= 3, parts[0] == "algid" else { return nil }
        let hash = parts.count > 4 ? HashKind(name: parts[4]) : nil
        switch (parts[1], parts[2], parts.count > 3 ? parts[3] : "") {
        case ("sign", "RSA", "raw"): self = .sign(.rsaRaw, nil, hashesMessage: false)
        case ("sign", "RSA", "digest-PKCS1v15"): self = .sign(.pkcs1, hash, hashesMessage: false)
        case ("sign", "RSA", "message-PKCS1v15") where hash != nil: self = .sign(.pkcs1, hash, hashesMessage: true)
        case ("sign", "RSA", "digest-PSS") where hash != nil: self = .sign(.pss, hash, hashesMessage: false)
        case ("sign", "RSA", "message-PSS") where hash != nil: self = .sign(.pss, hash, hashesMessage: true)
        case ("sign", "ECDSA", "RFC4754"): self = .sign(.rfc4754, nil, hashesMessage: false)
        case ("sign", "ECDSA", "digest-X962"): self = .sign(.x962, hash, hashesMessage: false)
        case ("sign", "ECDSA", "message-X962") where hash != nil: self = .sign(.x962, hash, hashesMessage: true)
        case ("sign", "ECDSA", "digest-RFC4754"): self = .sign(.rfc4754, hash, hashesMessage: false)
        case ("sign", "ECDSA", "message-RFC4754") where hash != nil: self = .sign(.rfc4754, hash, hashesMessage: true)
        case ("encrypt", "RSA", "raw"): self = .encrypt(.raw, nil)
        case ("encrypt", "RSA", "PKCS1"): self = .encrypt(.pkcs1, nil)
        case ("encrypt", "RSA", "OAEP") where hash != nil && parts.count == 5: self = .encrypt(.oaep, hash)
        case ("encrypt", "ECIES", "ECDH"), ("encrypt", "ECIES", "ECDHC"):
            // The curves here have a cofactor of one, so the two are the same.
            guard parts.count == 7, let hash = HashKind(name: parts[5]) else { return nil }
            switch parts[6] {
            case "AESGCM": self = .ecies(hash, derivesVector: false)
            case "AESGCM-KDFIV": self = .ecies(hash, derivesVector: true)
            default: return nil
            }
        case ("keyexchange", "ECDH", ""), ("keyexchange", "ECDHC", ""): self = .exchange(nil)
        case ("keyexchange", "ECDH", "KDFX963"), ("keyexchange", "ECDHC", "KDFX963"):
            guard let hash else { return nil }
            self = .exchange(hash)
        default: return nil
        }
    }

    /// Whether it is for RSA keys, and not for those on curves.
    public var isRSA: Bool {
        switch self {
        case .sign(let signature, _, _): signature == .pkcs1 || signature == .pss || signature == .rsaRaw
        case .encrypt: true
        case .ecies, .exchange: false
        }
    }
}

/// A public or private key.
public struct KeyMaterial: Sendable {
    public enum Kind: Sendable {
        case rsa(RSAKey)
        case ec(ECKey)
    }

    public let kind: Kind

    public init(_ key: RSAKey) { kind = .rsa(key) }
    public init(_ key: ECKey) { kind = .ec(key) }

    /// Reads a key from the form that programs get and give keys in.
    public init(external data: Data, isRSA: Bool, isPrivate: Bool) throws {
        kind = isRSA ? .rsa(try RSAKey(der: data, isPrivate: isPrivate)) : .ec(try ECKey(x963: data, isPrivate: isPrivate))
    }

    /// The key of a certificate, if it is of a type that is known here.
    public init?(_ info: PublicKeyInfo) {
        switch info.algorithm {
        case PublicKeyInfo.rsa:
            guard let key = try? RSAKey(der: info.key, isPrivate: false) else { return nil }
            kind = .rsa(key)
        case PublicKeyInfo.ec:
            guard let key = try? ECKey(x963: info.key, isPrivate: false), key.curve.identifier == info.curve else { return nil }
            kind = .ec(key)
        default: return nil
        }
    }

    /// The private key in a PrivateKeyInfo of PKCS #8 (RFC 5958), which can be of any of the types.
    public init?(pkcs8 der: Data) {
        guard let parts = DERElement(der)?.elements(DERElement.sequence), parts.count >= 3, let names = parts[1].elements(DERElement.sequence),
              let algorithm = names.first?.identifier, parts[2].tag == DERElement.octetString else { return nil }
        switch algorithm {
        case PublicKeyInfo.rsa:
            guard let key = try? RSAKey(der: parts[2].content, isPrivate: true) else { return nil }
            kind = .rsa(key)
        case PublicKeyInfo.ec:
            guard let curve = Curve.allCases.first(where: { $0.identifier == names.last?.identifier }),
                  let key = DERElement(parts[2].content)?.elements(DERElement.sequence), key.count >= 2, key[1].tag == DERElement.octetString,
                  let result = try? ECKey(scalar: key[1].content, on: curve) else { return nil }
            kind = .ec(result)
        default: return nil
        }
    }

    public var isRSA: Bool { if case .rsa = kind { true } else { false } }

    public var isPrivate: Bool {
        switch kind {
        case .rsa(let key): key.isPrivate
        case .ec(let key): key.isPrivate
        }
    }

    public var bits: Int {
        switch kind {
        case .rsa(let key): key.bits
        case .ec(let key): key.curve.rawValue
        }
    }

    /// The size of a block, or of a coordinate.
    public var blockSize: Int {
        switch kind {
        case .rsa(let key): key.blockSize
        case .ec(let key): key.curve.size
        }
    }

    /// The form that programs get and give keys in: PKCS #1 for RSA, X9.63 for the curves.
    public var external: Data {
        switch kind {
        case .rsa(let key): key.der
        case .ec(let key): key.x963
        }
    }

    public var publicKey: KeyMaterial {
        switch kind {
        case .rsa(let key): KeyMaterial(key.publicKey)
        case .ec(let key): KeyMaterial(key.publicKey)
        }
    }

    /// What both keys of a pair are found by: the SHA-1 of the public one.
    public var label: Data { HashKind.sha1.hash(publicKey.external) }

    /// Whether the key is of the right type and side for an algorithm, and long enough for its encoding.
    public func supports(_ operation: KeyOperation, _ algorithm: KeyAlgorithm) -> Bool {
        guard algorithm.isRSA == isRSA else { return false }
        switch (operation, algorithm) {
        case (.sign, .sign(let signature, let hash, _)), (.verify, .sign(let signature, let hash, _)):
            if signature == .pss, let hash, blockSize < 2 * hash.length + 2 { return false }
            return isPrivate == (operation == .sign)
        case (.encrypt, .encrypt(let padding, let hash)), (.decrypt, .encrypt(let padding, let hash)):
            if padding == .oaep, let hash, blockSize < 2 * hash.length + 2 { return false }
            return isPrivate == (operation == .decrypt)
        case (.encrypt, .ecies): return !isPrivate
        case (.decrypt, .ecies), (.exchange, .exchange): return isPrivate
        default: return false
        }
    }

    public func sign(_ data: Data, _ algorithm: KeyAlgorithm) throws -> Data {
        guard case .sign(let signature, let hash, let hashesMessage) = algorithm else { throw KeyFailure.unsupported }
        let digest = try digest(data, hash, hashesMessage)
        switch (kind, signature) {
        case (.rsa(let key), .pkcs1): return try key.signPKCS1(digest, hash: hash)
        case (.rsa(let key), .pss): return try key.signPSS(digest, hash: hash!)
        case (.rsa(let key), .rsaRaw): return try key.signRaw(digest)
        case (.ec(let key), .x962): return try key.sign(digest, isRaw: false)
        case (.ec(let key), .rfc4754): return try key.sign(digest, isRaw: true)
        default: throw KeyFailure.unsupported
        }
    }

    public func verify(_ data: Data, signature bytes: Data, _ algorithm: KeyAlgorithm) -> Bool {
        guard case .sign(let signature, let hash, let hashesMessage) = algorithm, let digest = try? digest(data, hash, hashesMessage) else { return false }
        switch (kind, signature) {
        case (.rsa(let key), .pkcs1): return key.verifyPKCS1(digest, signature: bytes, hash: hash)
        case (.rsa(let key), .pss): return key.verifyPSS(digest, signature: bytes, hash: hash!)
        case (.rsa(let key), .rsaRaw): return key.verifyRaw(digest, signature: bytes)
        case (.ec(let key), .x962): return key.verify(digest, signature: bytes, isRaw: false)
        case (.ec(let key), .rfc4754): return key.verify(digest, signature: bytes, isRaw: true)
        default: return false
        }
    }

    private func digest(_ data: Data, _ hash: HashKind?, _ hashesMessage: Bool) throws -> Data {
        guard let hash else { return data }
        if hashesMessage { return hash.hash(data) }
        guard data.count == hash.length else { throw KeyFailure.invalidInput }
        return data
    }

    public func encrypt(_ data: Data, _ algorithm: KeyAlgorithm) throws -> Data {
        switch (kind, algorithm) {
        case (.rsa(let key), .encrypt(.pkcs1, _)): try key.encryptPKCS1(data)
        case (.rsa(let key), .encrypt(.oaep, let hash?)): try key.encryptOAEP(data, hash: hash)
        case (.rsa(let key), .encrypt(.raw, _)): try key.encryptRaw(data)
        case (.ec(let key), .ecies(let hash, let derivesVector)): try key.encrypt(data, hash, derivesVector: derivesVector)
        default: throw KeyFailure.unsupported
        }
    }

    public func decrypt(_ data: Data, _ algorithm: KeyAlgorithm) throws -> Data {
        switch (kind, algorithm) {
        case (.rsa(let key), .encrypt(.pkcs1, _)): try key.decryptPKCS1(data)
        case (.rsa(let key), .encrypt(.oaep, let hash?)): try key.decryptOAEP(data, hash: hash)
        case (.rsa(let key), .encrypt(.raw, _)): try key.decryptRaw(data)
        case (.ec(let key), .ecies(let hash, let derivesVector)): try key.decrypt(data, hash, derivesVector: derivesVector)
        default: throw KeyFailure.unsupported
        }
    }

    /// The secret shared with another key, or as many bytes derived from it as asked for.
    public func exchange(with other: KeyMaterial, _ algorithm: KeyAlgorithm, size: Int?, info: Data) throws -> Data {
        guard case .exchange(let hash) = algorithm, case .ec(let key) = kind, case .ec(let otherKey) = other.kind else { throw KeyFailure.unsupported }
        let secret = try key.sharedSecret(with: otherKey)
        guard let hash else { return secret }
        guard let size, size > 0 else { throw KeyFailure.invalidInput }
        return ECKey.derive(secret, hash, info: info, count: size)
    }
}

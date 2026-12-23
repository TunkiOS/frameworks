#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif
internal import Crypto

/// The curves over prime fields that keys can be on.
public enum Curve: Int, Sendable, CaseIterable {
    case p256 = 256, p384 = 384, p521 = 521

    /// The size of a coordinate, and of a private key.
    public var size: Int { (rawValue + 7) / 8 }

    /// The object identifier of the curve.
    public var identifier: String {
        switch self {
        case .p256: "1.2.840.10045.3.1.7"
        case .p384: "1.3.132.0.34"
        case .p521: "1.3.132.0.35"
        }
    }
}

/// A digest that was made elsewhere.
private struct GivenDigest: Digest {
    static var byteCount: Int { 32 }
    let bytes: [UInt8]

    func withUnsafeBytes<R>(_ body: (UnsafeRawBufferPointer) throws -> R) rethrows -> R { try bytes.withUnsafeBytes(body) }
    func makeIterator() -> Array<UInt8>.Iterator { bytes.makeIterator() }
    var description: String { "\(bytes.count) bytes" }
}

/// A key on a curve in the form of X9.63: 4 and the point's coordinates, and after them the private number.
public struct ECKey: Sendable {
    public let curve: Curve
    public let isPrivate: Bool
    public let x963: Data

    /// Reads a key, and sees that the point is on the curve and the private number its own.
    public init(x963: Data, isPrivate: Bool) throws {
        guard let curve = Curve.allCases.first(where: { 1 + (isPrivate ? 3 : 2) * $0.size == x963.count }), x963.first == 4
        else { throw KeyFailure.invalidKey }
        (self.curve, self.isPrivate, self.x963) = (curve, isPrivate, Data(x963))
        do {
            switch curve {
            case .p256: _ = isPrivate ? try P256.Signing.PrivateKey(x963Representation: x963).publicKey : try P256.Signing.PublicKey(x963Representation: x963)
            case .p384: _ = isPrivate ? try P384.Signing.PrivateKey(x963Representation: x963).publicKey : try P384.Signing.PublicKey(x963Representation: x963)
            case .p521: _ = isPrivate ? try P521.Signing.PrivateKey(x963Representation: x963).publicKey : try P521.Signing.PublicKey(x963Representation: x963)
            }
        } catch { throw KeyFailure.invalidKey }
    }

    /// The private key with a number.
    public init(scalar: Data, on curve: Curve) throws {
        do {
            switch curve {
            case .p256: try self.init(x963: P256.Signing.PrivateKey(rawRepresentation: scalar).x963Representation, isPrivate: true)
            case .p384: try self.init(x963: P384.Signing.PrivateKey(rawRepresentation: scalar).x963Representation, isPrivate: true)
            case .p521: try self.init(x963: P521.Signing.PrivateKey(rawRepresentation: scalar).x963Representation, isPrivate: true)
            }
        } catch { throw KeyFailure.invalidKey }
    }

    /// Makes a new private key.
    public static func generate(_ curve: Curve) throws -> ECKey {
        switch curve {
        case .p256: try ECKey(x963: P256.Signing.PrivateKey().x963Representation, isPrivate: true)
        case .p384: try ECKey(x963: P384.Signing.PrivateKey().x963Representation, isPrivate: true)
        case .p521: try ECKey(x963: P521.Signing.PrivateKey().x963Representation, isPrivate: true)
        }
    }

    /// The public key's form.
    var point: Data { x963.prefix(1 + 2 * curve.size) }

    public var publicKey: ECKey {
        // The point was seen to be one.
        isPrivate ? try! ECKey(x963: point, isPrivate: false) : self
    }

    /// Signs a digest with ECDSA (FIPS 186-5): both numbers after each other, or in DER.
    public func sign(_ digest: Data, isRaw: Bool) throws -> Data {
        guard isPrivate else { throw KeyFailure.unsupported }
        let digest = GivenDigest(bytes: [UInt8](digest))
        switch curve {
        case .p256:
            let signature = try P256.Signing.PrivateKey(x963Representation: x963).signature(for: digest)
            return isRaw ? signature.rawRepresentation : signature.derRepresentation
        case .p384:
            let signature = try P384.Signing.PrivateKey(x963Representation: x963).signature(for: digest)
            return isRaw ? signature.rawRepresentation : signature.derRepresentation
        case .p521:
            let signature = try P521.Signing.PrivateKey(x963Representation: x963).signature(for: digest)
            return isRaw ? signature.rawRepresentation : signature.derRepresentation
        }
    }

    public func verify(_ digest: Data, signature: Data, isRaw: Bool) -> Bool {
        let digest = GivenDigest(bytes: [UInt8](digest))
        do {
            switch curve {
            case .p256:
                let signature = try isRaw ? P256.Signing.ECDSASignature(rawRepresentation: signature) : P256.Signing.ECDSASignature(derRepresentation: signature)
                return try P256.Signing.PublicKey(x963Representation: point).isValidSignature(signature, for: digest)
            case .p384:
                let signature = try isRaw ? P384.Signing.ECDSASignature(rawRepresentation: signature) : P384.Signing.ECDSASignature(derRepresentation: signature)
                return try P384.Signing.PublicKey(x963Representation: point).isValidSignature(signature, for: digest)
            case .p521:
                let signature = try isRaw ? P521.Signing.ECDSASignature(rawRepresentation: signature) : P521.Signing.ECDSASignature(derRepresentation: signature)
                return try P521.Signing.PublicKey(x963Representation: point).isValidSignature(signature, for: digest)
            }
        } catch { return false }
    }

    /// The secret that this private key and another one's public key share: the first coordinate of their product.
    public func sharedSecret(with other: ECKey) throws -> Data {
        guard isPrivate, other.curve == curve else { throw KeyFailure.unsupported }
        let secret: SharedSecret = switch curve {
        case .p256: try P256.KeyAgreement.PrivateKey(x963Representation: x963).sharedSecretFromKeyAgreement(with: .init(x963Representation: other.point))
        case .p384: try P384.KeyAgreement.PrivateKey(x963Representation: x963).sharedSecretFromKeyAgreement(with: .init(x963Representation: other.point))
        case .p521: try P521.KeyAgreement.PrivateKey(x963Representation: x963).sharedSecretFromKeyAgreement(with: .init(x963Representation: other.point))
        }
        return secret.withUnsafeBytes { Data($0) }
    }

    /// The key derivation of X9.63 (SEC 1, 3.6.1): hashes of the secret, a counter and what both sides know.
    public static func derive(_ secret: Data, _ hash: HashKind, info: Data, count: Int) -> Data {
        var output = Data(), counter: UInt32 = 1
        while output.count < count {
            output += hash.hash(secret + withUnsafeBytes(of: counter.bigEndian) { Data($0) } + info)
            counter += 1
        }
        return output.prefix(count)
    }

    // MARK: Encryption

    /// The key and the initialization vector for a message to this curve. The system's have 16 bytes for the key on
    /// P-256 and 32 on the others, and a vector of 16 bytes: zeros, or derived after the key.
    private func cipher(_ secret: Data, _ hash: HashKind, ephemeral: Data, derivesVector: Bool) throws -> (SymmetricKey, AES.GCM.Nonce) {
        let size = curve == .p256 ? 16 : 32
        let bytes = Self.derive(secret, hash, info: ephemeral, count: size + (derivesVector ? 16 : 0))
        return (SymmetricKey(data: bytes.prefix(size)), try AES.GCM.Nonce(data: derivesVector ? bytes.suffix(16) : Data(count: 16)))
    }

    /// ECIES with AES-GCM: a new key's point, the message under the secret with it, and the tag.
    public func encrypt(_ message: Data, _ hash: HashKind, derivesVector: Bool) throws -> Data {
        let ephemeral = try ECKey.generate(curve)
        let (key, vector) = try cipher(ephemeral.sharedSecret(with: self), hash, ephemeral: ephemeral.point, derivesVector: derivesVector)
        let box = try AES.GCM.seal(message, using: key, nonce: vector)
        return ephemeral.point + box.ciphertext + box.tag
    }

    public func decrypt(_ message: Data, _ hash: HashKind, derivesVector: Bool) throws -> Data {
        let size = 1 + 2 * curve.size
        guard message.count >= size + 16 else { throw KeyFailure.invalidInput }
        guard let ephemeral = try? ECKey(x963: message.prefix(size), isPrivate: false) else { throw KeyFailure.invalidInput }
        let (key, vector) = try cipher(sharedSecret(with: ephemeral), hash, ephemeral: ephemeral.point, derivesVector: derivesVector)
        let box = try AES.GCM.SealedBox(nonce: vector, ciphertext: message.dropFirst(size).dropLast(16), tag: message.suffix(16))
        guard let result = try? AES.GCM.open(box, using: key) else { throw KeyFailure.invalidInput }
        return result
    }
}

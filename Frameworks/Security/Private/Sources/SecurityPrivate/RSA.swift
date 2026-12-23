#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif
internal import Crypto
internal import CryptoExtras

/// What goes wrong with a key.
public enum KeyFailure: Error, Equatable, Sendable {
    /// The bytes are no key of the type.
    case invalidKey
    /// The input is too long, too short or not what the operation gives.
    case invalidInput
    /// The key can't be used so.
    case unsupported
}

func randomBytes(_ count: Int) -> Data {
    var generator = SystemRandomNumberGenerator()
    return Data((0..<count).map { _ in UInt8.random(in: .min ... .max, using: &generator) })
}

private func xor(_ a: Data, _ b: Data) -> Data { Data(zip(a, b).map { $0 ^ $1 }) }

/// An RSA key in the form of PKCS #1 (RFC 8017). What involves the private exponent is done by the cryptography
/// underneath, unpadded and blinded; the encodings are here, for all the hashes and paddings that algorithms name.
public struct RSAKey: Sendable {
    public let isPrivate: Bool
    /// The DER of the RSAPublicKey or RSAPrivateKey.
    public let der: Data
    /// Without zeros in front.
    let modulus: Data
    let exponent: Data

    /// Reads a key. A public one can be a SubjectPublicKeyInfo as well.
    public init(der: Data, isPrivate: Bool) throws {
        var der = der
        if !isPrivate, let info = PublicKeyInfo(der), info.algorithm == PublicKeyInfo.rsa { der = info.key }
        guard let numbers = DERElement(der)?.elements(DERElement.sequence), numbers.count >= (isPrivate ? 9 : 2),
              numbers.allSatisfy({ $0.tag == DERElement.integer || $0.tag == DERElement.sequence }) else { throw KeyFailure.invalidKey }
        let place = isPrivate ? 1 : 0
        guard isPrivate || numbers.count == 2 else { throw KeyFailure.invalidKey }
        (modulus, exponent) = (numbers[place].content.drop { $0 == 0 }, numbers[place + 1].content.drop { $0 == 0 })
        // An even modulus or exponent is no key, and Montgomery's method needs an odd one.
        guard let last = modulus.last, last & 1 == 1, let end = exponent.last, end & 1 == 1, exponent.count <= 8, modulus.count >= 64
        else { throw KeyFailure.invalidKey }
        self.isPrivate = isPrivate
        self.der = der
        if isPrivate, (try? _RSA.Signing.PrivateKey(unsafeDERRepresentation: der)) == nil { throw KeyFailure.invalidKey }
    }

    /// Makes a new private key.
    public static func generate(bits: Int) throws -> RSAKey {
        guard (1024...8192).contains(bits), bits % 8 == 0 else { throw KeyFailure.unsupported }
        return try RSAKey(der: _RSA.Signing.PrivateKey(unsafeKeySize: _RSA.Signing.KeySize(bitCount: bits)).derRepresentation, isPrivate: true)
    }

    public var publicKey: RSAKey {
        guard isPrivate else { return self }
        // What was read has both numbers, so this is a key.
        return try! RSAKey(der: Data(DER.sequence([DER.integer(modulus), DER.integer(exponent)])), isPrivate: false)
    }

    public var bits: Int { modulus.count * 8 - modulus.first!.leadingZeroBitCount }

    /// The size of what the operations take and give.
    public var blockSize: Int { modulus.count }

    // MARK: The two operations

    private func privateOperation(_ input: Data) throws -> Data {
        guard isPrivate else { throw KeyFailure.unsupported }
        guard input.count == blockSize else { throw KeyFailure.invalidInput }
        // Blind signing's signature is the operation by itself. The hash isn't used.
        let key = try _RSA.BlindSigning.PrivateKey<SHA384>(unsafeDERRepresentation: der)
        guard let result = try? key.blindSignature(for: input) else { throw KeyFailure.invalidInput }
        return result.rawRepresentation
    }

    private func publicOperation(_ input: Data) throws -> Data {
        guard input.count == blockSize, let result = Montgomery(modulus: modulus).power(input, exponent) else { throw KeyFailure.invalidInput }
        return result
    }

    private func block(_ message: Data) throws -> Data {
        guard message.count <= blockSize else { throw KeyFailure.invalidInput }
        return Data(count: blockSize - message.count) + message
    }

    // MARK: Signatures

    /// EMSA-PKCS1-v1_5 (RFC 8017, 9.2), with the digest as it is if no hash is named.
    private func encode(_ digest: Data, _ hash: HashKind?) throws -> Data {
        guard hash == nil || hash!.length == digest.count else { throw KeyFailure.invalidInput }
        let payload = (hash?.digestInfoPrefix ?? Data()) + digest
        guard payload.count + 11 <= blockSize else { throw KeyFailure.invalidInput }
        return Data([0, 1]) + Data(repeating: 0xff, count: blockSize - payload.count - 3) + Data([0]) + payload
    }

    public func signPKCS1(_ digest: Data, hash: HashKind?) throws -> Data { try privateOperation(encode(digest, hash)) }

    public func verifyPKCS1(_ digest: Data, signature: Data, hash: HashKind?) -> Bool {
        guard let expected = try? encode(digest, hash), let block = try? publicOperation(signature) else { return false }
        return block == expected
    }

    /// EMSA-PSS (RFC 8017, 9.1), with a salt as long as the digest.
    public func signPSS(_ digest: Data, hash: HashKind) throws -> Data {
        let size = (bits + 6) / 8, salt = randomBytes(hash.length)
        guard digest.count == hash.length, size >= hash.length * 2 + 2 else { throw KeyFailure.invalidInput }
        let h = hash.hash(Data(count: 8) + digest + salt)
        let db = Data(count: size - 2 * hash.length - 2) + Data([1]) + salt
        var masked = xor(db, hash.mask(h, length: db.count))
        masked[0] &= 0xff >> (8 * size - bits + 1)
        return try privateOperation(block(masked + h + Data([0xbc])))
    }

    public func verifyPSS(_ digest: Data, signature: Data, hash: HashKind) -> Bool {
        let size = (bits + 6) / 8, zeros = size - 2 * hash.length - 2
        guard digest.count == hash.length, zeros >= 0, let block = try? publicOperation(signature) else { return false }
        let encoded = [UInt8](block.suffix(size)), top: UInt8 = 0xff >> (8 * size - bits + 1)
        guard block.dropLast(size).allSatisfy({ $0 == 0 }), encoded.last == 0xbc, encoded[0] & ~top == 0 else { return false }
        let masked = Data(encoded[..<(size - hash.length - 1)]), h = Data(encoded[(size - hash.length - 1)..<(size - 1)])
        var db = xor(masked, hash.mask(h, length: masked.count))
        db[0] &= top
        guard db[..<zeros].allSatisfy({ $0 == 0 }), db[zeros] == 1 else { return false }
        return hash.hash(Data(count: 8) + digest + db.suffix(hash.length)) == h
    }

    /// The operation by itself, on a number.
    public func signRaw(_ message: Data) throws -> Data { try privateOperation(block(message)) }

    public func verifyRaw(_ message: Data, signature: Data) -> Bool {
        guard let expected = try? block(message), let block = try? publicOperation(signature) else { return false }
        return block == expected
    }

    // MARK: Encryption

    /// RSAES-PKCS1-v1_5 (RFC 8017, 7.2).
    public func encryptPKCS1(_ message: Data) throws -> Data {
        guard message.count + 11 <= blockSize else { throw KeyFailure.invalidInput }
        var padding = Data()
        while padding.count < blockSize - message.count - 3 { padding += randomBytes(blockSize).filter { $0 != 0 } }
        return try publicOperation(Data([0, 2]) + padding.prefix(blockSize - message.count - 3) + Data([0]) + message)
    }

    public func decryptPKCS1(_ cipher: Data) throws -> Data {
        let block = [UInt8](try privateOperation(cipher))
        // Every byte is looked at, whatever is found, so that the time says little of where the message begins.
        var end = 0, bad = block[0] | (block[1] ^ 2)
        for index in 2..<block.count {
            let isEnd = (end == 0 ? 1 : 0) & (block[index] == 0 ? 1 : 0)
            end += isEnd * index
        }
        bad |= end < 10 ? 1 : 0
        guard bad == 0 else { throw KeyFailure.invalidInput }
        return Data(block[(end + 1)...])
    }

    /// RSAES-OAEP (RFC 8017, 7.1), without a label.
    public func encryptOAEP(_ message: Data, hash: HashKind) throws -> Data {
        let size = hash.length
        guard message.count + 2 * size + 2 <= blockSize else { throw KeyFailure.invalidInput }
        let db = hash.hash(Data()) + Data(count: blockSize - message.count - 2 * size - 2) + Data([1]) + message
        let seed = randomBytes(size), maskedDB = xor(db, hash.mask(seed, length: db.count))
        return try publicOperation(Data([0]) + xor(seed, hash.mask(maskedDB, length: size)) + maskedDB)
    }

    public func decryptOAEP(_ cipher: Data, hash: HashKind) throws -> Data {
        let size = hash.length
        guard blockSize >= 2 * size + 2 else { throw KeyFailure.invalidInput }
        let block = try privateOperation(cipher)
        let maskedSeed = Data(block[1...size]), maskedDB = Data(block[(size + 1)...])
        let db = [UInt8](xor(maskedDB, hash.mask(xor(maskedSeed, hash.mask(maskedDB, length: size)), length: maskedDB.count)))
        // As above. A caller mustn't learn which of the checks failed.
        var bad = block[0]
        for (a, b) in zip(db, hash.hash(Data())) { bad |= a ^ b }
        var start = 0
        for index in size..<db.count {
            let isFirst = start == 0 ? 1 : 0, isOne = db[index] == 1 ? 1 : 0, isZero = db[index] == 0 ? 1 : 0
            start += isFirst * isOne * index
            bad |= UInt8(isFirst * (1 - isOne) * (1 - isZero))
        }
        bad |= start == 0 ? 1 : 0
        guard bad == 0 else { throw KeyFailure.invalidInput }
        return Data(db[(start + 1)...])
    }

    /// The operation by itself, on a number.
    public func encryptRaw(_ message: Data) throws -> Data { try publicOperation(block(message)) }

    public func decryptRaw(_ cipher: Data) throws -> Data { try privateOperation(block(cipher)) }
}

/// Powers modulo an odd number by Montgomery's method, in digits of 64 bits with the lowest first. It takes a time that
/// depends on the numbers, so it is only for those that everyone may know.
struct Montgomery {
    private let modulus: [UInt64]
    private let size: Int
    /// -1/modulus modulo 2^64.
    private let inverse: UInt64
    /// 2^(128 * digits) modulo the modulus.
    private let square: [UInt64]

    init(modulus bytes: Data) {
        modulus = Self.digits(bytes, count: (bytes.count + 7) / 8)
        size = bytes.count
        var inverse: UInt64 = 1
        for _ in 0..<6 { inverse = inverse &* (2 &- modulus[0] &* inverse) }
        self.inverse = 0 &- inverse
        var value = [UInt64](repeating: 0, count: modulus.count)
        value[0] = 1
        for _ in 0..<(128 * modulus.count) {
            let carry = value.last! >> 63
            for i in value.indices.reversed() { value[i] = value[i] << 1 | (i > 0 ? value[i - 1] >> 63 : 0) }
            if carry == 1 || !Self.isLess(value, modulus) { Self.subtract(&value, modulus) }
        }
        square = value
    }

    private static func digits(_ bytes: Data, count: Int) -> [UInt64] {
        var result = [UInt64](repeating: 0, count: count)
        for (index, byte) in bytes.reversed().enumerated() where index / 8 < count { result[index / 8] |= UInt64(byte) << (index % 8 * 8) }
        return result
    }

    private static func isLess(_ a: [UInt64], _ b: [UInt64]) -> Bool {
        for i in a.indices.reversed() where a[i] != b[i] { return a[i] < b[i] }
        return false
    }

    private static func subtract(_ a: inout [UInt64], _ b: [UInt64]) {
        var borrow = false
        for i in a.indices {
            let (first, x) = a[i].subtractingReportingOverflow(b[i])
            let (second, y) = first.subtractingReportingOverflow(borrow ? 1 : 0)
            (a[i], borrow) = (second, x || y)
        }
    }

    /// a * b / 2^(64 * digits) modulo the modulus.
    private func multiply(_ a: [UInt64], _ b: [UInt64]) -> [UInt64] {
        let count = modulus.count
        var t = [UInt64](repeating: 0, count: count + 2)
        /// Adds factor * number to t.
        func add(_ number: [UInt64], _ factor: UInt64) {
            var carry: UInt64 = 0
            for i in 0..<count {
                let (high, low) = number[i].multipliedFullWidth(by: factor)
                let (first, x) = t[i].addingReportingOverflow(low)
                let (second, y) = first.addingReportingOverflow(carry)
                t[i] = second
                carry = high &+ (x ? 1 : 0) &+ (y ? 1 : 0)
            }
            let (sum, x) = t[count].addingReportingOverflow(carry)
            t[count] = sum
            if x { t[count + 1] &+= 1 }
        }
        for digit in b {
            add(a, digit)
            add(modulus, t[0] &* inverse)
            // The lowest digit is zero now.
            t.removeFirst()
            t.append(0)
        }
        var result = Array(t[..<count])
        if t[count] != 0 || !Self.isLess(result, modulus) { Self.subtract(&result, modulus) }
        return result
    }

    /// base^exponent, as many bytes as the modulus has, or nil if the base isn't below the modulus.
    func power(_ base: Data, _ exponent: Data) -> Data? {
        let number = Self.digits(base, count: modulus.count)
        guard base.count <= size, Self.isLess(number, modulus) else { return nil }
        let factor = multiply(number, square)
        var one = [UInt64](repeating: 0, count: modulus.count)
        one[0] = 1
        var result = multiply(one, square)
        for byte in exponent {
            for bit in (0..<8).reversed() {
                result = multiply(result, result)
                if byte >> bit & 1 == 1 { result = multiply(result, factor) }
            }
        }
        result = multiply(result, one)
        return Data((0..<size).reversed().map { UInt8(truncatingIfNeeded: result[$0 / 8] >> ($0 % 8 * 8)) })
    }
}

#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif
internal import Crypto
internal import CryptoExtras

/// Keys and certificates that are kept together under a password (RFC 7292).
public struct PKCS12: Sendable {
    public enum Failure: Error { case malformed, wrongPassword }

    public struct Entry<Value: Sendable>: Sendable {
        public var value: Value
        /// What the certificate and the key of a pair have in common.
        public var identifier: Data?
        public var name: String?
    }

    public private(set) var keys: [Entry<KeyMaterial>] = []
    public private(set) var certificates: [Entry<Certificate>] = []

    /// The highest number of rounds that is taken. More would only keep the program busy.
    static let mostRounds = 10_000_000

    public init(_ data: Data, password: String) throws(Failure) {
        guard let der = BER.distinguished(data), let parts = DERElement(der)?.elements(DERElement.sequence), parts.count >= 2,
              parts[0].number == 3, let safe = Self.plainContent(parts[1]) else { throw .malformed }
        // Without a code nothing would tell a wrong password or changed contents.
        guard parts.count > 2 else { throw .malformed }
        var secret = PasswordForms(password)
        if try !Self.isAuthentic(safe, parts[2], secret) {
            // No password can also be written without the zero at its end.
            guard password.isEmpty else { throw .wrongPassword }
            secret.wide = Data()
            guard try Self.isAuthentic(safe, parts[2], secret) else { throw .wrongPassword }
        }
        guard let infos = DERElement(safe)?.elements(DERElement.sequence) else { throw .malformed }
        for info in infos {
            let contents: Data
            if let plain = Self.plainContent(info) {
                contents = plain
            } else {
                contents = try Self.encryptedContent(info, secret)
            }
            try read(contents, secret, 0)
        }
    }

    /// The private key and the certificates that belong to it, its own first and after it the ones that signed it.
    public var identities: [(key: KeyMaterial, name: String?, certificates: [Certificate])] {
        keys.compactMap { entry in
            let external = entry.value.publicKey.external
            guard let own = certificates.first(where: { $0.value.key?.external == external }) else { return nil }
            var chain = [own.value]
            while let last = chain.last, !last.isSelfIssued, let next = certificates.first(where: { other in
                other.value.subject.matches(last.issuer) && !chain.contains { $0.der == other.value.der }
            }) { chain.append(next.value) }
            return (entry.value, entry.name ?? own.name, chain)
        }
    }

    /// A password in the ways that the algorithms have it.
    private struct PasswordForms {
        /// Two bytes for each unit, and two zeros.
        var wide: Data
        var text: Data

        init(_ password: String) {
            wide = Data(password.utf16.flatMap { [UInt8($0 >> 8), UInt8($0 & 0xff)] } + [0, 0])
            text = Data(password.utf8)
        }
    }

    // MARK: The parts

    /// The bytes of a ContentInfo that has just data.
    private static func plainContent(_ info: DERElement) -> Data? {
        guard let parts = info.elements(DERElement.sequence), parts.count == 2, parts[0].identifier == "1.2.840.113549.1.7.1",
              let inner = DERElement(parts[1].content), inner.tag == DERElement.octetString else { return nil }
        return inner.content
    }

    private static func encryptedContent(_ info: DERElement, _ secret: PasswordForms) throws(Failure) -> Data {
        guard let parts = info.elements(DERElement.sequence), parts.count == 2, parts[0].identifier == "1.2.840.113549.1.7.6",
              let fields = DERElement(parts[1].content)?.elements(DERElement.sequence), fields.count >= 2,
              let inner = fields[1].elements(DERElement.sequence), inner.count == 3, inner[2].tag & 0xdf == 0x80 else { throw .malformed }
        var cipher = inner[2].content
        if inner[2].tag == 0xa0 { cipher = (DERElement.list(cipher) ?? []).reduce(Data()) { $0 + $1.content } }
        return try decrypt(cipher, inner[1], secret)
    }

    private mutating func read(_ contents: Data, _ secret: PasswordForms, _ depth: Int) throws(Failure) {
        guard depth < 8, let bags = DERElement(contents)?.elements(DERElement.sequence) else { throw .malformed }
        for bag in bags {
            guard let parts = bag.elements(DERElement.sequence), parts.count >= 2, let type = parts[0].identifier else { throw .malformed }
            let value = parts[1].content
            var identifier: Data?, name: String?
            for attribute in parts.count > 2 ? parts[2].elements ?? [] : [] {
                guard let fields = attribute.elements(DERElement.sequence), fields.count == 2, let first = fields[1].elements?.first else { continue }
                if fields[0].identifier == "1.2.840.113549.1.9.21" { identifier = first.content }
                if fields[0].identifier == "1.2.840.113549.1.9.20" { name = first.text }
            }
            switch type {
            case "1.2.840.113549.1.12.10.1.1":
                if let key = KeyMaterial(pkcs8: value) { keys.append(Entry(value: key, identifier: identifier, name: name)) }
            case "1.2.840.113549.1.12.10.1.2":
                guard let fields = DERElement(value)?.elements(DERElement.sequence), fields.count == 2 else { throw .malformed }
                if let key = KeyMaterial(pkcs8: try Self.decrypt(fields[1].content, fields[0], secret)) {
                    keys.append(Entry(value: key, identifier: identifier, name: name))
                }
            case "1.2.840.113549.1.12.10.1.3":
                guard let fields = DERElement(value)?.elements(DERElement.sequence), fields.count == 2 else { throw .malformed }
                if fields[0].identifier == "1.2.840.113549.1.9.22.1", let inner = DERElement(fields[1].content), let certificate = Certificate(der: inner.content) {
                    certificates.append(Entry(value: certificate, identifier: identifier, name: name))
                }
            case "1.2.840.113549.1.12.10.1.6": try read(value, secret, depth + 1)
            default: break
            }
        }
    }

    // MARK: What the password is for

    private static func isAuthentic(_ contents: Data, _ element: DERElement, _ secret: PasswordForms) throws(Failure) -> Bool {
        guard let parts = element.elements(DERElement.sequence), parts.count >= 2, let digest = parts[0].elements(DERElement.sequence), digest.count == 2,
              let name = digest[0].elements(DERElement.sequence)?.first?.identifier, let hash = HashKind.allCases.first(where: { $0.identifier == name }),
              let rounds = parts.count > 2 ? parts[2].number : 1, (1...mostRounds).contains(rounds) else { throw .malformed }
        let key = derive(secret.wide, salt: parts[1].content, purpose: 3, rounds: rounds, count: hash.length, hash)
        let code = authenticationCode(contents, key, hash)
        // The time says nothing of where they differ.
        return code.count == digest[1].content.count && zip(code, digest[1].content).reduce(0) { $0 | $1.0 ^ $1.1 } == 0
    }

    /// HMAC (RFC 2104).
    static func authenticationCode(_ data: Data, _ key: Data, _ hash: HashKind) -> Data {
        let size = hash.length > 32 ? 128 : 64
        let short = key.count > size ? hash.hash(key) : key, full = short + Data(count: size - short.count)
        return hash.hash(Data(full.map { $0 ^ 0x5c }) + hash.hash(Data(full.map { $0 ^ 0x36 }) + data))
    }

    /// Makes keys (purpose 1), vectors (2) and keys of codes (3) of a password (RFC 7292, B.2).
    static func derive(_ password: Data, salt: Data, purpose: UInt8, rounds: Int, count: Int, _ hash: HashKind) -> Data {
        let size = hash.length > 32 ? 128 : 64
        func filled(_ data: Data) -> [UInt8] {
            let bytes = [UInt8](data)
            return bytes.isEmpty ? [] : (0..<((bytes.count + size - 1) / size * size)).map { bytes[$0 % bytes.count] }
        }
        var input = filled(salt) + filled(password), output = Data()
        let start = Data(repeating: purpose, count: size)
        while true {
            var digest = hash.hash(start + input)
            for _ in 1..<rounds { digest = hash.hash(digest) }
            output += digest
            if output.count >= count { return output.prefix(count) }
            // Adds the digest, repeated to a block, and one to each block.
            let block = [UInt8](digest)
            for first in stride(from: 0, to: input.count, by: size) {
                var carry = 1
                for i in (0..<size).reversed() {
                    carry += Int(input[first + i]) + Int(block[i % block.count])
                    input[first + i] = UInt8(carry & 0xff)
                    carry >>= 8
                }
            }
        }
    }

    private static func decrypt(_ cipher: Data, _ algorithm: DERElement, _ secret: PasswordForms) throws(Failure) -> Data {
        guard let parts = algorithm.elements(DERElement.sequence), parts.count == 2, let name = parts[0].identifier,
              let options = parts[1].elements(DERElement.sequence), options.count == 2 else { throw .malformed }
        let result: Data?
        if name == "1.2.840.113549.1.5.13" {
            result = try decryptModern(cipher, options, secret)
        } else {
            guard let rounds = options[1].number, (1...mostRounds).contains(rounds) else { throw .malformed }
            func derived(_ purpose: UInt8, _ count: Int) -> Data { derive(secret.wide, salt: options[0].content, purpose: purpose, rounds: rounds, count: count, .sha1) }
            switch name {
            case "1.2.840.113549.1.12.1.3": result = OldCipher.decryptChained(cipher, vector: derived(2, 8), TripleDES(key: derived(1, 24)).decrypt)
            case "1.2.840.113549.1.12.1.4":
                let key = derived(1, 16)
                result = OldCipher.decryptChained(cipher, vector: derived(2, 8), TripleDES(key: key + key.prefix(8)).decrypt)
            case "1.2.840.113549.1.12.1.5": result = OldCipher.decryptChained(cipher, vector: derived(2, 8), RC2(key: derived(1, 16)).decrypt)
            case "1.2.840.113549.1.12.1.6": result = OldCipher.decryptChained(cipher, vector: derived(2, 8), RC2(key: derived(1, 5)).decrypt)
            default: throw .malformed
            }
        }
        guard let result else { throw .wrongPassword }
        return result
    }

    /// PBES2 of PKCS #5 with PBKDF2 (RFC 8018, 6.2) and AES or triple DES.
    private static func decryptModern(_ cipher: Data, _ options: [DERElement], _ secret: PasswordForms) throws(Failure) -> Data? {
        guard let derivation = options[0].elements(DERElement.sequence), derivation.count == 2, derivation[0].identifier == "1.2.840.113549.1.5.12",
              let details = derivation[1].elements(DERElement.sequence), details.count >= 2, details[0].tag == DERElement.octetString,
              let rounds = details[1].number, (1...mostRounds).contains(rounds),
              let scheme = options[1].elements(DERElement.sequence), scheme.count == 2, let name = scheme[0].identifier else { throw .malformed }
        let function: KDF.Insecure.PBKDF2.HashFunction
        switch details.last!.elements(DERElement.sequence)?.first?.identifier {
        case nil, "1.2.840.113549.2.7": function = .insecureSHA1
        case "1.2.840.113549.2.9": function = .sha256
        case "1.2.840.113549.2.10": function = .sha384
        case "1.2.840.113549.2.11": function = .sha512
        default: throw .malformed
        }
        let size: Int
        switch name {
        case "2.16.840.1.101.3.4.1.2": size = 16
        case "2.16.840.1.101.3.4.1.22", "1.2.840.113549.3.7": size = 24
        case "2.16.840.1.101.3.4.1.42": size = 32
        default: throw .malformed
        }
        guard let key = try? KDF.Insecure.PBKDF2.deriveKey(from: secret.text, salt: details[0].content, using: function, outputByteCount: size, unsafeUncheckedRounds: rounds)
        else { throw .malformed }
        let vector = scheme[1].content
        if name == "1.2.840.113549.3.7" { return OldCipher.decryptChained(cipher, vector: vector, TripleDES(key: key.withUnsafeBytes { Data($0) }).decrypt) }
        guard let vector = try? AES._CBC.IV(ivBytes: vector) else { throw .malformed }
        return try? AES._CBC.decrypt(cipher, using: key, iv: vector)
    }
}

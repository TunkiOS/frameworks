#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif
internal import Crypto

/// The hash functions that algorithms of keys, certificates and signed messages name.
public enum HashKind: Int, Sendable, CaseIterable {
    case sha1 = 20, sha224 = 28, sha256 = 32, sha384 = 48, sha512 = 64

    /// How many bytes a digest has.
    public var length: Int { rawValue }

    /// The hash with a name such as "SHA256".
    public init?(name: some StringProtocol) {
        switch name {
        case "SHA1": self = .sha1
        case "SHA224": self = .sha224
        case "SHA256": self = .sha256
        case "SHA384": self = .sha384
        case "SHA512": self = .sha512
        default: return nil
        }
    }

    /// The object identifier of the hash.
    public var identifier: String {
        switch self {
        case .sha1: "1.3.14.3.2.26"
        case .sha224: "2.16.840.1.101.3.4.2.4"
        case .sha256: "2.16.840.1.101.3.4.2.1"
        case .sha384: "2.16.840.1.101.3.4.2.2"
        case .sha512: "2.16.840.1.101.3.4.2.3"
        }
    }

    public func hash(_ data: Data) -> Data {
        switch self {
        case .sha1: Data(Insecure.SHA1.hash(data: data))
        case .sha224: SHA224.hash(data)
        case .sha256: Data(SHA256.hash(data: data))
        case .sha384: Data(SHA384.hash(data: data))
        case .sha512: Data(SHA512.hash(data: data))
        }
    }

    /// What goes before a digest in a signature of PKCS #1: the DER of a DigestInfo up to the digest (RFC 8017, 9.2).
    var digestInfoPrefix: Data {
        let identifier = DER.objectIdentifier(self.identifier)
        let algorithm = DER.sequence([identifier, DER.null])
        let digest: [UInt8] = [0x04, UInt8(length)]
        return Data([0x30, UInt8(algorithm.count + digest.count + length)] + algorithm + digest)
    }

    /// The mask generation function MGF1 (RFC 8017, B.2.1).
    func mask(_ seed: Data, length: Int) -> Data {
        var output = Data()
        var counter: UInt32 = 0
        while output.count < length {
            output += hash(seed + withUnsafeBytes(of: counter.bigEndian) { Data($0) })
            counter += 1
        }
        return output.prefix(length)
    }
}

/// SHA-224 (FIPS 180-4), which the cryptography underneath doesn't have.
enum SHA224 {
    /// The first 32 bits of the fractions of the cube roots of the first 64 primes.
    private static let constants: [UInt32] = [
        0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
        0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
        0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
        0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
        0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
        0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
        0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
        0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
    ]

    static func hash(_ data: Data) -> Data {
        var message = [UInt8](data)
        message.append(0x80)
        while message.count % 64 != 56 { message.append(0) }
        withUnsafeBytes(of: UInt64(data.count * 8).bigEndian) { message += $0 }
        var state: [UInt32] = [0xc1059ed8, 0x367cd507, 0x3070dd17, 0xf70e5939, 0xffc00b31, 0x68581511, 0x64f98fa7, 0xbefa4fa4]
        func rotate(_ word: UInt32, _ count: UInt32) -> UInt32 { word >> count | word << (32 - count) }
        for block in stride(from: 0, to: message.count, by: 64) {
            var words = (0..<16).map { word in (0..<4).reduce(UInt32(0)) { $0 << 8 | UInt32(message[block + word * 4 + $1]) } }
            for i in 16..<64 {
                let a = words[i - 15], b = words[i - 2]
                words.append(words[i - 16] &+ (rotate(a, 7) ^ rotate(a, 18) ^ a >> 3) &+ words[i - 7] &+ (rotate(b, 17) ^ rotate(b, 19) ^ b >> 10))
            }
            var s = state
            for i in 0..<64 {
                let choice = s[4] & s[5] ^ ~s[4] & s[6], majority = s[0] & s[1] ^ s[0] & s[2] ^ s[1] & s[2]
                let first = s[7] &+ (rotate(s[4], 6) ^ rotate(s[4], 11) ^ rotate(s[4], 25)) &+ choice &+ constants[i] &+ words[i]
                let second = (rotate(s[0], 2) ^ rotate(s[0], 13) ^ rotate(s[0], 22)) &+ majority
                s = [first &+ second, s[0], s[1], s[2], s[3] &+ first, s[4], s[5], s[6]]
            }
            for i in 0..<8 { state[i] = state[i] &+ s[i] }
        }
        return Data(state.prefix(7).flatMap { word in withUnsafeBytes(of: word.bigEndian) { [UInt8]($0) } })
    }
}

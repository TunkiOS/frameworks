import Foundation

/// The hashes HTTP's authentication and the WebSocket handshake are defined with. They keep nothing secret by themselves.
public enum Hash {
    public static func hex(_ bytes: [UInt8]) -> String {
        let digits = Array("0123456789abcdef".utf8)
        return String(decoding: bytes.flatMap { [digits[Int($0 >> 4)], digits[Int($0 & 15)]] }, as: UTF8.self)
    }

    /// RFC 1321.
    public static func md5(_ message: [UInt8]) -> [UInt8] {
        let shifts = [[7, 12, 17, 22], [5, 9, 14, 20], [4, 11, 16, 23], [6, 10, 15, 21]] as [[UInt32]]
        var state: [UInt32] = [0x6745_2301, 0xefcd_ab89, 0x98ba_dcfe, 0x1032_5476]
        for block in blocks(message, isBigEndian: false) {
            var (a, b, c, d) = (state[0], state[1], state[2], state[3])
            for i in 0..<64 {
                let mix: UInt32, word: Int
                switch i / 16 {
                case 0: (mix, word) = (b & c | ~b & d, i)
                case 1: (mix, word) = (d & b | ~d & c, (5 * i + 1) % 16)
                case 2: (mix, word) = (b ^ c ^ d, (3 * i + 5) % 16)
                default: (mix, word) = (c ^ (b | ~d), 7 * i % 16)
                }
                let sum = a &+ mix &+ sines[i] &+ block[word]
                (a, d, c, b) = (d, c, b, b &+ left(sum, shifts[i / 16][i % 4]))
            }
            state = zip(state, [a, b, c, d]).map { $0 &+ $1 }
        }
        return state.flatMap { word in (0..<4).map { UInt8(truncatingIfNeeded: word >> (8 * UInt32($0))) } }
    }

    /// RFC 3174.
    public static func sha1(_ message: [UInt8]) -> [UInt8] {
        var state: [UInt32] = [0x6745_2301, 0xefcd_ab89, 0x98ba_dcfe, 0x1032_5476, 0xc3d2_e1f0]
        for block in blocks(message, isBigEndian: true) {
            var words = block
            for i in 16..<80 { words.append(left(words[i - 3] ^ words[i - 8] ^ words[i - 14] ^ words[i - 16], 1)) }
            var (a, b, c, d, e) = (state[0], state[1], state[2], state[3], state[4])
            for i in 0..<80 {
                let mix: UInt32, constant: UInt32
                switch i / 20 {
                case 0: (mix, constant) = (b & c | ~b & d, 0x5a82_7999)
                case 1: (mix, constant) = (b ^ c ^ d, 0x6ed9_eba1)
                case 2: (mix, constant) = (b & c | b & d | c & d, 0x8f1b_bcdc)
                default: (mix, constant) = (b ^ c ^ d, 0xca62_c1d6)
                }
                (a, b, c, d, e) = (left(a, 5) &+ mix &+ e &+ constant &+ words[i], a, left(b, 30), c, d)
            }
            state = zip(state, [a, b, c, d, e]).map { $0 &+ $1 }
        }
        return bigEndian(state)
    }

    /// FIPS 180-4.
    public static func sha256(_ message: [UInt8]) -> [UInt8] {
        var state = primes.prefix(8).map { fraction(Double($0).squareRoot()) }
        let constants = primes.map { fraction(cbrt(Double($0))) }
        for block in blocks(message, isBigEndian: true) {
            var words = block
            for i in 16..<64 {
                let a = words[i - 15], b = words[i - 2]
                words.append(words[i - 16] &+ (right(a, 7) ^ right(a, 18) ^ a >> 3) &+ words[i - 7] &+ (right(b, 17) ^ right(b, 19) ^ b >> 10))
            }
            var v = state
            for i in 0..<64 {
                let first = v[7] &+ (right(v[4], 6) ^ right(v[4], 11) ^ right(v[4], 25)) &+ (v[4] & v[5] ^ ~v[4] & v[6]) &+ constants[i] &+ words[i]
                let second = (right(v[0], 2) ^ right(v[0], 13) ^ right(v[0], 22)) &+ (v[0] & v[1] ^ v[0] & v[2] ^ v[1] & v[2])
                v = [first &+ second, v[0], v[1], v[2], v[3] &+ first, v[4], v[5], v[6]]
            }
            state = zip(state, v).map { $0 &+ $1 }
        }
        return bigEndian(state)
    }

    private static let sines: [UInt32] = (1...64).map { UInt32(abs(sin(Double($0))) * 4_294_967_296) }
    private static let primes: [Int] = {
        var found: [Int] = [], next = 2
        while found.count < 64 {
            if !found.contains(where: { next % $0 == 0 }) { found.append(next) }
            next += 1
        }
        return found
    }()
    private static func fraction(_ root: Double) -> UInt32 { UInt32((root - root.rounded(.down)) * 4_294_967_296) }
    private static func left(_ x: UInt32, _ n: UInt32) -> UInt32 { x << n | x >> (32 - n) }
    private static func right(_ x: UInt32, _ n: UInt32) -> UInt32 { x >> n | x << (32 - n) }
    private static func bigEndian(_ words: [UInt32]) -> [UInt8] {
        words.flatMap { [UInt8(truncatingIfNeeded: $0 >> 24), UInt8(truncatingIfNeeded: $0 >> 16), UInt8(truncatingIfNeeded: $0 >> 8), UInt8(truncatingIfNeeded: $0)] }
    }

    /// The message with its padding and length, as blocks of 16 words.
    private static func blocks(_ message: [UInt8], isBigEndian: Bool) -> [[UInt32]] {
        var bytes = message + [0x80]
        while bytes.count % 64 != 56 { bytes.append(0) }
        let length = UInt64(message.count) * 8
        bytes += (0..<8).map { UInt8(truncatingIfNeeded: length >> (8 * UInt64(isBigEndian ? 7 - $0 : $0))) }
        return stride(from: 0, to: bytes.count, by: 64).map { block in
            (0..<16).map { word in
                (0..<4).reduce(UInt32(0)) { $0 | UInt32(bytes[block + word * 4 + $1]) << UInt32(8 * (isBigEndian ? 3 - $1 : $1)) }
            }
        }
    }
}

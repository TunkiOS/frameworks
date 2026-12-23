#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif

/// Ciphers that nothing should be encrypted with anymore, but that files of PKCS #12 still are. They only decrypt here.
enum OldCipher {
    /// Undoes cipher block chaining with blocks of 8 bytes, and takes the padding away. Nil if it isn't right.
    static func decryptChained(_ data: Data, vector: Data, _ block: (UInt64) -> UInt64) -> Data? {
        guard !data.isEmpty, data.count % 8 == 0, vector.count == 8 else { return nil }
        func number(_ bytes: Data) -> UInt64 { bytes.reduce(0) { $0 << 8 | UInt64($1) } }
        var output = Data(capacity: data.count), last = number(vector), rest = data
        while !rest.isEmpty {
            let current = number(rest.prefix(8))
            rest = rest.dropFirst(8)
            withUnsafeBytes(of: (block(current) ^ last).bigEndian) { output.append(contentsOf: $0) }
            last = current
        }
        let count = Int(output.last!)
        guard (1...8).contains(count), output.suffix(count).allSatisfy({ $0 == UInt8(count) }) else { return nil }
        return output.dropLast(count)
    }
}

/// The Data Encryption Standard three times (FIPS 46-3).
struct TripleDES {
    private static let initial: [UInt8] = [
        58, 50, 42, 34, 26, 18, 10, 2, 60, 52, 44, 36, 28, 20, 12, 4, 62, 54, 46, 38, 30, 22, 14, 6, 64, 56, 48, 40, 32, 24, 16, 8,
        57, 49, 41, 33, 25, 17, 9, 1, 59, 51, 43, 35, 27, 19, 11, 3, 61, 53, 45, 37, 29, 21, 13, 5, 63, 55, 47, 39, 31, 23, 15, 7,
    ]
    private static let final: [UInt8] = [
        40, 8, 48, 16, 56, 24, 64, 32, 39, 7, 47, 15, 55, 23, 63, 31, 38, 6, 46, 14, 54, 22, 62, 30, 37, 5, 45, 13, 53, 21, 61, 29,
        36, 4, 44, 12, 52, 20, 60, 28, 35, 3, 43, 11, 51, 19, 59, 27, 34, 2, 42, 10, 50, 18, 58, 26, 33, 1, 41, 9, 49, 17, 57, 25,
    ]
    private static let expansion: [UInt8] = [
        32, 1, 2, 3, 4, 5, 4, 5, 6, 7, 8, 9, 8, 9, 10, 11, 12, 13, 12, 13, 14, 15, 16, 17,
        16, 17, 18, 19, 20, 21, 20, 21, 22, 23, 24, 25, 24, 25, 26, 27, 28, 29, 28, 29, 30, 31, 32, 1,
    ]
    private static let permutation: [UInt8] = [16, 7, 20, 21, 29, 12, 28, 17, 1, 15, 23, 26, 5, 18, 31, 10, 2, 8, 24, 14, 32, 27, 3, 9, 19, 13, 30, 6, 22, 11, 4, 25]
    private static let keyChoice: [UInt8] = [
        57, 49, 41, 33, 25, 17, 9, 1, 58, 50, 42, 34, 26, 18, 10, 2, 59, 51, 43, 35, 27, 19, 11, 3, 60, 52, 44, 36,
        63, 55, 47, 39, 31, 23, 15, 7, 62, 54, 46, 38, 30, 22, 14, 6, 61, 53, 45, 37, 29, 21, 13, 5, 28, 20, 12, 4,
    ]
    private static let roundChoice: [UInt8] = [
        14, 17, 11, 24, 1, 5, 3, 28, 15, 6, 21, 10, 23, 19, 12, 4, 26, 8, 16, 7, 27, 20, 13, 2,
        41, 52, 31, 37, 47, 55, 30, 40, 51, 45, 33, 48, 44, 49, 39, 56, 34, 53, 46, 42, 50, 36, 29, 32,
    ]
    private static let shifts = [1, 1, 2, 2, 2, 2, 2, 2, 1, 2, 2, 2, 2, 2, 2, 1]
    /// The eight selection functions with a hexadecimal digit for each result, row by row.
    private static let selections: [[UInt8]] = [
        "E4D12FB83A6C59070F74E2D1A6CB953841E8D62BFC973A50FC8249175B3EA06D".hexDigits,
        "F18E6B34972DC05A3D47F28EC01A69B50E7BA4D158C6932FD8A13F42B67C05E9".hexDigits,
        "A09E63F51DC7B428D709346A285ECBF1D6498F30B12C5AE71AD069874FE3B52C".hexDigits,
        "7DE3069A1285BC4FD8B56F03472C1AE9A690CB7DF13E52843F06A1D8945BC72E".hexDigits,
        "2C417AB6853FD0E9EB2C47D150FA3986421BAD78F9C5630EB8C71E2D6F09A453".hexDigits,
        "C1AF92680D34E75BAF427C9561DE0B389EF528C3704A1DB6432C95FABE17608D".hexDigits,
        "4B2EF08D3C975A61D0B7491AE35C2F8614BDC37EAF6805926BD814A7950FE23C".hexDigits,
        "D2846FB1A93E50C71FD8A374C56B0E927B419CE206ADF35821E74A8DFC90356B".hexDigits,
    ]

    /// Takes the bits at places that are counted from 1 at the highest.
    private static func permute(_ value: UInt64, _ width: Int, _ places: [UInt8]) -> UInt64 {
        places.reduce(0) { $0 << 1 | value >> UInt64(width - Int($1)) & 1 }
    }

    private let keys: [[UInt64]]

    /// A key of 24 bytes.
    init(key: Data) {
        let bytes = [UInt8](key)
        keys = (0..<3).map { part in
            let number = bytes[(part * 8)..<(part * 8 + 8)].reduce(UInt64(0)) { $0 << 8 | UInt64($1) }
            var both = Self.permute(number, 64, Self.keyChoice)
            return Self.shifts.map { shift in
                func rotate(_ half: UInt64) -> UInt64 { (half << UInt64(shift) | half >> UInt64(28 - shift)) & 0xfff_ffff }
                both = rotate(both >> 28) << 28 | rotate(both & 0xfff_ffff)
                return Self.permute(both, 56, Self.roundChoice)
            }
        }
    }

    private static func run(_ block: UInt64, _ keys: some Sequence<UInt64>) -> UInt64 {
        let start = permute(block, 64, initial)
        var left = start >> 32, right = start & 0xffff_ffff
        for key in keys {
            let mixed = permute(right, 32, expansion) ^ key
            var output: UInt64 = 0
            for box in 0..<8 {
                let bits = Int(mixed >> UInt64(42 - 6 * box) & 0x3f)
                // The outer bits are the row.
                output = output << 4 | UInt64(selections[box][(bits >> 4 & 2 | bits & 1) * 16 + (bits >> 1 & 15)])
            }
            (left, right) = (right, left ^ permute(output, 32, permutation))
        }
        return permute(right << 32 | left, 64, final)
    }

    func decrypt(_ block: UInt64) -> UInt64 {
        Self.run(Self.run(Self.run(block, keys[2].reversed()), keys[1]), keys[0].reversed())
    }
}

extension String {
    fileprivate var hexDigits: [UInt8] { compactMap { $0.hexDigitValue.map(UInt8.init) } }
}

/// RC2 (RFC 2268).
struct RC2 {
    /// The permutation that is made from the digits of pi (section 2).
    private static let pi: [UInt8] = [
        0xd9, 0x78, 0xf9, 0xc4, 0x19, 0xdd, 0xb5, 0xed, 0x28, 0xe9, 0xfd, 0x79, 0x4a, 0xa0, 0xd8, 0x9d, 0xc6, 0x7e, 0x37, 0x83, 0x2b, 0x76, 0x53, 0x8e, 0x62, 0x4c, 0x64, 0x88, 0x44, 0x8b, 0xfb, 0xa2,
        0x17, 0x9a, 0x59, 0xf5, 0x87, 0xb3, 0x4f, 0x13, 0x61, 0x45, 0x6d, 0x8d, 0x09, 0x81, 0x7d, 0x32, 0xbd, 0x8f, 0x40, 0xeb, 0x86, 0xb7, 0x7b, 0x0b, 0xf0, 0x95, 0x21, 0x22, 0x5c, 0x6b, 0x4e, 0x82,
        0x54, 0xd6, 0x65, 0x93, 0xce, 0x60, 0xb2, 0x1c, 0x73, 0x56, 0xc0, 0x14, 0xa7, 0x8c, 0xf1, 0xdc, 0x12, 0x75, 0xca, 0x1f, 0x3b, 0xbe, 0xe4, 0xd1, 0x42, 0x3d, 0xd4, 0x30, 0xa3, 0x3c, 0xb6, 0x26,
        0x6f, 0xbf, 0x0e, 0xda, 0x46, 0x69, 0x07, 0x57, 0x27, 0xf2, 0x1d, 0x9b, 0xbc, 0x94, 0x43, 0x03, 0xf8, 0x11, 0xc7, 0xf6, 0x90, 0xef, 0x3e, 0xe7, 0x06, 0xc3, 0xd5, 0x2f, 0xc8, 0x66, 0x1e, 0xd7,
        0x08, 0xe8, 0xea, 0xde, 0x80, 0x52, 0xee, 0xf7, 0x84, 0xaa, 0x72, 0xac, 0x35, 0x4d, 0x6a, 0x2a, 0x96, 0x1a, 0xd2, 0x71, 0x5a, 0x15, 0x49, 0x74, 0x4b, 0x9f, 0xd0, 0x5e, 0x04, 0x18, 0xa4, 0xec,
        0xc2, 0xe0, 0x41, 0x6e, 0x0f, 0x51, 0xcb, 0xcc, 0x24, 0x91, 0xaf, 0x50, 0xa1, 0xf4, 0x70, 0x39, 0x99, 0x7c, 0x3a, 0x85, 0x23, 0xb8, 0xb4, 0x7a, 0xfc, 0x02, 0x36, 0x5b, 0x25, 0x55, 0x97, 0x31,
        0x2d, 0x5d, 0xfa, 0x98, 0xe3, 0x8a, 0x92, 0xae, 0x05, 0xdf, 0x29, 0x10, 0x67, 0x6c, 0xba, 0xc9, 0xd3, 0x00, 0xe6, 0xcf, 0xe1, 0x9e, 0xa8, 0x2c, 0x63, 0x16, 0x01, 0x3f, 0x58, 0xe2, 0x89, 0xa9,
        0x0d, 0x38, 0x34, 0x1b, 0xab, 0x33, 0xff, 0xb0, 0xbb, 0x48, 0x0c, 0x5f, 0xb9, 0xb1, 0xcd, 0x2e, 0xc5, 0xf3, 0xdb, 0x47, 0xe5, 0xa5, 0x9c, 0x77, 0x0a, 0xa6, 0x20, 0x68, 0xfe, 0x7f, 0xc1, 0xad,
    ]

    private let words: [UInt16]

    /// A key whose bytes all count.
    init(key: Data) {
        var bytes = [UInt8](key)
        let count = bytes.count
        for i in count..<128 { bytes.append(Self.pi[Int(bytes[i - 1] &+ bytes[i - count])]) }
        bytes[128 - count] = Self.pi[Int(bytes[128 - count])]
        for i in (0..<(128 - count)).reversed() { bytes[i] = Self.pi[Int(bytes[i + 1] ^ bytes[i + count])] }
        words = (0..<64).map { UInt16(bytes[2 * $0]) | UInt16(bytes[2 * $0 + 1]) << 8 }
    }

    func decrypt(_ block: UInt64) -> UInt64 {
        var r = (0..<4).map { UInt16(truncatingIfNeeded: block >> UInt64(48 - 16 * $0)).byteSwapped }
        var next = 63
        let shifts: [UInt16] = [1, 2, 3, 5]
        for round in 0..<16 {
            for i in (0..<4).reversed() {
                r[i] = r[i] >> shifts[i] | r[i] << (16 - shifts[i])
                r[i] = r[i] &- words[next] &- (r[(i + 3) % 4] & r[(i + 2) % 4]) &- (~r[(i + 3) % 4] & r[(i + 1) % 4])
                next -= 1
            }
            if round == 4 || round == 10 {
                for i in (0..<4).reversed() { r[i] = r[i] &- words[Int(r[(i + 3) % 4] & 63)] }
            }
        }
        return r.reduce(0) { $0 << 16 | UInt64($1.byteSwapped) }
    }
}

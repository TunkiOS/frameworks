/// SHA-1 (FIPS 180-4) and Base64 (RFC 4648), by which a WebSocket server shows that it read a client's key.
///
/// SHA-1 protects nothing here. The protocol asks for it.
public func sha1(_ message: some Sequence<UInt8>) -> [UInt8] {
    var data = Array(message)
    let length = UInt64(data.count) * 8
    data.append(0x80)
    data += [UInt8](repeating: 0, count: (120 - data.count % 64) % 64)
    data += (0..<8).map { UInt8(truncatingIfNeeded: length >> (56 - 8 * UInt64($0))) }

    func turned(_ word: UInt32, _ bits: UInt32) -> UInt32 { word << bits | word >> (32 - bits) }
    var state: [UInt32] = [0x67452301, 0xefcdab89, 0x98badcfe, 0x10325476, 0xc3d2e1f0]
    for block in stride(from: 0, to: data.count, by: 64) {
        var words = (0..<16).map { index in data[(block + index * 4)..<(block + index * 4 + 4)].reduce(UInt32(0)) { $0 << 8 | UInt32($1) } }
        for index in 16..<80 { words.append(turned(words[index - 3] ^ words[index - 8] ^ words[index - 14] ^ words[index - 16], 1)) }
        var (a, b, c, d, e) = (state[0], state[1], state[2], state[3], state[4])
        for (round, word) in words.enumerated() {
            let (mixed, constant): (UInt32, UInt32) = switch round / 20 {
            case 0: (b & c | ~b & d, 0x5a827999)
            case 1: (b ^ c ^ d, 0x6ed9eba1)
            case 2: (b & c | b & d | c & d, 0x8f1bbcdc)
            default: (b ^ c ^ d, 0xca62c1d6)
            }
            (a, b, c, d, e) = (turned(a, 5) &+ mixed &+ e &+ constant &+ word, a, turned(b, 30), c, d)
        }
        for (index, value) in [a, b, c, d, e].enumerated() { state[index] &+= value }
    }
    return state.flatMap { word in (0..<4).map { UInt8(truncatingIfNeeded: word >> (24 - 8 * UInt32($0))) } }
}

public func base64(_ bytes: [UInt8]) -> String {
    let letters = Array("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/".utf8)
    var text: [UInt8] = []
    for start in stride(from: 0, to: bytes.count, by: 3) {
        let group = bytes[start..<min(start + 3, bytes.count)]
        let bits = group.reduce(0) { $0 << 8 | Int($1) } << (8 * (3 - group.count))
        for index in 0..<4 { text.append(index <= group.count ? letters[bits >> (18 - 6 * index) & 63] : UInt8(ascii: "=")) }
    }
    return String(decoding: text, as: UTF8.self)
}

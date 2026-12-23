/// Reads numbers at places in bytes; what lies outside reads as nothing.
struct ByteCursor {
    let bytes: [UInt8]
    /// Whether the low byte of a number comes first.
    var isLittle: Bool

    init(_ bytes: [UInt8], isLittle: Bool = false) {
        self.bytes = bytes
        self.isLittle = isLittle
    }

    func byte(_ at: Int) -> Int? { bytes.indices.contains(at) ? Int(bytes[at]) : nil }

    func short(_ at: Int) -> Int? {
        guard at >= 0, at + 2 <= bytes.count else { return nil }
        let (a, b) = (Int(bytes[at]), Int(bytes[at + 1]))
        return isLittle ? b << 8 | a : a << 8 | b
    }

    func long(_ at: Int) -> Int? {
        guard at >= 0, at + 4 <= bytes.count, let first = short(at), let second = short(at + 2) else { return nil }
        return isLittle ? second << 16 | first : first << 16 | second
    }

    /// The bytes from a place on; nil when they aren't all there.
    func slice(_ at: Int, _ count: Int) -> [UInt8]? {
        guard at >= 0, count >= 0, at <= bytes.count, count <= bytes.count - at else { return nil }
        return Array(bytes[at..<at + count])
    }

    /// Whether some text's bytes are at a place.
    func has(_ text: String, at: Int) -> Bool { slice(at, text.utf8.count).map { $0 == Array(text.utf8) } ?? false }
}

/// Collects numbers as bytes.
struct ByteBuilder {
    var bytes: [UInt8] = []
    var isLittle = false

    init(isLittle: Bool = false) { self.isLittle = isLittle }

    mutating func byte(_ value: Int) { bytes.append(UInt8(truncatingIfNeeded: value)) }
    mutating func short(_ value: Int) {
        if isLittle { byte(value); byte(value >> 8) } else { byte(value >> 8); byte(value) }
    }
    mutating func long(_ value: Int) {
        if isLittle { short(value); short(value >> 16) } else { short(value >> 16); short(value) }
    }
    mutating func text(_ value: String) { bytes += Array(value.utf8) }
    /// Puts a number of 32 bits over one that was left open.
    mutating func patch(long value: Int, at: Int) {
        var number = ByteBuilder(isLittle: isLittle)
        number.long(value)
        bytes.replaceSubrange(at..<at + 4, with: number.bytes)
    }
}

extension Array where Element == UInt8 {
    /// The bytes as text: UTF-8, or Latin-1 where they aren't that. It ends at a zero byte.
    var decodedText: String {
        let kept = prefix { $0 != 0 }
        if let text = String(validating: kept, as: UTF8.self) { return text }
        return String(String.UnicodeScalarView(kept.map { Unicode.Scalar($0) }))
    }
}

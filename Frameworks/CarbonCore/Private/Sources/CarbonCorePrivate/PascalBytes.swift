// Strings with a length byte, as arrays of the bytes after it.

public enum PascalBytes {

    /// How the first `limit` bytes of two strings compare: the difference of the first two bytes that differ, or -1 or 1
    /// where one string is the beginning of the other.
    public static func compare(_ a: some Collection<UInt8>, _ b: some Collection<UInt8>, limit: Int = 255) -> Int {
        let (x, y) = (a.prefix(limit), b.prefix(limit))
        for (left, right) in zip(x, y) where left != right { return Int(left) - Int(right) }
        return x.count == y.count ? 0 : x.count < y.count ? -1 : 1
    }

    /// Where one string first occurs in another, counted from 0. An empty one occurs at the start of any.
    public static func find(_ wanted: [UInt8], in text: [UInt8]) -> Int? {
        guard wanted.count <= text.count else { return nil }
        return (0 ... text.count - wanted.count).first { text[$0...].starts(with: wanted) }
    }
}

/// Bits counted from the most significant one of the first byte.
public enum BitNumber {
    public static func byte(_ bit: Int) -> Int { bit >> 3 }
    public static func mask(_ bit: Int) -> UInt8 { 0x80 >> UInt8(bit & 7) }

    /// A number shifted left, or right by a negative count, keeping its sign. A count of 32 is a count of 0.
    public static func shift(_ value: Int, by count: Int16) -> Int {
        count >= 0 ? value << (Int(count) % 32) : value >> (Int(count.magnitude) % 32)
    }
}

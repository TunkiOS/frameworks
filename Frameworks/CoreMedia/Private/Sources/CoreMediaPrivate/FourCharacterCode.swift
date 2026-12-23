/// The four characters of a code, without those that can't be printed.
public func fourCharacterText(_ code: UInt32) -> String {
    let bytes = [24, 16, 8, 0].map { UInt8(truncatingIfNeeded: code >> $0) }
    return String(decoding: bytes.filter { (0x20..<0x7f).contains($0) }, as: UTF8.self)
}

/// The code of four characters.
public func fourCharacterCode(_ text: StaticString) -> UInt32 {
    text.withUTF8Buffer { $0.reduce(0) { $0 << 8 | UInt32($1) } }
}

/// Bytes that are written with the greatest first, as media files have them.
struct BigEndianWriter {
    var bytes: [UInt8] = []

    mutating func write(_ value: some FixedWidthInteger) {
        withUnsafeBytes(of: value.bigEndian) { bytes.append(contentsOf: $0) }
    }

    /// A box: its length, its kind, and what is in it.
    mutating func writeBox(_ kind: StaticString, _ body: (inout BigEndianWriter) -> Void) {
        var inner = BigEndianWriter()
        body(&inner)
        write(UInt32(inner.bytes.count + 8))
        write(fourCharacterCode(kind))
        bytes += inner.bytes
    }
}

/// Reads such bytes. Every read returns nil past the end.
struct BigEndianReader {
    var bytes: ArraySlice<UInt8>
    init(_ bytes: some Collection<UInt8>) { self.bytes = ArraySlice(Array(bytes)) }

    mutating func read<Value: FixedWidthInteger>(_ type: Value.Type = Value.self) -> Value? {
        let size = Value.bitWidth / 8
        guard bytes.count >= size else { return nil }
        defer { bytes = bytes.dropFirst(size) }
        return bytes.prefix(size).reduce(0) { $0 << 8 | Value(truncatingIfNeeded: $1) }
    }

    /// What is in the next box, if it is of a kind.
    mutating func readBox(_ kind: StaticString) -> BigEndianReader? {
        guard let size = read(UInt32.self), size >= 8, read(UInt32.self) == fourCharacterCode(kind), bytes.count >= Int(size) - 8 else { return nil }
        defer { bytes = bytes.dropFirst(Int(size) - 8) }
        return BigEndianReader(bytes.prefix(Int(size) - 8))
    }
}

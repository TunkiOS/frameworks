import Foundation

/// A TrueType or OpenType file's bytes, and where the tables of each of its faces are.
public struct FontFile: Sendable {
    /// The whole file, mapped from disk where it is on one.
    public let bytes: Data
    /// Each face's tables, by tag.
    private let directories: [[UInt32: Range<Int>]]

    /// Reads a font file or collection; nil for bytes that are neither.
    public init?(bytes: Data) {
        let file = TableBytes(bytes)
        guard let version = file.u32(0) else { return nil }
        let starts: [Int]
        if version == FontFile.tag("ttcf") {
            guard let count = file.u32(8), count > 0, count < 0x10000 else { return nil }
            starts = (0 ..< Int(count)).compactMap { file.u32(12 + $0 * 4).map(Int.init) }
        } else {
            starts = [0]
        }
        directories = starts.compactMap { FontFile.directory(file, at: $0) }
        guard !directories.isEmpty, directories.count == starts.count else { return nil }
        self.bytes = bytes
    }

    /// Reads a font file from disk; nil if it can't be read or isn't a font.
    public init?(path: String) {
        guard let data = try? Data(contentsOf: URL(fileURLWithPath: path), options: .mappedIfSafe) else { return nil }
        self.init(bytes: data)
    }

    /// How many faces are in the file: one, but for a collection.
    public var faceCount: Int { directories.count }

    /// The tags of a face's tables, in order.
    public func tags(face: Int) -> [UInt32] { directories.indices.contains(face) ? directories[face].keys.sorted() : [] }

    /// A table of a face.
    public func table(_ tag: UInt32, face: Int) -> TableBytes? {
        guard directories.indices.contains(face), let range = directories[face][tag] else { return nil }
        return TableBytes(bytes[bytes.startIndex + range.lowerBound ..< bytes.startIndex + range.upperBound])
    }

    /// The number of a four-character tag.
    public static func tag(_ name: String) -> UInt32 { name.utf8.prefix(4).reduce(0) { $0 << 8 | UInt32($1) } }

    /// The four characters of a tag's number.
    public static func name(_ tag: UInt32) -> String {
        String([24, 16, 8, 0].map { Character(Unicode.Scalar(UInt8(truncatingIfNeeded: tag >> $0))) })
    }

    /// A font file of some tables; nil if there are none.
    public static func data(_ tables: [(tag: UInt32, bytes: Data)]) -> Data? {
        guard !tables.isEmpty else { return nil }
        let tables = tables.sorted { $0.tag < $1.tag }
        func bytes(_ value: UInt32) -> [UInt8] { withUnsafeBytes(of: value.bigEndian, Array.init) }
        let isCompact = tables.contains { $0.tag == tag("CFF ") || $0.tag == tag("CFF2") }
        var file = Data(bytes(isCompact ? tag("OTTO") : 0x10000) + [UInt8(tables.count >> 8), UInt8(tables.count & 0xFF)] + [0, 0, 0, 0, 0, 0])
        var offset = 12 + tables.count * 16
        for table in tables {
            file.append(contentsOf: bytes(table.tag) + bytes(0) + bytes(UInt32(offset)) + bytes(UInt32(table.bytes.count)))
            offset += (table.bytes.count + 3) & ~3
        }
        for table in tables {
            file.append(table.bytes)
            file.append(contentsOf: [UInt8](repeating: 0, count: -table.bytes.count & 3))
        }
        return file
    }

    private static let versions: Set<UInt32> = [0x0001_0000, tag("OTTO"), tag("true"), tag("typ1")]

    /// A face's table directory; nil if it isn't one, or a table is outside the file.
    private static func directory(_ file: TableBytes, at start: Int) -> [UInt32: Range<Int>]? {
        guard let version = file.u32(start), versions.contains(version), let count = file.u16(start + 4), count > 0 else { return nil }
        var tables: [UInt32: Range<Int>] = [:]
        for index in 0 ..< count {
            let record = start + 12 + index * 16
            guard let tag = file.u32(record), let offset = file.u32(record + 8).map(Int.init), let length = file.u32(record + 12).map(Int.init),
                  offset + length <= file.count else { return nil }
            tables[tag] = offset ..< offset + length
        }
        return tables
    }
}

/// Big-endian values at offsets into a table; nil past its end.
public struct TableBytes: Sendable {
    /// The table's bytes.
    public let bytes: Data

    /// A table of some bytes.
    public init(_ bytes: Data) { self.bytes = bytes }

    /// How many bytes there are.
    public var count: Int { bytes.count }

    func u8(_ offset: Int) -> Int? { offset >= 0 && offset < bytes.count ? Int(bytes[bytes.startIndex + offset]) : nil }

    func u16(_ offset: Int) -> Int? {
        guard let high = u8(offset), let low = u8(offset + 1) else { return nil }
        return high << 8 | low
    }

    func i16(_ offset: Int) -> Int? { u16(offset).map { Int(Int16(truncatingIfNeeded: $0)) } }

    func u32(_ offset: Int) -> UInt32? {
        guard let high = u16(offset), let low = u16(offset + 2) else { return nil }
        return UInt32(high) << 16 | UInt32(low)
    }

    func fixed(_ offset: Int) -> Double? { u32(offset).map { Double(Int32(bitPattern: $0)) / 65536 } }

    func tag(_ offset: Int) -> String? { u32(offset).map(FontFile.name) }

    func slice(_ range: Range<Int>) -> Data? {
        guard range.lowerBound >= 0, range.upperBound <= bytes.count else { return nil }
        return bytes[bytes.startIndex + range.lowerBound ..< bytes.startIndex + range.upperBound]
    }
}

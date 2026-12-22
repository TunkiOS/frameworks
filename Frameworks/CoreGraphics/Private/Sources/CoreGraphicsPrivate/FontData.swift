#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif

/// Big-endian values at offsets into font data; nil past its end.
struct FontBytes: Sendable {
    let data: Data

    init(_ data: Data) { self.data = data }

    var count: Int { data.count }

    func u8(_ offset: Int) -> Int? { offset >= 0 && offset < data.count ? Int(data[data.startIndex + offset]) : nil }

    func u16(_ offset: Int) -> Int? {
        guard let high = u8(offset), let low = u8(offset + 1) else { return nil }
        return high << 8 | low
    }

    func i16(_ offset: Int) -> Int? { u16(offset).map { Int(Int16(truncatingIfNeeded: $0)) } }

    func u32(_ offset: Int) -> Int? {
        guard let high = u16(offset), let low = u16(offset + 2) else { return nil }
        return high << 16 | low
    }

    func fixed(_ offset: Int) -> Double? { u32(offset).map { Double(Int32(truncatingIfNeeded: $0)) / 65536 } }

    func slice(_ offset: Int, _ length: Int) -> FontBytes? {
        guard offset >= 0, length >= 0, offset <= count, length <= count - offset else { return nil }
        return FontBytes(data[data.startIndex + offset ..< data.startIndex + offset + length])
    }
}

/// The tables of one face of a TrueType or OpenType file, and what the small ones say.
/// Reading one doesn't touch the glyphs, so many files can be looked through.
public struct FontTableDirectory: Sendable {
    private let file: FontBytes
    private let ranges: [UInt32: Range<Int>]

    /// The number of a four-character tag.
    public static func tag(_ name: String) -> UInt32 { name.utf8.prefix(4).reduce(0) { $0 << 8 | UInt32($1) } }

    /// How many faces font data has: 0 if it isn't a font.
    public static func faceCount(_ data: Data) -> Int {
        let file = FontBytes(data)
        guard let version = file.u32(0) else { return 0 }
        guard version == Int(tag("ttcf")) else { return FontTableDirectory(data) == nil ? 0 : 1 }
        return min(file.u32(8) ?? 0, 0xFFFF)
    }

    /// Reads the directory of a face; nil if there is none, or a table is outside the data.
    public init?(_ data: Data, face: Int = 0) {
        file = FontBytes(data)
        var start = 0
        if file.u32(0) == Int(Self.tag("ttcf")) {
            guard face >= 0, let count = file.u32(8), face < count, let offset = file.u32(12 + face * 4) else { return nil }
            start = offset
        } else if face != 0 {
            return nil
        }
        guard let version = file.u32(start), [0x10000, Int(Self.tag("OTTO")), Int(Self.tag("true"))].contains(version),
              let count = file.u16(start + 4), count > 0 else { return nil }
        var ranges: [UInt32: Range<Int>] = [:]
        for index in 0 ..< count {
            let record = start + 12 + index * 16
            guard let tag = file.u32(record), let offset = file.u32(record + 8), let length = file.u32(record + 12),
                  offset + length <= file.count else { return nil }
            ranges[UInt32(tag)] = offset ..< offset + length
        }
        self.ranges = ranges
    }

    /// The tags of the tables, in order.
    public var tags: [UInt32] { ranges.keys.sorted() }

    /// The bytes of a table; nil without it.
    public func table(_ tag: UInt32) -> Data? { bytes(tag).map { Data($0.data) } }

    func bytes(_ tag: UInt32) -> FontBytes? { ranges[tag].flatMap { file.slice($0.lowerBound, $0.count) } }

    func bytes(_ name: String) -> FontBytes? { bytes(Self.tag(name)) }

    // MARK: Names

    /// A string of the font's: 1 is its family, 2 its style, 4 its full name and 6 its PostScript name.
    /// The English one, if it has several.
    public func name(_ id: Int) -> String? {
        guard let table = bytes("name"), let count = table.u16(2), let strings = table.u16(4) else { return nil }
        var best: (rank: Int, text: String)?
        for index in 0 ..< count {
            let record = 6 + index * 12
            guard table.u16(record + 6) == id, let platform = table.u16(record), let encoding = table.u16(record + 2), let language = table.u16(record + 4),
                  let length = table.u16(record + 8), let offset = table.u16(record + 10), let bytes = table.slice(strings + offset, length) else { continue }
            let rank: Int, text: String
            switch platform {
            case 0, 3:
                rank = platform == 0 ? 2 : language == 0x409 ? 4 : language & 0x3FF == 9 ? 3 : 0
                text = String(decoding: stride(from: 0, to: length - 1, by: 2).map { UInt16(bytes.u16($0) ?? 0) }, as: UTF16.self)
            case 1 where encoding == 0:
                rank = language == 0 ? 2 : 0
                text = MacRoman.string(bytes.data)
            default: continue
            }
            if !text.isEmpty, rank > best?.rank ?? -1 { best = (rank, text) }
        }
        return best?.text
    }

    /// The family's name, with all its styles in it.
    public var family: String? { name(16) ?? name(1) }
    /// The name of its style in the family.
    public var style: String? { name(17) ?? name(2) }

    // MARK: Axes

    /// Something about a font that can be varied.
    public struct Axis: Hashable, Sendable {
        /// The four characters that say which it is.
        public var tag: UInt32
        /// What people call it.
        public var name: String
        /// How far it goes, and where it is when nothing else is said.
        public var minimum: Double, defaultValue: Double, maximum: Double
    }

    /// The axes of a variable font.
    public var axes: [Axis] {
        guard let table = bytes("fvar"), let offset = table.u16(4), let count = table.u16(8), let size = table.u16(10) else { return [] }
        return (0 ..< count).compactMap { index in
            let axis = offset + index * size
            guard let tag = table.u32(axis), let minimum = table.fixed(axis + 4), let middle = table.fixed(axis + 8), let maximum = table.fixed(axis + 12),
                  let name = table.u16(axis + 18) else { return nil }
            // QUIRK: only four decimals are given. Observed on macOS 27.0.1 with Skia; TextABI pins it.
            func short(_ value: Double) -> Double { (value * 10000).rounded(.down) / 10000 }
            return Axis(tag: UInt32(tag), name: self.name(name) ?? "", minimum: short(minimum), defaultValue: short(middle), maximum: short(maximum))
        }
    }

    /// A place on the axes that has a name of its own.
    struct Instance {
        var style: String, postScriptName: String?
        var values: [UInt32: Double]
    }

    /// The PostScript name of an instance that doesn't have one.
    static func instanceName(_ name: String, _ style: String) -> String { name + "_" + style.filter { $0 != " " } }

    var instances: [Instance] {
        let axes = self.axes
        guard !axes.isEmpty, let table = bytes("fvar"), let offset = table.u16(4), let axisSize = table.u16(10), let count = table.u16(12), let size = table.u16(14) else { return [] }
        return (0 ..< count).compactMap { index in
            let instance = offset + axes.count * axisSize + index * size
            guard let style = table.u16(instance).flatMap(name) else { return nil }
            let places = axes.indices.compactMap { axis in table.fixed(instance + 4 + axis * 4).map { (axes[axis].tag, $0) } }
            guard places.count == axes.count else { return nil }
            let named = size >= axes.count * 4 + 6 ? table.u16(instance + 4 + axes.count * 4).flatMap(name) : nil
            return Instance(style: style, postScriptName: named, values: Dictionary(places) { first, _ in first })
        }
    }
}

/// The Mac's first character encoding.
enum MacRoman {
    private static let upper = Array(("ÄÅÇÉÑÖÜáàâäãåçéèêëíìîïñóòôöõúùûü†°¢£§•¶ß®©™´¨≠ÆØ∞±≤≥¥µ∂∑∏π∫ªºΩæø¿¡¬√ƒ≈∆«»…\u{A0}ÀÃÕŒœ–—“”‘’÷◊ÿŸ⁄€‹›ﬁﬂ‡·‚„‰ÂÊÁËÈÍÎÏÌÓÔ\u{F8FF}ÒÚÛÙıˆ˜¯˘˙˚¸˝˛ˇ").unicodeScalars)

    /// The character a byte is.
    static func scalar(_ byte: UInt8) -> Unicode.Scalar { byte < 128 ? Unicode.Scalar(byte) : upper[Int(byte) - 128] }

    /// The string some bytes are.
    static func string(_ bytes: Data) -> String {
        var scalars = String.UnicodeScalarView()
        scalars.append(contentsOf: bytes.map(scalar))
        return String(scalars)
    }
}

import CarbonCorePrivate
import CoreFoundation

// Characters to bytes and back, one at a time, over Core Foundation's converters.

/// What the bytes at one place hold.
enum DecodedUnit {
    /// Characters, and how many bytes they took.
    case text([UInt16], Int)
    /// The start of a character whose end is missing.
    case partial
    /// Bytes that no character has, and how many.
    case malformed(Int)
}

/// One encoding's converter. It has no memory between characters; `StatefulCodec` adds one for the encodings that need it.
final class TextCodec {
    let encoding: EncodingNumber
    private let coreEncoding: CFStringEncoding
    /// The text of each byte, for the encodings with one byte for a character.
    private let singles: [[UInt16]?]?
    private var encoded: [UInt32: [UInt8]?] = [:]

    /// Whether every character has bytes of its own, with no switching between sets.
    let isStateless: Bool

    init?(_ number: UInt32) {
        let encoding = EncodingNumber(number).resolved
        self.encoding = encoding
        if encoding.isUnicode {
            guard encoding.format < 3, encoding.base <= EncodingNumber.latestUnicode else { return nil }
            coreEncoding = encoding.format == 1 ? 0x4000100 : 0x100
            isStateless = encoding.format != 1
            singles = nil
            return
        }
        guard hasConverter(encoding.rawValue), encoding.base != 0xFFF else { return nil }
        let core = CFStringIsEncodingAvailable(encoding.rawValue) ? encoding.rawValue : encoding.base
        coreEncoding = core
        isStateless = !(0x820...0x840).contains(encoding.base) && encoding.base != 0xA05
        if isStateless, CFStringGetMaximumSizeForEncoding(1, core) == 1 {
            singles = (0...255).map { byte in TextCodec.text([UInt8(byte)], core) }
        } else {
            singles = nil
        }
    }

    private static func text(_ bytes: [UInt8], _ encoding: CFStringEncoding) -> [UInt16]? {
        guard let string = CFStringCreateWithBytes(nil, bytes, bytes.count, encoding, false) else { return nil }
        let length = CFStringGetLength(string)
        guard length > 0 else { return nil }
        var units = [UInt16](repeating: 0, count: length)
        CFStringGetCharacters(string, CFRange(location: 0, length: length), &units)
        return units
    }

    /// Reads a whole text at once.
    func decodeAll(_ bytes: [UInt8]) -> [UInt16]? { bytes.isEmpty ? [] : TextCodec.text(bytes, coreEncoding) }

    /// Reads the character at the start of some bytes. There is at least one.
    func decode(_ bytes: UnsafeBufferPointer<UInt8>) -> DecodedUnit {
        if let singles { return singles[Int(bytes[0])].map { .text($0, 1) } ?? .malformed(1) }
        if encoding.isUnicode { return encoding.format == 0 ? decodeUTF16(bytes) : decodeUTF8(bytes) }
        if bytes[0] < 0x80 { return TextCodec.text([bytes[0]], coreEncoding).map { .text($0, 1) } ?? .malformed(1) }
        for count in 1...4 {
            guard count <= bytes.count else { break }
            if let units = TextCodec.text(Array(bytes.prefix(count)), coreEncoding) { return .text(units, count) }
        }
        return bytes.count < longest(first: bytes[0], second: bytes.count > 1 ? bytes[1] : nil) ? .partial : .malformed(1)
    }

    /// How many bytes a character that starts with these has.
    private func longest(first: UInt8, second: UInt8?) -> Int {
        switch encoding.base {
        case 0x632: return second.map { (0x30...0x39).contains($0) } == true ? 4 : 2
        case 0x920: return first == 0x8F ? 3 : 2
        case 0x931: return first == 0x8E ? 4 : 2
        default: return 2
        }
    }

    private func decodeUTF16(_ bytes: UnsafeBufferPointer<UInt8>) -> DecodedUnit {
        guard bytes.count >= 2 else { return .partial }
        let first = UInt16(bytesOf: (bytes[0], bytes[1]))
        guard first & 0xFC00 == 0xD800 else { return .text([first], 2) }
        guard bytes.count >= 4 else { return .partial }
        let second = UInt16(bytesOf: (bytes[2], bytes[3]))
        return second & 0xFC00 == 0xDC00 ? .text([first, second], 4) : .text([first], 2)
    }

    private func decodeUTF8(_ bytes: UnsafeBufferPointer<UInt8>) -> DecodedUnit {
        let first = bytes[0]
        if first < 0x80 { return .text([UInt16(first)], 1) }
        let count = first >= 0xF0 && first < 0xF5 ? 4 : first >= 0xE0 && first < 0xF0 ? 3 : first >= 0xC2 && first < 0xE0 ? 2 : 0
        guard count > 0 else { return .malformed(1) }
        var value = UInt32(first) & (0x7F >> UInt32(count))
        for index in 1..<count {
            guard index < bytes.count else { return .partial }
            guard bytes[index] & 0xC0 == 0x80 else { return .malformed(index) }
            value = value << 6 | UInt32(bytes[index] & 0x3F)
        }
        guard value >= [0, 0, 0x80, 0x800, 0x10000][count], let scalar = Unicode.Scalar(value) else { return .malformed(1) }
        return .text(Array(String(Character(scalar)).utf16), count)
    }

    /// The bytes for one character, or for a base with its accents. `nil` when the encoding hasn't got it.
    func encode(_ units: [UInt16]) -> [UInt8]? {
        if encoding.isUnicode {
            let form = units.count == 1 && units[0] < 0x80 ? units : normalized(units)
            if encoding.format == 0 { return form.flatMap(\.ownBytes) }
            if encoding.format == 2 { return Array(String(decoding: form, as: UTF16.self).utf8) }
            return bytes(form)
        }
        guard units.count == 1 || units.count == 2 else { return bytes(units) }
        let key = UInt32(units[0]) | (units.count == 2 ? UInt32(units[1]) << 16 : 0)
        if units.count == 2, units[1] == 0 { return bytes(units) }
        if let known = encoded[key] { return known }
        // Core Foundation also writes characters that only look like one of the encoding's. Those don't come back as they were.
        var found = bytes(units)
        if let made = found, isStateless, let back = decodeAll(made), back != units, Substitute.transformed(back, .C) != Substitute.transformed(units, .C) { found = nil }
        encoded[key] = .some(found)
        return found
    }

    /// Writes a whole text at once, if the encoding has all of it.
    func bytes(_ units: [UInt16]) -> [UInt8]? {
        guard let string = CFStringCreateWithCharacters(nil, units, units.count) else { return nil }
        var used = 0
        var result = [UInt8](repeating: 0, count: max(16, CFStringGetMaximumSizeForEncoding(units.count, coreEncoding) + 16))
        let read = CFStringGetBytes(string, CFRange(location: 0, length: units.count), coreEncoding, 0, false, &result, result.count, &used)
        guard read == units.count, used > 0 || units.isEmpty else { return nil }
        return Array(result.prefix(used))
    }

    /// Text in the form that this Unicode variant asks for: decomposed, composed, or as it is.
    func normalized(_ units: [UInt16]) -> [UInt16] {
        guard encoding.isUnicode, encoding.variant != 0 else { return units }
        let isHFS = encoding.variant == 8 || encoding.variant == 9
        // HFS+ leaves these ranges as they are, whatever they decompose to.
        if isHFS, let first = units.first, (0x2000...0x2FFF).contains(first) || (0xF900...0xFAFF).contains(first) { return units }
        guard let string = CFStringCreateMutable(nil, 0) else { return units }
        CFStringAppendCharacters(string, units, units.count)
        CFStringNormalize(string, encoding.variant == 3 || encoding.variant == 9 ? .C : .D)
        var result = [UInt16](repeating: 0, count: CFStringGetLength(string))
        CFStringGetCharacters(string, CFRange(location: 0, length: result.count), &result)
        return result
    }
}

extension UInt16 {
    /// A number from its bytes in the machine's order, in which UTF-16 is written here.
    init(bytesOf bytes: (UInt8, UInt8)) {
        #if _endian(big)
        self = UInt16(bytes.0) << 8 | UInt16(bytes.1)
        #else
        self = UInt16(bytes.1) << 8 | UInt16(bytes.0)
        #endif
    }

    /// The two bytes, in the machine's order.
    var ownBytes: [UInt8] { Swift.withUnsafeBytes(of: self) { Array($0) } }
}

// MARK: Characters that an encoding hasn't got

/// What stands for a character that an encoding hasn't got.
enum Substitute {
    /// The accents that have a character of their own, without a letter below.
    private static let accents: [UInt16: UInt16] = [
        0x300: 0x60, 0x301: 0xB4, 0x302: 0x2C6, 0x303: 0x2DC, 0x304: 0xAF, 0x306: 0x2D8, 0x307: 0x2D9, 0x308: 0xA8, 0x30A: 0x2DA, 0x30B: 0x2DD, 0x327: 0xB8,
        0x328: 0x2DB,
    ]
    private static let spellings: [UInt16: String] = [
        0xA9: "(C)", 0xAE: "(R)", 0x2122: "(TM)", 0x2026: "...", 0x2014: "--", 0x2013: "-", 0xBC: "1/4", 0xBD: "1/2", 0xBE: "3/4", 0xA0: " ", 0xAB: "<<",
        0xBB: ">>", 0xC6: "AE", 0xE6: "ae", 0x152: "OE", 0x153: "oe", 0xDF: "ss", 0xD8: "O", 0xF8: "o", 0x2018: "'", 0x2019: "'", 0x201A: ",", 0x201C: "\"",
        0x201D: "\"", 0x201E: ",,", 0x2022: "*", 0x2039: "<", 0x203A: ">", 0x2044: "/", 0xD7: "x", 0xF7: "/", 0xB1: "+-", 0xAD: "-",
    ]
    /// Characters that look alike, and count as the same in a loose conversion.
    private static let alike: [UInt16: UInt16] = [0x2212: 0x2D, 0x2010: 0x2D, 0x2011: 0x2D, 0x3BC: 0xB5, 0x2126: 0x3A9, 0x3A9: 0x2126]

    /// A character that means the same, for a loose conversion.
    static func loose(_ units: [UInt16], _ codec: TextCodec) -> [UInt8]? {
        if units.count == 1, let other = alike[units[0]], let bytes = codec.encode([other]) { return bytes }
        // Ligatures are two letters.
        if units.count == 1, (0xFB00...0xFB06).contains(units[0]), let form = transformed(units, .KC) { return all(form, codec) }
        return nil
    }

    /// Something close, or a question mark.
    static func fallback(_ units: [UInt16], _ codec: TextCodec) -> [UInt8] {
        if codec.encoding.isUnicode { return codec.encode([0xFFFD]) ?? [] }
        if units.count == 1 {
            if let accent = accents[units[0]], let bytes = codec.encode([accent]) { return bytes }
            if let spelling = spellings[units[0]], let bytes = all(Array(spelling.utf16), codec) { return bytes }
        }
        // The letter without its accents.
        if let form = transformed(units, .D), let base = form.first, base != units[0], let bytes = codec.encode([base]) { return bytes }
        return codec.encode([0x3F]) ?? [0x3F]
    }

    private static func all(_ units: [UInt16], _ codec: TextCodec) -> [UInt8]? {
        var result: [UInt8] = []
        for unit in units {
            guard let bytes = codec.encode([unit]) else { return nil }
            result += bytes
        }
        return result
    }

    static func transformed(_ units: [UInt16], _ form: CFStringNormalizationForm) -> [UInt16]? {
        guard let string = CFStringCreateMutable(nil, 0) else { return nil }
        CFStringAppendCharacters(string, units, units.count)
        CFStringNormalize(string, form)
        var result = [UInt16](repeating: 0, count: CFStringGetLength(string))
        CFStringGetCharacters(string, CFRange(location: 0, length: result.count), &result)
        return result
    }
}

/// Whether a character sits on the one before it.
func isAccent(_ unit: UInt16) -> Bool {
    (0x300...0x36F).contains(unit) || unit >= 0x483 && CFCharacterSetIsCharacterMember(CFCharacterSetGetPredefined(.nonBase), unit)
}

/// How many units the character at one place has: two for a surrogate pair.
func characterLength(_ units: UnsafeBufferPointer<UInt16>, _ index: Int) -> Int {
    units[index] & 0xFC00 == 0xD800 && index + 1 < units.count && units[index + 1] & 0xFC00 == 0xDC00 ? 2 : 1
}

/// How many units a character has with the accents on it.
func elementLength(_ units: UnsafeBufferPointer<UInt16>, _ index: Int) -> Int {
    var end = index + characterLength(units, index)
    while end < units.count, isAccent(units[end]) { end += 1 }
    return end - index
}

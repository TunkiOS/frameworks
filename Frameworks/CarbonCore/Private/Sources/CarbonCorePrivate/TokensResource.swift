// The 'itl4' resource: which token each character of a script is, the text of the tokens that are always written the same,
// and the characters that numbers are written with.

import Foundation
import GraphiteCore

/// The codes of tokens, as Script.h numbers them.
public enum TokenCode {
    /// Stands for a delimiter that isn't there.
    public static let none: Int16 = -2
    /// In the table of characters, the first byte of a character of two.
    public static let twoBytes: Int16 = -1
    public static let unknown: Int16 = 0, white: Int16 = 1, leftLiteral: Int16 = 2, rightLiteral: Int16 = 3, letters: Int16 = 4, number: Int16 = 5
    public static let newLine: Int16 = 6, leftComment: Int16 = 7, rightComment: Int16 = 8, literal: Int16 = 9, escape: Int16 = 10
    public static let otherNumber: Int16 = 11, realNumber: Int16 = 12, otherRealNumber: Int16 = 13
}

/// The characters that numbers are written with, each of one byte or two.
public struct NumberParts: Equatable, Sendable {

    /// What a character is for, by its place in the table.
    public enum Part: Int, CaseIterable, Sendable {
        case leftQuote = 1, rightQuote, paddingDigit, padding, optionalDigit, zeroDigit, percent, plus, minus, thousands
        case separator = 12, escape, decimalPoint
    }

    static let count = 31, firstUnquoted = 15

    public var version: Int16
    /// The characters, the first of which the table numbers 1.
    public var characters: [UInt16]
    /// How a power of ten above 0 is introduced, one below, and one above where the format shows only the sign of those below.
    public var positiveExponent: [UInt16], negativeExponent: [UInt16], unsignedExponent: [UInt16]
    /// The script's other digits, from 0 to 9.
    public var otherDigits: [UInt16]

    /// The table's size in memory.
    public static let size = 2 + 2 * count + 4 * 22 + 20

    static func bytes(of character: UInt16) -> [UInt8] {
        character > 0xFF ? [UInt8(character >> 8), UInt8(truncatingIfNeeded: character)] : [UInt8(character)]
    }

    public subscript(_ part: Part) -> [UInt8] { characters[part.rawValue - 1] == 0 ? [] : Self.bytes(of: characters[part.rawValue - 1]) }

    /// The characters that are shown as they are, without quotes around them.
    public var unquoted: [[UInt8]] { characters[(Self.firstUnquoted - 1)...].filter { $0 != 0 }.map(Self.bytes) }

    /// Whether the table has a character for all that a format needs, and no character for two of them.
    public var isValid: Bool {
        let needed: [Part] = [.leftQuote, .paddingDigit, .optionalDigit, .zeroDigit, .percent, .plus, .minus, .thousands, .separator, .escape, .decimalPoint]
        let found = needed.map { self[$0] }
        return version >= 1 && !found.contains([]) && Set(found).count == found.count
    }

    /// The Roman script's in the United States.
    public static let roman: NumberParts = {
        func characters(_ text: String) -> [UInt16] { text.utf8.map { UInt16($0) } }
        // 0xCA is the space that lines aren't broken at.
        var parts = characters("''^") + [0xCA] + characters("#0%+-,")
        parts += [0] + characters(";\\.") + characters(" ()[]{}$/:") + [0xCA]
        parts += [UInt16](repeating: 0, count: count - parts.count)
        return NumberParts(version: 1, characters: parts, positiveExponent: characters("E+"), negativeExponent: characters("E-"), unsignedExponent: characters("E"),
                           otherDigits: characters("0123456789"))
    }()

    init(version: Int16, characters: [UInt16], positiveExponent: [UInt16], negativeExponent: [UInt16], unsignedExponent: [UInt16], otherDigits: [UInt16]) {
        self.version = version
        self.characters = characters
        self.positiveExponent = positiveExponent
        self.negativeExponent = negativeExponent
        self.unsignedExponent = unsignedExponent
        self.otherDigits = otherDigits
    }

    /// Reads a table in memory, in the order of bytes of this processor.
    public init(_ table: UnsafeRawPointer) {
        func word(_ index: Int) -> UInt16 { table.loadUnaligned(fromByteOffset: 2 * index, as: UInt16.self) }
        // An array starts with one less than how many characters it has, of up to ten.
        func array(_ index: Int) -> [UInt16] {
            let start = 1 + Self.count + 11 * index, count = min(max(Int(Int16(bitPattern: word(start))) + 1, 0), 10)
            return (0 ..< count).map { word(start + 1 + $0) }
        }
        self.init(version: Int16(bitPattern: word(0)), characters: (1 ... Self.count).map(word),
                  positiveExponent: array(0), negativeExponent: array(1), unsignedExponent: array(2), otherDigits: array(3))
    }

    var words: [UInt16] {
        func array(_ characters: [UInt16]) -> [UInt16] {
            [UInt16(bitPattern: Int16(characters.count - 1))] + characters + [UInt16](repeating: 0, count: 10 - characters.count)
        }
        return [UInt16(bitPattern: version)] + characters + array(positiveExponent) + array(negativeExponent) + array(unsignedExponent) + array(otherDigits)
            + [UInt16](repeating: 0, count: 10)
    }
}

/// A table of an 'itl4' resource, by the numbers that GetIntlResourceTable takes.
public enum TokensTable: Int16, Sendable {
    case numberParts = 2, tokenTexts, whiteSpace
}

public struct TokensResource: Sendable {

    /// What each byte is, or -1 for the first of two.
    public var codes: [Int8]
    public var numberParts: NumberParts

    /// The size of the resource's first part, which says where the tables are.
    static let headerSize = 68

    /// The characters of tokens that are always one.
    private static let symbols: [(code: Int16, text: String)] = [
        (16, "("), (17, ")"), (18, "["), (19, "]"), (20, "{"), (21, "}"), (22, "«"), (23, "»"), (24, "+"), (25, "-"), (26, "*"), (27, "÷"), (28, "±"), (29, "/"),
        (30, "\\"), (31, "<"), (32, ">"), (33, "="), (35, "≤"), (37, "≥"), (40, "≠"), (43, "!"), (44, "~"), (45, ","), (46, "."), (47, "“"), (48, "”"), (49, "‘"),
        (50, "’"), (51, "\""), (52, "'"), (53, ";"), (54, "%"), (55, "^"), (56, "_"), (57, "&"), (58, "@"), (59, "|"), (60, "?"), (61, "π"), (62, "√"), (63, "∑"),
        (64, "∫"), (65, "µ"), (66, "∏"), (67, "∞"), (68, ":"), (69, "#"), (70, "$"), (71, "\u{A0}"), (72, "⁄"), (74, "‹"), (75, "›"), (76, "‰"), (77, "…"), (78, "·"),
    ]

    /// The tokens of two characters that are tokens too.
    static let pairs: [(code: Int16, first: Int16, second: Int16)] = [(34, 31, 33), (36, 32, 33), (38, 33, 33), (39, 68, 33), (41, 31, 32), (42, 43, 33)]

    /// The byte of the sign for any currency, which the euro took over.
    private static let currency: (code: Int16, byte: UInt8) = (73, 0xDB)

    /// The Roman script's: letters are those of all its languages, and both ends of lines that are in use are new lines.
    public static let roman: TokensResource = {
        var codes = (0 ... 255).map { (byte: UInt8) -> Int8 in
            switch byte {
            case 0x09, 0x20: return Int8(TokenCode.white)
            case 0x0A, 0x0D: return Int8(TokenCode.newLine)
            case 0x30 ... 0x39: return Int8(TokenCode.number)
            default: return Int8(MacRoman.scalar(byte).properties.isAlphabetic ? TokenCode.letters : TokenCode.unknown)
            }
        }
        for (code, text) in symbols { codes[Int(MacRoman.encode(text)![0])] = Int8(code) }
        codes[Int(currency.byte)] = Int8(currency.code)
        return TokensResource(codes: codes, numberParts: .roman)
    }()

    init(codes: [Int8], numberParts: NumberParts) {
        self.codes = codes
        self.numberParts = numberParts
    }

    /// Reads a resource in memory; nil for one that is too short to have its tables.
    public init?(_ resource: [UInt8]) {
        guard resource.count >= Self.headerSize else { return nil }
        let (codes, parts) = resource.withUnsafeBytes { bytes -> ([Int8]?, NumberParts?) in
            func table(_ field: Int, _ size: Int) -> UnsafeRawPointer? {
                let offset = Int(bytes.loadUnaligned(fromByteOffset: field, as: Int32.self))
                return offset >= Self.headerSize && offset <= bytes.count - size ? bytes.baseAddress! + offset : nil
            }
            return (table(20, 256).map { start in (0 ..< 256).map { start.load(fromByteOffset: $0, as: Int8.self) } }, table(36, NumberParts.size).map(NumberParts.init))
        }
        guard let codes, let parts else { return nil }
        self.init(codes: codes, numberParts: parts)
    }

    /// Where a table is in a resource in memory, and its size. 0 and 0 for one that isn't there.
    public static func place(of table: TokensTable, in resource: [UInt8]) -> (offset: Int, size: Int) {
        guard resource.count >= headerSize else { return (0, 0) }
        let index = [TokensTable.tokenTexts, .numberParts, .whiteSpace].firstIndex(of: table)!
        return resource.withUnsafeBytes { bytes in
            let offset = Int(bytes.loadUnaligned(fromByteOffset: 32 + 4 * index, as: Int32.self)), size = Int(bytes.loadUnaligned(fromByteOffset: 58 + 2 * index, as: UInt16.self))
            return offset >= headerSize && offset + size <= bytes.count ? (offset, size) : (0, 0)
        }
    }

    /// The text of the tokens that are always written the same: how long the table is, the last token's code, where the
    /// text of each of 256 codes is, and Pascal strings.
    private static var tokenTexts: [UInt8] {
        var texts: [Int16: [UInt8]] = [TokenCode.white: [0x20], TokenCode.newLine: [0x0D], currency.code: [currency.byte]]
        for (code, text) in symbols { texts[code] = MacRoman.encode(text)! }
        for pair in pairs { texts[pair.code] = texts[pair.first]! + texts[pair.second]! }
        let start = 2 + 2 + 2 * 256
        // The empty string of the codes that have no text is the first.
        var strings: [UInt8] = [0], places = [UInt16](repeating: UInt16(start), count: 256)
        for (code, text) in texts.sorted(by: { $0.key < $1.key }) {
            places[Int(code)] = UInt16(start + strings.count)
            strings += [UInt8(text.count)] + text
        }
        if strings.count % 2 != 0 { strings.append(0) }
        return bytes([UInt16(start + strings.count), UInt16(texts.keys.max()!)] + places) + strings
    }

    private static func bytes(_ words: [UInt16]) -> [UInt8] { words.withUnsafeBytes { Array($0) } }

    /// The resource in memory, in the order of bytes of this processor. It has no code for characters of two bytes, nor a
    /// list of white space, whose layout no document that is left shows.
    public var bytes: [UInt8] {
        let texts = Self.tokenTexts, parts = Self.bytes(numberParts.words)
        let codesPlace = Self.headerSize, textsPlace = codesPlace + codes.count, partsPlace = textsPlace + texts.count
        func long(_ value: Int) -> [UInt8] { withUnsafeBytes(of: Int32(value)) { Array($0) } }
        func short(_ value: Int) -> [UInt8] { withUnsafeBytes(of: Int16(value)) { Array($0) } }
        var header = short(0) + long(0x6974_6C34) + short(0) + short(1) + short(0) + short(0) + long(0) + short(3)
        header += long(codesPlace) + long(0) + long(0) + long(textsPlace) + long(partsPlace) + long(0) + long(0) + long(0)
        header += short(0) + short(0) + short(0) + short(texts.count) + short(parts.count) + short(0) + short(0) + short(0)
        return header + codes.map { UInt8(bitPattern: $0) } + texts + parts
    }
}

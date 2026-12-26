/// A text encoding's number: which character set, which variant of it, and which byte format.
public struct EncodingNumber: Hashable {
    public var rawValue: UInt32

    public init(_ rawValue: UInt32) { self.rawValue = rawValue }
    public init(base: UInt32, variant: UInt32, format: UInt32) { rawValue = base & 0xFFFF | (variant & 0x3FF) << 16 | (format & 0xF) << 26 }

    public var base: UInt32 { rawValue & 0xFFFF }
    public var variant: UInt32 { rawValue >> 16 & 0x3FF }
    public var format: UInt32 { rawValue >> 26 & 0xF }
    public var isUnicode: Bool { base & 0xFF00 == 0x100 }

    /// The Unicode version that the default stands for.
    public static let latestUnicode: UInt32 = 0x11A

    /// The variants that stand for "the default variant" of a Mac encoding.
    private static let defaultVariants: [UInt32: UInt32] = [0: 2, 6: 2, 7: 3, 0x24: 2, 0x25: 4, 0x26: 2]

    /// The encoding with its default variant and version filled in.
    public var resolved: EncodingNumber {
        if base == 0x100 || base == 0x7E { return EncodingNumber(base: Self.latestUnicode, variant: variant, format: format) }
        if variant == 0, let standard = Self.defaultVariants[base] { return EncodingNumber(base: base, variant: standard, format: format) }
        return self
    }

    // MARK: Scripts, languages and regions

    /// The languages that a Mac script's encoding is made for, where one is.
    private static let scriptLanguages: [UInt32: Int16] = [1: 11, 2: 19, 3: 23, 6: 14, 0x15: 22, 0x19: 33]
    /// Encodings of the Roman script that belong to one language.
    private static let romanLanguages: [UInt32: Int16] = [0x23: 17, 0x26: 37, 0x28: 146]

    /// The script and language of a Mac encoding. -128 is a language that isn't known.
    public var script: (script: Int16, language: Int16)? {
        guard base < 0x7E else { return nil }
        if base >= 0x21 { return (0, Self.romanLanguages[base] ?? -128) }
        return (Int16(base), Self.scriptLanguages[base] ?? -128)
    }

    /// The font that a Mac encoding is for.
    public var font: String? { [0x21: "Symbol", 0x22: "Zapf Dingbats"][base] }

    /// Languages written in an encoding other than Mac Roman. The first is the script.
    private static let languageEncodings: [Int16: UInt32] = [
        10: 5, 11: 1, 12: 4, 14: 6, 15: 0x25, 17: 0x23, 18: 0x24, 19: 2, 20: 4, 21: 9, 22: 0x15, 23: 3, 24: 0x1D, 25: 0x1D, 26: 0x1D, 27: 0x1D,
        28: 0x1D, 30: 0x25, 31: 0x8C, 32: 7, 33: 0x19, 37: 0x26, 38: 0x1D, 39: 0x1D, 40: 0x24, 41: 5, 42: 7, 43: 7, 44: 7, 45: 7, 46: 7, 47: 7,
        48: 7, 49: 7, 50: 4, 51: 0x18, 52: 0x17, 53: 7, 54: 7, 55: 7, 56: 7, 57: 0x1B, 58: 7, 59: 4, 61: 4, 62: 4, 63: 0x1A, 64: 9, 65: 9, 66: 9,
        67: 0xD, 68: 0xD, 69: 0xB, 70: 0xA, 71: 0xC, 72: 0x11, 73: 0x10, 74: 0xE, 75: 0xF, 76: 0x12, 77: 0x13, 78: 0x14, 79: 0x16, 80: 0x1E, 84: 4,
        85: 0x1C, 86: 0x1C, 124: 4, 128: 0x27, 135: 7, 136: 4, 137: 0x1A, 143: 0xEC, 146: 0x28,
    ]

    /// The language a region speaks.
    private static let regionLanguages: [Int16: Int16] = [
        1: 1, 3: 2, 4: 3, 13: 10, 14: 11, 16: 12, 20: 14, 21: 15, 23: 14, 24: 17, 25: 18, 33: 21, 34: 20, 39: 37, 41: 24, 42: 25, 43: 26, 44: 27,
        45: 28, 47: 30, 48: 31, 49: 32, 51: 23, 52: 33, 53: 19, 54: 22, 56: 38, 57: 39, 61: 46, 62: 45, 64: 14, 65: 42, 66: 40, 67: 43, 68: 18, 72: 44,
        79: 128, 81: 146, 97: 80,
    ]
    /// Regions that there is no number for any more.
    private static let unusedRegions: Set<Int16> = [38, 63, 69]

    /// The Mac encoding for a script, a language, a region and a font. -128 leaves one out. `nil` when they don't go together.
    public init?(script: Int16, language: Int16, region: Int16, font: String?) {
        let any: Int16 = -128
        guard script != any || language != any || region != any, script == any || (0...32).contains(script),
              language == any || (0...94).contains(language) || (128...151).contains(language),
              region == any || (0...108).contains(region) && !Self.unusedRegions.contains(region) else { return nil }
        if let font, script == 0 || script == any {
            if font == "Symbol" { self = EncodingNumber(0x21); return }
            if font == "Zapf Dingbats" { self = EncodingNumber(0x22); return }
        }
        var spoken = language
        if spoken == any, region != any { spoken = Self.regionLanguages[region] ?? 0 }
        guard spoken != any else { self = EncodingNumber(UInt32(script)).resolved; return }
        let encoding = Self.languageEncodings[spoken] ?? 0
        let itsScript = encoding >= 0x21 ? (encoding == 0x8C ? 4 : 0) : Int16(encoding)
        guard script == any || script == itsScript else { return nil }
        self = EncodingNumber(encoding).resolved
    }

    /// The Mac encodings that hold most of another encoding's text.
    public var nearestMac: UInt32? {
        if base < 0x100 { return base == 0x7E ? nil : resolved.rawValue }
        let table: [UInt32: UInt32] = [
            0x201: 0, 0x202: 0x1D, 0x203: 0, 0x204: 0x1D, 0x205: 7, 0x206: 4, 0x207: 6, 0x208: 5, 0x209: 0x23, 0x20A: 0, 0x20D: 0x1D, 0x20F: 0,
            0x210: 0x26, 0x400: 0, 0x405: 6, 0x406: 0x1D, 0x410: 0, 0x411: 6, 0x412: 0x1D, 0x413: 7, 0x414: 0x23, 0x415: 0, 0x416: 0x25, 0x417: 5, 0x418: 0,
            0x419: 4, 0x41A: 0, 0x41B: 7, 0x41C: 6, 0x41D: 0x15, 0x420: 1, 0x421: 0x19, 0x422: 3, 0x423: 2, 0x500: 0, 0x501: 0x1D, 0x502: 7, 0x503: 6,
            0x504: 0x23, 0x505: 5, 0x506: 4, 0x507: 0x1D, 0x508: 0, 0x600: 0, 0x620: 1, 0x622: 1, 0x628: 1, 0x630: 0x19, 0x631: 0x19, 0x640: 3, 0x820: 1,
            0x821: 1, 0x822: 1, 0x830: 0x19, 0x840: 3, 0x920: 1, 0x930: 0x19, 0x931: 2, 0x940: 3, 0xA01: 1, 0xA02: 7, 0xA03: 2, 0xA04: 0, 0xA05: 0x19,
            0xA06: 2, 0xA08: 7, 0xA09: 2, 0xB01: 0, 0xC01: 0, 0xC02: 0,
        ]
        return table[base]
    }

    // MARK: Lists

    /// The Mac encodings and those of other systems, in the order they are listed. The Unicode ones go between the two.
    private static let macEncodings: [UInt32] = [
        0x10000, 0x20000, 1, 0x10001, 0x20001, 0x30001, 0x40001, 2, 3, 4, 0x10004, 0x20004, 0x30004, 5, 0x10005, 0x10006, 0x20006, 0x10007, 0x20007,
        0x30007, 9, 0xA, 0xB, 0x15, 0x19, 0x1A, 0x1D, 0x21, 0x22, 0x23, 0x10024, 0x20024, 0x20025, 0x30025, 0x40025, 0x50025, 0x10026, 0x20026, 0x27,
        0x28, 0x29, 0x8C, 0x1008C, 0xEC,
    ]
    private static let otherEncodings: [UInt32] = [
        0x201, 0x10201, 0x202, 0x203, 0x204, 0x205, 0x206, 0x207, 0x208, 0x209, 0x20A, 0x20D, 0x20F, 0x210, 0x400, 0x405, 0x406, 0x410, 0x411, 0x412,
        0x413, 0x414, 0x415, 0x416, 0x417, 0x418, 0x419, 0x41A, 0x41B, 0x41C, 0x41D, 0x420, 0x421, 0x422, 0x423, 0x500, 0x501, 0x502, 0x503, 0x504, 0x505,
        0x506, 0x507, 0x508, 0x600, 0x622, 0x628, 0x629, 0x630, 0x631, 0x632, 0x640, 0x820, 0x821, 0x822, 0x830, 0x840, 0x920, 0x930, 0x10930, 0x931,
        0x940, 0x10940, 0xA01, 0x10A01, 0x20A01, 0xA02, 0xA03, 0x30A03, 0x20A04, 0x60A04, 0xB0A04, 0xE0A04, 0xA05, 0xA06, 0xA08, 0xA09, 0xB01, 0xC01,
        0xC02, 0xFFF,
    ]
    /// Unicode versions, with the variants of each: none, decomposed, composed, canonically decomposed, and HFS+'s two.
    private static let unicodeVariants: [(version: UInt32, variants: [UInt32])] = [
        (3, [0, 2, 8]), (4, [0, 2, 3, 5, 8, 9]), (6, [0, 2, 3, 5, 8, 9]), (8, [0, 2, 3, 8, 9]), (0xE, [0, 2, 3, 5, 8, 9]), (0x11, [0, 2, 3, 5, 8, 9]),
        (0x1A, [0, 2, 3, 5, 8, 9]),
    ]
    /// Every Unicode encoding.
    public static let unicode: [UInt32] = unicodeVariants.flatMap { version, variants in
        variants.flatMap { variant in (variant == 5 ? [0] : [0, 1, 2]).map { EncodingNumber(base: 0x100 + version, variant: variant, format: $0).rawValue } }
    }
    /// Every encoding.
    public static let all = macEncodings + unicode + otherEncodings
    /// The encodings that aren't Unicode.
    public static let legacy = macEncodings + otherEncodings

    /// The encodings that text can be tested for.
    public static let detectable: [UInt32] = [1, 2, 3, 0x19, 0x622, 0x630, 0x640, 0x820, 0x830, 0x840, 0x920, 0x930, 0x931, 0x940, 0xA01, 0xA03, 0xA05]

    /// The character sets that an encoding switches between.
    public var parts: [UInt32] {
        switch base {
        case 1, 0x820: return [0x600, 0x622, 0x620]
        case 0x821: return [0x600, 0x622, 0x623, 0x620, 0x630, 0x640, 0x201, 0x207]
        case 0x822, 0x920: return [0x600, 0x622, 0x623, 0x620]
        default: return []
        }
    }

    /// Encodings that turn into each other without going through Unicode.
    private static let shortcuts: [UInt32: [UInt32]] = [
        0x622: [1], 1: [0x622, 0x920], 3: [0x640, 0x840], 0x19: [0x630, 0x830], 0x630: [0x19, 0x930], 0x640: [3, 0x940], 0x830: [0x19, 0x930, 0xA05],
        0x840: [3, 0x940], 0x920: [1, 0xA01], 0x930: [0x630, 0x830], 0x940: [0x640, 0x840], 0xA01: [0x920], 0xA05: [0x830],
    ]

    /// The encodings that text in this one can be turned into in one step.
    public var destinations: [UInt32] {
        if format == 1 { return [EncodingNumber(base: base, variant: variant, format: 0).rawValue] }
        let formats = [UInt32(0), 2, 1].filter { $0 != format }.map { EncodingNumber(base: base, variant: variant, format: $0).rawValue }
        if isUnicode {
            let others: [UInt32]
            switch variant {
            case 0, 8: others = Self.legacy.filter { ![0x622, 0x630, 0x640, 0xFFF].contains($0) }
            case 2: others = [0x20000, 1, 2, 3, 0x19]
            case 9 where base == Self.latestUnicode: others = Self.legacy.filter { ![0x622, 0x630, 0x640, 0xFFF].contains($0) }
            default: others = []
            }
            return formats.filter(Self.unicode.contains) + others
        }
        if [0x622, 0x630, 0x640, 0xFFF].contains(base) { return Self.shortcuts[base] ?? [] }
        let decomposes: Bool = [0x20000, 1, 2, 3, 0x19].contains(rawValue)
        var result: [UInt32] = []
        for candidate in Self.unicode.map({ EncodingNumber($0) }) where candidate.format != 1 {
            switch candidate.variant {
            case 0, 8: result.append(candidate.rawValue)
            case 2: if decomposes { result.append(candidate.rawValue) }
            case 9: if candidate.base == Self.latestUnicode { result.append(candidate.rawValue) }
            default: break
            }
        }
        if variant == 0 { result += Self.shortcuts[base] ?? [] }
        return result
    }

    /// The encodings that web pages and mail in a region use, most likely first. `nil` for a region that isn't one.
    public static func common(region: Int16, inMail: Bool) -> [UInt32]? {
        // QUIRK: only these regions have a list. Observed on macOS 27.0, pinned by TestEncodings in Tests/main.m.
        let known: Set<Int16> = [24, 25, 35, 36, 37, 39, 47, 56, 57, 61, 62, 82, 86, 91, 92, 97, 98, 101, 102, 108]
        guard known.contains(region) || (0...21).contains(region) || (41...45).contains(region) || (49...54).contains(region) ||
              (65...68).contains(region) || (70...73).contains(region) else { return nil }
        let utf8: UInt32 = 0x8000100
        let web: [UInt32], mail: [UInt32]
        switch region {
        case 13: (web, mail) = ([0x505, 0x208], [0x208, 0x505])
        case 14: (web, mail) = ([0xA01, 0x420, 0x920, 0x820], [0x820, 0x920, 0x420, 0x821])
        case 16: (web, mail) = ([0x506, 0x206], [0x206, 0x506])
        case 20: (web, mail) = ([0x207, 0x503], [0x207, 0x503])
        case 21: (web, mail) = ([0x201, 0x500], [0x201, 0x500])
        case 24, 35: (web, mail) = ([0x209, 0x504], [0x209, 0x504])
        case 39: (web, mail) = ([0x202, 0x501, 0x210], [0x202, 0x501, 0x210])
        case 41, 44, 45: (web, mail) = ([0x204, 0x507], [0x204, 0x507, 0x202])
        case 25, 42, 43, 56, 57, 66, 68: (web, mail) = ([0x202, 0x501], [0x202, 0x501])
        case 49: (web, mail) = ([0x502, 0x205, 0xA02], [0xA02, 0x205, 0x502])
        case 51: (web, mail) = ([0x422, 0x940, 0x840], [0x600, 0x940, 0x201, 0x422])
        case 52: (web, mail) = ([0x632, 0x930, 0xA05], [0x930, 0x830, 0xA05, 0x632, 0x421])
        case 53: (web, mail) = ([0xA06, 0xA03], [0xA03, 0xA06, 0x931])
        case 54: (web, mail) = ([0x41D], [0x41D])
        case 97: (web, mail) = ([0x508], [0x508])
        case 61, 65, 67: (web, mail) = ([0x502, 0x205], [0x205, 0x502])
        case 62: (web, mail) = ([0x502, 0x205, 0xA08], [0xA08, 0x502, 0x205])
        case 72: (web, mail) = ([0x502, 0x205], [0x502, 0x205])
        default: (web, mail) = ([0x201, 0x500, 0], [0x201, 0x500, 0])
        }
        return inMail ? ([0, 2, 15, 37, 82, 108].contains(region) ? [0x600] : []) + [utf8] + mail : region == 97 ? web : web + [utf8]
    }
}

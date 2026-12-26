extension EncodingNumber {
    /// The names that mail and web pages use for each character set, from the IANA registry, with the set's number there.
    /// The number is 0 for a name that isn't registered.
    private static let internetNames: [UInt32: (name: String, number: Int32)] = [
        0x0: ("macintosh", 2027), 0x1: ("Shift_JIS", 17), 0x2: ("Big5", 2026), 0x3: ("EUC-KR", 38), 0x4: ("X-MAC-ARABIC", 0),
        0x5: ("X-MAC-HEBREW", 0), 0x6: ("X-MAC-GREEK", 0), 0x7: ("X-MAC-CYRILLIC", 0), 0x9: ("X-MAC-DEVANAGARI", 0), 0xA: ("X-MAC-GURMUKHI", 0),
        0xB: ("X-MAC-GUJARATI", 0), 0x15: ("TIS-620", 2259), 0x19: ("GB2312", 2025), 0x1A: ("X-MAC-TIBETAN", 0), 0x1D: ("X-MAC-CE", 0),
        0x21: ("Adobe-Symbol-Encoding", 2020), 0x22: ("X-MAC-DINGBATS", 0), 0x23: ("X-MAC-TURKISH", 0), 0x24: ("X-MAC-CROATIAN", 0),
        0x25: ("X-MAC-ICELANDIC", 0), 0x26: ("X-MAC-ROMANIAN", 0), 0x8C: ("X-MAC-FARSI", 0), 0x201: ("ISO-8859-1", 4), 0x202: ("ISO-8859-2", 5),
        0x203: ("ISO-8859-3", 6), 0x204: ("ISO-8859-4", 7), 0x205: ("ISO-8859-5", 8), 0x206: ("ISO-8859-6-I", 82), 0x207: ("ISO-8859-7", 10),
        0x208: ("ISO-8859-8-I", 85), 0x209: ("ISO-8859-9", 12), 0x20A: ("ISO-8859-10", 13), 0x20D: ("ISO-8859-13", 109),
        0x20F: ("ISO-8859-15", 111), 0x210: ("ISO-8859-16", 112), 0x400: ("cp437", 2011), 0x405: ("cp737", 0), 0x406: ("cp775", 2087),
        0x410: ("cp850", 2009), 0x411: ("IBM851", 2045), 0x412: ("cp852", 2010), 0x413: ("cp855", 2046), 0x414: ("cp857", 2047),
        0x415: ("cp860", 2048), 0x416: ("cp861", 2049), 0x417: ("DOS-862", 2013), 0x418: ("cp863", 2050), 0x419: ("cp864", 2051),
        0x41A: ("cp865", 2052), 0x41B: ("cp866", 2086), 0x41C: ("IBM869", 2054), 0x41D: ("TIS-620", 2259), 0x420: ("Shift_JIS", 17),
        0x421: ("GBK", 113), 0x422: ("EUC-KR", 38), 0x423: ("Big5", 2026), 0x500: ("windows-1252", 2252), 0x501: ("windows-1250", 2250),
        0x502: ("windows-1251", 2251), 0x503: ("windows-1253", 2253), 0x504: ("windows-1254", 2254), 0x505: ("windows-1255", 2255),
        0x506: ("windows-1256", 2256), 0x507: ("windows-1257", 2257), 0x508: ("windows-1258", 2258), 0x600: ("US-ASCII", 3),
        0x620: ("JIS_X0201", 15), 0x622: ("JIS_X0208-1983", 63), 0x628: ("Shift_JIS", 17), 0x630: ("GB_2312-80", 57), 0x631: ("GBK", 113),
        0x632: ("GB18030", 114), 0x640: ("KS_C_5601-1987", 36), 0x820: ("ISO-2022-JP", 39), 0x821: ("ISO-2022-JP-2", 40),
        0x822: ("ISO-2022-JP-2", 40), 0x830: ("ISO-2022-CN", 104), 0x840: ("ISO-2022-KR", 37), 0x920: ("EUC-JP", 18), 0x930: ("GB2312", 2025),
        0x931: ("EUC-TW", 0), 0x940: ("EUC-KR", 38), 0xA01: ("Shift_JIS", 17), 0xA02: ("KOI8-R", 2084), 0xA03: ("Big5", 2026),
        0xA04: ("ISO-8859-1", 4), 0xA05: ("HZ-GB-2312", 2085), 0xA06: ("Big5-HKSCS", 2101), 0xA08: ("KOI8-U", 2088), 0xB01: ("X-NEXTSTEP", 0),
        0xC02: ("IBM037", 2028),
    ]
    /// The encoding for each number in the registry.
    private static let registryNumbers: [Int32: UInt32] = [
        3: 0x600, 4: 0x500, 5: 0x202, 6: 0x203, 7: 0x204, 8: 0x205, 9: 0x206, 10: 0x207, 11: 0x10208, 12: 0x209, 13: 0x20A, 15: 0x620, 16: 0x820,
        17: 0x10A01, 18: 0x920, 36: 0x10940, 37: 0x840, 38: 0x10940, 39: 0x820, 40: 0x821, 49: 0x624, 57: 0x10930, 63: 0x622, 81: 0x20206,
        82: 0x206, 84: 0x20208, 85: 0x208, 98: 0x623, 103: 0x4000101, 104: 0x830, 105: 0x831, 106: 0x8000100, 109: 0x20D, 110: 0x20E, 111: 0x20F,
        112: 0x210, 113: 0x631, 114: 0x632, 1000: 0x100, 1001: 0xC000100, 1010: 0x101, 1012: 0x4000100, 1013: 0x10000100, 1014: 0x14000100,
        1015: 0x100, 1017: 0xC000100, 1018: 0x18000100, 1019: 0x1C000100, 2001: 0x500, 2002: 0x501, 2003: 0x504, 2009: 0x410, 2010: 0x412,
        2011: 0x400, 2013: 0x417, 2020: 0x21, 2024: 0x420, 2025: 0x10930, 2026: 0xA06, 2027: 0x20000, 2028: 0xC02, 2045: 0x411, 2046: 0x413,
        2047: 0x414, 2048: 0x415, 2049: 0x416, 2050: 0x418, 2051: 0x419, 2052: 0x41A, 2054: 0x41C, 2082: 0xA07, 2084: 0xA02, 2085: 0xA05,
        2086: 0x41B, 2087: 0x406, 2088: 0xA08, 2101: 0xA06, 2250: 0x501, 2251: 0x502, 2252: 0x500, 2253: 0x503, 2254: 0x504, 2255: 0x505,
        2256: 0x506, 2257: 0x507, 2258: 0x508, 2259: 0x41D,
    ]

    /// The name of the encoding on the internet, and its number in the IANA registry.
    public var internetName: (name: String, number: Int32)? {
        if isUnicode || base == 0x7E {
            switch format {
            case 0: return ("UTF-16", 1015)
            case 1: return ("UTF-7", 1012)
            case 2: return ("UTF-8", 106)
            default: return nil
            }
        }
        if rawValue == 0x10930 { return ("GBK", 113) }
        if rawValue == 0x10201 || rawValue == 0x60A04 { return nil }
        return Self.internetNames[base]
    }

    /// The encoding for a number in the registry.
    public init?(registryNumber: Int32) {
        guard let encoding = Self.registryNumbers[registryNumber] else { return nil }
        self.init(encoding)
    }

    /// Names whose text is, in practice, in a larger set than the one they name.
    private static let namedEncodings: [String: UInt32] = [
        "utf-8": 0x8000100, "utf-16": 0x100, "utf-7": 0x4000100, "utf-16be": 0x10000100, "utf-16le": 0x14000100, "utf-32": 0xC000100,
        "iso-8859-1": 0x500, "latin1": 0x500, "x-sjis": 0x10A01, "shift_jis": 0x10A01, "macintosh": 0x20000, "x-mac-roman": 0x20000, "cp1252": 0x500,
        "ascii": 0x600, "us-ascii": 0x600, "big5": 0xA06, "gb2312": 0x10930, "euc-kr": 0x10940, "x-mac-ce": 0x1D,
    ]

    /// The encoding for a name that mail or a web page uses.
    public init?(internetName: String) {
        let name = internetName.lowercased()
        if let encoding = Self.namedEncodings[name] { self.init(encoding); return }
        guard let base = Self.internetNames.filter({ $0.value.name.lowercased() == name }).keys.min() else { return nil }
        self = EncodingNumber(base).resolved
    }

    /// Unicode versions by their number in an encoding.
    private static let versions: [UInt32: String] = [3: "2.1", 4: "3.0", 6: "3.2", 8: "4.0", 0xE: "6.1", 0x11: "7.0", 0x1A: "15.1"]

    /// Names for people, where Core Foundation has another one or none.
    public var displayName: String? {
        if isUnicode || base == 0x7E {
            guard let version = Self.versions[resolved.base & 0xFF], format < 3 else { return nil }
            let name = "Unicode " + version
            if format != 0 { return variant == 0 ? name + (format == 1 ? " UTF-7" : " UTF-8") : nil }
            let suffixes: [UInt32: String] = [0: "", 2: (resolved.base & 0xFF) >= 0xE ? " Decomposition" : " Canonical Decomposition", 3: " Canonical Composition",
                                             5: " Canonical Decomposition", 8: " HFS Extended Decomposition", 9: " HFS Extended Composition"]
            return suffixes[variant].map { name + $0 }
        }
        let names: [UInt32: String] = [
            0x20007: "Ukrainian (Mac OS)", 0x10201: "Western (Music CD Latin 1)", 0x208: "Hebrew (ISO 8859-8 implicit order)", 0x20A: "Western (ISO Latin 6)",
            0x830: "Simplified Chinese (ISO 2022-CN)", 0x930: "Simplified Chinese (EUC)", 0x10930: "Simplified Chinese (EUC)", 0xA02: "Russian (KOI8-R)",
            0x60A04: "Turkish (Mac Mail)", 0xB0A04: "Icelandic (Mac Mail)", 0xE0A04: "Romanian (Mac Mail)", 0xA05: "Simplified Chinese (HZ)",
            0xC02: "Western (EBCDIC US Latin 1)",
        ]
        return names[rawValue]
    }
}

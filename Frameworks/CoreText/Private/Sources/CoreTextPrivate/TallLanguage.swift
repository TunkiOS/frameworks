/// Languages whose letters are taller, or reach lower, than the lines of the system's Latin fonts, by the characters of a text.
public enum TallLanguage {
    /// Languages by how tall their letters are, the tallest first, with where the characters of their scripts are.
    ///
    /// A script of several languages has one of them here: Devanagari always counts as Hindi's.
    // QUIRK: a text with letters of several is of the tallest, and of the last there is among those as tall. Observed on macOS and Mac Catalyst 27.0 with
    // CTFontCopyTallestTextStyleLanguageForString, for each character alone and for pairs of every two languages; checkTallLanguages pins it.
    private static let heights: [[(language: String, characters: [ClosedRange<UInt32>])]] = [
        [("my", [0x1000 ... 0x109F, 0xA9E0 ... 0xA9FF, 0xAA60 ... 0xAA7F]), ("km", [0x1780 ... 0x17FF, 0x19E0 ... 0x19FF]), ("kn", [0xC80 ... 0xCFF]),
         ("te", [0xC00 ... 0xC7F]), ("bo", [0xF00 ... 0xF1F, 0xF34 ... 0xFFF, 0x11C92 ... 0x11CBF])],
        [("bn", [0x980 ... 0x9FF]), ("gu", [0xA80 ... 0xAFF]), ("pa", [0xA00 ... 0xA7F]), ("th", [0xE00 ... 0xE7F]), ("lo", [0xE80 ... 0xEFF]),
         ("hi", [0x900 ... 0x97F])],
        [("ar", [0x600 ... 0x6FF, 0x750 ... 0x77F, 0x8A0 ... 0x8FF, 0xFB50 ... 0xFBC1, 0xFBD3 ... 0xFD3D, 0xFD50 ... 0xFD8F, 0xFD92 ... 0xFDC7, 0xFDF0 ... 0xFDFD,
                 0xFE70 ... 0xFEFC]), ("ml", [0xD00 ... 0xD7F]),
         ("or", [0xB00 ... 0xB7F]), ("ta", [0xB80 ... 0xBFF]), ("vi", latin)],
        [("hy", [0x530 ... 0x58F, 0xFB13 ... 0xFB17]), ("si", [0xD80 ... 0xDFF])],
    ]

    /// Latin letters that need such lines, which are Vietnamese's and others with marks above or below.
    private static let latin: [ClosedRange<UInt32>] = [
        0xC5 ... 0xC5, 0xC7 ... 0xC7, 0xE7 ... 0xE7, 0xEE ... 0xEF, 0x102 ... 0x105, 0x10C ... 0x10D, 0x110 ... 0x111, 0x118 ... 0x119, 0x122 ...
        0x122, 0x125 ... 0x125, 0x128 ... 0x129, 0x12D ... 0x12F, 0x135 ... 0x137, 0x13B ... 0x13C, 0x141 ... 0x142, 0x145 ... 0x146, 0x156 ...
        0x157, 0x15E ... 0x163, 0x168 ... 0x169, 0x16E ... 0x16E, 0x172 ... 0x173, 0x187 ... 0x187, 0x18F ... 0x18F, 0x193 ... 0x193, 0x19B ...
        0x19B, 0x19D ... 0x19D, 0x1A0 ... 0x1A3, 0x1AA ... 0x1AB, 0x1AE ... 0x1B0, 0x1B9 ... 0x1BA, 0x1D0 ... 0x1D0, 0x1E9 ... 0x1ED, 0x1EF ...
        0x1F0, 0x1FB ... 0x1FB, 0x208 ... 0x209, 0x20B ... 0x20B, 0x211 ... 0x211, 0x218 ... 0x21B, 0x21D ... 0x21D, 0x21F ... 0x21F, 0x224 ...
        0x225, 0x228 ... 0x229, 0x239 ... 0x239, 0x23F ... 0x240, 0x249 ... 0x24B, 0x24F ... 0x24F, 0x259 ... 0x259, 0x293 ... 0x294, 0x29E ...
        0x29E, 0x2B7 ... 0x2B7, 0x1D62 ... 0x1D65, 0x1D71 ... 0x1D71, 0x1D77 ... 0x1D77, 0x1D79 ... 0x1D79, 0x1D7D ... 0x1D7D, 0x1D80 ... 0x1D9A,
        0x1DBB ... 0x1DBB, 0x1E00 ... 0x1E01, 0x1E04 ... 0x1E05, 0x1E08 ... 0x1E09, 0x1E0C ... 0x1E0D, 0x1E10 ... 0x1E13, 0x1E18 ... 0x1E1D, 0x1E24
        ... 0x1E25, 0x1E28 ... 0x1E2D, 0x1E2F ... 0x1E2F, 0x1E31 ... 0x1E33, 0x1E36 ... 0x1E39, 0x1E3B ... 0x1E3D, 0x1E42 ... 0x1E43, 0x1E46 ...
        0x1E47, 0x1E4A ... 0x1E4C, 0x1E5A ... 0x1E5D, 0x1E5F ... 0x1E5F, 0x1E62 ... 0x1E63, 0x1E68 ... 0x1E69, 0x1E6C ... 0x1E6D, 0x1E70 ... 0x1E71,
        0x1E74 ... 0x1E78, 0x1E7E ... 0x1E7F, 0x1E88 ... 0x1E89, 0x1E92 ... 0x1E93, 0x1E9C ... 0x1E9D, 0x1EA0 ... 0x1EF9, 0x1EFE ... 0x1EFF, 0x2094
        ... 0x2094, 0x209A ... 0x209A, 0x212B ... 0x212B, 0x2185 ... 0x2185, 0x2C64 ... 0x2C64, 0x2C6E ... 0x2C6E, 0x2C72 ... 0x2C73, 0x2C7E ...
        0x2C7F, 0xA726 ... 0xA729, 0xA72D ... 0xA72D, 0xA72F ... 0xA72F, 0xA73C ... 0xA73D, 0xA751 ... 0xA751, 0xA753 ... 0xA753, 0xA755 ... 0xA759,
        0xA75C ... 0xA75D, 0xA760 ... 0xA761, 0xA763 ... 0xA763, 0xA765 ... 0xA765, 0xA767 ... 0xA76B, 0xA76D ... 0xA76D, 0xA76F ... 0xA76F, 0xA77B
        ... 0xA77C, 0xA77F ... 0xA77F, 0xA781 ... 0xA785, 0xA78E ... 0xA78E, 0xA790 ... 0xA791, 0xA7A1 ... 0xA7A1, 0xFF47 ... 0xFF47,
    ]

    /// Marks and signs in those places that belong to no script, or to all of them.
    private static let shared: [ClosedRange<UInt32>] = [
        0x605 ... 0x605, 0x60C ... 0x60C, 0x61B ... 0x61B, 0x61F ... 0x61F, 0x640 ... 0x640, 0x64B ... 0x655, 0x670 ... 0x670, 0x6DD ... 0x6DD, 0x8E2 ... 0x8E2,
        0x951 ... 0x954, 0x964 ... 0x965, 0xE3F ... 0xE3F, 0xFD5 ... 0xFD8,
    ]

    /// The digits of these scripts are no taller than others.
    private static func isLetter(_ scalar: Unicode.Scalar) -> Bool {
        scalar.properties.generalCategory != .unassigned && scalar.properties.numericType != .decimal && !shared.contains { $0.contains(scalar.value) }
    }

    /// How tall the language of a character is, as a place in that list; nil for one that fits.
    private static func language(of scalar: Unicode.Scalar) -> (height: Int, language: String)? {
        guard scalar.value >= 0xC5, isLetter(scalar) else { return nil }
        for (height, languages) in heights.enumerated() {
            if let found = languages.first(where: { $0.characters.contains { $0.contains(scalar.value) } }) { return (height, found.language) }
        }
        return nil
    }

    /// The language of a text's tallest letters; nil where all of them fit.
    public static func tallest(in text: String) -> String? {
        var tallest: (height: Int, language: String)?
        for scalar in text.unicodeScalars {
            guard let found = language(of: scalar) else { continue }
            if found.height <= tallest?.height ?? .max { tallest = found }
        }
        return tallest?.language
    }

    /// The characters that need taller lines: the letters of those languages, with the marks that go on others and with emoji.
    public static let characters: [ClosedRange<UInt32>] = {
        var found: [ClosedRange<UInt32>] = []
        for value in UInt32(0xA0) ... 0x1FAFF {
            guard let scalar = Unicode.Scalar(value), language(of: scalar) != nil || scalar.properties.isEmojiPresentation || isMark(scalar) else { continue }
            if let last = found.last, last.upperBound == value - 1 { found[found.count - 1] = last.lowerBound ... value } else { found.append(value ... value) }
        }
        return found
    }()

    /// Whether a character is a mark of European and Hebrew letters.
    private static func isMark(_ scalar: Unicode.Scalar) -> Bool {
        (0x300 ... 0x34E ~= scalar.value || 0x350 ... 0x36F ~= scalar.value || 0x591 ... 0x5C7 ~= scalar.value) && scalar.properties.generalCategory == .nonspacingMark
    }
}

/// The languages whose text is composed by rules of their own, by the numbers Core Text has for them.
public enum CompositionLanguage: UInt8, Sendable {
    /// None of them, or one of the others.
    case none = 1, japanese, simplifiedChinese, traditionalChinese

    /// The one a language's identifier is of.
    // QUIRK: codes count only in small letters, and Cantonese is written in traditional characters unless its identifier says otherwise. Observed on macOS
    // and Mac Catalyst 27.0 with CTParagraphStyleGetCompositionLanguageForLanguage; checkCompositionLanguages pins it.
    public init(identifier: String) {
        let parts = identifier.split { $0 == "-" || $0 == "_" }.map(String.init)
        switch parts.first {
        case "ja": self = .japanese
        case "zh", "yue", "wuu":
            let isTraditional = parts.contains("Hant") || !parts.contains("Hans") && (parts[0] == "yue" || parts.contains { ["TW", "HK", "MO"].contains($0) })
            self = isTraditional ? .traditionalChinese : .simplifiedChinese
        default: self = .none
        }
    }
}

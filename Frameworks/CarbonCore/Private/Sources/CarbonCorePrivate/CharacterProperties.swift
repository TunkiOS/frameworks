/// The properties of a character as `UnicodeUtilities.h` numbers them.
public enum CharacterProperties {

    /// The general category, from `kUCGenlCatOtherNotAssigned` (0) to `kUCGenlCatSymbolOther` (31).
    public static func category(_ scalar: Unicode.Scalar) -> UInt32 {
        switch scalar.properties.generalCategory {
        case .unassigned: return 0
        case .control: return 1
        case .format: return 2
        case .surrogate: return 3
        case .privateUse: return 4
        case .nonspacingMark: return 5
        case .spacingMark: return 6
        case .enclosingMark: return 7
        case .decimalNumber: return 8
        case .letterNumber: return 9
        case .otherNumber: return 10
        case .spaceSeparator: return 11
        case .lineSeparator: return 12
        case .paragraphSeparator: return 13
        case .uppercaseLetter: return 14
        case .lowercaseLetter: return 15
        case .titlecaseLetter: return 16
        case .modifierLetter: return 17
        case .otherLetter: return 18
        case .connectorPunctuation: return 20
        case .dashPunctuation: return 21
        case .openPunctuation: return 22
        case .closePunctuation: return 23
        case .initialPunctuation: return 24
        case .finalPunctuation: return 25
        case .otherPunctuation: return 26
        case .mathSymbol: return 28
        case .currencySymbol: return 29
        case .modifierSymbol: return 30
        case .otherSymbol: return 31
        @unknown default: return 0
        }
    }

    public static func combiningClass(_ scalar: Unicode.Scalar) -> UInt32 { UInt32(scalar.properties.canonicalCombiningClass.rawValue) }

    /// The value of a decimal digit, or nil for another character.
    public static func digit(_ scalar: Unicode.Scalar) -> UInt32? {
        guard scalar.properties.numericType == .decimal, let value = scalar.properties.numericValue else { return nil }
        return UInt32(value)
    }

    /// The direction in which the bidirectional algorithm lays a character out, from `kUCBidiCatLeftRight` (1).
    ///
    /// Swift has no table of it, so it follows from the category, the script's block, and the characters that
    /// Unicode Standard Annex 9 names. Some symbols of single scripts have another direction in Unicode's own table.
    public static func direction(_ scalar: Unicode.Scalar) -> UInt32 {
        let value = scalar.value, category = scalar.properties.generalCategory
        switch value {
        case 0x202A...0x202E: return [13, 14, 17, 15, 16][Int(value - 0x202A)]
        case 0x2066...0x2069: return 20 + value - 0x2066
        case 0x0A, 0x0D, 0x1C...0x1E, 0x85, 0x2029: return 8
        case 0x09, 0x0B, 0x1F: return 9
        case 0x0C, 0x2028: return 10
        case 0x200E: return 1
        case 0x200F, 0x7FE, 0x7FF: return 2
        // Marks that take room of their own, and others with a category that says less than Unicode's table.
        case 0xCBF, 0xCC6: return 1
        case 0xFFF9...0xFFFB, 0xFBC3...0xFBD2, 0xFD90, 0xFD91, 0xFDC8...0xFDCE, 0xFDFE, 0xFDFF, 0x2E2F, 0xA67F, 0xA717...0xA71F, 0xA788: return 11
        case 0x61C, 0x70F, 0xFDFC: return 12
        case 0xA0, 0x2C, 0x2E, 0x2F, 0x3A, 0x60C, 0x202F, 0x2044, 0xFE50, 0xFE52, 0xFE55, 0xFF0C, 0xFF0E, 0xFF0F, 0xFF1A: return 7
        case 0x2B, 0x2D, 0x207A, 0x207B, 0x208A, 0x208B, 0x2212, 0xFB29, 0xFE62, 0xFE63, 0xFF0B, 0xFF0D: return 4
        case 0x23, 0x25, 0xB0, 0xB1, 0x58F, 0x609, 0x60A, 0x66A, 0x2030...0x2034, 0x212E, 0x2213, 0xFE5F, 0xFE6A, 0xA839, 0xFF03, 0xFF05: return 5
        case 0x600...0x605, 0x660...0x669, 0x66B, 0x66C, 0x6DD, 0x890, 0x891, 0x8E2: return 6
        case 0xB2, 0xB3, 0xB9, 0x6F0...0x6F9, 0x2070, 0x2074...0x2079, 0x2080...0x2089, 0x2488...0x249B, 0xFF10...0xFF19, 0x1D7CE...0x1D7FF: return 3
        default: break
        }
        switch category {
        case .nonspacingMark, .enclosingMark: return 18
        case .control, .format: return 19
        case .currencySymbol where value != 0x60B: return 5
        case .spaceSeparator: return 10
        default: break
        }
        switch value {
        case 0x30...0x39: return 3
        case 0x606, 0x607, 0x60E, 0x60F, 0x6DE, 0x6E9, 0xFD3E...0xFD4F, 0xFDCF, 0xFDFD: return 11
        case 0x608...0x7BF, 0x860...0x8FF, 0xFB50...0xFDFF, 0xFE70...0xFEFE: return 12
        case 0x7F6...0x7F9: return 11
        case 0x590...0x85F, 0xFB1D...0xFB4F, 0x10800...0x10FFF, 0x1E800...0x1EFFF: return 2
        // Letters, and symbols of the scripts between Greek and Greek Extended, go with the text. These are the ones that don't.
        case 0x2B9, 0x2BA, 0x2C2...0x2CF, 0x2D2...0x2DF, 0x2E5...0x2ED, 0x2EF...0x2FF, 0x374, 0x375, 0x37E, 0x384, 0x385, 0x387, 0x3F6, 0x58A, 0x58D, 0x58E, 0xBF3...0xBF8, 0xBFA,
             0xC78...0xC7E, 0xF3A...0xF3D, 0x1390...0x1399, 0x1400, 0x169B, 0x169C, 0x17F0...0x17F9, 0x1800...0x180A, 0x1940, 0x1944, 0x1945, 0x19DE...0x19FF: return 11
        case 0x370...0x1FBC: return 1
        // Numbers in fractions, circles and brackets.
        case 0xBC...0xBE, 0x2150...0x215F, 0x2189, 0x2460...0x2487, 0x24EA...0x24FF, 0x2776...0x2793, 0x2CFD, 0x3251...0x325F, 0x32B1...0x32BF: return 11
        // Letters in circles, APL, Braille, and squared words.
        case 0x214F, 0x2336...0x237A, 0x2395, 0x249C...0x24E9, 0x26AC, 0x2800...0x28FF, 0x2D70, 0x3190...0x319F, 0x3200...0x321C, 0x3220...0x324F, 0x3260...0x327B, 0x327F...0x32B0,
             0x32C0...0x32CB, 0x32D0...0x3376, 0x337B...0x33DD, 0x33E0...0x33FE, 0xA4FE, 0xA4FF, 0xA6F2...0xA6F7, 0xA789, 0xA78A,
             0xA836, 0xA837, 0xA880...0xABFF: return 1
        default: break
        }
        switch category {
        case .mathSymbol, .modifierSymbol, .otherSymbol, .connectorPunctuation, .dashPunctuation, .openPunctuation, .closePunctuation, .initialPunctuation, .finalPunctuation,
             .otherPunctuation: return 11
        default: return 1
        }
    }
}

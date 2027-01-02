/// A style of text whose size goes with the size people choose for all text, by the names Core Text has for both.
///
/// The names and numbers are what the functions about them give, which SwiftUICore is bound to and no header declares.
// QUIRK: observed on macOS and Mac Catalyst 27.0 with CTFontDescriptorGetTextStyleSize, for each style, size and platform;
// checkTextStyles pins them.
///
/// A style has others made of it, which its name begins with: one with lines closer together ("Short") or further apart ("Tall"), one
/// that is heavier ("Emphasized") and one that is slanted ("Italic"), in that order. Not every style has each.
// QUIRK: which there are, how heavy the heavier ones are on each platform, and that the lines of the others are two points closer or
// further. Observed on macOS 27.0.1 with CTFontDescriptorGetTextStyleSize and CTFontGetUIFontType over the 180 names that can be made
// of 15 styles; checkTextStyleVariants pins it.
public struct TextStyle: Hashable, Sendable {
    /// Its name, without what the names of all of them begin with.
    public let name: String
    /// How heavy its text is, as a trait.
    public let weight: Double
    /// Whether its text is slanted.
    public let isItalic: Bool
    /// Whether it is the heavier one of its style.
    public let isEmphasized: Bool
    /// The platform whose style it is.
    public let platform: UInt32
    /// The name of the style it is made of, and what its name has before that for its lines.
    private let base: String, lines: String
    /// Its size at each of the sizes people choose, or the one for all.
    private let sizes: [Double]
    /// How far apart its lines are at each of those.
    private let lineHeights: [Double]

    private struct Measures {
        let weight: Double, sizes: [Double], lineHeights: [Double]
        init(_ weight: Double, _ sizes: [Double], _ lineHeights: [Double]) { (self.weight, self.sizes, self.lineHeights) = (weight, sizes, lineHeights) }
    }

    /// What the names of styles, of fonts of them, and of the sizes people choose begin with.
    public static let prefix = "UICTFontTextStyle", fontPrefix = ".AppleSystemUIFace"
    private static let categoryPrefix = "UICTContentSizeCategory"

    /// The numbers of the platforms whose styles differ. Any other number is of a phone.
    public enum Platform { public static let phone: UInt32 = 0, television: UInt32 = 2, mac: UInt32 = 3, watch: UInt32 = 4 }

    /// The style of a name on a platform; nil where there is none.
    public init?(_ fullName: String, platform: UInt32) {
        guard fullName.hasPrefix(TextStyle.prefix) else { return nil }
        let name = String(fullName.dropFirst(TextStyle.prefix.count))
        guard TextStyle.interfaceTypes[name] != nil else { return nil }
        var rest = Substring(name)
        func takes(_ part: String) -> Bool {
            guard rest.hasPrefix(part) else { return false }
            rest = rest.dropFirst(part.count)
            return true
        }
        let lines = takes("Short") ? "Short" : takes("Tall") ? "Tall" : "", lift: Double = lines == "Short" ? -2 : lines == "Tall" ? 2 : 0
        let isEmphasized = takes("Emphasized"), isItalic = takes("Italic"), base = String(rest)
        let own: [String: Measures] = switch platform {
        case Platform.television: TextStyle.television
        case Platform.mac: TextStyle.mac
        case Platform.watch: TextStyle.watch
        default: [:]
        }
        guard let phone = TextStyle.phone[base] else { return nil }
        // A Mac's text has one size, which for a style it has none of its own for is a phone's usual one.
        let usual = TextStyle.usualCategory, isMac = platform == Platform.mac
        let measures = own[base] ?? (isMac && phone.sizes.count > 1 ? Measures(phone.weight, [phone.sizes[usual]], [phone.lineHeights[usual]]) : phone)
        // The weights are numbers of fewer bits, which a program can tell.
        let heavier = TextStyle.emphasized[own[base] == nil ? Platform.phone : platform]?[base]
        (self.name, self.base, self.lines, self.platform, self.isItalic, self.isEmphasized) = (name, base, lines, platform, isItalic, isEmphasized)
        (weight, sizes, lineHeights) = (Double(Float(isEmphasized ? heavier ?? measures.weight : measures.weight)), measures.sizes, measures.lineHeights.map { $0 + lift })
    }

    /// The style made of the same one that is heavier or slanted or neither, as far as there is one: the slanted one may be missing.
    public func with(isEmphasized: Bool, isItalic: Bool) -> TextStyle {
        let heavy = isEmphasized ? "Emphasized" : "", slanted = isItalic ? "Italic" : ""
        return TextStyle(TextStyle.prefix + lines + heavy + slanted + base, platform: platform) ?? TextStyle(TextStyle.prefix + lines + heavy + base, platform: platform) ?? self
    }

    /// The traits its fonts have as bits whatever their faces are: bold and italic, and those of lines closer together or further apart.
    public var symbolicTraits: UInt32 {
        (isEmphasized ? FontTraits.bold : 0) | (isItalic ? FontTraits.italic : 0) | (lines == "Short" ? 0x8000 : lines == "Tall" ? 0x1_0000 : 0)
    }

    /// Its size at one of the sizes people choose.
    public func size(at category: Int) -> Double { sizes.count == 1 ? sizes[0] : sizes[category] }
    /// How far apart its lines are there.
    public func lineHeight(at category: Int) -> Double { lineHeights.count == 1 ? lineHeights[0] : lineHeights[category] }

    /// Which font of user interfaces one of the style is, which its size and platform don't change.
    // QUIRK: these aren't types the header has. Observed on Mac Catalyst 27.0 with CTFontGetUIFontType; checkTextStyleFonts pins them.
    public var interfaceType: UInt32 { TextStyle.interfaceTypes[name] ?? .max }
    private static let interfaceTypes: [String: UInt32] = [
        "Title0": 229, "EmphasizedTitle0": 230, "ShortTitle0": 231, "ShortEmphasizedTitle0": 232, "TallTitle0": 233, "TallEmphasizedTitle0": 234,
        "Title1": 182, "ItalicTitle1": 183, "EmphasizedTitle1": 184, "EmphasizedItalicTitle1": 185, "ShortTitle1": 186, "ShortItalicTitle1": 187,
        "ShortEmphasizedTitle1": 188, "ShortEmphasizedItalicTitle1": 189, "TallTitle1": 190, "TallItalicTitle1": 191, "TallEmphasizedTitle1": 192,
        "TallEmphasizedItalicTitle1": 193, "Title2": 194, "ItalicTitle2": 195, "EmphasizedTitle2": 196, "EmphasizedItalicTitle2": 197,
        "ShortTitle2": 198, "ShortItalicTitle2": 199, "ShortEmphasizedTitle2": 200, "ShortEmphasizedItalicTitle2": 201, "TallTitle2": 202,
        "TallItalicTitle2": 203, "TallEmphasizedTitle2": 204, "TallEmphasizedItalicTitle2": 205, "Title3": 206, "ItalicTitle3": 207,
        "EmphasizedTitle3": 208, "EmphasizedItalicTitle3": 209, "ShortTitle3": 210, "ShortItalicTitle3": 211, "ShortEmphasizedTitle3": 212,
        "ShortEmphasizedItalicTitle3": 213, "TallTitle3": 214, "TallItalicTitle3": 215, "TallEmphasizedTitle3": 216,
        "TallEmphasizedItalicTitle3": 217, "Headline": 55, "ItalicHeadline": 100, "EmphasizedHeadline": 235, "EmphasizedItalicHeadline": 236,
        "ShortHeadline": 56, "ShortItalicHeadline": 101, "ShortEmphasizedHeadline": 237, "ShortEmphasizedItalicHeadline": 238, "TallHeadline": 239,
        "TallEmphasizedHeadline": 240, "Subhead": 70, "ItalicSubhead": 71, "EmphasizedSubhead": 69, "ShortSubhead": 73, "ShortItalicSubhead": 74,
        "ShortEmphasizedSubhead": 72, "Body": 62, "ItalicBody": 64, "EmphasizedBody": 61, "EmphasizedItalicBody": 63, "ShortBody": 66,
        "ShortItalicBody": 68, "ShortEmphasizedBody": 65, "ShortEmphasizedItalicBody": 67, "TallBody": 97, "TallItalicBody": 99,
        "TallEmphasizedBody": 96, "TallEmphasizedItalicBody": 98, "Callout": 110, "ItalicCallout": 111, "EmphasizedCallout": 112,
        "EmphasizedItalicCallout": 113, "ShortCallout": 114, "ShortItalicCallout": 115, "ShortEmphasizedCallout": 116,
        "ShortEmphasizedItalicCallout": 117, "TallCallout": 118, "TallItalicCallout": 119, "TallEmphasizedCallout": 120,
        "TallEmphasizedItalicCallout": 121, "Footnote": 82, "ItalicFootnote": 83, "EmphasizedFootnote": 81, "ShortFootnote": 85,
        "ShortItalicFootnote": 86, "ShortEmphasizedFootnote": 84, "Caption1": 88, "ItalicCaption1": 89, "EmphasizedCaption1": 87,
        "EmphasizedItalicCaption1": 307, "ShortCaption1": 91, "ShortItalicCaption1": 92, "ShortEmphasizedCaption1": 90,
        "ShortEmphasizedItalicCaption1": 308, "TallCaption1": 309, "TallItalicCaption1": 310, "TallEmphasizedCaption1": 311,
        "TallEmphasizedItalicCaption1": 312, "Caption2": 94, "ItalicCaption2": 95, "EmphasizedCaption2": 93, "EmphasizedItalicCaption2": 313,
        "ShortCaption2": 129, "ShortItalicCaption2": 130, "ShortEmphasizedCaption2": 128, "ShortEmphasizedItalicCaption2": 314, "TallCaption2": 315,
        "TallItalicCaption2": 316, "TallEmphasizedCaption2": 317, "TallEmphasizedItalicCaption2": 318, "ExtraLargeTitle": 267,
        "ItalicExtraLargeTitle": 319, "EmphasizedExtraLargeTitle": 268, "EmphasizedItalicExtraLargeTitle": 320, "ExtraLargeTitle2": 269,
        "ItalicExtraLargeTitle2": 321, "EmphasizedExtraLargeTitle2": 270, "EmphasizedItalicExtraLargeTitle2": 322, "Caption3": 265,
        "EmphasizedCaption3": 266, "Footnote2": 123, "ItalicFootnote2": 124, "EmphasizedFootnote2": 122, "ShortFootnote2": 126,
        "ShortItalicFootnote2": 127, "ShortEmphasizedFootnote2": 125
    ]

    // MARK: The sizes people choose

    private static let categories = ["XS", "S", "M", "L", "XL", "XXL", "XXXL", "AccessibilityM", "AccessibilityL", "AccessibilityXL", "AccessibilityXXL", "AccessibilityXXXL"]
    /// Where the size is that people have who chose none. It is used for any that isn't known.
    public static let usualCategory = 3
    /// The name of a size by its place, from the smallest.
    public static func category(at index: Int) -> String { categoryPrefix + categories[categories.indices.contains(index) ? index : usualCategory] }
    /// The place of a size by its name.
    public static func index(ofCategory name: String?) -> Int { categories.firstIndex { categoryPrefix + $0 == name } ?? usualCategory }

    // MARK: Numbers

    /// How heavy the heavier one of each style is on the platforms that have their own, as a trait.
    private static let emphasized: [UInt32: [String: Double]] = [
        Platform.phone: ["Title0": 0.4, "Title1": 0.4, "Title2": 0.4, "Title3": 0.3, "Headline": 0.3, "Subhead": 0.3, "Body": 0.3, "Callout": 0.3, "Footnote": 0.3,
                         "Caption1": 0.3, "Caption2": 0.3, "ExtraLargeTitle": 0.62, "ExtraLargeTitle2": 0.62, "Caption3": 0.4, "Footnote2": 0.3],
        Platform.television: ["Title0": 0.4, "Title1": 0.3, "Title2": 0.3, "Title3": 0.3, "Headline": 0, "Subhead": 0.3, "Body": 0.3, "Callout": 0.4, "Footnote": 0.3,
                              "Caption1": 0.4, "Caption2": 0.4, "ExtraLargeTitle": 0.3, "ExtraLargeTitle2": 0.3, "Caption3": 0.4, "Footnote2": 0.3],
        Platform.mac: ["Title0": 0.4, "Title1": 0.4, "Title2": 0.4, "Title3": 0.3, "Headline": 0.56, "Subhead": 0.3, "Body": 0.3, "Callout": 0.3, "Footnote": 0.3,
                       "Caption1": 0.23, "Caption2": 0.3, "Footnote2": 0],
        Platform.watch: ["Title0": 0.4, "Title1": 0.4, "Title2": 0.4, "Title3": 0.3, "Headline": 0.3, "Subhead": 0.4, "Body": 0.3, "Callout": 0.4, "Footnote": 0.4,
                         "Caption1": 0.4, "Caption2": 0.4],
    ]

    private static let phone: [String: Measures] = [
        "Title0": Measures(0, [31, 32, 33, 34, 36, 38, 40, 44, 48, 52, 56, 60], [38, 39, 40, 41, 43, 46, 48, 52, 57, 61, 66, 70]),
        "Title1": Measures(0, [25, 26, 27, 28, 30, 32, 34, 38, 43, 48, 53, 58], [31, 32, 33, 34, 36, 38, 41, 46, 51, 57, 61, 68]),
        "Title2": Measures(0, [19, 20, 21, 22, 24, 26, 28, 34, 39, 44, 50, 56], [24, 25, 26, 28, 30, 32, 34, 41, 47, 52, 59, 66]),
        "Title3": Measures(0, [17, 18, 19, 20, 22, 24, 26, 31, 37, 43, 49, 55], [22, 23, 24, 25, 28, 30, 32, 38, 44, 51, 58, 65]),
        "Headline": Measures(0.3, [14, 15, 16, 17, 19, 21, 23, 28, 33, 40, 47, 53], [19, 20, 21, 22, 24, 26, 29, 34, 40, 48, 51, 62]),
        "Subhead": Measures(0, [12, 13, 14, 15, 17, 19, 21, 25, 30, 36, 42, 49], [16, 18, 19, 20, 22, 24, 26, 31, 36, 43, 50, 58]),
        "Body": Measures(0, [14, 15, 16, 17, 19, 21, 23, 28, 33, 40, 47, 53], [19, 20, 21, 22, 24, 26, 29, 34, 40, 48, 56, 62]),
        "Callout": Measures(0, [13, 14, 15, 16, 18, 20, 22, 26, 32, 38, 44, 51], [18, 19, 20, 21, 23, 25, 28, 32, 39, 46, 52, 60]),
        "Footnote": Measures(0, [12, 12, 12, 13, 15, 17, 19, 23, 27, 33, 38, 44], [16, 16, 16, 18, 20, 22, 24, 29, 33, 40, 46, 52]),
        "Caption1": Measures(0, [11, 11, 11, 12, 14, 16, 18, 22, 26, 32, 37, 43], [13, 13, 13, 16, 19, 21, 23, 27, 32, 39, 44, 51]),
        "Caption2": Measures(0, [11, 11, 11, 11, 13, 15, 17, 20, 24, 29, 34, 40], [13, 13, 13, 13, 18, 20, 22, 25, 29, 35, 41, 48]),
        "ExtraLargeTitle": Measures(0.4, [33, 34, 35, 36, 38, 40, 42, 44, 46, 48, 50, 52], [39, 40, 41, 42, 44, 46, 48, 50, 52, 54, 56, 58]),
        "ExtraLargeTitle2": Measures(0.4, [25, 26, 27, 28, 30, 32, 34, 36, 38, 40, 42, 44], [31, 32, 33, 34, 36, 38, 40, 42, 44, 46, 48, 50]),
        "Caption3": Measures(0.23, [10.5], [14]),
        "Footnote2": Measures(0, [12, 12, 12, 13, 15, 17, 19, 19, 19, 19, 19, 19], [16, 16, 16, 18, 20, 22, 24, 24, 24, 24, 24, 24]),
    ]
    private static let television: [String: Measures] = [
        "Title0": Measures(0.3, [38, 42, 46, 46, 46, 46, 46, 46, 46, 46, 46, 46], [45, 50, 55, 55, 55, 55, 55, 55, 55, 55, 55, 55]),
        "Title1": Measures(0, [32, 35, 38, 38, 42, 46, 50, 58, 68, 80, 80, 80], [38, 41, 45, 45, 50, 55, 60, 69, 81, 95, 95, 95]),
        "Title2": Measures(0, [26, 29, 32, 32, 35, 38, 42, 50, 60, 72, 72, 72], [31, 35, 38, 38, 41, 45, 50, 60, 71, 86, 86, 86]),
        "Title3": Measures(0, [23, 25, 28, 28, 31, 34, 38, 46, 56, 68, 68, 68], [28, 30, 34, 34, 37, 40, 45, 55, 67, 81, 81, 81]),
        "Headline": Measures(0, [15, 16, 18, 18, 20, 23, 26, 32, 40, 50, 50, 50], [18, 19, 21, 21, 24, 28, 31, 38, 48, 60, 60, 60]),
        "Subhead": Measures(0, [15, 16, 18, 18, 20, 23, 26, 32, 40, 50, 50, 50], [18, 19, 21, 21, 24, 28, 31, 38, 48, 60, 60, 60]),
        "Body": Measures(0, [18, 20, 22, 22, 25, 28, 32, 40, 50, 62, 62, 62], [21, 24, 26, 26, 30, 34, 38, 48, 60, 74, 74, 74]),
        "Callout": Measures(0.23, [18, 20, 22, 22, 25, 28, 32, 40, 50, 62, 62, 62], [21, 24, 26, 26, 30, 34, 38, 48, 60, 74, 74, 74]),
        "Footnote": Measures(0, [14, 15, 16, 16, 18, 21, 24, 30, 38, 48, 48, 48], [16, 18, 19, 19, 21, 25, 29, 36, 45, 58, 58, 58]),
        "Caption1": Measures(0.23, [14, 15, 16, 16, 18, 21, 24, 30, 38, 48, 48, 48], [16, 18, 19, 19, 21, 25, 29, 36, 45, 58, 58, 58]),
        "Caption2": Measures(0.23, [14, 15, 16, 16, 18, 21, 24, 30, 38, 48, 48, 48], [16, 18, 19, 19, 21, 25, 29, 36, 45, 58, 58, 58]),
        "ExtraLargeTitle": Measures(0.3, [38, 42, 46, 46, 46, 46, 46, 46, 46, 46, 46, 46], [45, 50, 55, 55, 55, 55, 55, 55, 55, 55, 55, 55]),
        "ExtraLargeTitle2": Measures(0.3, [38, 42, 46, 46, 46, 46, 46, 46, 46, 46, 46, 46], [45, 50, 55, 55, 55, 55, 55, 55, 55, 55, 55, 55]),
        "Caption3": Measures(0.23, [14, 15, 16, 16, 18, 21, 24, 30, 38, 48, 48, 48], [16, 18, 19, 19, 21, 25, 29, 36, 45, 58, 58, 58]),
        "Footnote2": Measures(0, [14, 15, 16, 16, 18, 21, 24, 30, 38, 48, 48, 48], [16, 18, 19, 19, 21, 25, 29, 36, 45, 58, 58, 58]),
    ]
    private static let mac: [String: Measures] = [
        "Title0": Measures(0, [26], [32]),
        "Title1": Measures(0, [22], [26]),
        "Title2": Measures(0, [17], [22]),
        "Title3": Measures(0, [15], [20]),
        "Headline": Measures(0.4, [13], [16]),
        "Subhead": Measures(0, [11], [14]),
        "Body": Measures(0, [13], [16]),
        "Callout": Measures(0, [12], [15]),
        "Footnote": Measures(0, [10], [13]),
        "Caption1": Measures(0, [10], [13]),
        "Caption2": Measures(0.23, [10], [13]),
        "Footnote2": Measures(-0.4, [10], [13]),
    ]
    private static let watch: [String: Measures] = [
        "Title0": Measures(0, [15], [18]),
        "Title1": Measures(0, [15], [18]),
        "Title2": Measures(0, [15], [18]),
        "Title3": Measures(0, [15], [18]),
        "Headline": Measures(0, [15], [18]),
        "Subhead": Measures(0, [12], [14]),
        "Body": Measures(0, [15], [18]),
        "Callout": Measures(0, [12], [14]),
        "Footnote": Measures(0, [12], [14]),
        "Caption1": Measures(0, [12], [14]),
        "Caption2": Measures(0, [12], [14]),
    ]
}

extension SystemWeight {
    /// The weight, as a trait, that text of a weight has where people ask for bold text.
    // QUIRK: each weight goes to one two or three steps up, and what lies between two that have names goes with the lighter one. Observed on macOS 27.0
    // with CTFontGetAccessibilityBoldWeightOfWeight for weights 0.005 apart; checkBoldText pins it.
    public static func bolder(than trait: Double) -> Double {
        let steps: [(from: Double, to: SystemWeight)] = [(-0.6, .light), (-0.4, .regular), (0, .semibold), (0.23, .bold), (0.3, .heavy), (0.4, .black)]
        // A program's weight may have been a number of fewer bits.
        return (steps.last { trait >= $0.from - 1e-6 }?.to ?? .thin).trait
    }
}

extension SystemRole {
    /// The font of user interfaces of a design, with the weight nearest to one it has.
    ///
    /// A design that isn't known is the plain one, and those with rounded ends have no slanted fonts.
    public init(design: String?, weight trait: Double, isItalic: Bool) {
        let kind = design.map { $0.hasPrefix(SystemRole.designPrefix) ? String($0.dropFirst(SystemRole.designPrefix.count)) : "" } ?? ""
        let weights = kind == "Monospaced" ? SystemRole.monospacedWeights : kind == "Serif" ? SystemRole.serifWeights : SystemWeight.allCases
        let weight = weights.min { abs($0.trait - trait) < abs($1.trait - trait) }!
        self = switch kind {
        case "Monospaced": .monospaced(weight, isItalic: isItalic)
        case "Compact": .compact(weight, isItalic: isItalic)
        case "Serif": .serif(weight, isItalic: isItalic)
        case "Rounded": .rounded(weight, isCompact: false)
        case "CompactRounded": .rounded(weight, isCompact: true)
        default: SystemRole(weight, isItalic: isItalic)
        }
    }

    /// What the names of designs begin with, and the name of the plain one.
    static let designPrefix = "NSCTFontUIFontDesign"
    public static let plainDesign = designPrefix + "Default"
    /// The design that gives the font, if it isn't the plain one.
    public var design: String? {
        let kind: String? = switch self {
        case .rounded(_, let isCompact): isCompact ? "CompactRounded" : "Rounded"
        default: isMonospaced ? "Monospaced" : isSerif ? "Serif" : isCompact ? "Compact" : nil
        }
        return kind.map { SystemRole.designPrefix + $0 }
    }
}

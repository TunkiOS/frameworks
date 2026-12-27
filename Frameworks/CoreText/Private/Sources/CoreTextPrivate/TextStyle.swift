/// A style of text whose size goes with the size people choose for all text, by the names Core Text has for both.
///
/// The names and numbers are what the functions about them give, which SwiftUICore is bound to and no header declares.
// QUIRK: observed on macOS and Mac Catalyst 27.0 with CTFontDescriptorGetTextStyleSize, for each style, size and platform;
// checkTextStyles pins them.
public struct TextStyle: Hashable, Sendable {
    /// Its name, without what the names of all of them begin with.
    public let name: String
    /// How heavy its text is, as a trait.
    public let weight: Double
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
        let own: [String: Measures] = switch platform {
        case Platform.television: TextStyle.television
        case Platform.mac: TextStyle.mac
        case Platform.watch: TextStyle.watch
        default: [:]
        }
        guard let phone = TextStyle.phone[name] else { return nil }
        // A Mac's text has one size, which for a style it has none of its own for is a phone's usual one.
        let usual = TextStyle.usualCategory, isMac = platform == Platform.mac
        let measures = own[name] ?? (isMac && phone.sizes.count > 1 ? Measures(phone.weight, [phone.sizes[usual]], [phone.lineHeights[usual]]) : phone)
        // The weights are numbers of fewer bits, which a program can tell.
        (self.name, weight, sizes, lineHeights) = (name, Double(Float(measures.weight)), measures.sizes, measures.lineHeights)
    }

    /// Its size at one of the sizes people choose.
    public func size(at category: Int) -> Double { sizes.count == 1 ? sizes[0] : sizes[category] }
    /// How far apart its lines are there.
    public func lineHeight(at category: Int) -> Double { lineHeights.count == 1 ? lineHeights[0] : lineHeights[category] }

    /// Which font of user interfaces one of the style is, which its size and platform don't change.
    // QUIRK: these aren't types the header has. Observed on Mac Catalyst 27.0 with CTFontGetUIFontType; checkTextStyleFonts pins them.
    public var interfaceType: UInt32 { TextStyle.interfaceTypes[name]! }
    private static let interfaceTypes: [String: UInt32] = [
        "Title0": 229, "Title1": 182, "Title2": 194, "Title3": 206, "Headline": 55, "Subhead": 70, "Body": 62, "Callout": 110, "Footnote": 82,
        "Caption1": 88, "Caption2": 94, "ExtraLargeTitle": 267, "ExtraLargeTitle2": 269, "Caption3": 265, "Footnote2": 123, "ShortCaption1": 91,
        "ShortCaption2": 129, "ShortBody": 66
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
        "ShortCaption1": Measures(0, [11, 11, 11, 12, 14, 16, 18, 22, 26, 32, 37, 43], [11, 11, 11, 14, 17, 19, 21, 25, 30, 37, 42, 49]),
        "ShortCaption2": Measures(0, [11, 11, 11, 11, 13, 15, 17, 20, 24, 29, 34, 40], [11, 11, 11, 11, 16, 18, 20, 23, 27, 33, 39, 46]),
        "ShortBody": Measures(0, [14, 15, 16, 17, 19, 21, 23, 28, 33, 40, 47, 53], [17, 18, 19, 20, 22, 24, 27, 32, 38, 46, 54, 60]),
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
        "ShortCaption1": Measures(0.23, [14, 15, 16, 16, 18, 21, 24, 30, 38, 48, 48, 48], [14, 16, 17, 17, 19, 23, 27, 34, 43, 56, 56, 56]),
        "ShortCaption2": Measures(0.23, [14, 15, 16, 16, 18, 21, 24, 30, 38, 48, 48, 48], [14, 16, 17, 17, 19, 23, 27, 34, 43, 56, 56, 56]),
        "ShortBody": Measures(0, [18, 20, 22, 22, 25, 28, 32, 40, 50, 62, 62, 62], [19, 22, 24, 24, 28, 32, 36, 46, 58, 72, 72, 72]),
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
        "ShortCaption1": Measures(0, [10], [11]),
        "ShortCaption2": Measures(0.23, [10], [11]),
        "ShortBody": Measures(0, [13], [14]),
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
        "ShortCaption1": Measures(0, [12], [12]),
        "ShortCaption2": Measures(0, [12], [12]),
        "ShortBody": Measures(0, [15], [16]),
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
    /// The rounded and serif designs are drawn in the plain one, whose names and widths of letters differ from the system's for them.
    public init(design: String?, weight trait: Double, isItalic: Bool) {
        let isMonospaced = design == SystemRole.designPrefix + "Monospaced", isCompact = design?.hasPrefix(SystemRole.designPrefix + "Compact") == true
        let weights = isMonospaced ? SystemRole.monospacedWeights : SystemWeight.allCases
        let weight = weights.min { abs($0.trait - trait) < abs($1.trait - trait) }!
        self = isMonospaced ? .monospaced(weight, isItalic: isItalic) : isCompact ? .compact(weight, isItalic: isItalic) : SystemRole(weight, isItalic: isItalic)
    }

    /// What the names of designs begin with.
    static let designPrefix = "NSCTFontUIFontDesign"
    /// The design that gives the font, if it isn't the plain one.
    public var design: String? { isMonospaced ? SystemRole.designPrefix + "Monospaced" : isCompact ? SystemRole.designPrefix + "Compact" : nil }
}

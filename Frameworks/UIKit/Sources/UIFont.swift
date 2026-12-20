import Foundation
import CoreGraphics
#if canImport(CoreText)
import CoreText
#endif

@objc @implementation
extension UIFont {
    @nonobjc private let record = FontRecord()

    @objc override init() { super.init() }

    // MARK: Making fonts

    /// The regular system font.
    @objc(systemFontOfSize:) class func systemFont(ofSize fontSize: CGFloat) -> UIFont {
        make(name: FontTable.systemName(weight: 0), size: fontSize)
    }

    /// The bold system font.
    @objc(boldSystemFontOfSize:) class func boldSystemFont(ofSize fontSize: CGFloat) -> UIFont {
        make(name: FontTable.systemName(weight: 0.4), size: fontSize)
    }

    /// The italic system font.
    @objc(italicSystemFontOfSize:) class func italicSystemFont(ofSize fontSize: CGFloat) -> UIFont {
        make(name: FontTable.systemName(weight: 0, italic: true), size: fontSize)
    }

    /// The system font at the weight nearest to the one asked for.
    @objc(systemFontOfSize:weight:) class func systemFont(ofSize fontSize: CGFloat, weight: UIFont.Weight) -> UIFont {
        make(name: FontTable.systemName(weight: weight.rawValue), size: fontSize)
    }

    /// The fixed-width system font at the weight nearest to the one asked for.
    @objc(monospacedSystemFontOfSize:weight:) class func monospacedSystemFont(ofSize fontSize: CGFloat, weight: UIFont.Weight) -> UIFont {
        make(name: FontTable.monospacedName(weight: weight.rawValue), size: fontSize)
    }

    /// A known font by its exact name; nil for a name nobody knows.
    @objc(fontWithName:size:) class func font(withName fontName: String, size fontSize: CGFloat) -> UIFont? {
        FontTable.knows(fontName) ? make(name: fontName, size: fontSize) : nil
    }

    /// The same font at another size.
    @objc(fontWithSize:) func withSize(_ fontSize: CGFloat) -> UIFont { UIFont.make(name: record.name, size: fontSize) }

    // MARK: Standard sizes

    /// The size of a label's text.
    @objc class var labelFontSize: CGFloat { 17 }
    /// The size of a button's text.
    @objc class var buttonFontSize: CGFloat { 18 }
    /// The size of small text.
    @objc class var smallSystemFontSize: CGFloat { 12 }
    /// The size of ordinary system text.
    @objc class var systemFontSize: CGFloat { 14 }

    // MARK: Families

    /// The known families, in alphabetical order.
    @objc class var familyNames: [String] { FontTable.families.keys.sorted() }

    /// The names of the fonts in a family; none for a family nobody knows.
    @objc(fontNamesForFamilyName:) class func fontNames(forFamilyName familyName: String) -> [String] {
        FontTable.families[familyName] ?? []
    }

    // MARK: Description

    /// The font's name.
    @objc var fontName: String { record.name }
    /// The family the name belongs to.
    @objc var familyName: String { FontTable.family(of: record.name) }
    /// The size in points.
    @objc var pointSize: CGFloat { record.size }
    /// How far the tallest letters rise above the baseline, from the typeface's own metrics.
    @objc var ascender: CGFloat { record.metrics.ascent }
    /// How far the lowest letters fall below the baseline, negative.
    @objc var descender: CGFloat { -record.metrics.descent }
    /// The height of a capital letter.
    @objc var capHeight: CGFloat { record.metrics.capHeight }
    /// The height of a small letter such as x.
    @objc var xHeight: CGFloat { record.metrics.xHeight }
    /// The space the typeface asks between lines.
    @objc var leading: CGFloat { record.metrics.leading }
    /// Baseline to baseline: the rise, the fall and the leading.
    @objc var lineHeight: CGFloat { ascender - descender + leading }

    /// Fonts are the same when name and size are.
    @objc(isEqual:) public override func isEqual(_ other: Any?) -> Bool {
        guard let other = other as? UIFont else { return false }
        return other === self || (other.record.name == record.name && other.record.size == record.size)
    }

    /// Agrees with equality.
    @objc public override var hash: Int {
        var hasher = Hasher()
        hasher.combine(record.name)
        hasher.combine(record.size)
        return hasher.finalize()
    }

    /// Fonts never change, so a copy is the font itself.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }

    /// The name and the size.
    @objc public override var description: String { "<UIFont: \(record.name); size: \(record.size)>" }
}

extension UIFont {
    #if canImport(CoreText)
    /// The Core Text font this font is described by.
    @nonobjc var coreTextFont: CTFont { record.coreText }
    #endif

    @nonobjc fileprivate class func make(name: String, size: CGFloat) -> UIFont {
        let font = UIFont()
        font.record.name = name
        font.record.size = size
        return font
    }
}

/// A font's values, in an object of their own.
final class FontRecord {
    var name = ""
    var size: CGFloat = 0

    /// The vertical measures of a font, in points.
    struct Metrics {
        var ascent: CGFloat, descent: CGFloat, leading: CGFloat, capHeight: CGFloat, xHeight: CGFloat
    }

    private var made: Metrics?

    /// The metrics: the Core Text font's where there is Core Text, else shares of the size.
    var metrics: Metrics {
        if let made { return made }
        #if canImport(CoreText)
        let font = coreText
        let value = Metrics(ascent: CTFontGetAscent(font), descent: CTFontGetDescent(font), leading: CTFontGetLeading(font),
                            capHeight: CTFontGetCapHeight(font), xHeight: CTFontGetXHeight(font))
        #else
        let value = Metrics(ascent: size * 0.952, descent: size * 0.238, leading: 0, capHeight: size * 0.705, xHeight: size * 0.5)
        #endif
        made = value
        return value
    }

    #if canImport(CoreText)
    private var madeFont: CTFont?

    /// The Core Text font of the name and size.
    var coreText: CTFont {
        if let madeFont { return madeFont }
        let font = FontTable.coreTextFont(name: name, size: size)
        madeFont = font
        return font
    }
    #endif
}

/// The fonts that can be named: the system's, in each weight, and a few classic families.
enum FontTable {
    static let weights: [(limit: CGFloat, word: String)] = [
        (-0.7, "Ultralight"), (-0.5, "Thin"), (-0.2, "Light"), (0.115, "Regular"),
        (0.265, "Medium"), (0.35, "Semibold"), (0.48, "Bold"), (0.59, "Heavy"),
    ]

    static func word(for weight: CGFloat) -> String {
        weights.first { weight < $0.limit }?.word ?? "Black"
    }

    static func systemName(weight: CGFloat, italic: Bool = false) -> String {
        ".SFUI-" + word(for: weight) + (italic ? "Italic" : "")
    }

    static func monospacedName(weight: CGFloat) -> String { ".SFNSMono-" + word(for: weight) }

    static let system = ".AppleSystemUIFont"
    static let monospaced = ".AppleSystemUIFontMonospaced"

    static let families: [String: [String]] = {
        var table: [String: [String]] = [
            "Helvetica": ["Helvetica", "Helvetica-Bold", "Helvetica-BoldOblique", "Helvetica-Light", "Helvetica-Oblique"],
            "Courier": ["Courier", "Courier-Bold", "Courier-BoldOblique", "Courier-Oblique"],
            "Times New Roman": ["TimesNewRomanPS-BoldItalicMT", "TimesNewRomanPS-BoldMT", "TimesNewRomanPS-ItalicMT", "TimesNewRomanPSMT"],
        ]
        table[system] = weights.map { systemName(weight: $0.limit - 0.01) } + [systemName(weight: 1), systemName(weight: 0, italic: true)]
        table[monospaced] = (weights.map { $0.limit - 0.01 } + [1]).map { monospacedName(weight: $0) }
        return table
    }()

    #if canImport(CoreText)
    /// The weight each name's word stands for, as Core Text's weight trait.
    static func weight(of word: String) -> CGFloat {
        let values: [String: CGFloat] = ["Ultralight": -0.8, "Thin": -0.6, "Light": -0.4, "Regular": 0, "Medium": 0.23,
                                         "Semibold": 0.3, "Bold": 0.4, "Heavy": 0.56, "Black": 0.62]
        return values[word] ?? 0
    }

    /// A Core Text font for a name: the system font in a weight, the monospaced one, or a named font.
    static func coreTextFont(name: String, size: CGFloat) -> CTFont {
        if name.hasPrefix(".SFUI-") {
            var word = String(name.dropFirst(6))
            let italic = word.hasSuffix("Italic")
            if italic { word = String(word.dropLast(6)) }
            var font = CTFontCreateUIFontForLanguage(.system, size, nil) ?? CTFontCreateWithName("Helvetica" as CFString, size, nil)
            let weight = weight(of: word)
            if weight != 0 {
                let traits: [CFString: Any] = [kCTFontWeightTrait: weight]
                let descriptor = CTFontDescriptorCreateWithAttributes([kCTFontTraitsAttribute: traits] as CFDictionary)
                font = CTFontCreateCopyWithAttributes(font, size, nil, descriptor)
            }
            if italic, let slanted = CTFontCreateCopyWithSymbolicTraits(font, size, nil, .italicTrait, .italicTrait) { font = slanted }
            return font
        }
        if name.hasPrefix(".SFNSMono-") {
            return CTFontCreateWithName((monospaced + "-" + String(name.dropFirst(10))) as CFString, size, nil)
        }
        return CTFontCreateWithName(name as CFString, size, nil)
    }
    #endif

    static func knows(_ name: String) -> Bool { families.values.contains { $0.contains(name) } }

    static func family(of name: String) -> String {
        families.first { $0.value.contains(name) }?.key ?? name
    }
}

import Foundation
import CoreGraphics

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
    /// How far the tallest letters rise above the baseline: a fixed share of the size.
    @objc var ascender: CGFloat { record.size * 0.952 }
    /// How far the lowest letters fall below the baseline, negative.
    @objc var descender: CGFloat { -record.size * 0.238 }
    /// The height of a capital letter.
    @objc var capHeight: CGFloat { record.size * 0.705 }
    /// The height of a small letter such as x.
    @objc var xHeight: CGFloat { record.size * 0.5 }
    /// No space is added between lines.
    @objc var leading: CGFloat { 0 }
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

    static func knows(_ name: String) -> Bool { families.values.contains { $0.contains(name) } }

    static func family(of name: String) -> String {
        families.first { $0.value.contains(name) }?.key ?? name
    }
}

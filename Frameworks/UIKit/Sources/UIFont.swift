import Foundation
import CoreGraphics
#if canImport(CoreText)
import CoreText
#endif
import UIKitPrivate

@objc @implementation
extension UIFont {
    @nonobjc final let record = FontRecord()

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

    /// A known font, or an installed one, by its exact name; nil for a name nobody knows.
    @objc(_compatFontWithName:size:) private class func compatFont(name fontName: String, size fontSize: CGFloat) -> UIFont? {
        if FontTable.knows(fontName) { return make(name: fontName, size: fontSize) }
        guard !fontName.isEmpty, !fontName.hasPrefix(".") || fontName.hasPrefix(".SFNS-") else { return nil }
        let font = CTFontCreateWithName(fontName as CFString, fontSize, nil)
        return CTFontCopyPostScriptName(font) as String == fontName ? bridged(font) : nil
    }


    /// The system font at the weight nearest to the one asked for, narrowed or widened.
    @objc(systemFontOfSize:weight:width:) class func systemFont(ofSize fontSize: CGFloat, weight: UIFont.Weight, width: UIFont.Width) -> UIFont {
        let font = make(name: FontTable.systemName(weight: weight.rawValue), size: fontSize)
        font.record.width = width.rawValue
        return font
    }

    /// The system font at a weight; its digits are all as wide as each other, as the system font's already are here.
    @objc(monospacedDigitSystemFontOfSize:weight:) class func monospacedDigitSystemFont(ofSize fontSize: CGFloat, weight: UIFont.Weight) -> UIFont {
        make(name: FontTable.systemName(weight: weight.rawValue), size: fontSize)
    }

    /// The font of a text style at the default text size.
    @objc(preferredFontForTextStyle:) class func preferredFont(forTextStyle style: UIFont.TextStyle) -> UIFont {
        preferredFont(forTextStyle: style, compatibleWith: nil)
    }

    /// The font of a text style at the text size a trait collection asks for; a style nobody knows is the body's.
    @objc(preferredFontForTextStyle:compatibleWithTraitCollection:)
    class func preferredFont(forTextStyle style: UIFont.TextStyle, compatibleWith traitCollection: UITraitCollection?) -> UIFont {
        let textStyle = DynamicTextStyle(rawValue: style.rawValue) ?? .body
        let category = ContentSizes.category(of: traitCollection)
        let font = make(name: FontTable.systemName(weight: CGFloat(textStyle.weight)), size: CGFloat(textStyle.pointSize(in: category)))
        font.record.textStyle = textStyle
        font.record.category = category
        return font
    }

    /// The font a descriptor describes: a text style's, the system font's in a weight and slant, or a named font
    /// (Helvetica when the name is unknown), at the size given, else the descriptor's, else 12 points.
    /// QUIRK: a descriptor with no size makes a 12-point font, and one naming no known font makes Helvetica; observed on
    /// Mac Catalyst 27.0, pinned by TextTests.
    @objc(_compatFontWithDescriptor:size:) private class func compatFont(descriptor: UIFontDescriptor, size pointSize: CGFloat) -> UIFont {
        if let own = descriptor.values.coreText { return bridged(CTFontCreateWithFontDescriptor(own, pointSize, nil)) }
        let attributes = descriptor.fontAttributes
        let described = (attributes[UIFontDescriptor.AttributeName(rawValue: "NSFontSizeAttribute")] as? NSNumber).map { CGFloat($0.doubleValue) } ?? 0
        let size = pointSize > 0 ? pointSize : described > 0 ? described : 12
        let resolved = FontDescriptions.resolve(attributes)
        let font = make(name: resolved.name, size: size)
        font.record.textStyle = resolved.textStyle
        return font
    }

    /// The descriptor of the font: its name or the system usage it stands for, and its size.
    @objc var fontDescriptor: UIFontDescriptor {
        if record.isCoreTexts { return .bridged(CTFontCopyFontDescriptor(coreTextFont)) }
        return UIFontDescriptor(fontAttributes: FontDescriptions.attributes(name: record.name, size: record.size, textStyle: record.textStyle,
                                                                     category: record.category))
    }

    /// Reads a font from its name and size; the system font when the name is the system's or missing.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        let size = coder.decodeDouble(forKey: "UIFontPointSize")
        record.size = size > 0 ? CGFloat(size) : 17
        let name = coder.decodeObject(of: NSString.self, forKey: "UIFontName") as String?
        if let name, FontTable.knows(name) {
            record.name = name
        } else if let name, let font = UIFont(name: name, size: record.size) {
            record.name = name
            record.hold(font.coreTextFont)
        } else {
            let bold = coder.decodeInteger(forKey: "UIFontTraits") & 2 != 0 || name?.contains("Bold") == true
            record.name = FontTable.systemName(weight: bold ? 0.4 : 0)
        }
        if let style = coder.decodeObject(of: NSString.self, forKey: "UIIBTextStyle") as String? { record.textStyle = DynamicTextStyle(rawValue: style) }
    }

    /// Fonts archive securely.
    @objc class var supportsSecureCoding: Bool { true }

    /// Writes the name, size and text style.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(record.name as NSString, forKey: "UIFontName")
        coder.encode(Double(record.size), forKey: "UIFontPointSize")
        if record.name.hasPrefix(".") { coder.encode(true, forKey: "UISystemFont") }
        if let style = record.textStyle { coder.encode(style.rawValue as NSString, forKey: "UIIBTextStyle") }
    }

    /// The same font at another size.
    @objc(fontWithSize:) func withSize(_ fontSize: CGFloat) -> UIFont {
        if record.isCoreTexts {
            // The matrix goes with the font, so what it adds to the size is taken off first.
            let height = abs(CTFontGetMatrix(coreTextFont).d)
            return .bridged(CTFontCreateCopyWithAttributes(coreTextFont, height > 0 ? fontSize / height : fontSize, nil, nil))
        }
        let font = UIFont.make(name: record.name, size: fontSize)
        font.record.width = record.width
        // QUIRK: a text style's font at another size is still that style's: it reports the style's leading in
        // proportion and an unrounded line height; observed with `withSize(_:)` on the fonts of 13 text styles on Mac
        // Catalyst 27.0, pinned by FontMetricsTests.
        font.record.textStyle = record.textStyle
        font.record.category = record.category
        return font
    }

    // MARK: Standard sizes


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
    @objc var familyName: String { record.isCoreTexts ? CTFontCopyFamilyName(coreTextFont) as String : FontTable.family(of: record.name) }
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
    /// The space the typeface asks between lines; for a text style's font, what the style's distance between baselines
    /// leaves beyond the rise and the fall (see `DynamicTextStyle.leading(ascent:descent:size:)`).
    @objc var leading: CGFloat {
        let metrics = record.metrics
        guard let style = record.textStyle else { return metrics.leading }
        return CGFloat(style.leading(ascent: Double(metrics.ascent), descent: Double(metrics.descent), size: Double(record.size)))
    }
    /// The height of a line of the font: the rise and the fall, each rounded to a whole point, or as they are for a
    /// text style's font; the leading is left out (see `LineMetrics.fontLineHeight(ascent:descent:isTextStyle:)`).
    @objc var lineHeight: CGFloat {
        CGFloat(LineMetrics.fontLineHeight(ascent: Double(ascender), descent: Double(-descender), isTextStyle: record.textStyle != nil))
    }

    /// Fonts are the same when name and size are; one of Core Text's equals a font whose Core Text font equals it.
    @objc(isEqual:) public override func isEqual(_ other: Any?) -> Bool {
        guard let other = other as? UIFont else { return false }
        if other === self { return true }
        if record.isCoreTexts || other.record.isCoreTexts { return CFEqual(coreTextFont, other.coreTextFont) }
        return (other.record.name == record.name && other.record.size == record.size)
    }

    /// Agrees with equality: equal fonts may have different names, as the system font has here and in Core Text.
    @objc public override var hash: Int {
        var hasher = Hasher()
        hasher.combine(record.size)
        return hasher.finalize()
    }

    /// Fonts never change, so a copy is the font itself.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }

    /// The name, the size and the advance of a space, in quotation marks.
    ///
    /// QUIRK: the quotation marks are part of the text, and the font's address is in it twice; observed on Mac Catalyst 27.0,
    /// pinned by runTextObjectDescriptionTests.
    @objc public override var description: String {
        let address = String(format: "0x%lx", unsafeBitCast(self, to: Int.self))
        return String(format: "\"%@ %.2f pt. P [] (%@) fobj=%@, spc=%.2f\"", drawnName as NSString, Double(record.size), address as NSString, address as NSString,
                      Double(spaceAdvance))
    }
}

extension UIFont {
    /// The name of the font that is drawn: of the system font, that of its file.
    @nonobjc private var drawnName: String {
        #if canImport(CoreText)
        return CTFontCopyPostScriptName(coreTextFont) as String
        #else
        return record.name
        #endif
    }

    /// How far a space moves the pen.
    @nonobjc private var spaceAdvance: CGFloat {
        #if canImport(CoreText)
        var space: UniChar = 32, glyph: CGGlyph = 0
        guard CTFontGetGlyphsForCharacters(coreTextFont, &space, &glyph, 1) else { return 0 }
        return CGFloat(CTFontGetAdvancesForGlyphs(coreTextFont, .default, &glyph, nil, 1))
        #else
        return 0
        #endif
    }

    #if canImport(CoreText)
    /// The Core Text font this font is described by.
    @nonobjc var coreTextFont: CTFont { record.coreText }
    #endif

    /// The room the font takes on a line of drawn text: whole points above and below the baseline, or for a text
    /// style's font a whole point above and what is left of its height below.
    @nonobjc var drawnLine: FontLine {
        if record.textStyle != nil {
            let metrics = record.metrics
            return LineMetrics.textStyleLine(ascent: Double(metrics.ascent), descent: Double(metrics.descent), size: Double(record.size))
        }
        #if canImport(CoreText)
        let name = CTFontCopyPostScriptName(coreTextFont) as String
        #else
        let name = record.name
        #endif
        let metrics = record.metrics
        return LineMetrics.line(ascent: Double(metrics.ascent), descent: Double(metrics.descent), leading: Double(metrics.leading),
                                size: Double(record.size), isSystemFont: LineMetrics.isSystemFont(fontName: name),
                                hasLegacyLeading: LineMetrics.hasLegacyLeading(fontName: name))
    }

    /// The room the font takes on a line that a text view's TextKit 2 layout sets: a system font's descent is rounded
    /// to the nearest whole point, not upward, and a text style's font has its height unrounded at every size.
    /// QUIRK: a text view with the footnote style's font fits one line in 34 points and two in 52 with its insets of
    /// 8 above and below (18 a line: 15.31 and the style's leading of 2.69), and 35 and 53.5 once its TextKit 1
    /// layout manager has been asked for (16 and 2.69); observed with `sizeThatFits(_:)` for eleven text styles on
    /// Mac Catalyst 27.0, pinned by FontMetricsTests.
    @nonobjc var textKit2Line: FontLine {
        let metrics = record.metrics
        if record.textStyle != nil {
            return LineMetrics.textStyleLine(ascent: Double(metrics.ascent), descent: Double(metrics.descent), size: Double(record.size), exact: true)
        }
        var line = drawnLine
        line.descent = min(line.descent, Double(metrics.descent).rounded())
        return line
    }

    @nonobjc class func make(name: String, size: CGFloat) -> UIFont {
        let font = UIFont()
        font.record.name = name
        font.record.size = size
        return font
    }
}

/// A font's values, in an object of their own.
///
/// Fonts may be shared between threads. The values are written only while the
/// font that owns them is being made, before anyone else can see it; the ones
/// filled in later, the metrics and the Core Text font, are kept under locks.
final class FontRecord: @unchecked Sendable {
    var name = ""
    var size: CGFloat = 0
    /// The width of a system font, 0 for standard.
    var width: CGFloat = 0
    /// The text style the font was made for, if any.
    var textStyle: DynamicTextStyle?
    /// The text size it was made for.
    var category = ContentSizeCategory.large

    /// The vertical measures of a font, in points.
    struct Metrics {
        var ascent: CGFloat, descent: CGFloat, leading: CGFloat, capHeight: CGFloat, xHeight: CGFloat
    }

    /// Guards the metrics of all fonts.
    private static let metricsLock = NSLock()
    private var made: Metrics?

    /// The metrics: the Core Text font's where there is Core Text, else shares of the size.
    var metrics: Metrics {
        if let made = FontRecord.metricsLock.withLock({ made }) { return made }
        #if canImport(CoreText)
        let font = coreText
        let value = Metrics(ascent: CTFontGetAscent(font), descent: CTFontGetDescent(font), leading: CTFontGetLeading(font),
                            capHeight: CTFontGetCapHeight(font), xHeight: CTFontGetXHeight(font))
        #else
        let value = Metrics(ascent: size * 0.952, descent: size * 0.238, leading: 0, capHeight: size * 0.705, xHeight: size * 0.5)
        #endif
        FontRecord.metricsLock.withLock { made = value }
        return value
    }

    #if canImport(CoreText)
    private var madeFont: CTFont?

    /// The Core Text font of the name and size.
    var coreText: CTFont {
        if let known = CoreTextBridge.lock.withLock({ madeFont }) { return known }
        let made = CoreTextBridge.font(CoreTextBridge.held(FontTable.coreTextFont(name: name, size: size), by: "_coreTextFont"))
        return CoreTextBridge.lock.withLock {
            if let known = madeFont { return known }
            madeFont = made
            return made
        }
    }

    /// Whether the font was made of the Core Text font, and not found for its name.
    private(set) var isCoreTexts = false

    /// Makes it a Core Text font's.
    func hold(_ font: CTFont) { CoreTextBridge.lock.withLock { (madeFont, isCoreTexts) = (font, true) } }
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

@objc(UIFontSystemFonts) @implementation
extension UIFont {
    /// The size of a label's text.
    @objc class var labelFontSize: CGFloat { 17 }
    /// The size of a button's text.
    @objc class var buttonFontSize: CGFloat { 18 }
    /// The size of small text.
    @objc class var smallSystemFontSize: CGFloat { 12 }
    /// The size of ordinary system text.
    @objc class var systemFontSize: CGFloat { 14 }
}

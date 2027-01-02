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
        bridged(SystemFonts.font(.system, size: fontSize))
    }

    /// The bold system font.
    @objc(boldSystemFontOfSize:) class func boldSystemFont(ofSize fontSize: CGFloat) -> UIFont {
        bridged(SystemFonts.font(.emphasizedSystem, size: fontSize))
    }

    /// The italic system font.
    @objc(italicSystemFontOfSize:) class func italicSystemFont(ofSize fontSize: CGFloat) -> UIFont {
        bridged(CTFontCreateWithName(".AppleSystemUIFontItalic" as CFString, fontSize, nil))
    }

    /// The system font at a weight.
    @objc(systemFontOfSize:weight:) class func systemFont(ofSize fontSize: CGFloat, weight: UIFont.Weight) -> UIFont {
        bridged(SystemFonts.font(size: fontSize, weight: weight.rawValue))
    }

    /// The fixed-width system font at a weight; it has those from light to heavy.
    @objc(monospacedSystemFontOfSize:weight:) class func monospacedSystemFont(ofSize fontSize: CGFloat, weight: UIFont.Weight) -> UIFont {
        bridged(SystemFonts.monospaced(size: fontSize, weight: weight.rawValue))
    }

    /// The font Core Text finds for a name; nil where it finds none.
    ///
    /// QUIRK: besides a font's own name, the name of a family gives the family's regular font and a full name such as
    /// `Arial Bold` its font, in large letters or small. A name that begins with a dot is nobody's: it gives Times New
    /// Roman, the system fonts' own names too (`.SFNS-Regular`, `.SFUI-Bold`), but for those that begin with
    /// `.AppleSystemUIFont`, which give the system font they name or nil. Observed with 90 names on Mac Catalyst 27.0,
    /// pinned by runNamedFontTests.
    @objc(_compatFontWithName:size:) private class func compatFont(name fontName: String, size fontSize: CGFloat) -> UIFont? {
        guard !fontName.isEmpty else { return nil }
        let named = CTFontDescriptorCreateWithNameAndSize(fontName as CFString, fontSize)
        // Core Text makes a font for any name; only a match that has to have the name tells whether there is one.
        if CTFontDescriptorCreateMatchingFontDescriptor(named, [kCTFontNameAttribute] as NSSet) != nil {
            return bridged(CTFontCreateWithName(fontName as CFString, fontSize, nil))
        }
        // A design of the system font, which Core Text knows as a family.
        let faces = ["Monospaced": "Regular", "Rounded": "Regular", "Serif": "Regular", "Compact": "Light"]
        return faces.first { ".AppleSystemUIFont" + $0.key == fontName }.map { _, face in
            bridged(CTFontCreateWithName("\(fontName)-\(face)" as CFString, fontSize, nil))
        }
    }

    /// The system font at a weight, narrowed or widened.
    @objc(systemFontOfSize:weight:width:) class func systemFont(ofSize fontSize: CGFloat, weight: UIFont.Weight, width: UIFont.Width) -> UIFont {
        bridged(SystemFonts.font(size: fontSize, weight: weight.rawValue, width: width.rawValue))
    }

    /// The system font at a weight, with digits that are all as wide as each other.
    @objc(monospacedDigitSystemFontOfSize:weight:) class func monospacedDigitSystemFont(ofSize fontSize: CGFloat, weight: UIFont.Weight) -> UIFont {
        bridged(SystemFonts.withEvenDigits(SystemFonts.font(size: fontSize, weight: weight.rawValue)))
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
        return make(StyledFont(form: TextStyleForm(textStyle), category: category), size: CGFloat(textStyle.pointSize(in: category)))
    }

    /// The font a descriptor describes, at the size given, else the descriptor's, else 12 points; Helvetica where its
    /// attributes find none.
    /// QUIRK: a descriptor with no size makes a 12-point font, and one naming no known font makes Helvetica; observed on
    /// Mac Catalyst 27.0, pinned by TextTests.
    @objc(_compatFontWithDescriptor:size:) private class func compatFont(descriptor: UIFontDescriptor, size pointSize: CGFloat) -> UIFont {
        if let styled = descriptor.styledFont {
            let described = descriptor.pointSize
            return make(styled, size: pointSize > 0 ? pointSize : described > 0 ? described : CGFloat(styled.form.style.pointSize(in: styled.category)))
        }
        return bridged(descriptor.coreTextFont(size: pointSize))
    }

    /// The descriptor of the font: its name or the system usage it stands for, and its size.
    @objc var fontDescriptor: UIFontDescriptor {
        guard !record.isCoreTexts, let style = record.style else { return .bridged(CTFontCopyFontDescriptor(coreTextFont)) }
        return UIFontDescriptor(fontAttributes: FontDescriptions.attributes(of: style, size: record.size))
    }

    /// Reads a font from its descriptor, or from its name and size where there is none; the system font when the name
    /// is the system's, missing or unknown.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        let size = coder.decodeDouble(forKey: "UIFontPointSize"), wanted = size > 0 ? CGFloat(size) : 17
        let name = coder.decodeObject(of: NSString.self, forKey: "UIFontName") as String?
        let descriptor = coder.decodeObject(of: UIFontDescriptor.self, forKey: "UIFontDescriptor")
        if let descriptor, descriptor.namesFont {
            become(UIFont(descriptor: descriptor, size: wanted))
        } else if let name, let face = FontTable.systemFace(of: name) {
            become(.bridged(FontTable.coreTextFont(name: face, size: wanted)))
        } else if let name, !name.hasPrefix("."), let font = UIFont(name: name, size: wanted) {
            become(font)
        } else {
            let bold = coder.decodeInteger(forKey: "UIFontTraits") & 2 != 0 || name?.contains("Bold") == true
            become(bold ? .boldSystemFont(ofSize: wanted) : .systemFont(ofSize: wanted))
        }
        if record.style == nil, let style = coder.decodeObject(of: NSString.self, forKey: "UIIBTextStyle") as String? {
            record.style = TextStyleForm(named: style).map { StyledFont(form: $0) }
        }
    }

    /// Fonts archive securely.
    @objc class var supportsSecureCoding: Bool { true }

    /// Writes the descriptor, and the name, size and text style.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(record.name as NSString, forKey: "UIFontName")
        coder.encode(Double(record.size), forKey: "UIFontPointSize")
        coder.encode(fontDescriptor, forKey: "UIFontDescriptor")
        if record.name.hasPrefix(".") { coder.encode(true, forKey: "UISystemFont") }
        if let style = record.textStyle { coder.encode(style.rawValue as NSString, forKey: "UIIBTextStyle") }
    }

    /// The same font at another size.
    @objc(fontWithSize:) func withSize(_ fontSize: CGFloat) -> UIFont {
        if record.isCoreTexts {
            let descriptor = fontDescriptor
            if let font = descriptor.systemFontWithTraits(size: fontSize) { return .bridged(font) }
            // The matrix goes with the font, so what it adds to the size is taken off first.
            let height = abs(CTFontGetMatrix(coreTextFont).d)
            return .bridged(CTFontCreateCopyWithAttributes(coreTextFont, height > 0 ? fontSize / height : fontSize, nil, nil))
        }
        // QUIRK: a text style's font at another size is still that style's: it reports the style's leading in
        // proportion and an unrounded line height; observed with `withSize(_:)` on the fonts of 13 text styles on Mac
        // Catalyst 27.0, pinned by FontMetricsTests.
        return record.style.map { UIFont.make($0, size: fontSize) } ?? .systemFont(ofSize: fontSize)
    }

    // MARK: Standard sizes


    // MARK: Families

    /// The families of the installed fonts, but for the system's own, whose names begin with a dot.
    @objc class var familyNames: [String] {
        (CTFontManagerCopyAvailableFontFamilyNames() as? [String] ?? []).filter { !$0.hasPrefix(".") }
    }

    /// The names of the fonts in a family, in large letters or small; none for a family nobody knows.
    @objc(fontNamesForFamilyName:) class func fontNames(forFamilyName familyName: String) -> [String] {
        let family = CTFontDescriptorCreateWithAttributes([kCTFontFamilyNameAttribute: familyName] as CFDictionary)
        let found = CTFontDescriptorCreateMatchingFontDescriptors(family, [kCTFontFamilyNameAttribute] as NSSet) as? [CTFontDescriptor] ?? []
        return found.compactMap { CTFontDescriptorCopyAttribute($0, kCTFontNameAttribute) as? String }
    }

    // MARK: Description

    /// The font's name.
    @objc var fontName: String { record.name }
    /// The family the name belongs to.
    @objc var familyName: String { CTFontCopyFamilyName(coreTextFont) as String }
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
    /// leaves beyond the rise and the fall (see `TextStyleForm.leading(ascent:descent:size:)`). A style's font that
    /// Core Text made has the leading already.
    @objc var leading: CGFloat {
        let metrics = record.metrics
        guard let style = record.style, !record.isCoreTexts else { return metrics.leading }
        return CGFloat(style.form.leading(ascent: Double(metrics.ascent), descent: Double(metrics.descent), size: Double(record.size)))
    }
    /// The height of a line of the font: the rise and the fall, each rounded to a whole point, or as they are for a
    /// text style's font; the leading is left out (see `LineMetrics.fontLineHeight(ascent:descent:isTextStyle:)`).
    @objc var lineHeight: CGFloat {
        CGFloat(LineMetrics.fontLineHeight(ascent: Double(ascender), descent: Double(-descender), isTextStyle: record.textStyle != nil))
    }

    /// Fonts are the same when Core Text's are, and made for the same text style.
    @objc(isEqual:) public override func isEqual(_ other: Any?) -> Bool {
        guard let other = other as? UIFont else { return false }
        if other === self { return true }
        if record.isCoreTexts && other.record.isCoreTexts {
            // Core Text tells a system font made by its name from one made by its use, though both are described alike.
            func described(_ font: CTFont) -> CFDictionary { CTFontDescriptorCopyAttributes(CTFontCopyFontDescriptor(font)) }
            return CFEqual(coreTextFont, other.coreTextFont) || CFEqual(described(coreTextFont), described(other.coreTextFont))
        }
        guard let style = record.style, let others = other.record.style, !record.isCoreTexts, !other.record.isCoreTexts else { return false }
        return other.record.size == record.size && style.form == others.form && CFEqual(coreTextFont, other.coreTextFont)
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

    /// Takes another font's values, while this one is being read.
    @nonobjc private func become(_ other: UIFont) {
        record.name = other.record.name
        record.size = other.record.size
        record.style = other.record.style
        if other.record.isCoreTexts { record.hold(other.coreTextFont) }
    }

    /// A font that is called by a name, and has the size.
    @nonobjc class func make(name: String, size: CGFloat) -> UIFont {
        let font = UIFont()
        font.record.name = name
        font.record.size = size
        return font
    }

    /// A text style's font, which is named as the font of its file is on a phone.
    @nonobjc class func make(_ style: StyledFont, size: CGFloat) -> UIFont {
        let name = style.isPlain ? FontTable.systemName(weight: CGFloat(style.form.weight)) + (style.form.isItalic ? "Italic" : "")
            : FontTable.phoneFileName(of: CTFontCopyPostScriptName(style.coreTextFont(size: size)) as String)
        let font = make(name: name, size: size)
        font.record.style = style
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
    /// The text style's font it is, if it is one.
    var style: StyledFont?
    var textStyle: DynamicTextStyle? { style?.form.style }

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
        let found = style?.coreTextFont(size: size) ?? FontTable.coreTextFont(name: name, size: size)
        let made = CoreTextBridge.font(CoreTextBridge.held(found, by: "_coreTextFont"))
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

/// A text style's font: its form, the text size it was made for, and what a descriptor adds to it.
struct StyledFont: @unchecked Sendable {
    var form: TextStyleForm
    var category = ContentSizeCategory.large
    /// Traits beside the form's: a design, a weight.
    var traits: [String: Any] = [:]
    /// Other attributes, such as settings of the typeface's features.
    var others: [UIFontDescriptor.AttributeName: Any] = [:]

    /// Whether nothing is added to the form, and it has the usual width.
    var isPlain: Bool { traits.isEmpty && others.isEmpty && !form.isNarrow }

    /// The Core Text font: the system's in the form's weight, width and slant.
    func coreTextFont(size: CGFloat) -> CTFont {
        let weight = (traits[kCTFontWeightTrait as String] as? NSNumber)?.doubleValue ?? form.weight
        let design = (traits["NSCTFontUIFontDesignTrait"] as? String).map(SystemFontForm.Design.init(trait:))
        var font: CTFont
        if form.isItalic, design != .rounded {
            font = SystemFonts.italic(size: size, weight: CGFloat(weight), design: design ?? .text)
        } else if form.isNarrow {
            font = CTFontCreateWithName(SystemFontForm(.narrow, weight: .init(value: weight)).faceName as CFString, size, nil)
        } else {
            font = SystemFonts.font(size: size, weight: CGFloat(form.weight))
            if !traits.isEmpty {
                var wanted = traits
                wanted[kCTFontWeightTrait as String] = weight
                font = CTFontCreateCopyWithAttributes(font, size, nil, CTFontDescriptorCreateWithAttributes([kCTFontTraitsAttribute: wanted] as CFDictionary))
            }
        }
        guard !others.isEmpty else { return font }
        return CTFontCreateCopyWithAttributes(font, size, nil, CTFontDescriptorCreateWithAttributes(UIFontDescriptor.plain(others) as CFDictionary))
    }
}

/// The names of the system font's weights and slants: `.SFUI-Regular`, `.SFUI-BoldItalic` and so on.
enum FontTable {
    static let weights: [(limit: CGFloat, word: String)] = [
        (-0.7, "Ultralight"), (-0.5, "Thin"), (-0.2, "Light"), (0.115, "Regular"),
        (0.265, "Medium"), (0.35, "Semibold"), (0.48, "Bold"), (0.59, "Heavy"),
    ]

    static func word(for weight: CGFloat) -> String {
        weights.first { weight < $0.limit }?.word ?? "Black"
    }

    /// The name a phone gives the system font's file where a Mac says `.SFNS`.
    static func phoneName(of name: String) -> String { name.hasPrefix(".SFNS-") ? ".SFUI-" + name.dropFirst(6) : name }

    /// The name of the file's font for a text style's one in a design, where Core Text answers the system font's face.
    static func phoneFileName(of name: String) -> String {
        for (face, file) in [(".AppleSystemUIFontRounded-", ".SFUIRounded-"), (".AppleSystemUIFontMonospaced-", ".SFUIMono-")] where name.hasPrefix(face) {
            return file + name.dropFirst(face.count)
        }
        return phoneName(of: name)
    }

    static func systemName(weight: CGFloat) -> String { ".SFUI-" + word(for: weight) }

    /// What Core Text calls a weight, as its weight trait.
    private static let values: [String: CGFloat] = ["Ultralight": -0.8, "Thin": -0.6, "Light": -0.4, "Regular": 0, "Medium": 0.23,
                                                    "Semibold": 0.3, "Bold": 0.4, "Heavy": 0.56, "Black": 0.62]

    /// The weight each name's word stands for.
    static func weight(of word: String) -> CGFloat { values[word] ?? 0 }

    /// The name of the system font that an archive names, in the forms the system has used: `.SFUI-Bold`,
    /// `.SFNS-Bold`, `.SFNSMono-Bold` and `.AppleSystemUIFont`; nil for any other name.
    static func systemFace(of name: String) -> String? {
        if name.hasPrefix(".SFUI-") || name.hasPrefix(".SFNS-") {
            let word = String(name.dropFirst(6)), upright = word.hasSuffix("Italic") ? String(word.dropLast(6)) : word
            return values[upright] == nil ? nil : ".SFUI-" + word
        }
        if name.hasPrefix(".SFNSMono-") { return SystemFonts.monospacedPrefix + name.dropFirst(10) }
        return name.hasPrefix(".AppleSystemUIFont") ? name : nil
    }

    /// The Core Text font of a system font's name, or of any other.
    static func coreTextFont(name: String, size: CGFloat) -> CTFont {
        guard name.hasPrefix(".SFUI-") else { return CTFontCreateWithName(name as CFString, size, nil) }
        var word = String(name.dropFirst(6))
        let italic = word.hasSuffix("Italic")
        if italic { word = String(word.dropLast(6)) }
        let weight = weight(of: word)
        return italic ? SystemFonts.italic(size: size, weight: weight) : SystemFonts.font(size: size, weight: weight)
    }
}

/// Core Text's fonts for the system font's weights, widths and kinds.
enum SystemFonts {
    static let monospacedPrefix = ".AppleSystemUIFontMonospaced-"

    static func font(_ type: CTFontUIFontType, size: CGFloat) -> CTFont {
        CTFontCreateUIFontForLanguage(type, size, nil) ?? CTFontCreateWithName("Helvetica" as CFString, size, nil)
    }

    /// The system font in a weight and a width, both on Core Text's scale of -1 to 1 where 0 is the usual.
    static func font(size: CGFloat, weight: CGFloat, width: CGFloat = 0) -> CTFont {
        let font = self.font(.system, size: size)
        var traits: [CFString: Any] = [:]
        if weight != 0 { traits[kCTFontWeightTrait] = weight }
        if width != 0 { traits[kCTFontWidthTrait] = width }
        guard !traits.isEmpty else { return font }
        return CTFontCreateCopyWithAttributes(font, size, nil, CTFontDescriptorCreateWithAttributes([kCTFontTraitsAttribute: traits] as CFDictionary))
    }

    /// The slanted system font in a weight and a design that has one.
    static func italic(size: CGFloat, weight: CGFloat, design: SystemFontForm.Design = .text) -> CTFont {
        CTFontCreateWithName(SystemFontForm(design, weight: .init(value: Double(weight)), isItalic: true).faceName as CFString, size, nil)
    }

    /// The fixed-width system font, which has the weights from light to heavy.
    static func monospaced(size: CGFloat, weight: CGFloat) -> CTFont {
        let word = FontTable.word(for: min(max(weight, -0.4), 0.56))
        return CTFontCreateWithName((monospacedPrefix + word) as CFString, size, nil)
    }

    /// A font with digits that are all as wide as each other: the first choice of Apple's feature 6, number spacing.
    static func withEvenDigits(_ font: CTFont) -> CTFont {
        let setting: [CFString: Any] = [kCTFontFeatureTypeIdentifierKey: 6, kCTFontFeatureSelectorIdentifierKey: 0]
        let descriptor = CTFontDescriptorCreateWithAttributes([kCTFontFeatureSettingsAttribute: [setting]] as CFDictionary)
        return CTFontCreateCopyWithAttributes(font, CTFontGetSize(font), nil, descriptor)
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

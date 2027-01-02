import Foundation
import CoreGraphics
import CoreText
import UIKitPrivate

// Font descriptors: a dictionary of attributes, and the font it resolves to.
// The attribute names are the ones Core Text uses for the same things
// ("NSFontNameAttribute", "NSFontFamilyAttribute", "NSFontFaceAttribute",
// "NSFontSizeAttribute"), so a descriptor's attributes go to Core Text as
// they are, and it finds the fonts they describe. The system's font is described
// by a usage ("CTFontRegularUsage", "CTFontEmphasizedUsage" and so on) and a
// text style's font by the style's name. The attributes each kind of font
// gives were read from the system's fonts on Mac Catalyst 27.0 and are
// pinned by TextTests.

private enum Key {
    static let name = "NSFontNameAttribute"
    static let family = "NSFontFamilyAttribute"
    static let size = "NSFontSizeAttribute"
    static let matrix = "NSFontMatrixAttribute"
    static let usage = "NSCTFontUIUsageAttribute"
    static let traits = "NSCTFontTraitsAttribute"
    static let sizeCategory = "NSCTFontSizeCategoryAttribute"
    static let design = "NSCTFontUIFontDesignTrait"
    static let symbolic = "NSCTFontSymbolicTrait"
}

/// The text size a trait collection asks for, large when it names none.
enum ContentSizes {
    static func category(of traits: NSObject?) -> ContentSizeCategory {
        guard let traits, traits.responds(to: NSSelectorFromString("preferredContentSizeCategory")),
              let name = traits.value(forKey: "preferredContentSizeCategory") as? String else { return .large }
        return ContentSizeCategory(rawValue: name) ?? .large
    }
}

/// What a font's attributes are called, and what a text style's are.
enum FontDescriptions {
    /// The attribute that says what the system's font is used for.
    static let usage = Key.usage

    /// The attributes that describe a text style's font.
    static func attributes(of font: StyledFont, size: CGFloat) -> [UIFontDescriptor.AttributeName: Any] {
        var attributes = font.others
        attributes[.init(rawValue: Key.size)] = NSNumber(value: Double(size))
        attributes[.init(rawValue: Key.usage)] = font.form.usage
        attributes[.init(rawValue: Key.sizeCategory)] = NSNumber(value: font.category.index)
        var traits = font.traits
        if font.form.isItalicByTrait { traits[Key.symbolic] = NSNumber(value: TextStyleForm.italic) }
        if !traits.isEmpty { attributes[.init(rawValue: Key.traits)] = traits as NSDictionary }
        return attributes
    }
}

/// A descriptor's attributes, in an object of their own.
///
/// Descriptors may be shared between threads. The values are written only while
/// the descriptor that owns them is being made, and never after.
final class DescriptorValues: @unchecked Sendable {
    var attributes: [UIFontDescriptor.AttributeName: Any] = [:]
    /// The Core Text descriptor it was made of, if it was.
    var coreText: CTFontDescriptor?
}

@objc @implementation
extension UIFontDescriptor {
    @nonobjc final let values = DescriptorValues()
    @nonobjc private final var descriptor: DescriptorValues { values }

    /// A descriptor with no attributes.
    @objc override init() { super.init() }

    /// A descriptor with the attributes.
    @objc(initWithFontAttributes:) init(fontAttributes attributes: [UIFontDescriptor.AttributeName: Any]) {
        super.init()
        descriptor.attributes = attributes.mapValues(Self.plainValue)
    }

    /// Reads the attributes.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        let classes: [AnyClass] = [NSDictionary.self, NSString.self, NSNumber.self, NSArray.self, NSValue.self]
        if let stored = coder.decodeObject(of: classes, forKey: "UIFontDescriptorAttributes") as? [String: Any] {
            descriptor.attributes = Dictionary(uniqueKeysWithValues: stored.map { (UIFontDescriptor.AttributeName(rawValue: $0.key), $0.value) })
        }
    }

    /// Descriptors archive securely.
    @objc class var supportsSecureCoding: Bool { true }

    /// Writes the attributes.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(Dictionary(uniqueKeysWithValues: descriptor.attributes.map { ($0.key.rawValue, $0.value) }) as NSDictionary,
                     forKey: "UIFontDescriptorAttributes")
    }

    /// The text style's descriptor: its face, usage, size category and size.
    /// QUIRK: these four attributes, the category as its place from extra small (0); observed on Mac Catalyst 27.0, pinned
    /// by TextTests.
    @objc(preferredFontDescriptorWithTextStyle:) class func preferredFontDescriptor(withTextStyle style: UIFont.TextStyle) -> UIFontDescriptor {
        preferredFontDescriptor(withTextStyle: style, compatibleWith: nil)
    }

    @objc(preferredFontDescriptorWithTextStyle:compatibleWithTraitCollection:)
    class func preferredFontDescriptor(withTextStyle style: UIFont.TextStyle, compatibleWith traitCollection: UITraitCollection?) -> UIFontDescriptor {
        let textStyle = DynamicTextStyle(rawValue: style.rawValue) ?? .body
        let category = ContentSizes.category(of: traitCollection)
        return UIFontDescriptor(fontAttributes: [
            .init(rawValue: Key.sizeCategory): NSNumber(value: category.index),
            .init(rawValue: Key.usage): textStyle.rawValue,
            .init(rawValue: Key.name): textStyle.faceName,
            .init(rawValue: Key.size): NSNumber(value: textStyle.pointSize(in: category)),
        ])
    }

    @objc var fontAttributes: [UIFontDescriptor.AttributeName: Any] { descriptor.attributes }

    /// The size attribute, 0 without one.
    @objc var pointSize: CGFloat {
        (descriptor.attributes[.init(rawValue: Key.size)] as? NSNumber).map { CGFloat($0.doubleValue) } ?? 0
    }

    /// The name of the font the attributes resolve to, or the one they give where it does not begin with a dot.
    @objc var postscriptName: String {
        if let name = descriptor.attributes[.init(rawValue: Key.name)] as? String, !name.hasPrefix(".") { return name }
        return resolved.fontName
    }

    /// The matrix attribute, the identity without one.
    @objc var matrix: CGAffineTransform {
        guard let value = descriptor.attributes[.init(rawValue: Key.matrix)] as? NSValue else { return .identity }
        var transform = CGAffineTransform.identity
        value.getValue(&transform, size: MemoryLayout<CGAffineTransform>.size)
        return transform
    }

    /// The traits of the resolved font.
    @objc var symbolicTraits: UIFontDescriptor.SymbolicTraits {
        let spacing = styledFont?.form.spacing
        return UIFontDescriptor.SymbolicTraits(rawValue: CTFontGetSymbolicTraits(coreTextFont(size: 12)).rawValue | (spacing == .close ? TextStyleForm.close : spacing == .loose ? TextStyleForm.loose : 0))
    }

    /// An attribute; one the attributes lack, such as the family or the traits, is the resolved font's.
    @objc(objectForKey:) func object(forKey anAttribute: UIFontDescriptor.AttributeName) -> Any? {
        if let value = descriptor.attributes[anAttribute] { return value }
        if anAttribute.rawValue == Key.name { return postscriptName }
        return CTFontDescriptorCopyAttribute(CoreTextBridge.descriptor(_coreTextFontDescriptor), anAttribute.rawValue as CFString)
    }

    /// The installed fonts that match the attributes Core Text knows.
    @objc(matchingFontDescriptorsWithMandatoryKeys:) func matchingFontDescriptors(withMandatoryKeys mandatoryKeys: Set<UIFontDescriptor.AttributeName>?) -> [UIFontDescriptor] {
        let keys = mandatoryKeys.map { Set($0.map(\.rawValue)) as CFSet }
        let found = CTFontDescriptorCreateMatchingFontDescriptors(CoreTextBridge.descriptor(_coreTextFontDescriptor), keys) as? [CTFontDescriptor]
        return (found ?? []).map { .bridged($0) }
    }

    @objc(fontDescriptorByAddingAttributes:) func addingAttributes(_ attributes: [UIFontDescriptor.AttributeName: Any]) -> UIFontDescriptor {
        // Core Text's descriptor knows where its font is, which a copy keeps while it names the same font.
        if let own = values.coreText {
            let more = CTFontDescriptorCopyAttributes(CoreTextBridge.descriptor(UIFontDescriptor(fontAttributes: attributes)._coreTextFontDescriptor))
            return .bridged(CTFontDescriptorCreateCopyWithAttributes(own, more))
        }
        return UIFontDescriptor(fontAttributes: descriptor.attributes.merging(attributes) { $1 })
    }

    @objc(fontDescriptorWithSize:) func withSize(_ newPointSize: CGFloat) -> UIFontDescriptor {
        addingAttributes([.init(rawValue: Key.size): NSNumber(value: Double(newPointSize))])
    }

    @objc(fontDescriptorWithMatrix:) func withMatrix(_ matrix: CGAffineTransform) -> UIFontDescriptor {
        addingAttributes([.init(rawValue: Key.matrix): Self.boxed(matrix)])
    }

    /// QUIRK: a face or a family replaces the name; observed on Mac Catalyst 27.0, pinned by TextTests.
    @objc(fontDescriptorWithFace:) func withFace(_ newFace: String) -> UIFontDescriptor {
        var attributes = descriptor.attributes
        attributes[.init(rawValue: Key.name)] = nil
        attributes[.init(rawValue: "NSFontFaceAttribute")] = newFace
        return UIFontDescriptor(fontAttributes: attributes)
    }

    @objc(fontDescriptorWithFamily:) func withFamily(_ newFamily: String) -> UIFontDescriptor {
        var attributes = descriptor.attributes
        attributes[.init(rawValue: Key.name)] = nil
        attributes[.init(rawValue: Key.family)] = newFamily
        return UIFontDescriptor(fontAttributes: attributes)
    }

    /// The font with the traits and without the others of the bold, italic, narrow, wide, monospaced and leading ones;
    /// nil where there is none that is as narrow or wide.
    /// QUIRK: a named font without a bold or an italic form keeps its name, and a system font's forms are named
    /// .AppleSystemUIFontEmphasized, .AppleSystemUIFaceItalicBody and so on, with the matching usage; observed for all
    /// weights, designs and text styles on Mac Catalyst 27.0, pinned by TextTests and runFontFormTests.
    @objc(fontDescriptorWithSymbolicTraits:) func withSymbolicTraits(_ symbolicTraits: UIFontDescriptor.SymbolicTraits) -> UIFontDescriptor? {
        let chosen = CTFontSymbolicTraits(rawValue: 0x1_8463)
        let value = CTFontSymbolicTraits(rawValue: symbolicTraits.rawValue).intersection(chosen)
        let style = styledFont
        // Core Text is not asked for the system font's forms: the system's own needs to know UIKit's text styles for them,
        // and loads UIKit to ask.
        var form = (CTFontCopyAttribute(coreTextFont(size: 12), FontDescriptions.usage as CFString) as? String).flatMap(SystemFontForm.init(usage:))
        if var font = style {
            guard value.contains(.traitMonoSpace) else {
                font.form = TextStyleForm(font.form.style, traits: value.rawValue)
                var attributes = FontDescriptions.attributes(of: font, size: pointSize)
                attributes[.init(rawValue: Key.name)] = font.form.faceName
                return UIFontDescriptor(fontAttributes: attributes)
            }
            form = SystemFontForm(weight: font.form.style.weight > 0 ? .medium : .regular)
        }
        if let form {
            guard let changed = form.with(traits: value.rawValue) else { return nil }
            var attributes = descriptor.attributes
            for key in [Key.family, "NSFontFaceAttribute", Key.sizeCategory, Key.traits] { attributes[.init(rawValue: key)] = nil }
            attributes[.init(rawValue: Key.name)] = changed.faceName
            attributes[.init(rawValue: Key.usage)] = changed.usage
            attributes[.init(rawValue: Key.size)] = NSNumber(value: Double(pointSize))
            if changed.isItalicByTrait { attributes[.init(rawValue: Key.traits)] = [Key.symbolic: NSNumber(value: 1)] as NSDictionary }
            return UIFontDescriptor(fontAttributes: attributes)
        }
        return CTFontDescriptorCreateCopyWithSymbolicTraits(CoreTextBridge.descriptor(_coreTextFontDescriptor), value, chosen).map { .bridged($0) }
    }

    /// The system font in a design: the default, rounded, serif or monospaced one; nil for any other font.
    /// QUIRK: the design goes in the traits, beside those the descriptor has, or the weight, width and slant of its font;
    /// the usage is dropped, but a text style's, and the size kept; a named font has no designs. Observed on Mac Catalyst
    /// 27.0, pinned by TextTests and runFontFormTests.
    @objc(fontDescriptorWithDesign:) func withDesign(_ design: UIFontDescriptor.SystemDesign) -> UIFontDescriptor? {
        let font = coreTextFont(size: 12)
        guard (CTFontCopyFamilyName(font) as String).hasPrefix(".AppleSystemUIFont") else { return nil }
        var attributes = descriptor.attributes
        let isStyle = styledFont != nil
        attributes[.init(rawValue: Key.name)] = nil
        if !isStyle { attributes[.init(rawValue: Key.usage)] = nil }
        var traits = attributes[.init(rawValue: Key.traits)] as? [String: Any] ?? (isStyle ? [:] : CTFontCopyTraits(font) as? [String: Any] ?? [:])
        traits[Key.design] = design.rawValue
        attributes[.init(rawValue: Key.traits)] = traits as NSDictionary
        return UIFontDescriptor(fontAttributes: attributes)
    }

    /// Equal when the attributes are.
    @objc(isEqual:) public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? UIFontDescriptor else { return false }
        return other === self || (Self.plain(descriptor.attributes) as NSDictionary).isEqual(to: Self.plain(other.descriptor.attributes))
    }

    @objc public override var hash: Int { descriptor.attributes.count }

    /// A descriptor never changes, so a copy is itself.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }

    /// The attributes as a dictionary prints them.
    ///
    /// QUIRK: the class is named as Core Text's descriptor; observed on Mac Catalyst 27.0, pinned by
    /// runTextObjectDescriptionTests.
    @objc public override var description: String {
        String(format: "NSCTFontDescriptor <0x%lx> = ", unsafeBitCast(self, to: Int.self)) + (Self.plain(descriptor.attributes) as NSDictionary).description
    }
}

extension UIFontDescriptor {
    /// The Core Text font the attributes describe; without a size it is the descriptor's, or 12 points.
    @nonobjc func coreTextFont(size: CGFloat) -> CTFont {
        let wanted = size > 0 ? size : pointSize > 0 ? pointSize : 12
        if let styled = styledFont { return styled.coreTextFont(size: wanted) }
        if let system = systemFontWithTraits(size: wanted) { return system }
        return CTFontCreateWithFontDescriptor(CoreTextBridge.descriptor(_coreTextFontDescriptor), size, nil)
    }

    /// The system font that the attributes describe by a use or a design, with symbolic traits; nil for any other, which
    /// Core Text finds. (The system's Core Text has to know UIKit's text styles for these, and loads UIKit to ask.)
    /// QUIRK: a narrow font made italic by a trait has the usual width and is upright, and a rounded one is upright;
    /// observed on Mac Catalyst 27.0, pinned by runFontFormTests.
    @nonobjc func systemFontWithTraits(size: CGFloat) -> CTFont? {
        guard var traits = values.attributes[.init(rawValue: Key.traits)] as? [String: Any],
              let symbolic = (traits.removeValue(forKey: Key.symbolic) as? NSNumber)?.uint32Value else { return nil }
        let given = traits.removeValue(forKey: Key.design) as? String
        var form: SystemFontForm
        if let usage = values.attributes[.init(rawValue: Key.usage)] as? String {
            guard let known = SystemFontForm(usage: usage) else { return nil }
            form = known
        } else {
            guard let given else { return nil }
            let weight = (traits.removeValue(forKey: kCTFontWeightTrait as String) as? NSNumber)?.doubleValue ?? (symbolic & 2 != 0 ? 0.4 : 0)
            form = SystemFontForm(.init(trait: given), weight: .init(value: weight))
        }
        if symbolic & 1 != 0 {
            if form.design == .narrow {
                form = SystemFontForm(weight: form.weight == .bold ? .regular : form.weight)
            } else if form.design != .rounded {
                form.isItalic = true
            }
        }
        let font = CTFontCreateWithName(form.faceName as CFString, size, nil)
        traits[kCTFontSlantTrait as String] = nil
        if (traits[kCTFontWidthTrait as String] as? NSNumber)?.doubleValue == 0 { traits[kCTFontWidthTrait as String] = nil }
        var others = Self.plain(values.attributes)
        for key in [Key.name, Key.usage, Key.size, Key.traits, Key.family, "NSFontFaceAttribute"] { others[key] = nil }
        if !traits.isEmpty { others[Key.traits] = traits }
        return others.isEmpty ? font : CTFontCreateCopyWithAttributes(font, size, nil, CTFontDescriptorCreateWithAttributes(others as CFDictionary))
    }

    /// The font the attributes describe.
    @nonobjc private var resolved: UIFont { UIFont(descriptor: self, size: 0) }

    /// Whether the attributes name a font, or a family or a use of one.
    @nonobjc var namesFont: Bool { [Key.name, Key.family, Key.usage].contains { values.attributes[.init(rawValue: $0)] != nil } }

    /// The text style's font that the attributes describe, by its use or the name of its face; nil for any other font.
    /// QUIRK: a face or a family beside a text style changes nothing, while traits such as a weight do and the line stays
    /// the style's; observed on Mac Catalyst 27.0, pinned by runFontFormTests.
    @nonobjc var styledFont: StyledFont? {
        var others = values.attributes
        func take(_ key: String) -> Any? { others.removeValue(forKey: .init(rawValue: key)) }
        let usage = take(Key.usage) as? String, name = take(Key.name) as? String, index = (take(Key.sizeCategory) as? NSNumber)?.intValue
        guard let called = usage ?? name else { return nil }
        var traits = take(Key.traits) as? [String: Any] ?? [:]
        let symbolic = (traits.removeValue(forKey: Key.symbolic) as? NSNumber)?.uint32Value ?? 0
        guard let form = TextStyleForm(named: called, italicTrait: symbolic & TextStyleForm.italic != 0) else { return nil }
        if traits[Key.design] as? String == UIFontDescriptor.SystemDesign.default.rawValue { traits[Key.design] = nil }
        for key in [Key.size, Key.family, "NSFontFaceAttribute"] { _ = take(key) }
        let category = index.flatMap { ContentSizeCategory.ordered.indices.contains($0) ? ContentSizeCategory.ordered[$0] : nil } ?? .large
        return StyledFont(form: form, category: category, traits: traits, others: others)
    }

    /// A value as Foundation has it, so that Swift's names of traits and its weights are strings and numbers.
    @nonobjc private static func plainValue(_ value: Any) -> Any { value as AnyObject }

    @nonobjc static func plain(_ attributes: [UIFontDescriptor.AttributeName: Any]) -> [String: Any] {
        Dictionary(uniqueKeysWithValues: attributes.map { ($0.key.rawValue, $0.value) })
    }

    @nonobjc static func boxed(_ matrix: CGAffineTransform) -> NSValue {
        var value = matrix
        return NSValue(bytes: &value, objCType: "{CGAffineTransform=dddddd}")
    }
}

import Foundation
import CoreGraphics
import CoreText
import UIKitPrivate

// Font descriptors: a dictionary of attributes, and the font it resolves to.
// The attribute names are the ones Core Text uses for the same things
// ("NSFontNameAttribute", "NSFontFamilyAttribute", "NSFontFaceAttribute",
// "NSFontSizeAttribute"), so a descriptor's attributes go to Core Text as
// they are when installed fonts are matched. The system's font is described
// by a usage ("CTFontRegularUsage", "CTFontEmphasizedUsage" and so on) and a
// text style's font by the style's name. The attributes each kind of font
// gives were read from the system's fonts on Mac Catalyst 27.0 and are
// pinned by TextTests.

private enum Key {
    static let name = "NSFontNameAttribute"
    static let family = "NSFontFamilyAttribute"
    static let face = "NSFontFaceAttribute"
    static let size = "NSFontSizeAttribute"
    static let matrix = "NSFontMatrixAttribute"
    static let usage = "NSCTFontUIUsageAttribute"
    static let traits = "NSCTFontTraitsAttribute"
    static let sizeCategory = "NSCTFontSizeCategoryAttribute"
    static let symbolic = "NSCTFontSymbolicTrait"
    static let weight = "NSCTFontWeightTrait"
    static let design = "NSCTFontUIFontDesignTrait"
}

/// The text size a trait collection asks for, large when it names none.
enum ContentSizes {
    static func category(of traits: NSObject?) -> ContentSizeCategory {
        guard let traits, traits.responds(to: NSSelectorFromString("preferredContentSizeCategory")),
              let name = traits.value(forKey: "preferredContentSizeCategory") as? String else { return .large }
        return ContentSizeCategory(rawValue: name) ?? .large
    }
}

/// Turning attributes into a font, and a font into attributes.
enum FontDescriptions {
    /// The usages of the system font in each weight, by the weight's word.
    /// QUIRK: regular, bold and light system fonts describe themselves as CTFontRegularUsage, CTFontEmphasizedUsage and
    /// CTFontLightUsage, and the italic one as CTFontObliqueUsage with the italic trait; observed on Mac Catalyst 27.0,
    /// pinned by TextTests.
    static let usages: [String: String] = [
        "Ultralight": "CTFontUltraLightUsage", "Thin": "CTFontThinUsage", "Light": "CTFontLightUsage", "Regular": "CTFontRegularUsage",
        "Medium": "CTFontMediumUsage", "Semibold": "CTFontDemiUsage", "Bold": "CTFontEmphasizedUsage", "Heavy": "CTFontHeavyUsage",
        "Black": "CTFontBlackUsage",
    ]

    static let weights: [String: CGFloat] = [
        "Ultralight": -0.8, "Thin": -0.6, "Light": -0.4, "Regular": 0, "Medium": 0.23, "Semibold": 0.3, "Bold": 0.4, "Heavy": 0.56, "Black": 0.62,
    ]

    /// The weight word and slant of a system font's name, or nil for another font.
    static func systemParts(of name: String) -> (word: String, italic: Bool)? {
        guard name.hasPrefix(".SFUI-") else { return nil }
        var word = String(name.dropFirst(6))
        let italic = word.hasSuffix("Italic")
        if italic { word = String(word.dropLast(6)) }
        return (word, italic)
    }

    /// The attributes that describe a font.
    static func attributes(name: String, size: CGFloat, textStyle: DynamicTextStyle?, category: ContentSizeCategory) -> [UIFontDescriptor.AttributeName: Any] {
        var made: [String: Any] = [Key.size: NSNumber(value: Double(size))]
        if let textStyle {
            made[Key.usage] = textStyle.rawValue
            made[Key.sizeCategory] = NSNumber(value: category.index)
        } else if let parts = systemParts(of: name) {
            made[Key.usage] = parts.italic ? "CTFontObliqueUsage" : usages[parts.word] ?? "CTFontRegularUsage"
            if parts.italic { made[Key.traits] = [Key.symbolic: NSNumber(value: UInt32(1))] as NSDictionary }
        } else if name.hasPrefix(".SFNSMono-") {
            made[Key.usage] = "CTFontSystemUIMonospaced" + name.dropFirst(10)
        } else {
            made[Key.name] = name
        }
        return Dictionary(uniqueKeysWithValues: made.map { (UIFontDescriptor.AttributeName(rawValue: $0.key), $0.value) })
    }

    /// The font name and text style attributes resolve to.
    static func resolve(_ attributes: [UIFontDescriptor.AttributeName: Any]) -> (name: String, textStyle: DynamicTextStyle?) {
        let get = { (key: String) in attributes[UIFontDescriptor.AttributeName(rawValue: key)] }
        let traits = get(Key.traits) as? [String: Any]
        let symbolic = (traits?[Key.symbolic] as? NSNumber)?.uint32Value ?? 0
        if let usage = get(Key.usage) as? String {
            if let style = DynamicTextStyle(rawValue: usage) {
                let bold = symbolic & 2 != 0
                return (FontTable.systemName(weight: CGFloat(bold ? style.emphasizedWeight : style.weight), italic: symbolic & 1 != 0), style)
            }
            if usage.hasPrefix("UICTFontTextStyleEmphasized"), let style = DynamicTextStyle(rawValue: "UICTFontTextStyle" + usage.dropFirst(27)) {
                return (FontTable.systemName(weight: CGFloat(style.emphasizedWeight)), style)
            }
            if usage == "CTFontObliqueUsage" { return (FontTable.systemName(weight: 0, italic: true), nil) }
            if usage.hasPrefix("CTFontSystemUIMonospaced") { return (".SFNSMono-" + usage.dropFirst(24), nil) }
            if let word = usages.first(where: { $0.value == usage })?.key {
                return (FontTable.systemName(weight: weights[word] ?? 0, italic: symbolic & 1 != 0), nil)
            }
        }
        if let name = get(Key.name) as? String {
            switch name {
            case ".AppleSystemUIFont": return (FontTable.systemName(weight: 0), nil)
            case ".AppleSystemUIFontEmphasized": return (FontTable.systemName(weight: 0.4), nil)
            case ".AppleSystemUIFontItalic": return (FontTable.systemName(weight: 0, italic: true), nil)
            default: break
            }
            if let style = DynamicTextStyle.allCases.first(where: { $0.faceName == name }) { return (FontTable.systemName(weight: CGFloat(style.weight)), style) }
            if FontTable.knows(name) || systemParts(of: name) != nil || installed(name) { return (name, nil) }
            return ("Helvetica", nil)
        }
        if get(Key.family) != nil || get(Key.face) != nil {
            var query: [String: Any] = [:]
            for key in [Key.family, Key.face] { if let value = get(key) { query[key] = value } }
            let descriptor = CTFontDescriptorCreateWithAttributes(query as CFDictionary)
            if let match = CTFontDescriptorCreateMatchingFontDescriptor(descriptor, nil),
               let name = CTFontDescriptorCopyAttribute(match, kCTFontNameAttribute) as? String {
                return (name, nil)
            }
        }
        return ("Helvetica", nil)
    }

    /// Whether Core Text has a font of exactly this name.
    static func installed(_ name: String) -> Bool {
        let font = CTFontCreateWithName(name as CFString, 12, nil)
        return CTFontCopyPostScriptName(font) as String == name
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
        descriptor.attributes = attributes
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

    /// The name of the font the attributes resolve to.
    @objc var postscriptName: String {
        if let name = descriptor.attributes[.init(rawValue: Key.name)] as? String, !name.hasPrefix(".") { return name }
        if let own = values.coreText, let name = CTFontDescriptorCopyAttribute(own, kCTFontNameAttribute) as? String { return name }
        return FontDescriptions.resolve(descriptor.attributes).name
    }

    /// The matrix attribute, the identity without one.
    @objc var matrix: CGAffineTransform {
        guard let value = descriptor.attributes[.init(rawValue: Key.matrix)] as? NSValue else { return .identity }
        var transform = CGAffineTransform.identity
        value.getValue(&transform, size: MemoryLayout<CGAffineTransform>.size)
        return transform
    }

    /// The traits of the resolved font: bold and italic for the system's, Core Text's for others.
    @objc var symbolicTraits: UIFontDescriptor.SymbolicTraits {
        if let own = values.coreText { return UIFontDescriptor.SymbolicTraits(rawValue: CTFontGetSymbolicTraits(CTFontCreateWithFontDescriptor(own, 12, nil)).rawValue) }
        let name = FontDescriptions.resolve(descriptor.attributes).name
        if let parts = FontDescriptions.systemParts(of: name) {
            var bits: UInt32 = parts.italic ? 1 : 0
            if (FontDescriptions.weights[parts.word] ?? 0) >= 0.3 { bits |= 2 }
            return UIFontDescriptor.SymbolicTraits(rawValue: bits)
        }
        if name.hasPrefix(".SFNSMono-") { return .traitMonoSpace }
        return UIFontDescriptor.SymbolicTraits(rawValue: CTFontGetSymbolicTraits(CTFontCreateWithName(name as CFString, 12, nil)).rawValue)
    }

    /// An attribute; a name the attributes lack is the resolved font's.
    @objc(objectForKey:) func object(forKey anAttribute: UIFontDescriptor.AttributeName) -> Any? {
        if let value = descriptor.attributes[anAttribute] { return value }
        if anAttribute.rawValue == Key.name { return postscriptName }
        return nil
    }

    /// The installed fonts that match the attributes Core Text knows.
    @objc(matchingFontDescriptorsWithMandatoryKeys:) func matchingFontDescriptors(withMandatoryKeys mandatoryKeys: Set<UIFontDescriptor.AttributeName>?) -> [UIFontDescriptor] {
        var query: [String: Any] = [:]
        for key in [Key.name, Key.family, Key.face] { if let value = descriptor.attributes[.init(rawValue: key)] { query[key] = value } }
        let keys = mandatoryKeys.map { Set($0.map(\.rawValue)) as CFSet }
        let search = CTFontDescriptorCreateWithAttributes(query as CFDictionary)
        guard let found = CTFontDescriptorCreateMatchingFontDescriptors(search, keys) as? [CTFontDescriptor] else { return [] }
        return found.compactMap { match in
            guard let name = CTFontDescriptorCopyAttribute(match, kCTFontNameAttribute) as? String else { return nil }
            var attributes = descriptor.attributes
            attributes[.init(rawValue: Key.name)] = name
            return UIFontDescriptor(fontAttributes: attributes)
        }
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
        attributes[.init(rawValue: Key.face)] = newFace
        return UIFontDescriptor(fontAttributes: attributes)
    }

    @objc(fontDescriptorWithFamily:) func withFamily(_ newFamily: String) -> UIFontDescriptor {
        var attributes = descriptor.attributes
        attributes[.init(rawValue: Key.name)] = nil
        attributes[.init(rawValue: Key.family)] = newFamily
        return UIFontDescriptor(fontAttributes: attributes)
    }

    /// The system font in the bold or italic form, or the named font Core Text has with the traits.
    /// QUIRK: a named font with no form of the traits keeps its name, and the system font's forms are named
    /// .AppleSystemUIFontEmphasized and .AppleSystemUIFontItalic with the matching usage; observed on Mac Catalyst 27.0,
    /// pinned by TextTests.
    @objc(fontDescriptorWithSymbolicTraits:) func withSymbolicTraits(_ symbolicTraits: UIFontDescriptor.SymbolicTraits) -> UIFontDescriptor? {
        var attributes = descriptor.attributes
        let resolved = FontDescriptions.resolve(attributes)
        let wanted = symbolicTraits.rawValue & 0x3
        if resolved.textStyle != nil || FontDescriptions.systemParts(of: resolved.name) != nil {
            var traits = (attributes[.init(rawValue: Key.traits)] as? [String: Any]) ?? [:]
            if let style = resolved.textStyle, wanted == 2 {
                let suffix = String(style.rawValue.dropFirst("UICTFontTextStyle".count))
                attributes[.init(rawValue: Key.usage)] = "UICTFontTextStyleEmphasized" + suffix
                attributes[.init(rawValue: Key.name)] = ".AppleSystemUIFaceEmphasized" + suffix
                return UIFontDescriptor(fontAttributes: attributes)
            }
            if resolved.textStyle == nil {
                switch wanted {
                case 2: attributes[.init(rawValue: Key.usage)] = "CTFontEmphasizedUsage"; attributes[.init(rawValue: Key.name)] = ".AppleSystemUIFontEmphasized"
                case 1: attributes[.init(rawValue: Key.usage)] = "CTFontObliqueUsage"; attributes[.init(rawValue: Key.name)] = ".AppleSystemUIFontItalic"
                case 0: attributes[.init(rawValue: Key.usage)] = "CTFontRegularUsage"; attributes[.init(rawValue: Key.name)] = ".AppleSystemUIFont"
                default: break
                }
                attributes[.init(rawValue: Key.traits)] = nil
                if wanted == 3 { traits[Key.symbolic] = NSNumber(value: wanted); attributes[.init(rawValue: Key.traits)] = traits as NSDictionary }
                return UIFontDescriptor(fontAttributes: attributes)
            }
            traits[Key.symbolic] = NSNumber(value: wanted)
            attributes[.init(rawValue: Key.traits)] = traits as NSDictionary
            return UIFontDescriptor(fontAttributes: attributes)
        }
        let base = CTFontCreateWithName(resolved.name as CFString, 12, nil)
        let traits = CTFontSymbolicTraits(rawValue: symbolicTraits.rawValue & 0xFFFF)
        if let changed = CTFontCreateCopyWithSymbolicTraits(base, 12, nil, traits, CTFontSymbolicTraits(rawValue: 0x3 | 0x400)) {
            attributes[.init(rawValue: Key.name)] = CTFontCopyPostScriptName(changed) as String
        } else {
            attributes[.init(rawValue: Key.name)] = resolved.name
        }
        attributes[.init(rawValue: Key.family)] = nil
        attributes[.init(rawValue: Key.face)] = nil
        return UIFontDescriptor(fontAttributes: attributes)
    }

    /// The system font in a design: the default, rounded, serif or monospaced one; nil for any other font.
    /// QUIRK: the design goes in the traits with the weight, slant and width at 0 and symbolic bit 0x4000, the usage is
    /// dropped and the size kept; a named font has no designs. Observed on Mac Catalyst 27.0, pinned by TextTests.
    @objc(fontDescriptorWithDesign:) func withDesign(_ design: UIFontDescriptor.SystemDesign) -> UIFontDescriptor? {
        let resolved = FontDescriptions.resolve(descriptor.attributes)
        guard resolved.textStyle != nil || FontDescriptions.systemParts(of: resolved.name) != nil || resolved.name.hasPrefix(".SFNSMono-") else { return nil }
        var attributes: [UIFontDescriptor.AttributeName: Any] = [:]
        if let size = descriptor.attributes[.init(rawValue: Key.size)] { attributes[.init(rawValue: Key.size)] = size }
        attributes[.init(rawValue: Key.traits)] = [
            "NSCTFontProportionTrait": NSNumber(value: 0), "NSCTFontSlantTrait": NSNumber(value: 0), Key.symbolic: NSNumber(value: 0x4000),
            Key.design: design.rawValue, Key.weight: NSNumber(value: 0),
        ] as NSDictionary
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
    @nonobjc static func plain(_ attributes: [UIFontDescriptor.AttributeName: Any]) -> [String: Any] {
        Dictionary(uniqueKeysWithValues: attributes.map { ($0.key.rawValue, $0.value) })
    }

    @nonobjc static func boxed(_ matrix: CGAffineTransform) -> NSValue {
        var value = matrix
        return NSValue(bytes: &value, objCType: "{CGAffineTransform=dddddd}")
    }
}

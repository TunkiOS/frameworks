import CoreGraphics
internal import CoreTextPrivate
import Foundation

// Functions that the system's Core Text exports and no header declares, for the fonts of user interfaces and the
// languages of text. SwiftUICore, which UIKit loads, is bound to them, so a program needs them here to start. What
// they do was observed by calling them on macOS and Mac Catalyst 27.0, and Tests/InterfaceFontTests.swift, which is
// run over the system's Core Text too, pins it.

/// What a descriptor was made with, as its options tell.
struct InterfaceOptions: OptionSet {
    let rawValue: UInt32

    /// It is of user interfaces, and its font is theirs if it names none and has no traits.
    static let isInterface = InterfaceOptions(rawValue: 0x400)

    // QUIRK: these are what descriptors that the system makes have, beside what a program gives. Observed on macOS and Mac Catalyst 27.0;
    // checkDescriptorOptions pins them.
    /// One of a font of user interfaces, or of a style of text.
    static let made: InterfaceOptions = [isInterface, InterfaceOptions(rawValue: 0x4)]
    /// One of a font that stands in for those.
    static let madePlain = InterfaceOptions(rawValue: 0x14)
    /// One of a font there is already.
    static let copied = InterfaceOptions(rawValue: 0x8000_0000)
    /// One of a font of the system there is already.
    static let copiedSystem: InterfaceOptions = [made, copied, InterfaceOptions(rawValue: 0x8000)]
}

/// A style of text at one of the sizes people choose.
struct InterfaceStyle: Equatable {
    let style: TextStyle, category: Int
    /// A design it was asked in that there isn't, which its fonts still tell.
    var design: String?

    /// The platform whose styles a program has unless it asks for another's.
    #if targetEnvironment(macCatalyst) || !os(macOS)
    static let platform = TextStyle.Platform.phone
    #else
    static let platform = TextStyle.Platform.mac
    #endif

    /// Which of the sizes a program gets by a name.
    // QUIRK: a Mac's text has one size, on Mac Catalyst too, where the sizes of a phone are given only by asking for its platform. Observed on macOS
    // and Mac Catalyst 27.0; checkTextStyles pins it.
    static func category(_ name: String?) -> Int {
        #if targetEnvironment(macCatalyst) || os(macOS)
        TextStyle.usualCategory
        #else
        TextStyle.index(ofCategory: name)
        #endif
    }

    /// The size of its text.
    var size: Double { style.size(at: category) }
    /// How far apart its lines are, as a part of that.
    var lineHeight: Double { style.lineHeight(at: category) / size }

    /// The attributes of a descriptor of it.
    var attributes: [String: Any] { [NativeFontDescriptor.usage: TextStyle.prefix + style.name, "NSCTFontSizeCategoryAttribute": category] }

    /// The attributes of a font of it, with what its role changes.
    func attributes(of role: SystemRole) -> [String: Any] {
        var attributes = attributes, traits: [String: Any] = [:]
        if role.weight != SystemRole(design: nil, weight: style.weight, isItalic: false).weight { traits[kCTFontWeightTrait as String] = role.weight.trait }
        if role.isItalic, !style.isItalic { traits[kCTFontSymbolicTrait as String] = FontTraits.italic }
        if let design = role.design ?? design { traits[NativeFontDescriptor.design] = design }
        if !traits.isEmpty { attributes[kCTFontTraitsAttribute as String] = traits }
        return attributes
    }
}

extension NativeFontDescriptor {
    /// The trait that names a design of the font of user interfaces.
    static let design = "NSCTFontUIFontDesignTrait"
    private var ownTraits: [String: Any]? { self[kCTFontTraitsAttribute] as? [String: Any] }
    private var hasBoldText: Bool { (attributes["CTFontLegibilityWeightAttribute"] as? NSNumber)?.intValue == 1 }

    private var ownSymbolic: UInt32 { (ownTraits?[kCTFontSymbolicTrait as String] as? NSNumber)?.uint32Value ?? 0 }

    /// The style of text its use names: the heavier or slanted one of it where its traits are bold or italic.
    // QUIRK: observed on macOS 27.0.1 with CTFontDescriptorCreateWithTextStyleAndAttributes and the traits of 18 styles;
    // checkTextStyleVariants pins it.
    var textStyle: InterfaceStyle? {
        let platform = (attributes["NSCTFontTextStylePlatformAttribute"] as? NSNumber)?.uint32Value ?? InterfaceStyle.platform
        let bits = ownSymbolic, design = (ownTraits?[NativeFontDescriptor.design] as? String).flatMap { $0 == SystemRole.plainDesign ? nil : $0 }
        return (attributes[NativeFontDescriptor.usage] as? String).flatMap { TextStyle($0, platform: platform) }.map {
            let style = $0.with(isEmphasized: $0.isEmphasized || bits & FontTraits.bold != 0, isItalic: $0.isItalic || bits & FontTraits.italic != 0)
            return InterfaceStyle(style: style, category: (attributes["NSCTFontSizeCategoryAttribute"] as? NSNumber)?.intValue ?? TextStyle.usualCategory, design: design)
        }
    }

    /// The font of user interfaces that a style of text, a design or a wish for bold text makes of it, with its weight; nil without any of those.
    var styled: (role: SystemRole, weight: Double)? {
        let style = textStyle, design = ownTraits?[NativeFontDescriptor.design] as? String, isNamed = attributes[kCTFontNameAttribute as String] != nil
        let used = style == nil ? usedRole : nil
        guard style != nil || used != nil && (design != nil || hasBoldText) || design != nil && !isNamed else { return nil }
        let symbolic = ownSymbolic, isBold = style == nil && design != nil && symbolic & FontTraits.bold != 0
        let given = weight ?? style?.style.weight ?? (isBold ? SystemWeight.bold.trait : nil) ?? used?.weight.trait ?? 0, trait = hasBoldText ? SystemWeight.bolder(than: given) : given
        return (SystemRole(design: design ?? used?.design, weight: trait, isItalic: symbolic & FontTraits.italic != 0 || style?.style.isItalic == true || used?.isItalic == true), trait)
    }

    /// The font of those.
    func styledFont(_ styled: (role: SystemRole, weight: Double), size: Double) -> SizedFont? {
        guard let plain = SizedFont(system: styled.role, size: size, width: width ?? 0) else { return nil }
        var font = plain.weighing(styled.weight) ?? plain
        font.lineHeight = textStyle?.lineHeight
        return font
    }

    /// The name of a font there isn't.
    fileprivate var isUnknown: Bool {
        guard location == nil, systemRole == nil, let name = self[kCTFontNameAttribute] as? String else { return false }
        return FontCatalog.shared.typeface(named: name) == nil && FontCatalog.shared.matches(FontRequest(name: name)).isEmpty
    }
}

// MARK: Descriptors

/// Makes a descriptor of a font of user interfaces, with its own size where none is given.
@c(CTFontDescriptorCreateForUIType)
public func createInterfaceDescriptor(_ type: UInt32, _ size: CGFloat, _ language: OpaquePointer?) -> OpaquePointer? {
    guard let reference = createInterfaceFont(type, size, language) else { return nil }
    defer { Unmanaged<AnyObject>.fromOpaque(UnsafeRawPointer(reference)).release() }
    guard let font = NativeFont.of(reference) else { return nil }
    return retained(NativeFontDescriptor(font.descriptor.attributes, options: type < 2 ? .madePlain : .made))
}

/// Makes a descriptor of attributes, which says of itself what the options say.
@c(CTFontDescriptorCreateWithAttributesAndOptions)
public func createDescriptor(_ attributes: OpaquePointer?, _ options: UInt32) -> OpaquePointer? {
    retained((object(attributes, as: NSDictionary.self) as? [String: Any]).map { NativeFontDescriptor($0, options: InterfaceOptions(rawValue: options)) })
}

/// Makes a descriptor of a style of text at one of the sizes people choose, with more attributes. For a style there isn't, it is of the
/// font that stands in for others.
@c(CTFontDescriptorCreateWithTextStyleAndAttributes)
public func createDescriptor(style: OpaquePointer?, _ category: OpaquePointer?, _ attributes: OpaquePointer?) -> OpaquePointer? {
    let given = object(attributes, as: NSDictionary.self) as? [String: Any]
    // The styles are those of the platform the attributes name, if they name one.
    let platform = (given?["NSCTFontTextStylePlatformAttribute"] as? NSNumber)?.uint32Value ?? InterfaceStyle.platform
    guard let style = string(style).flatMap({ TextStyle($0, platform: platform) }) else { return createInterfaceDescriptor(0, 0, nil) }
    let use = InterfaceStyle(style: style, category: InterfaceStyle.category(string(category)))
    var all = use.attributes
    all[kCTFontNameAttribute as String] = TextStyle.fontPrefix + style.name
    all[kCTFontSizeAttribute as String] = use.size
    if let given {
        all.merge(given) { $1 }
        all["NSCTFontTextStyleTraitsAttribute"] = given[kCTFontTraitsAttribute as String]
    }
    return retained(NativeFontDescriptor(all, options: .made))
}

/// The options a descriptor was made with.
@c(CTFontDescriptorGetOptions)
public func descriptorOptions(_ descriptor: OpaquePointer?) -> UInt32 {
    NativeFontDescriptor.of(descriptor)?.options.rawValue ?? 0
}

/// A descriptor's traits as bits: those it has itself if it has any traits, or its font's.
@c(CTFontDescriptorGetSymbolicTraits)
public func descriptorSymbolicTraits(_ descriptor: OpaquePointer?) -> UInt32 {
    let traits = NativeFontDescriptor.of(descriptor)?.attribute(kCTFontTraitsAttribute as String) as? [String: Any]
    return (traits?[kCTFontSymbolicTrait as String] as? NSNumber)?.uint32Value ?? 0
}

/// The weight of a descriptor's font, as a trait.
@c(CTFontDescriptorGetWeight)
public func descriptorWeight(_ descriptor: OpaquePointer?) -> CGFloat { NativeFontDescriptor.of(descriptor).flatMap { NativeFont($0) }?.font.traits.weight ?? 0 }

/// Whether a descriptor is of a font of user interfaces.
@c(CTFontDescriptorIsSystemUIFont)
public func descriptorIsInterface(_ descriptor: OpaquePointer?) -> Bool {
    guard let descriptor = NativeFontDescriptor.of(descriptor) else { return false }
    return descriptor.options.contains(.isInterface) || descriptor.systemRole != nil
}

/// Whether a descriptor is of a font that comes with the system.
// QUIRK: a font counts by where it is, so that a copy of one of the system's doesn't. Observed on macOS 27.0; checkSystemFiles pins it.
@c(CTFontDescriptorIsAppleFont)
public func descriptorIsOfSystem(_ descriptor: OpaquePointer?) -> Bool {
    guard let descriptor = NativeFontDescriptor.of(descriptor), !descriptor.isUnknown, let path = descriptor.typeface?.location.path else { return false }
    return path.hasPrefix("/System/") || path == "/Library/Fonts/Arial Unicode.ttf"
}

// MARK: Styles of text

/// The size of a style of text at one of the sizes people choose, on a platform, or with -1 on this one; 0 for a style there isn't. It
/// also gives the weight of the style's font and how far apart its lines are.
@c(CTFontDescriptorGetTextStyleSize)
public func textStyleSize(_ style: OpaquePointer?, _ category: OpaquePointer?, _ platform: Int32, _ weight: UnsafeMutablePointer<CGFloat>?,
                          _ lineHeight: UnsafeMutablePointer<CGFloat>?) -> CGFloat {
    let isOwn = platform == -1
    guard let style = string(style).flatMap({ TextStyle($0, platform: isOwn ? InterfaceStyle.platform : UInt32(bitPattern: platform)) }) else { return 0 }
    let place = isOwn ? InterfaceStyle.category(string(category)) : TextStyle.index(ofCategory: string(category))
    weight?.pointee = style.weight
    lineHeight?.pointee = style.lineHeight(at: place)
    return style.size(at: place)
}

/// The number of the platform whose styles of text a program has.
@c(CTFontDescriptorGetDefaultTextStylePlatform)
public func textStylePlatform() -> UInt32 { InterfaceStyle.platform }

private let categoryNames = (0 ... 12).map { TextStyle.category(at: $0) as NSString }

/// The name of one of the sizes people choose, by its place from the smallest; the usual one for any other place.
@c(CTFontDescriptorGetContentSizeCategoryFromIndex)
public func sizeCategory(at index: Int) -> OpaquePointer? { unretained(categoryNames[(0 ..< 12).contains(index) ? index : TextStyle.usualCategory]) }

/// The names given out so far. They are never let go of: a caller borrows one for as long as it likes, and there are few.
nonisolated(unsafe) private let usageNames = NSMutableSet()
private let usageNamesLock = NSLock()

/// The style of text a font is of, or for another font of user interfaces its use; none for any other font.
@c(CTFontGetTextStyle)
public func fontTextStyle(_ font: OpaquePointer?) -> OpaquePointer? {
    guard let font = NativeFont.of(font), let name = font.descriptor.attributes[NativeFontDescriptor.usage] as? NSString else { return nil }
    // The caller borrows it, so one of each is kept.
    return usageNamesLock.withLock {
        if let kept = usageNames.member(name) as? NSString { return unretained(kept) }
        usageNames.add(name)
        return unretained(name)
    }
}

// MARK: Fonts

/// Whether a font is one of user interfaces.
@c(CTFontIsSystemUIFont)
public func fontIsInterface(_ font: OpaquePointer?) -> Bool { NativeFont.of(font)?.font.isSystemFont ?? false }

/// A font's weight, as a trait.
@c(CTFontGetWeight)
public func fontWeight(_ font: OpaquePointer?) -> CGFloat { NativeFont.of(font)?.font.traits.weight ?? 0 }

/// The weight that text of a weight has where people ask for bold text.
@c(CTFontGetAccessibilityBoldWeightOfWeight)
public func boldTextWeight(_ weight: CGFloat) -> CGFloat { SystemWeight.bolder(than: weight) }

/// How far above and below the baseline a font says its glyphs may be drawn.
@c(CTFontGetClippingMetrics)
public func fontClippingMetrics(_ font: OpaquePointer?, _ ascent: UnsafeMutablePointer<CGFloat>?, _ descent: UnsafeMutablePointer<CGFloat>?) -> Bool {
    guard let heights = NativeFont.of(font)?.font.clippingHeights else { return false }
    ascent?.pointee = heights.ascent
    descent?.pointee = heights.descent
    return true
}

/// How much room beyond a font's lines the letters of languages need: this has none to tell, as the system hasn't for some fonts.
@c(CTFontGetLanguageAwareOutsets)
public func fontLanguageOutsets(_ font: OpaquePointer?, _ left: UnsafeMutablePointer<CGFloat>?, _ top: UnsafeMutablePointer<CGFloat>?,
                                _ right: UnsafeMutablePointer<CGFloat>?, _ bottom: UnsafeMutablePointer<CGFloat>?) -> Bool { false }

// MARK: Languages

/// The characters that need taller lines than those of the font of user interfaces.
@c(CTFontCopySystemUIFontExcessiveLineHeightCharacterSet)
public func tallCharacters() -> OpaquePointer? {
    let set = NSMutableCharacterSet()
    for range in TallLanguage.characters { set.addCharacters(in: NSRange(location: Int(range.lowerBound), length: range.count)) }
    return retained(set)
}

/// The language of a text whose letters need the tallest lines; none where all of them fit.
@c(CTFontCopyTallestTextStyleLanguageForString)
public func tallestLanguage(_ text: OpaquePointer?) -> OpaquePointer? { retained(string(text).flatMap(TallLanguage.tallest)) }

/// The number of the rules that text of a language is composed by.
@c(CTParagraphStyleGetCompositionLanguageForLanguage)
public func compositionLanguage(_ identifier: OpaquePointer?) -> UInt8 { CompositionLanguage(identifier: string(identifier) ?? "").rawValue }

import CoreGraphics
@_exported import CoreText
internal import CoreTextPrivate
import Foundation

/// What a CTFontRef is to: a face at a size.
final class NativeFont: NSObject {
    let font: SizedFont
    /// How far its lines go above and below the baseline, and the gap between them, which programs ask for all the time.
    let ascent, descent, leading: Double
    /// The outlines of glyphs that were asked for. It is only used with ``pathsLock``.
    var paths: [UInt16: CGPath] = [:]
    /// One for all fonts, as it is only held for as long as it takes to read or set a path.
    static let pathsLock = Guarded(())
    /// The descriptors of the fonts to try first for what this one hasn't.
    let cascade: [NativeFontDescriptor]
    /// Which font of user interfaces it was made as.
    let interfaceType: UInt32
    /// The style of text it is of, and at which of the sizes people choose.
    let textStyle: InterfaceStyle?

    init(_ font: SizedFont, cascade: [NativeFontDescriptor] = [], interfaceType: UInt32? = nil, textStyle: InterfaceStyle? = nil) {
        (self.font, self.cascade, self.textStyle) = (font, cascade, textStyle)
        (ascent, descent, leading) = (font.ascent, font.descent, font.leading)
        self.interfaceType = interfaceType ?? textStyle?.style.interfaceType ?? font.systemRole.map(NativeFont.interfaceType) ?? .max
    }

    // QUIRK: a font of the system says which it is only by these. Observed on macOS 27.0.1, where those from 27 on aren't
    // types the header has; checkInterfaceFonts, checkSystemWeights, checkMonospacedSystemFonts and checkSystemTraits pin it.
    private static func interfaceType(_ role: SystemRole) -> UInt32 {
        switch role {
        case .regular: return 2
        case .emphasized: return 3
        case .italic: return 27
        case .emphasizedItalic: return 52
        case .weight(let weight, let isItalic):
            let types: [SystemWeight: UInt32] = [.thin: 102, .light: 103, .ultralight: 104, .medium: 105, .semibold: 106, .bold: 107, .heavy: 108, .black: 109]
            return types[weight].map { isItalic ? $0 + 29 : $0 } ?? (isItalic ? 27 : 2)
        case .monospaced(let weight, let isItalic):
            let types: [SystemWeight: UInt32] = [.light: 253, .regular: 254, .medium: 255, .semibold: 256, .bold: 257, .heavy: 258]
            return types[weight].map { isItalic ? $0 + 6 : $0 } ?? .max
        case .compact(let weight, let isItalic):
            return 141 + place(weight) + (isItalic ? 9 : 0)
        case .serif, .rounded:
            return .max
        case .condensed(let weight):
            // These have two of the weights the other way around.
            return 168 + (weight == .light ? 3 : weight == .ultralight ? 4 : place(weight))
        }
    }

    /// Where a weight is among those of the fonts of small screens.
    private static func place(_ weight: SystemWeight) -> UInt32 {
        UInt32([.regular, .bold, .thin, .light, .ultralight, .medium, .semibold, .heavy, .black].firstIndex(of: weight)!)
    }

    @objc(_cfTypeID) func cfTypeID() -> UInt { NativeTextTypeID.font }

    override func isEqual(_ object: Any?) -> Bool {
        guard let other = (object as AnyObject?).flatMap(NativeFont.held(by:)) else { return false }
        return font == other.font && cascade == other.cascade
    }
    override var hash: Int { font.hashValue }
    override var description: String { "<CTFont>{name = \(font.name), size = \(font.size), matrix = \(font.matrix.transform)}" }

    /// The descriptor that the font can be made from again.
    /// What a font says of the size it was asked to be drawn for.
    static func attribute(of asked: OpticalSize) -> Any {
        switch asked {
        case .automatic: "auto"
        case .none: "none"
        case .points(let points): points
        }
    }

    var descriptor: NativeFontDescriptor {
        var attributes: [String: Any] = [kCTFontSizeAttribute as String: font.size]
        if let textStyle, let role = font.systemRole {
            attributes.merge(textStyle.attributes(of: role)) { $1 }
        } else if let role = font.systemRole {
            for (key, value) in NativeFontDescriptor.attributes(of: role, width: font.systemWidth, isCore: font.isOfCoreFamily) { attributes[key] = value }
        } else {
            attributes[kCTFontNameAttribute as String] = font.name
        }
        if font.matrix != .identity { attributes[kCTFontMatrixAttribute as String] = matrixData }
        // QUIRK: a place that only goes with the size isn't told. Observed on macOS 27.0.1 with New York; checkOpticalSizes pins it.
        let location = font.chosenLocation, variations = location.variations
        if font.systemRole == nil, !font.isAtUnnamedPlace, !variations.isEmpty, font.typeface.tables.at(variations).instanceName == nil {
            attributes[kCTFontVariationAttribute as String] = NativeFont.variationDictionary(variations)
        }
        if let role = font.systemRole, SizedFont(system: role, size: font.size, width: font.systemWidth)?.typeface.location.variations != variations {
            attributes[kCTFontVariationAttribute as String] = NativeFont.variationDictionary(variations)
        }
        if let asked = font.opticalSize { attributes[kCTFontOpticalSizeAttribute as String] = NativeFont.attribute(of: asked) }
        if !font.features.isEmpty { attributes[kCTFontFeatureSettingsAttribute as String] = font.features.map(\.dictionary) }
        if !cascade.isEmpty { attributes[kCTFontCascadeListAttribute as String] = bridged(cascade) }
        if let advance = font.fixedAdvance { attributes[kCTFontFixedAdvanceAttribute as String] = advance }
        if font.isVertical { attributes[kCTFontOrientationAttribute as String] = CTFontOrientation.vertical.rawValue }
        return NativeFontDescriptor(attributes, location: location, options: font.isSystemFont ? .copiedSystem : .copied)
    }

    /// The matrix's six numbers.
    var matrixData: Data { withUnsafeBytes(of: font.matrix.transform) { Data($0) } }

    static func variationDictionary(_ variations: [UInt32: Double]) -> NSDictionary {
        let dictionary = NSMutableDictionary()
        for (tag, value) in variations { dictionary[NSNumber(value: tag)] = NSNumber(value: place(value)) }
        return dictionary
    }

    // QUIRK: places on axes are given to four decimals, with the rest cut off. Observed on macOS 27.0.1 with Skia,
    // whose greatest weight, 3.199997, is given as 3.1999; checkVariations pins it.
    static func place(_ value: Double) -> Double { (value * 10000).rounded(.towardZero) / 10000 }

    /// Places on a face's axes, with where it is on the others as programs are told it, which is what Core Text keeps
    /// there; none where the face has none of the axes.
    static func places(_ variations: [UInt32: Double], from face: Typeface) -> [UInt32: Double] {
        let known = variations.filter { place in face.tables.axes.contains { $0.tag == place.key } }
        return known.isEmpty ? [:] : face.location.variations.mapValues(place).merging(known) { $1 }
    }

    /// The font an object is, or holds if it is of a framework above.
    static func held(by object: AnyObject) -> NativeFont? { object as? NativeFont ?? Bridge.font.unwrap(object) as? NativeFont }

    /// The font a reference is to. One of a framework that holds none of ours is found by its name.
    /// A number of a font, or 0 without one.
    ///
    /// One of ours is read without being held: holding and letting go of a font takes longer than reading a number of it,
    /// and these are asked for each line of each text.
    @inline(__always)
    static func number(of reference: OpaquePointer?, _ read: (NativeFont) -> Double) -> Double {
        guard let reference else { return 0 }
        let place = UnsafeRawPointer(reference)
        if Unmanaged<AnyObject>.fromOpaque(place)._withUnsafeGuaranteedRef({ type(of: $0) == NativeFont.self }) {
            return Unmanaged<NativeFont>.fromOpaque(place)._withUnsafeGuaranteedRef(read)
        }
        return of(reference).map(read) ?? 0
    }

    static func of(_ reference: OpaquePointer?) -> NativeFont? {
        guard let reference else { return nil }
        // Nearly all are to one of ours, which its class says faster than a cast.
        let any = Unmanaged<AnyObject>.fromOpaque(UnsafeRawPointer(reference)).takeUnretainedValue()
        if type(of: any) == NativeFont.self { return unsafeDowncast(any, to: NativeFont.self) }
        guard let object = any as? NSObject else { return nil }
        if let font = held(by: object) { return font }
        guard object.responds(to: NSSelectorFromString("fontName")), object.responds(to: NSSelectorFromString("pointSize")),
              let name = object.value(forKey: "fontName") as? String, let size = object.value(forKey: "pointSize") as? Double else { return nil }
        return SizedFont(named: name, size: size).map { NativeFont($0) }
    }

    /// The font a descriptor is of; of a size and with a matrix, if not those the descriptor has.
    convenience init?(_ descriptor: NativeFontDescriptor, size: Double = 0, matrix: FontMatrix? = nil) {
        let size = size > 0 ? size : descriptor.size ?? SizedFont.defaultSize, matrix = matrix ?? descriptor.matrix ?? .identity
        if var font = descriptor.systemFont(size: size) {
            font.matrix = matrix
            // One of the system keeps its names wherever it is on its axes.
            if let variations = descriptor.variations { font.typeface = font.typeface.varied(NativeFont.places(variations, from: font.typeface)) }
            self.init(descriptor.opticalSize.map(font.drawn) ?? font, textStyle: descriptor.textStyle)
        } else if let face = descriptor.typeface ?? FontCatalog.shared.defaultTypeface {
            let font = SizedFont(face, size: size, matrix: matrix).settingForSize()
            self.init(descriptor.opticalSize.map(font.drawn) ?? font, applying: descriptor)
        } else {
            return nil
        }
    }

    /// A font with what else a descriptor asks for: a place on its axes, features, and fonts to try after it.
    convenience init(_ font: SizedFont, applying descriptor: NativeFontDescriptor, over cascade: [NativeFontDescriptor] = []) {
        var font = font
        if let variations = descriptor.variations {
            let size = FontFile.tag("opsz"), axis = font.typeface.tables.axes.first { $0.tag == size }
            let isSizeChosen = variations[size].map { $0 != axis?.defaultValue } ?? false
            var chosen = NativeFont.places(variations, from: font.typeface)
            if !isSizeChosen { chosen[size] = nil }
            font = font.with(font.typeface.varied(chosen), isSetForSize: font.isSetForSize && !isSizeChosen)
        }
        if let features = descriptor.features { font.features = FontFeatures.settings(font.features + features, in: font.typeface.tables) }
        let cascade = descriptor.cascade ?? cascade
        font.cascade = cascade.compactMap(\.typeface)
        if let advance = descriptor[kCTFontFixedAdvanceAttribute] as? Double { font.fixedAdvance = advance }
        if let orientation = descriptor[kCTFontOrientationAttribute] as? UInt32 { font.isVertical = orientation == CTFontOrientation.vertical.rawValue }
        self.init(font, cascade: cascade)
    }

    /// A font of a style of text made bold or italic or neither: the font of the style's heavier or slanted one, in the same design.
    // QUIRK: a style without a slanted one keeps its name and its font is slanted all the same. Observed on macOS 27.0.1 with
    // CTFontCreateCopyWithSymbolicTraits over ten styles and three designs; checkTextStyleVariants pins it.
    func restyled(traits value: UInt32, _ mask: UInt32) -> NativeFont? {
        let both = FontTraits.bold | FontTraits.italic
        guard let textStyle, let role = font.systemRole, mask & both != 0 else { return nil }
        let style = textStyle.style, now = (style.isEmphasized ? FontTraits.bold : 0) | (role.isItalic || style.isItalic ? FontTraits.italic : 0)
        let wanted = now & ~mask | value & mask, isItalic = wanted & FontTraits.italic != 0
        let other = style.with(isEmphasized: wanted & FontTraits.bold != 0, isItalic: isItalic)
        guard let plain = SizedFont(system: SystemRole(design: role.design, weight: other.weight, isItalic: isItalic), size: font.size, width: font.systemWidth) else { return nil }
        var made = plain.weighing(other.weight) ?? plain
        (made.matrix, made.features, made.lineHeight) = (font.matrix, font.features, font.lineHeight)
        return NativeFont(made, cascade: cascade, textStyle: InterfaceStyle(style: other, category: textStyle.category, design: textStyle.design))
    }

    /// The traits as bits, with those a style of text gives whatever the face is.
    var symbolicTraits: UInt32 { font.symbolicTraits | (textStyle?.style.symbolicTraits ?? 0) }

    /// The font with changes, keeping what goes with it.
    func changed(size: Double, matrix: UnsafePointer<CGAffineTransform>?, _ change: (SizedFont) -> SizedFont? = { $0 }) -> NativeFont? {
        guard var font = change(font) else { return nil }
        if size > 0 { font = font.resized(to: size) }
        if let matrix = FontMatrix(matrix) { font.matrix = matrix }
        // One made bold or slanted is of another style, which has the same lines.
        if font.systemRole != nil { font.lineHeight = self.font.lineHeight }
        return NativeFont(font, cascade: cascade, textStyle: font.systemRole == self.font.systemRole ? textStyle : nil)
    }
}

extension FontFeatures.Setting {
    /// The setting as a descriptor has it.
    var dictionary: [String: Any] {
        var dictionary: [String: Any] = [:]
        if let type { dictionary[kCTFontFeatureTypeIdentifierKey as String] = type }
        if let selector { dictionary[kCTFontFeatureSelectorIdentifierKey as String] = selector }
        if let tag {
            dictionary[kCTFontOpenTypeFeatureTag as String] = tag
            dictionary[kCTFontOpenTypeFeatureValue as String] = value
        }
        return dictionary
    }

    /// The setting in a dictionary, or, by a tag alone or with a value after it, in a string or an array.
    init?(_ object: Any) {
        if let tag = object as? String { self.init(tag: tag); return }
        if let list = object as? [Any], let tag = list.first as? String { self.init(tag: tag, value: list.dropFirst().first as? Int ?? 1); return }
        guard let dictionary = object as? [String: Any] else { return nil }
        self.init(type: dictionary[kCTFontFeatureTypeIdentifierKey as String] as? Int, selector: dictionary[kCTFontFeatureSelectorIdentifierKey as String] as? Int,
                  tag: dictionary[kCTFontOpenTypeFeatureTag as String] as? String, value: dictionary[kCTFontOpenTypeFeatureValue as String] as? Int ?? 1)
    }
}

// MARK: Making fonts

/// The identity CFGetTypeID gives for a font.
@c(CTFontGetTypeID)
public func fontTypeID() -> UInt { NativeTextTypeID.font }

/// Makes the font of a name, or one that stands in for it.
@c(CTFontCreateWithName)
public func createFont(named name: OpaquePointer?, _ size: CGFloat, _ matrix: UnsafePointer<CGAffineTransform>?) -> OpaquePointer? {
    let name = string(name) ?? "", matrix = FontMatrix(matrix) ?? .identity
    if FontCatalog.isHidden(name) { return retained(FontCatalog.shared.hiddenStandIn.map { NativeFont(SizedFont($0, size: size, matrix: matrix).settingForSize()) }) }
    return retained(SizedFont(named: name, size: size, matrix: matrix).map { NativeFont($0) })
}

/// Makes the font of a name. The options are about finding fonts that aren't installed, which this never does.
@c(CTFontCreateWithNameAndOptions)
public func createFont(named name: OpaquePointer?, _ size: CGFloat, _ matrix: UnsafePointer<CGAffineTransform>?, _ options: UInt) -> OpaquePointer? {
    createFont(named: name, size, matrix)
}

/// Makes the font that best matches a descriptor.
@c(CTFontCreateWithFontDescriptor)
public func createFont(from descriptor: OpaquePointer?, _ size: CGFloat, _ matrix: UnsafePointer<CGAffineTransform>?) -> OpaquePointer? {
    retained(NativeFontDescriptor.of(descriptor).flatMap { NativeFont($0, size: size, matrix: FontMatrix(matrix)) })
}

/// Makes the font that best matches a descriptor, with options as for a name.
@c(CTFontCreateWithFontDescriptorAndOptions)
public func createFont(from descriptor: OpaquePointer?, _ size: CGFloat, _ matrix: UnsafePointer<CGAffineTransform>?, _ options: UInt) -> OpaquePointer? {
    createFont(from: descriptor, size, matrix)
}

/// Makes a font of user interfaces. The language is for choosing among scripts, which fallback does here.
@c(CTFontCreateUIFontForLanguage)
public func createInterfaceFont(_ type: UInt32, _ size: CGFloat, _ language: OpaquePointer?) -> OpaquePointer? {
    // QUIRK: the sizes of fonts made without one, and the types that aren't in the header. Observed on macOS
    // 27.0.1 by making every type from 0 to 30; checkInterfaceFonts pins it.
    let own: Double = switch type {
    case 4, 5, 17, 21, 24, 25: 11
    case 6, 7, 19, 20: 9
    case 0, 8, 26: 12
    case 1, 10, 22: 10
    case 2 ... 27: 13
    default: 0
    }
    guard own > 0 else { return nil }
    // QUIRK: this one has only its own size. Observed on macOS 27.0.1 with sizes of 13 and 17; checkInterfaceFonts pins it.
    let size = size > 0 && type != 15 ? size : own
    // QUIRK: the font of keys is a font by its name, and none of the system's. Observed on macOS 27.0.1; checkInterfaceFonts pins it.
    if type == 14, let keys = FontCatalog.shared.typeface(named: ".Keyboard") { return retained(NativeFont(SizedFont(keys, size: size))) }
    switch type {
    case 0: return retained(FontCatalog.shared.defaultTypeface.map { NativeFont(SizedFont($0, size: size)) })
    case 1: return retained(FontCatalog.shared.monospacedTypeface.map { NativeFont(SizedFont($0, size: size)) })
    default:
        let role: SystemRole = [3, 5, 7, 15, 18, 20].contains(type) ? .emphasized : type == 27 ? .italic : .regular
        let interfaceType: UInt32? = type == 15 ? 55 : type == 18 || type == 20 ? 107 : nil
        return retained(SizedFont(system: role, size: size).map { NativeFont($0, interfaceType: interfaceType) })
    }
}

/// Which font of user interfaces a font is.
@c(CTFontGetUIFontType)
public func fontInterfaceType(_ font: OpaquePointer?) -> UInt32 { NativeFont.of(font)?.interfaceType ?? .max }

/// Copies a font with a size and matrix, and with what a descriptor gives, but for its family, style and traits.
@c(CTFontCreateCopyWithAttributes)
public func copyFont(_ font: OpaquePointer?, _ size: CGFloat, _ matrix: UnsafePointer<CGAffineTransform>?, _ attributes: OpaquePointer?) -> OpaquePointer? {
    guard let font = NativeFont.of(font) else { return nil }
    guard let descriptor = NativeFontDescriptor.of(attributes) else { return retained(font.changed(size: size, matrix: matrix)) }
    // QUIRK: only a font's name changes the face; a family, style or traits don't, but for a weight or width that one
    // of the system's is given. Observed on macOS 27.0.1 with each alone; checkCopies, checkSystemWeights and checkSystemWidths pin it.
    var changed = font.font
    if descriptor[kCTFontNameAttribute] != nil, let face = descriptor.typeface {
        changed = changed.with(face)
    } else {
        if let width = descriptor.width { changed = changed.widening(width) ?? changed }
        if let weight = descriptor.weight { changed = changed.weighing(weight) ?? changed }
    }
    changed = changed.resized(to: size > 0 ? size : descriptor.size ?? changed.size)
    changed.matrix = FontMatrix(matrix) ?? descriptor.matrix ?? changed.matrix
    return retained(NativeFont(changed, applying: descriptor, over: font.cascade))
}

/// Copies a font with some symbolic traits changed; none where its family has no such face.
@c(CTFontCreateCopyWithSymbolicTraits)
public func copyFont(_ font: OpaquePointer?, _ size: CGFloat, _ matrix: UnsafePointer<CGAffineTransform>?, traits value: UInt32, _ mask: UInt32) -> OpaquePointer? {
    guard let font = NativeFont.of(font) else { return nil }
    if let other = font.restyled(traits: value, mask) { return retained(other.changed(size: size, matrix: matrix)) }
    return retained(font.changed(size: size, matrix: matrix) { $0.changing(traits: value, mask: mask) })
}

/// Copies a font as another family has it; none where there is no such family.
@c(CTFontCreateCopyWithFamily)
public func copyFont(_ font: OpaquePointer?, _ size: CGFloat, _ matrix: UnsafePointer<CGAffineTransform>?, family: OpaquePointer?) -> OpaquePointer? {
    guard let family = string(family) else { return nil }
    return retained(NativeFont.of(font)?.changed(size: size, matrix: matrix) { font in
        // QUIRK: this copy alone loses the font's matrix. Observed on macOS 27.0.1; checkCopies pins it.
        var copy = font.changing(family: family)
        copy?.matrix = .identity
        return copy
    })
}

/// The font to draw a part of a string in: the font itself, or one that has what it hasn't.
@c(CTFontCreateForString)
public func createFont(_ font: OpaquePointer?, for text: OpaquePointer?, _ range: CFRange) -> OpaquePointer? { createFont(font, for: text, range, language: nil) }

/// The font to draw a part of a string in, if it is in a language.
@c(CTFontCreateForStringWithLanguage)
public func createFont(_ font: OpaquePointer?, for text: OpaquePointer?, _ range: CFRange, language: OpaquePointer?) -> OpaquePointer? {
    guard let given: NSObject = object(font), let font = NativeFont.of(font) else { return nil }
    // A font that will do is given back, not another like it.
    guard let text = object(text, as: NSString.self), range.location >= 0, range.length > 0, range.location + range.length <= text.length else { return retained(given) }
    let part = text.substring(with: NSRange(location: range.location, length: range.length)), found = font.font.font(for: part, language: string(language))
    return retained(found == font.font ? given : NativeFont(found))
}

// The SDK declares these for macOS only, and lists them for macOS only. A Mac Catalyst process has them all the
// same (dlsym finds the three on Mac Catalyst 27.0): it has the macOS library, and so do the macOS libraries
// in it, AppKit for one, which are bound to them. Scripts/test-uikit-coretext.sh runs such a process.
#if os(macOS) || targetEnvironment(macCatalyst)
/// Makes a font by its name in QuickDraw, with its style's bits: 1 for bold and 2 for italic.
@c(CTFontCreateWithQuickdrawInstance)
public func createFont(quickDraw name: UnsafePointer<UInt8>?, _ identifier: Int16, _ style: UInt8, _ size: CGFloat) -> OpaquePointer? {
    guard let name, let text = String(bytes: UnsafeBufferPointer(start: name + 1, count: Int(name[0])), encoding: .macOSRoman),
          let plain = SizedFont(named: text, size: size) else { return nil }
    return retained(NativeFont(plain.changing(traits: UInt32(style & 3 >> 1 | style & 1 << 1), mask: 3) ?? plain))
}

/// Makes a font of Apple Type Services, which there is none of.
@c(CTFontCreateWithPlatformFont)
public func createFont(platformFont: UInt32, _ size: CGFloat, _ matrix: UnsafePointer<CGAffineTransform>?, _ attributes: OpaquePointer?) -> OpaquePointer? { nil }

/// The font Apple Type Services has for a font, which is none.
@c(CTFontGetPlatformFont)
public func platformFont(_ font: OpaquePointer?, _ attributes: UnsafeMutablePointer<OpaquePointer?>?) -> UInt32 {
    attributes?.pointee = nil
    return 0
}
#endif

/// The version of Core Text whose behavior this has.
@c(CTGetCoreTextVersion)
public func coreTextVersion() -> UInt32 { 0xD0000 }

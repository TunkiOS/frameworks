import CoreGraphics
import CoreTextPrivate
import Foundation

/// What a CTFontDescriptorRef is to: attributes that some fonts have, or one.
final class NativeFontDescriptor: NSObject {
    let attributes: [String: Any]
    /// Where the font is, for a descriptor that was made from one.
    let location: Typeface.Location?

    init(_ attributes: [String: Any], location: Typeface.Location? = nil) { (self.attributes, self.location) = (attributes, location) }

    @objc(_cfTypeID) func cfTypeID() -> UInt { NativeTextTypeID.fontDescriptor }

    override func isEqual(_ object: Any?) -> Bool {
        guard let other = (object as AnyObject?).flatMap(NativeFontDescriptor.held(by:)) else { return false }
        // The place of a font that isn't registered is all that tells it from another of its name.
        return (attributes as NSDictionary).isEqual(to: other.attributes) && (location?.path != nil || other.location?.path != nil || location == other.location)
    }
    override var hash: Int { (attributes as NSDictionary).hash }
    override var description: String { "<CTFontDescriptor>{attributes = \(attributes as NSDictionary)}" }

    subscript(key: CFString) -> Any? { attributes[key as String] }

    /// The descriptor an object is, or holds if it is of a framework above.
    static func held(by object: AnyObject) -> NativeFontDescriptor? { object as? NativeFontDescriptor ?? Bridge.descriptor.unwrap(object) as? NativeFontDescriptor }

    /// The descriptor a reference is to. One of a framework that holds none of ours is copied.
    static func of(_ reference: OpaquePointer?) -> NativeFontDescriptor? { object(reference, as: NSObject.self).flatMap(of) }

    static func of(_ object: Any) -> NativeFontDescriptor? {
        if let descriptor = held(by: object as AnyObject) { return descriptor }
        guard let object = object as? NSObject, object.responds(to: NSSelectorFromString("fontAttributes")) else { return nil }
        return (object.value(forKey: "fontAttributes") as? [String: Any]).map { NativeFontDescriptor($0) }
    }

    // MARK: Attributes

    var size: Double? { (self[kCTFontSizeAttribute] as? Double).flatMap { $0 > 0 ? $0 : nil } }

    var matrix: FontMatrix? {
        guard let data = self[kCTFontMatrixAttribute] as? Data, data.count == MemoryLayout<CGAffineTransform>.size else { return nil }
        return FontMatrix(data.withUnsafeBytes { $0.loadUnaligned(as: CGAffineTransform.self) })
    }

    var variations: [UInt32: Double]? {
        (self[kCTFontVariationAttribute] as? NSDictionary).map { dictionary in
            var variations: [UInt32: Double] = [:]
            for (key, value) in dictionary {
                if let tag = (key as? NSNumber)?.uint32Value, let value = value as? Double { variations[tag] = value }
            }
            return variations
        }
    }

    var features: [FontFeatures.Setting]? { (self[kCTFontFeatureSettingsAttribute] as? [Any]).map { $0.compactMap(FontFeatures.Setting.init) } }

    var cascade: [NativeFontDescriptor]? { (self[kCTFontCascadeListAttribute] as? [Any]).map { $0.compactMap(NativeFontDescriptor.of) } }

    // QUIRK: a font of the system has a use in place of a name. Observed on macOS 27.0.1 in the descriptors of the
    // fonts that CTFontCreateUIFontForLanguage makes; checkInterfaceFonts pins it.
    private static let usage = "NSCTFontUIUsageAttribute"
    private static let usages: [(role: SystemRole, usage: String)] = {
        var usages: [(SystemRole, String)] = [(.regular, "CTFontRegularUsage"), (.emphasized, "CTFontEmphasizedUsage"),
                                              (.italic, "CTFontObliqueUsage"), (.emphasizedItalic, "CTFontEmphasizedObliqueUsage")]
        for weight in SystemWeight.allCases {
            let name = weight == .ultralight ? "UltraLight" : weight == .semibold ? "Demi" : weight.rawValue
            for (isItalic, end) in [(false, ""), (true, "Italic")] {
                if weight != .regular { usages.append((.weight(weight, isItalic: isItalic), "CTFont\(name)\(end)Usage")) }
                usages.append((.monospaced(weight, isItalic: isItalic), "CTFontSystemUIMonospaced\(weight.rawValue)\(end)"))
            }
        }
        return usages
    }()

    static func attributes(of role: SystemRole, width: Double) -> [String: Any] {
        var attributes: [String: Any] = [usage: usages.first { $0.role == role }!.usage], traits: [String: Any] = [:]
        if role == .italic || role == .emphasizedItalic { traits[kCTFontSymbolicTrait as String] = FontTraits.italic }
        if width != 0 { traits[kCTFontWidthTrait as String] = width }
        if !traits.isEmpty { attributes[kCTFontTraitsAttribute as String] = traits }
        return attributes
    }

    var systemRole: SystemRole? {
        if let usage = attributes[NativeFontDescriptor.usage] as? String { return NativeFontDescriptor.usages.first { $0.usage == usage }?.role }
        if let name = attributes[kCTFontNameAttribute as String] as? String { return SystemRole(named: name) }
        return (attributes[kCTFontFamilyNameAttribute as String] as? String).flatMap(SystemRole.init(family:))
    }

    /// The weight its traits have.
    var weight: Double? { trait(kCTFontWeightTrait) }
    /// The width its traits have.
    var width: Double? { trait(kCTFontWidthTrait) }
    private func trait(_ key: CFString) -> Double? { ((self[kCTFontTraitsAttribute] as? [String: Any])?[key as String] as? NSNumber)?.doubleValue }

    /// The font of the system it is of; nil for any other.
    /// QUIRK: a weight changes one that has a use or only a family, and not one that has a name. Observed on macOS 27.0.1 with
    /// CTFontCreateWithFontDescriptor; checkSystemWeights pins it.
    func systemFont(size: Double) -> SizedFont? {
        guard let role = systemRole, let font = SizedFont(system: role, size: size, width: width ?? 0) else { return nil }
        guard attributes[NativeFontDescriptor.usage] != nil || attributes[kCTFontNameAttribute as String] == nil, let weight else { return font }
        return font.weighing(weight) ?? font
    }

    // MARK: Fonts

    /// What it asks for, by the attributes that fonts are told apart by; all of them, or those that must be matched.
    func request(only keys: Set<String>? = nil) -> FontRequest {
        func value(_ key: CFString) -> Any? { keys?.contains(key as String) == false ? nil : self[key] }
        var request = FontRequest(name: value(kCTFontNameAttribute) as? String, family: value(kCTFontFamilyNameAttribute) as? String,
                                  style: value(kCTFontStyleNameAttribute) as? String)
        request.displayName = value(kCTFontDisplayNameAttribute) as? String
        if let traits = value(kCTFontTraitsAttribute) as? [String: Any] {
            request.symbolicTraits = (traits[kCTFontSymbolicTrait as String] as? NSNumber)?.uint32Value
            request.weight = traits[kCTFontWeightTrait as String] as? Double
            request.width = traits[kCTFontWidthTrait as String] as? Double
            request.slant = traits[kCTFontSlantTrait as String] as? Double
        }
        return request
    }

    /// The font's file, where the descriptor gives it.
    private var file: Typeface.Location.Source? {
        let url = self[kCTFontURLAttribute] as? URL ?? (self[kCTFontURLAttribute] as? NSURL).map { $0 as URL }
        return url.flatMap { $0.isFileURL ? .file($0.path) : nil }
    }

    /// The face it is best matched by, without what it asks to vary; nil where nothing it asks for is there.
    var typeface: Typeface? {
        if let location, let face = Typeface.open(location) { return face }
        if systemRole != nil { return systemFont(size: size ?? SizedFont.defaultSize)?.typeface }
        let request = request()
        if let file {
            let faces = Typeface.faces(file)
            if let face = faces.first(where: { face in request.name.map { face.name == $0 } ?? true }) { return face }
        }
        // QUIRK: a descriptor that asks for nothing is matched by the font that stands in for others. Observed on
        // macOS 27.0.1 with one that has a size alone; checkMatching pins it.
        if request.isEmpty { return FontCatalog.shared.defaultTypeface }
        if let name = request.name, let face = FontCatalog.shared.typeface(named: name) { return face }
        return FontCatalog.shared.best(request).flatMap { Typeface.open($0.location) }
    }

    /// A descriptor of a font there is, which has its name alone.
    convenience init(_ entry: FontCatalog.Entry) {
        self.init([kCTFontNameAttribute as String: entry.name], location: entry.location)
    }

    /// Descriptors of the fonts it matches, all of them if it asks for nothing.
    func matches(mandatory: Set<String>? = nil) -> [NativeFontDescriptor] {
        if let file { return Typeface.faces(file).map { NativeFontDescriptor(FontCatalog.entry($0)) } }
        let request = request()
        if request.isEmpty, size != nil { return typeface.map { [NativeFontDescriptor(FontCatalog.entry($0))] } ?? [] }
        let found = FontCatalog.shared.matches(request)
        if !found.isEmpty { return found.map { NativeFontDescriptor($0) } }
        // The nearest will do, unless its traits must be those asked for.
        if mandatory?.contains(kCTFontTraitsAttribute as String) == true { return [] }
        return FontCatalog.shared.best(request).map { [NativeFontDescriptor($0)] } ?? []
    }

    /// The best of the fonts it matches.
    func match(mandatory: Set<String>? = nil) -> NativeFontDescriptor? {
        if let file { return Typeface.faces(file).first.map { NativeFontDescriptor(FontCatalog.entry($0)) } }
        let request = request()
        if request.isEmpty || systemRole != nil { return typeface.map { NativeFontDescriptor(FontCatalog.entry($0)) } }
        return FontCatalog.shared.best(request, needsTraits: mandatory?.contains(kCTFontTraitsAttribute as String) == true).map { NativeFontDescriptor($0) }
    }

    /// The descriptor with other attributes in place of its own.
    func adding(_ more: [String: Any]) -> NativeFontDescriptor {
        // Where the font is stays right only while it is named the same.
        let keys = [kCTFontNameAttribute, kCTFontFamilyNameAttribute, kCTFontStyleNameAttribute, kCTFontTraitsAttribute, kCTFontURLAttribute, kCTFontDisplayNameAttribute]
        return NativeFontDescriptor(attributes.merging(more) { $1 }, location: keys.contains { more[$0 as String] != nil } ? nil : location)
    }

    /// An attribute: its own, else that of the font it is matched by.
    func attribute(_ key: String) -> Any? {
        if let own = attributes[key] { return own }
        // These are of a font as it was made, and not of the face.
        let made = [kCTFontSizeAttribute, kCTFontMatrixAttribute, kCTFontCascadeListAttribute, kCTFontFeatureSettingsAttribute, kCTFontOrientationAttribute,
                    kCTFontVariationAttribute, kCTFontBaselineAdjustAttribute, kCTFontFixedAdvanceAttribute]
        guard !made.contains(where: { $0 as String == key }) else { return nil }
        return NativeFont(self).flatMap { $0.attribute(key) }
    }
}

private func strings(_ set: OpaquePointer?) -> Set<String>? { object(set, as: NSSet.self) as? Set<String> }

/// The identity CFGetTypeID gives for a font descriptor.
@c(CTFontDescriptorGetTypeID)
public func descriptorTypeID() -> UInt { NativeTextTypeID.fontDescriptor }

/// Makes a descriptor of a font by its name, with a size unless it is 0.
@c(CTFontDescriptorCreateWithNameAndSize)
public func createDescriptor(named name: OpaquePointer?, _ size: CGFloat) -> OpaquePointer? {
    var attributes: [String: Any] = [:]
    if let name = string(name) { attributes[kCTFontNameAttribute as String] = name }
    if size != 0 { attributes[kCTFontSizeAttribute as String] = Double(size) }
    return retained(NativeFontDescriptor(attributes))
}

/// Makes a descriptor of attributes, which it keeps as they are.
@c(CTFontDescriptorCreateWithAttributes)
public func createDescriptor(_ attributes: OpaquePointer?) -> OpaquePointer? {
    retained((object(attributes, as: NSDictionary.self) as? [String: Any]).map { NativeFontDescriptor($0) })
}

/// Copies a descriptor with more attributes, which replace those it has.
@c(CTFontDescriptorCreateCopyWithAttributes)
public func copyDescriptor(_ descriptor: OpaquePointer?, _ attributes: OpaquePointer?) -> OpaquePointer? {
    retained(NativeFontDescriptor.of(descriptor)?.adding(object(attributes, as: NSDictionary.self) as? [String: Any] ?? [:]))
}

/// Makes a descriptor of the font of another family that is most like the one a descriptor matches.
@c(CTFontDescriptorCreateCopyWithFamily)
public func copyDescriptor(_ descriptor: OpaquePointer?, family: OpaquePointer?) -> OpaquePointer? {
    guard let face = NativeFontDescriptor.of(descriptor)?.typeface, let family = string(family) else { return nil }
    return retained(FontCatalog.shared.face(ofFamily: family, like: face.traits).map { NativeFontDescriptor($0) })
}

/// Copies a descriptor for the face of its family that has some symbolic traits changed; none where there is none.
@c(CTFontDescriptorCreateCopyWithSymbolicTraits)
public func copyDescriptor(_ descriptor: OpaquePointer?, traits value: UInt32, _ mask: UInt32) -> OpaquePointer? {
    guard let descriptor = NativeFontDescriptor.of(descriptor), let font = NativeFont(descriptor)?.font.changing(traits: value, mask: mask) else { return nil }
    if let role = font.systemRole { return retained(descriptor.adding(NativeFontDescriptor.attributes(of: role, width: font.systemWidth))) }
    return retained(NativeFontDescriptor(descriptor.attributes.merging([kCTFontNameAttribute as String: font.name]) { $1 }, location: font.typeface.location))
}

/// Copies a descriptor with a place on a font's axis.
@c(CTFontDescriptorCreateCopyWithVariation)
public func copyDescriptor(_ descriptor: OpaquePointer?, axis: OpaquePointer?, _ value: CGFloat) -> OpaquePointer? {
    guard let descriptor = NativeFontDescriptor.of(descriptor), let axis = object(axis, as: NSNumber.self) else { return nil }
    // QUIRK: the place replaces those on every axis. Observed on macOS 27.0.1 by copying twice; checkDescriptors pins it.
    return retained(descriptor.adding([kCTFontVariationAttribute as String: [axis: value] as NSDictionary]))
}

/// Copies a descriptor with one more setting of a feature.
@c(CTFontDescriptorCreateCopyWithFeature)
public func copyDescriptor(_ descriptor: OpaquePointer?, feature: OpaquePointer?, _ selector: OpaquePointer?) -> OpaquePointer? {
    guard let descriptor = NativeFontDescriptor.of(descriptor), let feature = object(feature, as: NSNumber.self), let selector = object(selector, as: NSNumber.self) else { return nil }
    let setting: [String: Any] = [kCTFontFeatureTypeIdentifierKey as String: feature, kCTFontFeatureSelectorIdentifierKey as String: selector]
    return retained(descriptor.adding([kCTFontFeatureSettingsAttribute as String: (descriptor[kCTFontFeatureSettingsAttribute] as? [Any] ?? []) + [setting]]))
}

/// The descriptors of the fonts that match a descriptor; none where no font does.
@c(CTFontDescriptorCreateMatchingFontDescriptors)
public func matchingDescriptors(_ descriptor: OpaquePointer?, _ mandatory: OpaquePointer?) -> OpaquePointer? {
    guard let found = NativeFontDescriptor.of(descriptor)?.matches(mandatory: strings(mandatory)), !found.isEmpty else { return nil }
    return retained(bridged(found))
}

/// The descriptor of the font that matches a descriptor best; none where no font does.
@c(CTFontDescriptorCreateMatchingFontDescriptor)
public func matchingDescriptor(_ descriptor: OpaquePointer?, _ mandatory: OpaquePointer?) -> OpaquePointer? {
    retained(NativeFontDescriptor.of(descriptor)?.match(mandatory: strings(mandatory)))
}

/// Matches descriptors, telling a program how it goes. Fonts are here or not: nothing is downloaded, so the
/// program is told only that matching began, what matched, and that it ended.
@c(CTFontDescriptorMatchFontDescriptorsWithProgressHandler)
public func matchDescriptors(_ descriptors: OpaquePointer?, _ mandatory: OpaquePointer?, _ progress: (@convention(block) (UInt32, OpaquePointer?) -> Bool)?) -> Bool {
    guard let progress, let descriptors = object(descriptors, as: NSArray.self) else { return false }
    let keys = strings(mandatory), wanted = descriptors.compactMap { NativeFontDescriptor.of($0) }
    DispatchQueue.global().async {
        func tell(_ state: CTFontDescriptorMatchingState, _ values: [CFString: Any]) -> Bool {
            withExtendedLifetime(values as NSDictionary) { progress(state.rawValue, OpaquePointer(Unmanaged.passUnretained($0).toOpaque())) }
        }
        guard tell(.didBegin, [kCTFontDescriptorMatchingDescriptors: bridged(wanted)]) else { return }
        let found = wanted.flatMap { $0.matches(mandatory: keys) }
        for descriptor in wanted {
            guard tell(.didMatch, [kCTFontDescriptorMatchingSourceDescriptor: bridged(descriptor), kCTFontDescriptorMatchingResult: bridged(descriptor.matches(mandatory: keys))]) else { return }
        }
        _ = tell(.didFinish, [kCTFontDescriptorMatchingDescriptors: bridged(wanted), kCTFontDescriptorMatchingResult: bridged(found)])
    }
    return true
}

/// The attributes a descriptor was made with.
@c(CTFontDescriptorCopyAttributes)
public func descriptorAttributes(_ descriptor: OpaquePointer?) -> OpaquePointer? { retained(NativeFontDescriptor.of(descriptor).map { $0.attributes as NSDictionary }) }

/// An attribute of a descriptor, or of the font it matches.
@c(CTFontDescriptorCopyAttribute)
public func descriptorAttribute(_ descriptor: OpaquePointer?, _ key: OpaquePointer?) -> OpaquePointer? {
    guard let key = string(key) else { return nil }
    return retained(NativeFontDescriptor.of(descriptor)?.attribute(key).map { $0 as AnyObject })
}

/// An attribute in a language of the user's, and which that is.
@c(CTFontDescriptorCopyLocalizedAttribute)
public func descriptorAttribute(_ descriptor: OpaquePointer?, _ key: OpaquePointer?, _ language: UnsafeMutablePointer<OpaquePointer?>?) -> OpaquePointer? {
    language?.pointee = nil
    guard let descriptor = NativeFontDescriptor.of(descriptor), let key = string(key) else { return nil }
    let names = [kCTFontFamilyNameAttribute as String: 1, kCTFontStyleNameAttribute as String: 2, kCTFontDisplayNameAttribute as String: 4]
    guard descriptor.attributes[key] == nil, descriptor.systemRole == nil, let id = names[key], let face = descriptor.typeface,
          let name = face.tables.name(id, languages: Locale.preferredLanguages.map(languageCode)) else { return retained(descriptor.attribute(key).map { $0 as AnyObject }) }
    language?.pointee = retained(name.language)
    return retained(name.string)
}

/// The language of an identifier such as en-US.
func languageCode(_ identifier: String) -> String { String(identifier.prefix { $0 != "-" && $0 != "_" }) }

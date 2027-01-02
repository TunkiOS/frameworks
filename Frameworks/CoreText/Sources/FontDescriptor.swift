import CoreGraphics
internal import CoreTextPrivate
import Foundation

/// What a CTFontDescriptorRef is to: attributes that some fonts have, or one.
final class NativeFontDescriptor: NSObject {
    let attributes: [String: Any]
    /// Where the font is, for a descriptor that was made from one.
    let location: Typeface.Location?
    /// What it was made with for the functions no header declares (InterfaceFonts.swift).
    let options: InterfaceOptions

    init(_ attributes: [String: Any], location: Typeface.Location? = nil, options: InterfaceOptions = []) {
        (self.attributes, self.location, self.options) = (attributes, location, options)
    }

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
    static let usage = "NSCTFontUIUsageAttribute"
    private static let usages: [(role: SystemRole, usage: String)] = {
        var usages: [(SystemRole, String)] = [(.regular, "CTFontRegularUsage"), (.emphasized, "CTFontEmphasizedUsage"),
                                              (.italic, "CTFontObliqueUsage"), (.emphasizedItalic, "CTFontEmphasizedObliqueUsage")]
        for weight in SystemWeight.allCases {
            let name = weight == .ultralight ? "UltraLight" : weight == .semibold ? "Demi" : weight.rawValue
            for (isItalic, end) in [(false, ""), (true, "Italic")] {
                if weight != .regular { usages.append((.weight(weight, isItalic: isItalic), "CTFont\(name)\(end)Usage")) }
                usages.append((.monospaced(weight, isItalic: isItalic), "CTFontSystemUIMonospaced\(weight.rawValue)\(end)"))
                let part = weight == .ultralight ? "UltraLight" : weight == .semibold ? "SemiBold" : weight == .regular && isItalic ? "" : weight.rawValue
                usages.append((.compact(weight, isItalic: isItalic), "CTFontSystemUIAlternate\(part)\(end)"))
                if !isItalic { usages.append((.condensed(weight), "CTFontSystemUICondensed\(part)")) }
                if SystemRole.serifWeights.contains(weight) { usages.append((.serif(weight, isItalic: isItalic), "CTFontSystemUISerif\(weight == .regular && isItalic ? "" : weight.rawValue)\(end)")) }
                if !isItalic {
                    usages.append((.rounded(weight, isCompact: false), "CTFontSystemUIRounded\(weight.rawValue)"))
                    usages.append((.rounded(weight, isCompact: true), "CTFontSystemUICompactRounded\(weight.rawValue)"))
                }
            }
        }
        return usages
    }()

    /// - Parameter isCore: Whether the font is of the second family of the font of user interfaces, which has uses of its own.
    static func attributes(of role: SystemRole, width: Double, isCore: Bool = false) -> [String: Any] {
        let core = isCore ? role.coreEnd.map { coreUsage + $0 } : nil
        var attributes: [String: Any] = [usage: core ?? usages.first { $0.role == role }!.usage], traits: [String: Any] = [:]
        if core == nil, role == .italic || role == .emphasizedItalic { traits[kCTFontSymbolicTrait as String] = FontTraits.italic }
        if width != 0 { traits[kCTFontWidthTrait as String] = width }
        if !traits.isEmpty { attributes[kCTFontTraitsAttribute as String] = traits }
        return attributes
    }

    var systemRole: SystemRole? {
        if let styled { return styled.role }
        return usedRole
    }

    /// What the uses of the second family of the font of user interfaces begin with, before what its fonts' names end with.
    /// QUIRK: observed on macOS 27.0.1 in the attributes of the descriptors of 5 fonts and of their narrower ones; checkCoreFamily pins it.
    static let coreUsage = "CTFontSystemUICore"

    /// Whether it is of that second family, by its use, name or family.
    var isCore: Bool {
        if let usage = attributes[NativeFontDescriptor.usage] as? String { return usage.hasPrefix(NativeFontDescriptor.coreUsage) }
        if let name = attributes[kCTFontNameAttribute as String] as? String { return name.hasPrefix(SystemRole.coreFamily) }
        return attributes[kCTFontFamilyNameAttribute as String] as? String == SystemRole.coreFamily
    }

    /// The role its use, name or family gives, whatever its traits are.
    var usedRole: SystemRole? {
        if let usage = attributes[NativeFontDescriptor.usage] as? String {
            if usage.hasPrefix(NativeFontDescriptor.coreUsage) { return SystemRole(coreEnd: String(usage.dropFirst(NativeFontDescriptor.coreUsage.count))) }
            return NativeFontDescriptor.usages.first { $0.usage == usage }?.role
        }
        if let name = attributes[kCTFontNameAttribute as String] as? String { return SystemRole(named: name) }
        if let family = attributes[kCTFontFamilyNameAttribute as String] as? String { return SystemRole(family: family) }
        return options.contains(.isInterface) && attributes[kCTFontTraitsAttribute as String] == nil ? .regular : nil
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
        if let styled { return styledFont(styled, size: size) }
        guard let role = systemRole, var font = SizedFont(system: role, size: size, width: width ?? 0) else { return nil }
        font.isCore = isCore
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

    /// Whether a name is of no font for a descriptor. Those of the system's text styles aren't told here.
    private static func isHidden(_ name: String) -> Bool { FontCatalog.isHidden(name) && !name.hasPrefix(".AppleSystemUIFace") }

    /// The size it asks a font to be drawn for: a number, or one of two words. Anything else asks for nothing.
    var opticalSize: OpticalSize? {
        switch self[kCTFontOpticalSizeAttribute] {
        case let number as NSNumber: .points(number.doubleValue)
        case let word as String where word == "auto": .automatic
        case let word as String where word == "none": OpticalSize.none
        default: nil
        }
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
        if let name = request.name, NativeFontDescriptor.isHidden(name) { return FontCatalog.shared.hiddenStandIn }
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

    /// The fonts found for what was asked for before. They are the same until the fonts there are change, or which of them
    /// can be found by asking, which the catalog doesn't count and is counted here.
    private static let kept = Guarded((changes: 0, forgotten: 0, entries: [FontRequest: [FontCatalog.Entry]]()))

    /// The fonts that match a request, looked for once as long as the fonts there are stay the same.
    private static func entries(matching request: FontRequest) -> [FontCatalog.Entry] {
        let changes = FontCatalog.shared.changeCount
        let (found, forgotten) = kept { ($0.changes == changes ? $0.entries[request] : nil, $0.forgotten) }
        if let found { return found }
        let entries = FontCatalog.shared.matches(request)
        kept {
            // What was found while a font was enabled or disabled may be from before that.
            guard $0.forgotten == forgotten else { return }
            if $0.changes != changes || $0.entries.count >= 256 { ($0.changes, $0.entries) = (changes, [:]) }
            $0.entries[request] = entries
        }
        return entries
    }

    /// Forgets the fonts found, as a font can or can't be found by asking any more.
    static func forgetMatches() { kept { ($0.forgotten, $0.entries) = ($0.forgotten + 1, [:]) } }

    /// Descriptors of the fonts it matches, all of them if it asks for nothing.
    func matches(mandatory: Set<String>? = nil) -> [NativeFontDescriptor] {
        if let file {
            // In the order of the fonts there are, for a file that is one of theirs.
            let listed = FontCatalog.shared.entries.filter { $0.location.source == file }
            return (listed.isEmpty ? Typeface.faces(file).flatMap(FontCatalog.entries) : listed).map { NativeFontDescriptor($0) }
        }
        let request = request()
        if request.isEmpty, size != nil { return typeface.map { [NativeFontDescriptor(FontCatalog.entry($0))] } ?? [] }
        let found = Self.entries(matching: request)
        if !found.isEmpty { return found.map { NativeFontDescriptor($0) } }
        // The nearest will do, unless its traits must be those asked for.
        if mandatory?.contains(kCTFontTraitsAttribute as String) == true { return [] }
        return FontCatalog.shared.best(request).map { [NativeFontDescriptor($0)] } ?? []
    }

    /// The best of the fonts it matches, where it asks for it to be on its axes.
    func match(mandatory: Set<String>? = nil) -> NativeFontDescriptor? {
        guard let found = face(mandatory: mandatory), let location = found.location else { return nil }
        // QUIRK: a match says where it is on its axes if that was asked for, or if its font has no name for there. Observed on
        // macOS 27.0.1 with Skia; checkVariedDescriptors pins it.
        let isAsked = variations?.isEmpty == false
        guard isAsked || !location.variations.isEmpty, let face = Typeface.open(location) else { return found }
        let varied = face.varied(NativeFont.places(variations ?? [:], from: face))
        guard isAsked || (varied.tables.instanceName == nil && systemRole == nil), !varied.tables.axes.isEmpty else { return found }
        // Where the font starts is of its own name.
        if varied.location.variations.isEmpty { return NativeFontDescriptor(FontCatalog.entry(varied)) }
        let name = systemRole == nil ? varied.name : found[kCTFontNameAttribute] as? String ?? varied.name
        return NativeFontDescriptor([kCTFontNameAttribute as String: name, kCTFontVariationAttribute as String: NativeFont.variationDictionary(varied.location.variations)],
                                    location: varied.location)
    }

    /// The best of the fonts it matches, whatever it asks of its axes.
    private func face(mandatory: Set<String>?) -> NativeFontDescriptor? {
        if let file { return (location.flatMap(Typeface.open) ?? Typeface.faces(file).first).map { NativeFontDescriptor(FontCatalog.entry($0)) } }
        let request = request()
        if request.isEmpty || systemRole != nil || request.name.map(NativeFontDescriptor.isHidden) == true { return typeface.map { NativeFontDescriptor(FontCatalog.entry($0)) } }
        return FontCatalog.shared.best(request, needsTraits: mandatory?.contains(kCTFontTraitsAttribute as String) == true).map { NativeFontDescriptor($0) }
    }

    /// The descriptor with other attributes in place of its own.
    func adding(_ more: [String: Any]) -> NativeFontDescriptor {
        // Where the font is stays right only while it is named the same.
        let keys = [kCTFontNameAttribute, kCTFontFamilyNameAttribute, kCTFontStyleNameAttribute, kCTFontTraitsAttribute, kCTFontURLAttribute, kCTFontDisplayNameAttribute]
        if keys.contains(where: { more[$0 as String] != nil }) { return NativeFontDescriptor(attributes.merging(more) { $1 }, options: options) }
        var others = more
        guard let places = others.removeValue(forKey: kCTFontVariationAttribute as String) as? NSDictionary else {
            return NativeFontDescriptor(attributes.merging(more) { $1 }, location: location, options: options)
        }
        return NativeFontDescriptor(attributes.merging(others) { $1 }, location: location, options: options).moving(to: places)
    }

    /// The descriptor with other places on its font's axes.
    ///
    /// QUIRK: they are added to where its font is, and it is then of the font's file and no longer of a name, unless the font is
    /// there already. A font without axes has them in place of any it had. Observed on macOS 27.0.1 with Skia and Helvetica;
    /// checkVariedDescriptors and checkDescriptors pin it.
    func moving(to places: NSDictionary) -> NativeFontDescriptor {
        let key = kCTFontVariationAttribute as String
        guard let face = typeface, !face.tables.axes.isEmpty, let path = face.location.path,
              systemRole == nil || attributes[NativeFontDescriptor.usage] != nil else {
            return NativeFontDescriptor(attributes.merging([key: places]) { $1 }, location: location, options: options)
        }
        let merged = NSMutableDictionary(dictionary: NativeFont.variationDictionary(face.location.variations))
        if let own = self[kCTFontVariationAttribute] as? NSDictionary { merged.addEntries(from: own as! [AnyHashable: Any]) }
        let isThere = places.count > 0 && places.allSatisfy { tag, value in
            guard let axis = face.tables.axes.first(where: { $0.tag == (tag as? NSNumber)?.uint32Value }) else { return false }
            return value as? Double == merged[tag] as? Double ?? axis.defaultValue
        }
        if isThere { return self }
        merged.addEntries(from: places as! [AnyHashable: Any])
        var attributes = attributes
        if places.count > 0 { attributes[key] = merged }
        if systemRole == nil {
            attributes[kCTFontNameAttribute as String] = nil
            attributes[kCTFontURLAttribute as String] = URL(fileURLWithPath: path) as NSURL
        }
        return NativeFontDescriptor(attributes, location: systemRole == nil ? face.location : nil, options: options)
    }

    /// An attribute: its own, else that of the font it is matched by.
    func attribute(_ key: String) -> Any? {
        if let own = attributes[key] { return own }
        // These are of a font as it was made, and not of the face.
        let made = [kCTFontSizeAttribute, kCTFontMatrixAttribute, kCTFontCascadeListAttribute, kCTFontFeatureSettingsAttribute, kCTFontOrientationAttribute,
                    kCTFontBaselineAdjustAttribute, kCTFontFixedAdvanceAttribute, kCTFontOpticalSizeAttribute]
        guard !made.contains(where: { $0 as String == key }) else { return nil }
        let font = NativeFont(self)
        // One of a descriptor doesn't tell the place that goes with a font's size.
        if key == kCTFontVariationAttribute as String, let font, font.variations != nil, systemRole == nil {
            return NativeFont.variationDictionary(font.font.chosenLocation.variations)
        }
        return font?.attribute(key)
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
    guard let descriptor = NativeFontDescriptor.of(descriptor), let own = NativeFont(descriptor)?.font, let font = own.changing(traits: value, mask: mask) else { return nil }
    // One at a place on its axes that is as asked already stays as it is.
    if descriptor.variations != nil, font.name == own.name { return retained(descriptor) }
    if let role = font.systemRole { return retained(descriptor.adding(NativeFontDescriptor.attributes(of: role, width: font.systemWidth, isCore: font.isOfCoreFamily))) }
    return retained(NativeFontDescriptor(descriptor.attributes.merging([kCTFontNameAttribute as String: font.name]) { $1 }, location: font.typeface.location))
}

/// Copies a descriptor with a place on a font's axis.
@c(CTFontDescriptorCreateCopyWithVariation)
public func copyDescriptor(_ descriptor: OpaquePointer?, axis: OpaquePointer?, _ value: CGFloat) -> OpaquePointer? {
    guard let descriptor = NativeFontDescriptor.of(descriptor), let axis = object(axis, as: NSNumber.self) else { return nil }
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

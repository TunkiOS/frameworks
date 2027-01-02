import CoreGraphics
internal import CoreTextPrivate
import Foundation

extension NativeFont {
    /// One of the font's attributes, by a descriptor's key.
    func attribute(_ key: String) -> Any? {
        let tables = font.typeface.tables
        switch key {
        case kCTFontURLAttribute: return font.typeface.location.path.map { URL(fileURLWithPath: $0) as NSURL }
        case kCTFontNameAttribute: return font.name
        case kCTFontDisplayNameAttribute: return font.displayName
        case kCTFontFamilyNameAttribute: return font.family
        case kCTFontStyleNameAttribute: return font.style
        case kCTFontTraitsAttribute: return traits
        // QUIRK: a variable font says where it is on its axes even if that is where it starts, with a dictionary of
        // nothing. Observed on macOS 27.0.1 with Skia; checkNamedStyles pins it.
        case kCTFontVariationAttribute: return variations
        case kCTFontVariationAxesAttribute: return axes
        case kCTFontSizeAttribute: return font.size
        case kCTFontMatrixAttribute: return matrixData
        case kCTFontCascadeListAttribute: return cascade.isEmpty ? nil : bridged(cascade)
        case kCTFontCharacterSetAttribute: return characterSet
        case kCTFontLanguagesAttribute: return FontCatalog.shared.languages(of: font.typeface)
        case kCTFontFeaturesAttribute: return features
        case kCTFontFeatureSettingsAttribute: return font.features.isEmpty ? nil : font.features.map(\.dictionary)
        case kCTFontFixedAdvanceAttribute: return font.fixedAdvance
        case kCTFontOrientationAttribute: return (font.isVertical ? CTFontOrientation.vertical : .horizontal).rawValue
        case kCTFontMacintoshEncodingsAttribute: return font.macintoshEncoding.map { $0 < 32 ? 1 << $0 : 0 }
        case kCTFontFormatAttribute: return font.format
        case kCTFontRegistrationScopeAttribute:
            guard let path = font.typeface.location.path else { return CTFontManagerScope.none.rawValue }
            return (FontCatalog.shared.registeredPaths.contains(path) ? CTFontManagerScope.process : .persistent).rawValue
        case kCTFontPriorityAttribute: return kCTFontPrioritySystem
        case kCTFontEnabledAttribute: return FontCatalog.shared.isEnabled(font.name) ? 1 : 0
        case kCTFontDownloadableAttribute: return 0
        // QUIRK: a font says what it was asked to be drawn for. Asked nothing, one of the system that is where its size has it on the
        // axis of sizes says "auto"; another of the system's own, whose names begin with a dot, says its size, wherever it is on that axis or
        // without one, and any other font 0. Observed on macOS 27.0.1 with seven fonts at eight sizes; checkOpticalSizeAttribute
        // and checkAskedOpticalSizes pin it.
        case kCTFontOpticalSizeAttribute:
            if let asked = font.opticalSize { return NativeFont.attribute(of: asked) }
            let size = FontFile.tag("opsz")
            if let role = font.systemRole, !role.isMonospaced, let plain = SizedFont(system: role, size: font.size, width: font.systemWidth),
               plain.typeface.location.variations[size] == font.typeface.location.variations[size] { return "auto" }
            return font.name.hasPrefix(".") ? font.size : 0
        default: return nil
        }
    }

    /// The font's traits, as descriptors have them.
    var traits: NSDictionary {
        let traits = font.traits
        // QUIRK: a font of the system is composite by this alone, and not by CTFontGetSymbolicTraits. Observed on
        // macOS 27.0.1; checkInterfaceFonts pins it.
        let symbolic = font.symbolicTraits | (font.isSystemFont ? FontTraits.composite : 0)
        return [kCTFontSymbolicTrait: symbolic, kCTFontWeightTrait: traits.weight, kCTFontWidthTrait: traits.width, kCTFontSlantTrait: traits.slant]
    }

    /// Where the font is on its axes, but for those at their defaults; nil for one without axes.
    var variations: NSDictionary? {
        font.typeface.tables.axes.isEmpty ? nil : NativeFont.variationDictionary(font.typeface.location.variations)
    }

    /// The font's axes; nil for one without them.
    var axes: [[String: Any]]? {
        let axes = font.typeface.tables.axes.map { axis -> [String: Any] in
            var dictionary: [CFString: Any] = [kCTFontVariationAxisIdentifierKey: axis.tag, kCTFontVariationAxisMinimumValueKey: NativeFont.place(axis.minimum),
                                               kCTFontVariationAxisDefaultValueKey: NativeFont.place(axis.defaultValue),
                                               kCTFontVariationAxisMaximumValueKey: NativeFont.place(axis.maximum)]
            if let name = axis.name { dictionary[kCTFontVariationAxisNameKey] = name }
            if axis.isHidden { dictionary[kCTFontVariationAxisHiddenKey] = true }
            return dictionary as [String: Any]
        }
        return axes.isEmpty ? nil : axes
    }

    /// The characters the font has glyphs for.
    var characterSet: NSCharacterSet {
        var set = CharacterSet()
        for range in font.typeface.characters {
            guard let low = Unicode.Scalar(range.lowerBound), let high = Unicode.Scalar(range.upperBound) else { continue }
            set.insert(charactersIn: low ... high)
        }
        return set as NSCharacterSet
    }

    /// The types of features the font has, with their selectors; nil for one without any.
    var features: [[String: Any]]? {
        let types = FontFeatures.types(font.typeface.tables).map { type -> [String: Any] in
            var dictionary: [CFString: Any] = [kCTFontFeatureTypeNameKey: type.name, kCTFontFeatureTypeSelectorsKey: type.selectors.map { selector -> [String: Any] in
                var dictionary: [CFString: Any] = [kCTFontFeatureSelectorNameKey: selector.name]
                if let identifier = selector.identifier { dictionary[kCTFontFeatureSelectorIdentifierKey] = identifier }
                if let tag = selector.tag {
                    dictionary[kCTFontOpenTypeFeatureTag] = tag
                    dictionary[kCTFontOpenTypeFeatureValue] = selector.value
                }
                if selector.isDefault { dictionary[kCTFontFeatureSelectorDefaultKey] = true }
                return dictionary as [String: Any]
            }]
            if let identifier = type.identifier { dictionary[kCTFontFeatureTypeIdentifierKey] = identifier }
            if type.isExclusive { dictionary[kCTFontFeatureTypeExclusiveKey] = true }
            return dictionary as [String: Any]
        }
        return types.isEmpty ? nil : types
    }

    /// One of the font's names, by its key.
    func name(_ key: String) -> String? {
        switch key {
        case kCTFontPostScriptNameKey: return font.name
        case kCTFontFamilyNameKey: return font.family
        case kCTFontSubFamilyNameKey: return font.style
        case kCTFontFullNameKey: return font.fullName
        default: return NativeFont.nameIdentifiers[key].flatMap { font.typeface.tables.name($0)?.string }
        }
    }

    /// The numbers of names in fonts' name tables.
    static let nameIdentifiers: [String: Int] = [
        kCTFontCopyrightNameKey as String: 0, kCTFontFamilyNameKey as String: 1, kCTFontSubFamilyNameKey as String: 2,
        kCTFontUniqueNameKey as String: 3, kCTFontFullNameKey as String: 4, kCTFontVersionNameKey as String: 5, kCTFontPostScriptNameKey as String: 6,
        kCTFontTrademarkNameKey as String: 7, kCTFontManufacturerNameKey as String: 8, kCTFontDesignerNameKey as String: 9, kCTFontDescriptionNameKey as String: 10,
        kCTFontVendorURLNameKey as String: 11, kCTFontDesignerURLNameKey as String: 12, kCTFontLicenseNameKey as String: 13, kCTFontLicenseURLNameKey as String: 14,
        kCTFontSampleTextNameKey as String: 19, kCTFontPostScriptCIDNameKey as String: 20,
    ]
}

/// A descriptor the font can be made from again.
@c(CTFontCopyFontDescriptor)
public func fontDescriptor(_ font: OpaquePointer?) -> OpaquePointer? { retained(NativeFont.of(font)?.descriptor) }

/// One of a font's attributes.
@c(CTFontCopyAttribute)
public func fontAttribute(_ font: OpaquePointer?, _ key: OpaquePointer?) -> OpaquePointer? {
    guard let key = string(key) else { return nil }
    return retained(NativeFont.of(font)?.attribute(key).map { $0 as AnyObject })
}

/// A font's size, before its matrix.
@c(CTFontGetSize)
public func fontSize(_ font: OpaquePointer?) -> CGFloat { NativeFont.number(of: font) { $0.font.size } }

/// A font's matrix.
@c(CTFontGetMatrix)
public func fontMatrix(_ font: OpaquePointer?) -> CGAffineTransform { NativeFont.of(font)?.font.matrix.transform ?? .identity }

/// A font's traits as bits.
@c(CTFontGetSymbolicTraits)
public func fontSymbolicTraits(_ font: OpaquePointer?) -> UInt32 { NativeFont.of(font)?.font.symbolicTraits ?? 0 }

/// A font's traits: the bits, and its weight, width and slant.
@c(CTFontCopyTraits)
public func fontTraits(_ font: OpaquePointer?) -> OpaquePointer? { retained(NativeFont.of(font)?.traits) }

/// The fonts that stand in for a font, in order, with those for some languages first.
@c(CTFontCopyDefaultCascadeListForLanguages)
public func fontCascade(_ font: OpaquePointer?, _ languages: OpaquePointer?) -> OpaquePointer? {
    guard let font = NativeFont.of(font) else { return nil }
    let faces = FontCatalog.shared.fallbacks(for: font.font.typeface, languages: object(languages, as: NSArray.self) as? [String])
    return retained(bridged(faces.map { NativeFontDescriptor(FontCatalog.entry($0)) }))
}

// MARK: Names

/// A font's PostScript name.
@c(CTFontCopyPostScriptName)
public func fontPostScriptName(_ font: OpaquePointer?) -> OpaquePointer? { retained(NativeFont.of(font)?.font.name) }

/// The name of a font's family.
@c(CTFontCopyFamilyName)
public func fontFamilyName(_ font: OpaquePointer?) -> OpaquePointer? { retained(NativeFont.of(font)?.font.family) }

/// A font's full name.
@c(CTFontCopyFullName)
public func fontFullName(_ font: OpaquePointer?) -> OpaquePointer? { retained(NativeFont.of(font)?.font.fullName) }

/// The name of a font that people are shown.
@c(CTFontCopyDisplayName)
public func fontDisplayName(_ font: OpaquePointer?) -> OpaquePointer? { retained(NativeFont.of(font)?.font.displayName) }

/// One of a font's names.
@c(CTFontCopyName)
public func fontName(_ font: OpaquePointer?, _ key: OpaquePointer?) -> OpaquePointer? {
    guard let key = string(key) else { return nil }
    return retained(NativeFont.of(font)?.name(key))
}

/// One of a font's names in a language of the user's, and which that is.
@c(CTFontCopyLocalizedName)
public func fontName(_ font: OpaquePointer?, _ key: OpaquePointer?, _ language: UnsafeMutablePointer<OpaquePointer?>?) -> OpaquePointer? {
    language?.pointee = nil
    guard let font = NativeFont.of(font), let key = string(key) else { return nil }
    guard font.font.systemRole == nil, let id = NativeFont.nameIdentifiers[key],
          let name = font.font.typeface.tables.name(id, languages: Locale.preferredLanguages.map(languageCode)) else { return retained(font.name(key)) }
    language?.pointee = retained(name.language)
    return retained(name.string)
}

// MARK: Characters and features

/// The characters a font has glyphs for.
@c(CTFontCopyCharacterSet)
public func fontCharacterSet(_ font: OpaquePointer?) -> OpaquePointer? { retained(NativeFont.of(font)?.characterSet) }

/// The encoding of old Macs a font is best for.
@c(CTFontGetStringEncoding)
public func fontStringEncoding(_ font: OpaquePointer?) -> UInt32 {
    // QUIRK: a font for none of them has the encoding 256, UTF-16. Observed on macOS 27.0.1; checkNoFont pins it.
    NativeFont.of(font)?.font.macintoshEncoding.map(UInt32.init) ?? 0x100
}

/// The languages a font has the letters of.
@c(CTFontCopySupportedLanguages)
public func fontLanguages(_ font: OpaquePointer?) -> OpaquePointer? { retained(NativeFont.of(font).map { FontCatalog.shared.languages(of: $0.font.typeface) as NSArray }) }

/// The features a font has.
@c(CTFontCopyFeatures)
public func fontFeatures(_ font: OpaquePointer?) -> OpaquePointer? { retained(NativeFont.of(font)?.features.map { $0 as NSArray }) }

/// The features set in a font, but for those as it has them by default.
@c(CTFontCopyFeatureSettings)
public func fontFeatureSettings(_ font: OpaquePointer?) -> OpaquePointer? {
    guard let settings = NativeFont.of(font)?.font.features, !settings.isEmpty else { return nil }
    return retained(settings.map(\.dictionary) as NSArray)
}

/// The axes a font varies on.
@c(CTFontCopyVariationAxes)
public func fontVariationAxes(_ font: OpaquePointer?) -> OpaquePointer? { retained(NativeFont.of(font)?.axes.map { $0 as NSArray }) }

/// Where on its axes a font is.
@c(CTFontCopyVariation)
public func fontVariation(_ font: OpaquePointer?) -> OpaquePointer? { retained(NativeFont.of(font)?.variations) }

// MARK: Tables

/// The tags of a font's tables, which are the array's values themselves and not numbers.
@c(CTFontCopyAvailableTables)
public func fontTables(_ font: OpaquePointer?, _ options: UInt32) -> OpaquePointer? {
    guard let tables = NativeFont.of(font)?.font.typeface.tables else { return nil }
    var tags = tables.file.tags(face: tables.face).sorted().map { UnsafeRawPointer(bitPattern: UInt($0)) }
    return retained(CFArrayCreate(nil, &tags, tags.count, nil))
}

/// Whether a font has a table.
@c(CTFontHasTable)
public func fontHasTable(_ font: OpaquePointer?, _ tag: UInt32) -> Bool { NativeFont.of(font)?.font.typeface.tables.table(tag) != nil }

/// One of a font's tables.
@c(CTFontCopyTable)
public func fontTable(_ font: OpaquePointer?, _ tag: UInt32, _ options: UInt32) -> OpaquePointer? {
    retained(NativeFont.of(font)?.font.typeface.tables.table(tag).map { Data($0.bytes) as NSData })
}

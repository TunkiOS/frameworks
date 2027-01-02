import CoreGraphics
import CoreText
import Foundation

func font(_ name: String, _ size: CGFloat = 0, _ matrix: CGAffineTransform? = nil) -> CTFont {
    guard let matrix else { return CTFontCreateWithName(name as CFString, size, nil) }
    return withUnsafePointer(to: matrix) { CTFontCreateWithName(name as CFString, size, $0) }
}
func name(_ font: CTFont?) -> String? { font.map { CTFontCopyPostScriptName($0) as String } }
func descriptor(_ attributes: [CFString: Any]) -> CTFontDescriptor { CTFontDescriptorCreateWithAttributes(attributes as CFDictionary) }
func attributes(_ descriptor: CTFontDescriptor?) -> NSDictionary? { descriptor.map { CTFontDescriptorCopyAttributes($0) } }
func isNear(_ a: CGFloat, _ b: CGFloat, within: CGFloat = 0.02) -> Bool { abs(a - b) < within }
func isNear(_ a: CGRect, _ b: CGRect, within: CGFloat = 0.02) -> Bool {
    isNear(a.minX, b.minX, within: within) && isNear(a.minY, b.minY, within: within) && isNear(a.width, b.width, within: within) && isNear(a.height, b.height, within: within)
}

/// Every function of fonts and their descriptors, on fonts that every Mac has.
func checkFonts() {
    checkTypeIdentifiers()
    checkNames()
    checkMetrics()
    checkGlyphs()
    checkCopies()
    checkDescriptors()
    checkMatching()
    checkVariations()
    checkTraitsOnAxes()
    checkFeatures()
    checkInterfaceFonts()
    checkSystemNames()
    checkDesignNames()
    checkSerifAndRoundedNames()
    checkCoreNames()
    checkCoreFamily()
    checkSystemWeights()
    checkSystemWidths()
    checkMonospacedSystemFonts()
    checkSystemTraits()
    checkTracking()
    checkFallback()
    checkGlyphDrawing()
    checkNoFont()
}

private func checkTypeIdentifiers() {
    check(CFGetTypeID(font("Helvetica")) == CTFontGetTypeID())
    check(CFGetTypeID(descriptor([:])) == CTFontDescriptorGetTypeID())
    check(CTFontGetTypeID() != CTFontDescriptorGetTypeID())
    check(CTGetCoreTextVersion() >= 0xD0000)
}

private func checkNames() {
    check(CTFontGetSize(font("Helvetica")) == 12 && CTFontGetSize(font("Helvetica", -3)) == 12 && CTFontGetSize(font("Helvetica", 7.5)) == 7.5)
    check(name(font("helvetica-bold")) == "Helvetica-Bold")
    check(name(font("Helvetica Bold")) == "Helvetica-Bold")
    check(name(font("Arial")) == "ArialMT")
    check(name(font("No Such Font")) == "Helvetica" && name(font("")) == "Helvetica")
    let light = font("HelveticaNeue-Light")
    check(CTFontCopyFamilyName(light) as String == "Helvetica Neue" && CTFontCopyFullName(light) as String == "Helvetica Neue Light")
    check(CTFontCopyDisplayName(light) as String == "Helvetica Neue Light")
    check(CTFontCopyName(light, kCTFontStyleNameKey) as String? == "Light" && CTFontCopyName(light, kCTFontSubFamilyNameKey) as String? == "Light")
    check((CTFontCopyName(light, kCTFontCopyrightNameKey) as String?)?.hasPrefix("Copyright") == true)
    check(CTFontCopyName(light, kCTFontManufacturerNameKey) == nil && CTFontCopyName(light, "nothing" as CFString) == nil)
    var language: Unmanaged<CFString>?
    check(CTFontCopyLocalizedName(font("Arial"), kCTFontFamilyNameKey, &language) as String? == "Arial" && language?.takeRetainedValue() != nil)
    check(name(CTFontCreateWithNameAndOptions("Menlo-Regular" as CFString, 9, nil, [])) == "Menlo-Regular")
    check(CFEqual(font("Helvetica", 9), font("Helvetica", 9)) && !CFEqual(font("Helvetica", 9), font("Helvetica", 10)))
    check(CFHash(font("Helvetica", 9)) == CFHash(font("Helvetica", 9)))
}

private func checkMetrics() {
    // Of Helvetica's 2048 units.
    let plain = font("Helvetica", 2048)
    check(CTFontGetUnitsPerEm(plain) == 2048 && CTFontGetGlyphCount(plain) > 1000)
    check(CTFontGetAscent(plain) == 1577 && CTFontGetDescent(plain) == 471 && CTFontGetLeading(plain) == 0)
    check(CTFontGetCapHeight(plain) == 1469 && CTFontGetXHeight(plain) == 1071)
    check(CTFontGetUnderlinePosition(plain) == -155 && CTFontGetUnderlineThickness(plain) == 101)
    check(CTFontGetSlantAngle(plain) == 0 && CTFontGetSlantAngle(font("Helvetica-Oblique")) < 0)
    // Heights go by the matrix's height, and a matrix never moves a font.
    let matrix = CGAffineTransform(a: 2, b: 0, c: 0.5, d: 3, tx: 7, ty: 8), changed = font("Helvetica", 2048, matrix)
    check(CTFontGetAscent(changed) == 1577 * 3 && CTFontGetSize(changed) == 2048 && CTFontGetSlantAngle(changed) == 0)
    check(CTFontGetMatrix(changed) == CGAffineTransform(a: 2, b: 0, c: 0.5, d: 3, tx: 0, ty: 0))
    check(!CTFontGetBoundingBox(plain).isEmpty && CTFontGetBoundingBox(changed).height > CTFontGetBoundingBox(plain).height)
}

private func checkGlyphs() {
    let plain = font("Helvetica", 2048)
    var characters = Array("A😀 ".utf16), glyphs = [CGGlyph](repeating: 9, count: 4)
    check(!CTFontGetGlyphsForCharacters(plain, &characters, &glyphs, 4) && glyphs == [36, 0, 0, 3])
    check(CTFontGetGlyphsForCharacters(plain, &characters, &glyphs, 1))
    // Arial has no glyphs for tabs, line ends and a no-break space, which are its space then, nor for other controls.
    var controls: [UniChar] = [0x09, 0x0A, 0x0D, 0xA0, 0x2028, 0x2029, 0x0B, 0x01], drawn = [CGGlyph](repeating: 9, count: 8)
    let arial = font("ArialMT", 20)
    check(CTFontGetGlyphsForCharacters(arial, &controls, &drawn, 6) && drawn.prefix(6).allSatisfy { $0 == 3 }, "\(drawn)")
    check(!CTFontGetGlyphsForCharacters(arial, &controls, &drawn, 8) && drawn.suffix(2) == [0, 0], "\(drawn)")
    check(CTFontGetGlyphWithName(plain, "A" as CFString) == 36 && CTFontGetGlyphWithName(plain, "nothing" as CFString) == 0)
    check(CTFontCopyNameForGlyph(plain, 36) as String? == "A" && CTFontCopyNameForGlyph(plain, 65000) == nil)
    // An A and a space, then a glyph there isn't.
    glyphs = [36, 3, 65000]
    var advances = [CGSize](repeating: .zero, count: 3), boxes = [CGRect](repeating: .zero, count: 3)
    check(CTFontGetAdvancesForGlyphs(plain, .default, glyphs, &advances, 3) == 1366 + 569)
    check(advances == [CGSize(width: 1366, height: 0), CGSize(width: 569, height: 0), .zero])
    let all = CTFontGetBoundingRectsForGlyphs(plain, .horizontal, glyphs, &boxes, 3)
    check(boxes[0] == all && all.height == 1469 && boxes[1].isEmpty && boxes[2].isEmpty)
    check(CTFontGetOpticalBoundsForGlyphs(plain, glyphs, &boxes, 1, 0) == CGRect(x: 0, y: -471, width: 1366, height: 2048))
    // From top to bottom, a glyph takes the typographic height, and a space its width.
    check(CTFontGetAdvancesForGlyphs(plain, .vertical, glyphs, &advances, 2) == 1536 + 348 + 569)
    var translations = [CGSize](repeating: .zero, count: 2)
    CTFontGetVerticalTranslationsForGlyphs(plain, glyphs, &translations, 2)
    check(translations == [CGSize(width: -683, height: -1536), .zero])
    check(CTFontGetLigatureCaretPositions(plain, 36, nil, 0) == 0)
    // Outlines.
    let path = CTFontCreatePathForGlyph(plain, 36, nil), moved = withUnsafePointer(to: CGAffineTransform(translationX: 100, y: 0)) { CTFontCreatePathForGlyph(plain, 36, $0) }
    check(isNear(path!.boundingBoxOfPath, all, within: 1))
    check(isNear(moved!.boundingBoxOfPath.minX - path!.boundingBoxOfPath.minX, 100))
    check(CTFontCreatePathForGlyph(plain, 3, nil) == nil && CTFontCreatePathForGlyph(plain, 65000, nil) == nil)
    // Tables, whose tags are in the array as they are.
    let tables = CTFontCopyAvailableTables(plain, [])!
    let tags = (0 ..< CFArrayGetCount(tables)).map { UInt32(UInt(bitPattern: CFArrayGetValueAtIndex(tables, $0))) }
    check(tags.contains(0x68656164) && CTFontHasTable(plain, 0x68656164) && !CTFontHasTable(plain, 0x7A7A7A7A))
    check((CTFontCopyTable(plain, 0x68656164, []) as Data?)?.count == 54 && CTFontCopyTable(plain, 0x7A7A7A7A, []) == nil)
    let set = CTFontCopyCharacterSet(plain) as CharacterSet
    check(set.contains("A") && !set.contains("日"))
    check(CTFontGetStringEncoding(plain) == 0 && CTFontGetStringEncoding(font("HiraginoSans-W3")) == 1)
    check((CTFontCopySupportedLanguages(plain) as! [String]).contains("en"))
}

private func checkCopies() {
    let plain = font("Helvetica", 13, CGAffineTransform(scaleX: 2, y: 2))
    let resized = CTFontCreateCopyWithAttributes(plain, 20, nil, nil)
    check(CTFontGetSize(resized) == 20 && CTFontGetMatrix(resized).a == 2)
    check(CTFontGetSize(CTFontCreateCopyWithAttributes(plain, 0, nil, nil)) == 13)
    check(CTFontGetSize(CTFontCreateCopyWithAttributes(plain, 0, nil, descriptor([kCTFontSizeAttribute: 30]))) == 30)
    check(CTFontGetSize(CTFontCreateCopyWithAttributes(plain, 7, nil, descriptor([kCTFontSizeAttribute: 30]))) == 7)
    check(name(CTFontCreateCopyWithAttributes(plain, 0, nil, descriptor([kCTFontNameAttribute: "Arial-BoldMT"]))) == "Arial-BoldMT")
    for other in [[kCTFontFamilyNameAttribute: "Arial"], [kCTFontStyleNameAttribute: "Bold"], [kCTFontTraitsAttribute: [kCTFontSymbolicTrait: 2]]] as [[CFString: Any]] {
        check(name(CTFontCreateCopyWithAttributes(plain, 0, nil, descriptor(other))) == "Helvetica")
    }
    let bold = CTFontCreateCopyWithSymbolicTraits(plain, 0, nil, .traitBold, .traitBold)!
    check(name(bold) == "Helvetica-Bold" && CTFontGetSize(bold) == 13 && CTFontGetMatrix(bold).a == 2)
    check(CTFontGetSymbolicTraits(bold).contains(.traitBold) && !CTFontGetSymbolicTraits(plain).contains(.traitBold))
    check(name(CTFontCreateCopyWithSymbolicTraits(font("Arial-BoldItalicMT"), 0, nil, [], .traitBold)) == "Arial-ItalicMT")
    check(CTFontCreateCopyWithSymbolicTraits(font("Menlo-Regular"), 0, nil, .traitCondensed, .traitCondensed) == nil)
    // Whether letters are all as wide isn't changed. A face must have every other trait as it is to be, and the weight that is usual for a trait.
    func changed(_ name: String, _ value: CTFontSymbolicTraits, _ mask: CTFontSymbolicTraits) -> String? { CTFontCreateCopyWithSymbolicTraits(font(name), 0, nil, value, mask).map(fontName) }
    check(changed("Menlo-Regular", .traitBold, [.traitBold, .traitMonoSpace]) == "Menlo-Bold" && changed("Menlo-Bold", [], .traitMonoSpace) == "Menlo-Bold")
    check(changed("Helvetica", .traitMonoSpace, .traitMonoSpace) == "Helvetica" && changed("Helvetica", [.traitItalic, .traitMonoSpace], [.traitItalic, .traitMonoSpace]) == "Helvetica-Oblique")
    check(changed("HelveticaNeue-CondensedBold", [], .traitBold) == nil && changed("HelveticaNeue", .traitCondensed, .traitCondensed) == nil && changed("Didot-Bold", .traitItalic, .traitItalic) == nil)
    check(changed("Avenir-Black", .traitItalic, .traitItalic) == "Avenir-BlackOblique" && changed("Avenir-Black", [.traitBold, .traitItalic], [.traitBold, .traitItalic]) == "Avenir-HeavyOblique")
    check(changed("HoeflerText-Black", [], .traitBold) == "HoeflerText-Regular")
    let family = CTFontCreateCopyWithFamily(bold, 0, nil, "Arial" as CFString)!
    check(name(family) == "Arial-BoldMT" && CTFontGetMatrix(family) == .identity)
    check(CTFontCreateCopyWithFamily(plain, 0, nil, "No Such Family" as CFString) == nil)
    let traits = CTFontCopyTraits(bold) as NSDictionary
    check(isNear(traits[kCTFontWeightTrait] as! CGFloat, 0.4) && traits[kCTFontWidthTrait] as? Double == 0 && traits[kCTFontSlantTrait] as? Double == 0)
}

private func checkDescriptors() {
    check(attributes(CTFontDescriptorCreateWithNameAndSize("Helvetica" as CFString, 0)) == [kCTFontNameAttribute: "Helvetica"])
    let own = CTFontDescriptorCreateWithNameAndSize("Helvetica" as CFString, 9)
    check(attributes(own) == [kCTFontNameAttribute: "Helvetica", kCTFontSizeAttribute: 9])
    check(CFEqual(CTFontCopyFontDescriptor(font("Helvetica", 9)), CTFontDescriptorCreateWithNameAndSize("Helvetica" as CFString, 9)))
    check(CTFontGetSize(CTFontCreateWithFontDescriptor(own, 0, nil)) == 9 && CTFontGetSize(CTFontCreateWithFontDescriptor(own, 4, nil)) == 4)
    check(CTFontGetSize(CTFontCreateWithFontDescriptorAndOptions(own, 0, nil, [])) == 9)
    // What a font is made with comes back, but for what a font hasn't.
    let slanted = font("Helvetica", 9, CGAffineTransform(a: 1, b: 0, c: 0.3, d: 1, tx: 0, ty: 0))
    check((attributes(CTFontCopyFontDescriptor(slanted))?[kCTFontMatrixAttribute] as? Data)?.count == 48)
    check(CTFontGetMatrix(CTFontCreateWithFontDescriptor(CTFontCopyFontDescriptor(slanted), 0, nil)).c == 0.3)
    check(CTFontDescriptorCopyAttribute(descriptor(["own" as CFString: "kept"]), "own" as CFString) as? String == "kept")
    check(attributes(CTFontCopyFontDescriptor(CTFontCreateWithFontDescriptor(descriptor([kCTFontNameAttribute: "Helvetica", "own" as CFString: "kept"]), 9, nil))) == attributes(own))
    // An attribute that a descriptor hasn't is its font's, unless it is one a font is made with.
    check(CTFontDescriptorCopyAttribute(own, kCTFontFamilyNameAttribute) as? String == "Helvetica")
    check((CTFontDescriptorCopyAttribute(own, kCTFontURLAttribute) as? URL)?.lastPathComponent == "Helvetica.ttc")
    for key in [kCTFontMatrixAttribute, kCTFontCascadeListAttribute, kCTFontFeatureSettingsAttribute, kCTFontOrientationAttribute, kCTFontVariationAttribute, kCTFontFixedAdvanceAttribute] {
        check(CTFontDescriptorCopyAttribute(own, key) == nil)
    }
    check(CTFontCopyAttribute(font("Helvetica"), kCTFontOrientationAttribute) as? Int == 1 && CTFontCopyAttribute(font("Helvetica"), kCTFontFormatAttribute) as? Int == 3)
    check(CTFontCopyAttribute(font("Helvetica"), "nothing" as CFString) == nil)
    var language: Unmanaged<CFString>?
    check(CTFontDescriptorCopyLocalizedAttribute(own, kCTFontFamilyNameAttribute, &language) as? String == "Helvetica")
    _ = language?.takeRetainedValue()
    // Copies.
    check(attributes(CTFontDescriptorCreateCopyWithAttributes(own, [kCTFontSizeAttribute: 3] as CFDictionary)) == [kCTFontNameAttribute: "Helvetica", kCTFontSizeAttribute: 3])
    check(attributes(CTFontDescriptorCreateCopyWithSymbolicTraits(own, .traitBold, .traitBold)) == [kCTFontNameAttribute: "Helvetica-Bold", kCTFontSizeAttribute: 9])
    check(CTFontDescriptorCreateCopyWithSymbolicTraits(CTFontDescriptorCreateWithNameAndSize("Menlo-Regular" as CFString, 9), .traitCondensed, .traitCondensed) == nil)
    check(attributes(CTFontDescriptorCreateCopyWithFamily(CTFontDescriptorCreateWithNameAndSize("Helvetica-Bold" as CFString, 9), "Arial" as CFString)) == [kCTFontNameAttribute: "Arial-BoldMT"])
    check(CTFontDescriptorCreateCopyWithFamily(own, "No Such Family" as CFString) == nil)
    let varied = CTFontDescriptorCreateCopyWithVariation(CTFontDescriptorCreateCopyWithVariation(descriptor([:]), 5 as CFNumber, 1), 6 as CFNumber, 2)
    check(attributes(varied) == [kCTFontVariationAttribute: [6: 2]])
    let set = CTFontDescriptorCreateCopyWithFeature(CTFontDescriptorCreateCopyWithFeature(descriptor([:]), 6 as CFNumber, 1 as CFNumber), 6 as CFNumber, 0 as CFNumber)
    check((attributes(set)?[kCTFontFeatureSettingsAttribute] as? [Any])?.count == 2)
    // A fixed advance.
    let fixed = CTFontCreateWithFontDescriptor(descriptor([kCTFontNameAttribute: "Helvetica", kCTFontFixedAdvanceAttribute: 50]), 20, nil)
    check(CTFontGetAdvancesForGlyphs(fixed, .default, [36], nil, 1) == 50)
}

private func checkMatching() {
    func names(_ attributes: [CFString: Any]) -> [String]? {
        (CTFontDescriptorCreateMatchingFontDescriptors(descriptor(attributes), nil) as? [CTFontDescriptor])?.compactMap { CTFontDescriptorCopyAttribute($0, kCTFontNameAttribute) as? String }.sorted()
    }
    let arial = ["Arial-BoldItalicMT", "Arial-BoldMT", "Arial-ItalicMT", "ArialMT"]
    check(names([kCTFontFamilyNameAttribute: "Arial"]) == arial && names([kCTFontNameAttribute: "Arial"]) == arial)
    check(names([kCTFontNameAttribute: "No Such Font"]) == nil && names([kCTFontFamilyNameAttribute: "No Such Family"]) == nil)
    check(names([kCTFontSizeAttribute: 9]) == ["Helvetica"] && names([:])!.count > 100)
    // A match has a name alone.
    check(attributes(CTFontDescriptorCreateMatchingFontDescriptor(CTFontDescriptorCreateWithNameAndSize("ArialMT" as CFString, 9), nil)) == [kCTFontNameAttribute: "ArialMT"])
    check(name(CTFontCreateWithFontDescriptor(descriptor([kCTFontNameAttribute: "No Such Font"]), 0, nil)) == "Helvetica")
    check(name(CTFontCreateWithFontDescriptor(descriptor([kCTFontFamilyNameAttribute: "Helvetica Neue", kCTFontTraitsAttribute: [kCTFontWeightTrait: -0.4]]), 0, nil)) == "HelveticaNeue-Light")
    check(name(CTFontCreateWithFontDescriptor(descriptor([kCTFontFamilyNameAttribute: "Arial", kCTFontTraitsAttribute: [kCTFontSymbolicTrait: 3]]), 0, nil)) == "Arial-BoldItalicMT")
    // Matching in the background ends with all that was found.
    let done = DispatchSemaphore(value: 0)
    check(CTFontDescriptorMatchFontDescriptorsWithProgressHandler([descriptor([kCTFontNameAttribute: "ArialMT"])] as CFArray, nil) { state, _ in
        if state == .didFinish { done.signal() }
        return true
    })
    check(done.wait(timeout: .now() + 30) == .success)
}

private func checkVariations() {
    check(CTFontCopyVariationAxes(font("Helvetica")) == nil && CTFontCopyVariation(font("Helvetica")) == nil)
    let skia = font("Skia-Regular", 20), weight = 0x77676874
    let axes = CTFontCopyVariationAxes(skia) as! [NSDictionary]
    check(axes.count == 2 && axes[0][kCTFontVariationAxisIdentifierKey] as? Int == weight && axes[0][kCTFontVariationAxisNameKey] as? String == "Weight")
    check(axes[0][kCTFontVariationAxisMaximumValueKey] as? Double == 3.1999 && axes[0][kCTFontVariationAxisDefaultValueKey] as? Double == 1)
    check((CTFontCopyVariation(skia) as NSDictionary?)?.count == 0)
    let heavier = CTFontCreateWithFontDescriptor(CTFontDescriptorCreateCopyWithVariation(CTFontDescriptorCreateWithNameAndSize("Skia" as CFString, 20), weight as CFNumber, 2), 0, nil)
    check(name(heavier) == "Skia-Regular_wght20000_wdth" && CTFontGetSize(heavier) == 20 && CTFontCopyVariation(heavier) == [weight: 2] as NSDictionary)
    check(CTFontCopyFullName(heavier) as String == "Skia Weight 2 Width 1" && CTFontCopyDisplayName(heavier) as String == "Skia Regular")
    check(CTFontGetAdvancesForGlyphs(heavier, .default, [65], nil, 1) != CTFontGetAdvancesForGlyphs(skia, .default, [65], nil, 1))
    check(name(font("Skia-Regular_wght20000_wdth")) == name(heavier) && CTFontCopyFullName(font("Skia-Regular_Black")) as String == "Skia Black")
}

/// Traits that the families of variable fonts have no face for.
private func checkTraitsOnAxes() {
    func changed(_ font: CTFont, _ value: CTFontSymbolicTraits, _ mask: CTFontSymbolicTraits) -> String? { CTFontCreateCopyWithSymbolicTraits(font, 0, nil, value, mask).map(fontName) }
    /// Whether this system has a font.
    func has(_ name: String) -> Bool { fontName(font(name)) == name }
    if has("KefaIII-ExtraBold") {
        let heavy = font("KefaIII-ExtraBold"), both: CTFontSymbolicTraits = [.traitBold, .traitItalic]
        check(changed(font("KefaIII-Regular"), .traitItalic, .traitItalic) == "KefaIII-Regular")
        check(changed(heavy, .traitItalic, .traitItalic) == "KefaIII-Regular_wght30C0000" && changed(heavy, both, both) == "KefaIII-Bold")
        // Its place would be lower than its axis goes, and the bold one's is where it is.
        check(changed(font("KefaIII-Light"), .traitItalic, .traitItalic) == nil && changed(font("KefaIII-Bold"), .traitItalic, .traitItalic) == nil)
    }
    if has("STIXTwoText_Medium") {
        check(changed(font("STIXTwoText_Medium"), .traitExpanded, .traitExpanded) == "STIXTwoText_wght2120000")
        // One between the named weights stays there.
        let between = CTFontCreateWithFontDescriptor(CTFontDescriptorCreateCopyWithVariation(CTFontDescriptorCreateWithNameAndSize("STIXTwoText" as CFString, 20), 0x77676874 as CFNumber, 425), 0, nil)
        check(changed(between, .traitItalic, .traitItalic) == "STIXTwoText-Italic_wght1A90000" && changed(between, .traitBold, .traitBold) == "STIXTwoText_wght1A90000")
    }
    if has("Skia-Regular_Extended") {
        check(CTFontGetSymbolicTraits(font("Skia-Regular_Extended")).contains(.traitCondensed) && !CTFontGetSymbolicTraits(font("Skia-Regular")).contains(.traitCondensed))
        check((CTFontCopyTraits(font("Skia-Regular_Extended")) as NSDictionary)[kCTFontWidthTrait] as? Double == -0.5)
    }
}

private func checkFeatures() {
    let neue = font("HelveticaNeue"), features = CTFontCopyFeatures(neue) as! [NSDictionary]
    check(features.map { $0[kCTFontFeatureTypeIdentifierKey] as? Int } == [1, 6, 17])
    let spacing = features[1][kCTFontFeatureTypeSelectorsKey] as! [NSDictionary]
    check(spacing.map { $0[kCTFontFeatureSelectorNameKey] as? String } == ["No Change", "Proportional Numbers"] && spacing[0][kCTFontFeatureSelectorDefaultKey] != nil)
    check(CTFontCopyFeatureSettings(neue) == nil)
    func settings(_ type: Int, _ selector: Int) -> [NSDictionary]? {
        CTFontCopyFeatureSettings(CTFontCreateWithFontDescriptor(CTFontDescriptorCreateCopyWithFeature(CTFontCopyFontDescriptor(neue), type as CFNumber, selector as CFNumber), 0, nil)) as? [NSDictionary]
    }
    check(settings(6, 1) == [[kCTFontFeatureTypeIdentifierKey: 6, kCTFontFeatureSelectorIdentifierKey: 1]])
    // The default changes nothing, one after a selector turns it off, and one the font hasn't is let go.
    check(settings(6, 0) == nil && settings(1, 2) == nil && settings(1, 3)?.count == 1 && settings(99, 1) == nil)
    let tagged = CTFontCreateWithFontDescriptor(descriptor([kCTFontNameAttribute: "HelveticaNeue", kCTFontFeatureSettingsAttribute: [[kCTFontOpenTypeFeatureTag: "pnum", kCTFontOpenTypeFeatureValue: 1]]]), 0, nil)
    let found = (CTFontCopyFeatureSettings(tagged) as! [NSDictionary])[0]
    check(found[kCTFontOpenTypeFeatureTag] as? String == "pnum" && found[kCTFontFeatureTypeIdentifierKey] as? Int == 6 && found[kCTFontFeatureSelectorIdentifierKey] as? Int == 1)
}

private func checkInterfaceFonts() {
    func interface(_ type: UInt32, _ size: CGFloat = 0) -> CTFont? { CTFontUIFontType(rawValue: type).flatMap { CTFontCreateUIFontForLanguage($0, size, nil) } }
    let sizes: [CGFloat] = [12, 10, 13, 13, 11, 11, 9, 9, 12, 13, 10, 13, 13, 13, 13, 13, 13, 11, 13, 9, 9, 11, 10, 13, 11, 11, 12]
    for (type, size) in sizes.enumerated() { check(CTFontGetSize(interface(UInt32(type))!) == size, "\(type)") }
    check(name(interface(0)) == "Helvetica" && name(interface(1)) == "Menlo-Regular")
    let regular = interface(2, 17)!, bold = interface(3)!
    check(CTFontGetSize(regular) == 17 && CTFontCopyFullName(regular) as String == "System Font Regular" && CTFontCopyFamilyName(regular) as String == ".AppleSystemUIFont")
    check(name(regular) == ".SFNS-Regular" && name(bold) == ".SFNS-Bold" && CTFontGetSymbolicTraits(bold) == .traitBold)
    check((CTFontCopyTraits(regular) as NSDictionary)[kCTFontSymbolicTrait] as? Int == 1 << 14 && CTFontGetSymbolicTraits(regular) == [])
    check(CTFontGetUIFontType(regular).rawValue == 2 && CTFontGetUIFontType(bold).rawValue == 3 && CTFontGetUIFontType(interface(15)!).rawValue == 55)
    check(CTFontGetUIFontType(font("Helvetica")) == .none)
    // One is always as large, and that of keys is of another file.
    check(CTFontGetSize(interface(15, 17)!) == 13 && CTFontGetSize(interface(18, 17)!) == 17 && name(interface(18)) == ".SFNS-Bold")
    check(name(interface(14)) == ".Keyboard" && CTFontGetSize(interface(14, 17)!) == 17 && CTFontGetUIFontType(interface(14)!) == .none)
    // The fonts can be made from their descriptors, which have no names.
    check(attributes(CTFontCopyFontDescriptor(bold))?[kCTFontNameAttribute] == nil && name(CTFontCreateWithFontDescriptor(CTFontCopyFontDescriptor(bold), 20, nil)) == ".SFNS-Bold")
    check(name(CTFontCreateCopyWithSymbolicTraits(regular, 0, nil, .traitItalic, .traitItalic)) == ".SFNS-RegularItalic")
}

private func checkSystemNames() {
    let ends = ["": "Regular", "Bold": "Bold", "Emphasized": "Bold", "Italic": "RegularItalic", "BoldItalic": "BoldItalic", "UltraLight": "Ultralight", "Thin": "Thin", "Light": "Light",
                "Medium": "Medium", "Demi": "Semibold", "Heavy": "Heavy", "Black": "Black", "HeavyItalic": "HeavyItalic", "DemiItalic": "SemiboldItalic"]
    for (end, face) in ends { check(name(font(".AppleSystemUIFont" + end, 13)) == ".SFNS-" + face, end) }
    let weights: KeyValuePairs = ["": 0, "UltraLight": -0.8, "Thin": -0.6, "Light": -0.4, "Medium": 0.23, "Demi": 0.3, "Bold": 0.4, "Heavy": 0.56, "Black": 0.62]
    for (end, weight) in weights {
        let traits = CTFontCopyTraits(font(".AppleSystemUIFont" + end, 13)) as NSDictionary
        check(isNear(traits[kCTFontWeightTrait] as? CGFloat ?? 9, weight, within: 0.001) && traits[kCTFontSymbolicTrait] as? Int == 1 << 14 | (weight >= 0.3 ? 2 : 0), end)
    }
    // Those that are slanted are drawn so.
    for end in ["Italic", "BoldItalic", "HeavyItalic"] {
        let slanted = font(".AppleSystemUIFont" + end, 13)
        check(isNear(CTFontGetSlantAngle(slanted), 12.5) && CTFontGetSymbolicTraits(slanted).contains(.traitItalic), end)
        check(isNear((CTFontCopyTraits(slanted) as NSDictionary)[kCTFontSlantTrait] as? CGFloat ?? 0, 12.5 / 180, within: 0.0001), end)
        check((CTFontCopyAttribute(slanted, kCTFontURLAttribute) as? URL)?.lastPathComponent == "SFNSItalic.ttf", end)
    }
    // Other ends are of no font.
    check(name(font(".AppleSystemUIFontRegular", 13)) == "Helvetica" && name(font(".AppleSystemUIFontSemibold", 13)) == "Helvetica")
    let regular = CTFontCreateUIFontForLanguage(.system, 13, nil)!
    check(attributes(CTFontCopyFontDescriptor(font(".AppleSystemUIFont", 13)))! == attributes(CTFontCopyFontDescriptor(regular))!)
    let named = CTFontDescriptorCreateWithNameAndSize(".AppleSystemUIFont" as CFString, 13)
    check(CFEqual(CTFontCreateWithFontDescriptor(named, 0, nil), regular))
}

private func fontName(_ font: CTFont) -> String { CTFontCopyPostScriptName(font) as String }

/// The second names of the font of user interfaces: one for each weight, upright and slanted, spelled as the narrower fonts' are.
/// Observed on macOS 27.0.1.
private func checkCoreNames() {
    func name(_ asked: String) -> String { CTFontCopyPostScriptName(CTFontCreateWithName(".AppleSystemUIFontCore\(asked)" as CFString, 14, nil)) as String }
    for weight in ["Thin", "Light", "Regular", "Medium", "Semibold", "Bold", "Heavy", "Black"] {
        check(name("-\(weight)") == ".SFNS-\(weight)", "Core-\(weight) is \(name("-\(weight)"))")
        if weight != "Regular" { check(name("-\(weight)Italic") == ".SFNS-\(weight)Italic", "Core-\(weight)Italic is \(name("-\(weight)Italic"))") }
    }
    check(name("-UltraLight") == ".SFNS-Ultralight" && name("-UltraLightItalic") == ".SFNS-UltralightItalic" && name("-Italic") == ".SFNS-RegularItalic")
    let plain = CTFontCreateWithName(".AppleSystemUIFontCore-Regular" as CFString, 14, nil), system = CTFontCreateUIFontForLanguage(.system, 14, nil)!
    var character: UniChar = 0x6E, glyph = CGGlyph(0)
    CTFontGetGlyphsForCharacters(plain, &character, &glyph, 1)
    check(CTFontGetAdvancesForGlyphs(plain, .default, &glyph, nil, 1) == CTFontGetAdvancesForGlyphs(system, .default, &glyph, nil, 1), "it is the font of user interfaces")
    // Names it hasn't are of the font that stands in for a hidden one.
    for other in ["", "-Ultralight", "-RegularItalic", "-Demi", "-Emphasized"] { check(!name(other).hasPrefix(".SFNS"), "Core\(other) is \(name(other))") }
}

/// A font made by one of those second names is of a second family, and stays of it as its traits and size change, until it is of
/// another design. Its descriptor has a use of that family's, and makes the same font again. Observed on macOS 27.0.1.
private func checkCoreFamily() {
    let core = ".AppleSystemUIFontCore"
    func family(_ font: CTFont) -> String { CTFontCopyFamilyName(font) as String }
    func told(_ font: CTFont) -> String { "\(fontName(font)) \(family(font)) \(CTFontCopyDisplayName(font))" }
    func usage(_ font: CTFont) -> String? { (CTFontDescriptorCopyAttributes(CTFontCopyFontDescriptor(font)) as NSDictionary)["NSCTFontUIUsageAttribute"] as? String }
    func changed(_ font: CTFont, _ value: UInt32, _ mask: UInt32) -> CTFont {
        CTFontCreateCopyWithSymbolicTraits(font, 0, nil, CTFontSymbolicTraits(rawValue: value), CTFontSymbolicTraits(rawValue: mask))!
    }
    let bold = CTFontCreateWithName("\(core)-Bold" as CFString, 14, nil), italic = CTFontCreateWithName("\(core)-Italic" as CFString, 14, nil)
    check(told(bold) == ".SFNS-Bold \(core) System Font Bold" && usage(bold) == "CTFontSystemUICoreBold", "\(told(bold)) \(usage(bold) ?? "none")")
    check(told(italic) == ".SFNS-RegularItalic \(core) System Font Regular Italic Regular Italic" && usage(italic) == "CTFontSystemUICoreItalic", "\(told(italic)) \(usage(italic) ?? "none")")
    check(told(changed(bold, 1, 1)) == ".SFNS-BoldItalic \(core) System Font Regular Italic Bold Italic", told(changed(bold, 1, 1)))
    check(told(changed(bold, 0, 2)) == ".SFNS-Regular \(core) System Font Regular", told(changed(bold, 0, 2)))
    let narrow = changed(bold, 0x40, 0x40)
    check(told(narrow) == ".SFNS-SemiCondensedBold \(core) \(core)Condensed-Bold" && usage(narrow) == "CTFontSystemUICoreCondensedBold", "\(told(narrow)) \(usage(narrow) ?? "none")")
    check(family(changed(bold, 0x400, 0x400)) == ".AppleSystemUIFontMonospaced", family(changed(bold, 0x400, 0x400)))
    check(family(CTFontCreateCopyWithAttributes(bold, 20, nil, nil)) == core)
    // Its descriptor, and one of its name or its family, make a font of the family.
    check(told(CTFontCreateWithFontDescriptor(CTFontCopyFontDescriptor(bold), 18, nil)) == told(bold))
    check(told(CTFontCreateWithFontDescriptor(CTFontCopyFontDescriptor(narrow), 18, nil)) == told(narrow))
    check(told(CTFontCreateWithFontDescriptor(CTFontDescriptorCreateWithNameAndSize("\(core)-Bold" as CFString, 14), 14, nil)) == told(bold))
    let byFamily = CTFontCreateWithFontDescriptor(CTFontDescriptorCreateWithAttributes([kCTFontFamilyNameAttribute: core] as CFDictionary), 14, nil)
    check(told(byFamily) == ".SFNS-Regular \(core) System Font Regular", told(byFamily))
    // The narrower fonts have second names too.
    let named = CTFontCreateWithName("\(core)Condensed-Bold" as CFString, 14, nil)
    check(told(named) == told(narrow), told(named))
    // The font's first names are of its first family.
    check(family(CTFontCreateWithName(".AppleSystemUIFontHeavy" as CFString, 14, nil)) == ".AppleSystemUIFont")
}

/// The narrower fonts of the system by their names: one for each weight, the lightest spelled with two capitals; the one of small
/// screens slanted too, and named by "Italic" alone where it is of the regular weight. Observed on macOS 27.0.1.
private func checkDesignNames() {
    func made(_ end: String) -> (name: String, family: String) {
        let font = CTFontCreateWithName((".AppleSystemUIFont" + end) as CFString, 14, nil)
        return (CTFontCopyPostScriptName(font) as String, CTFontCopyFamilyName(font) as String)
    }
    for (asked, weight) in [("UltraLight", "Ultralight"), ("Thin", "Thin"), ("Light", "Light"), ("Regular", "Regular"), ("Medium", "Medium"),
                            ("Semibold", "Semibold"), ("Bold", "Bold"), ("Heavy", "Heavy"), ("Black", "Black")] {
        check(made("Compact-" + asked) == (".SFCompact-" + weight, ".AppleSystemUIFontCompact"), "compact \(asked)")
        check(made("Condensed-" + asked) == (".SFNS-SemiCondensed" + weight, ".AppleSystemUIFont"), "condensed \(asked)")
        check(made("Condensed-" + asked + "Italic").name == "Helvetica", "condensed \(asked) italic")
        if asked != "Regular" { check(made("Compact-" + asked + "Italic").name == ".SFCompact-" + weight + "Italic", "compact \(asked) italic") }
    }
    check(made("Compact-Italic").name == ".SFCompact-RegularItalic", "compact italic")
    for other in ["Compact-RegularItalic", "Compact-Ultralight", "Condensed-Ultralight", "Compact", "Condensed", "Compact-Demi", "Condensed-Italic"] {
        check(made(other).name == "Helvetica", other)
    }
    let traits = CTFontCopyTraits(CTFontCreateWithName(".AppleSystemUIFontCondensed-Bold" as CFString, 14, nil)) as NSDictionary
    check((traits[kCTFontWidthTrait] as? Double).map { abs($0 + 0.2) < 0.001 } == true && (traits[kCTFontSymbolicTrait] as? UInt32).map { $0 & 0x42 == 0x42 } == true, "condensed traits")
}

/// The system's font with serifs and those with rounded ends, by their names: what they are called, what their descriptors say, and
/// which fonts they become with other traits. Observed on macOS 27.0.1.
private func checkSerifAndRoundedNames() {
    func font(_ end: String) -> CTFont { CTFontCreateWithName((".AppleSystemUIFont" + end) as CFString, 14, nil) }
    func name(_ font: CTFont) -> String { CTFontCopyPostScriptName(font) as String }
    func changed(_ font: CTFont, _ value: CTFontSymbolicTraits, _ mask: CTFontSymbolicTraits) -> String? { CTFontCreateCopyWithSymbolicTraits(font, 0, nil, value, mask).map(name) }
    func usage(_ font: CTFont) -> String? { (CTFontDescriptorCopyAttributes(CTFontCopyFontDescriptor(font)) as NSDictionary)["NSCTFontUIUsageAttribute"] as? String }
    for weight in ["Regular", "Medium", "Semibold", "Bold", "Heavy", "Black"] {
        let upright = font("Serif-" + weight)
        check(name(upright) == ".NewYork-" + weight && CTFontCopyFamilyName(upright) as String == ".AppleSystemUIFontSerif", "serif \(weight)")
        check(CTFontCopyFullName(upright) as String == ".New York " + weight && usage(upright) == "CTFontSystemUISerif" + weight, "serif \(weight)")
        check(name(CTFontCreateWithFontDescriptor(CTFontCopyFontDescriptor(upright), 0, nil)) == name(upright), "serif \(weight) again")
        let slanted = font("Serif-" + (weight == "Regular" ? "" : weight) + "Italic")
        check(name(slanted) == ".NewYork-" + weight + "Italic" && CTFontCopyFullName(slanted) as String == ".New York Italic \(weight) Italic", "serif \(weight) italic")
        check(changed(upright, .traitItalic, .traitItalic) == name(slanted) && changed(slanted, [], .traitItalic) == name(upright), "serif \(weight) slanted")
        check(changed(upright, [], .traitBold) == ".NewYork-Regular", "serif \(weight) not bold")
        check(changed(upright, .traitBold, .traitBold) == (["Regular", "Medium"].contains(weight) ? ".NewYork-Semibold" : name(upright)), "serif \(weight) bold")
        check(changed(upright, .traitCondensed, .traitCondensed) == name(upright), "serif \(weight) condensed")
    }
    check(changed(font("Serif-Black"), .traitMonoSpace, .traitMonoSpace) == ".AppleSystemUIFontMonospaced-Heavy", "serif monospaced")
    // It goes with its size from 12 points on.
    check((CTFontCopyVariation(font("Serif-Regular")) as? [Int: Double])?[0x6F70_737A] == 14, "serif size")
    for (design, shown) in [("Rounded", ".SF NS Rounded "), ("CompactRounded", ".SF Compact Rounded ")] {
        for weight in ["Ultralight", "Thin", "Light", "Regular", "Medium", "Semibold", "Bold", "Heavy", "Black"] {
            let made = font(design + "-" + weight), own = ".AppleSystemUIFont\(design)-\(weight)"
            check(name(made) == own && CTFontCopyFamilyName(made) as String == ".AppleSystemUIFont" + design, "\(design) \(weight)")
            // The system shows it by this name until its full name is asked for, and by that one after.
            check(CTFontCopyDisplayName(made) as String == shown + weight && CTFontCopyFullName(made) as String == own, "\(design) \(weight) names")
            check(usage(made) == "CTFontSystemUI\(design)\(weight)", "\(design) \(weight) use")
            check(changed(made, [], .traitBold) == own && changed(made, .traitItalic, .traitItalic) == own, "\(design) \(weight) stays")
            let isBold = ["Semibold", "Bold", "Heavy", "Black"].contains(weight)
            check(changed(made, .traitBold, .traitBold) == (isBold ? own : ".AppleSystemUIFont\(design)-Semibold"), "\(design) \(weight) bold")
            check(name(font(design + "-" + weight + "Italic")) == "Helvetica", "\(design) \(weight) italic")
        }
    }
    for other in ["Serif-Light", "Serif-Thin", "Serif-RegularItalic", "Serif", "Rounded", "Rounded-UltraLight"] { check(name(font(other)) == "Helvetica", other) }
}

/// A copy of a font in a weight.
private func weighed(_ font: CTFont, _ weight: Double) -> CTFont {
    CTFontCreateCopyWithAttributes(font, 0, nil, descriptor([kCTFontTraitsAttribute: [kCTFontWeightTrait: weight]]))
}

private func width(_ text: String, _ font: CTFont, _ more: [CFString: Any] = [:]) -> CGFloat {
    let attributes = more.merging([kCTFontAttributeName: font]) { $1 }
    return CGFloat(CTLineGetTypographicBounds(CTLineCreateWithAttributedString(CFAttributedStringCreate(nil, text as CFString, attributes as CFDictionary)), nil, nil, nil))
}

private func checkSystemWeights() {
    let regular = CTFontCreateUIFontForLanguage(.system, 17, nil)!, usage = "NSCTFontUIUsageAttribute" as CFString
    func type(_ font: CTFont) -> UInt32 { CTFontGetUIFontType(font).rawValue }
    let weights: [(weight: Double, name: String, use: String, type: UInt32, width: CGFloat)] = [
        (-0.8, "Ultralight", "UltraLight", 104, 68.733), (-0.6, "Thin", "Thin", 102, 69.162), (-0.4, "Light", "Light", 103, 70.040), (0.23, "Medium", "Medium", 105, 72.673),
        (0.3, "Semibold", "Demi", 106, 74.097), (0.4, "Bold", "Bold", 107, 76.056), (0.56, "Heavy", "Heavy", 108, 78.905), (0.62, "Black", "Black", 109, 81.397)]
    // The widths are near, since places on axes may round what a letter moves the pen by.
    for (weight, name, use, number, wide) in weights {
        let font = weighed(regular, weight), slanted = CTFontCreateCopyWithSymbolicTraits(font, 0, nil, .traitItalic, .traitItalic)!
        check(fontName(font) == ".SFNS-" + name && CTFontCopyFamilyName(font) as String == ".AppleSystemUIFont" && CTFontCopyFullName(font) as String == "System Font " + name, name)
        check(attributes(CTFontCopyFontDescriptor(font))?[usage] as? String == "CTFont\(use)Usage" && type(font) == number, name)
        check(CTFontGetSymbolicTraits(font) == (weight >= 0.3 ? .traitBold : []) && isNear(width("Hamburg", font), wide), "\(name) \(width("Hamburg", font))")
        check(fontName(slanted) == ".SFNS-\(name)Italic" && CTFontCopyFullName(slanted) as String == "System Font Regular Italic \(name) Italic" && type(slanted) == number + 29, name)
        check(attributes(CTFontCopyFontDescriptor(slanted))?[usage] as? String == "CTFont\(use)ItalicUsage", name)
        check(CFEqual(CTFontCreateWithFontDescriptor(CTFontCopyFontDescriptor(font), 0, nil), font), name)
    }
    check(CFEqual(weighed(regular, 0), regular) && name(weighed(regular, -1)) == ".SFNS-Ultralight" && name(weighed(regular, 1)) == ".SFNS-Black")
    // One between two is as far between them, and has no name but its place's.
    let between = weighed(regular, 0.1)
    check(fontName(between).hasPrefix(".SFNS-Regular_") && isNear((CTFontCopyTraits(between) as NSDictionary)[kCTFontWeightTrait] as? CGFloat ?? 9, 0.1, within: 0.001))
    check(isNear(width("Hamburg", between), 71.566), "\(width("Hamburg", between))")
    check(CTFontCopyFamilyName(between) as String == ".SF NS" && CTFontCopyFullName(between) as String == ".SF NS Regular" && attributes(CTFontCopyFontDescriptor(between))?.count == 2)
    // Only the regular one is made bold, and all are made regular.
    func bold(_ font: CTFont, _ isBold: Bool) -> String { CTFontCreateCopyWithSymbolicTraits(font, 0, nil, isBold ? .traitBold : [], .traitBold).map(fontName) ?? "" }
    check(bold(regular, true) == ".SFNS-Bold" && bold(weighed(regular, 0.23), true) == ".SFNS-Medium" && bold(weighed(regular, -0.4), true) == ".SFNS-Light")
    check(bold(weighed(regular, 0.56), false) == ".SFNS-Regular")
    // A weight changes what has a use, but not a name; nor does it change other fonts.
    func made(_ attributes: [CFString: Any]) -> String { fontName(CTFontCreateWithFontDescriptor(descriptor(attributes.merging([kCTFontTraitsAttribute: [kCTFontWeightTrait: 0.4]]) { $1 }), 17, nil)) }
    check(made([usage: "CTFontRegularUsage"]) == ".SFNS-Bold" && made([kCTFontNameAttribute: ".AppleSystemUIFont"]) == ".SFNS-Regular")
    check(made([kCTFontFamilyNameAttribute: ".AppleSystemUIFont"]) == ".SFNS-Bold" && made([usage: "CTFontNoSuchUsage"]) != ".SFNS-Regular")
    check(name(weighed(font("Helvetica"), 0.4)) == "Helvetica")
    // At another size it is drawn for that size.
    check(isNear(width("Hamburg", CTFontCreateCopyWithAttributes(weighed(regular, 0.4), 12, nil, nil)), 55.819))
    let slanted = CTFontCreateCopyWithSymbolicTraits(regular, 0, nil, .traitItalic, .traitItalic)!, emphasized = CTFontCreateUIFontForLanguage(.emphasizedSystem, 17, nil)!
    let both = CTFontCreateCopyWithSymbolicTraits(emphasized, 0, nil, .traitItalic, .traitItalic)!
    check(CTFontCopyFullName(slanted) as String == "System Font Regular Italic Regular Italic" && CTFontCopyDisplayName(slanted) as String == "System Font Italic")
    check(CTFontCopyDisplayName(emphasized) as String == "System Font Emphasized" && CTFontCopyDisplayName(both) as String == ".AppleSystemUIFontEmphasizedItalic" && type(both) == 52)
}

private func checkSystemWidths() {
    let regular = CTFontCreateUIFontForLanguage(.system, 20, nil)!, usage = "NSCTFontUIUsageAttribute" as CFString
    func with(_ font: CTFont, _ traits: [CFString: Any]) -> CTFont { CTFontCreateCopyWithAttributes(font, 0, nil, descriptor([kCTFontTraitsAttribute: traits])) }
    func traits(_ font: CTFont) -> (symbolic: Int, width: CGFloat) {
        let traits = CTFontCopyTraits(font) as NSDictionary
        return (traits[kCTFontSymbolicTrait] as? Int ?? 0, traits[kCTFontWidthTrait] as? CGFloat ?? 9)
    }
    func advance(_ font: CTFont) -> CGFloat {
        var character = UInt16(UInt8(ascii: "W")), glyph = CGGlyph(0)
        CTFontGetGlyphsForCharacters(font, &character, &glyph, 1)
        return CTFontGetAdvancesForGlyphs(font, .default, &glyph, nil, 1)
    }
    let widths: [(width: Double, name: String, advance: CGFloat)] = [
        (-1, "Ultra Compressed ", 8.570), (-0.5, "Ultra Compressed ", 8.570), (-0.4, "Extra Compressed ", 9.954), (-0.3, "Compressed ", 11.509), (-0.21, "Condensed ", 13.912),
        (-0.1, "Semi Condensed ", 16.319), (-0.04, "", 18.699), (0.1, "Semi Expanded ", 21.103), (0.2, "Expanded ", 23.480), (0.3, "Extra Expanded ", 26.153), (1, "Extra Expanded ", 26.153)]
    for (width, name, wide) in widths {
        let font = with(regular, [kCTFontWidthTrait: width]), bits = name.isEmpty ? 0 : width < 0 ? 0x40 : 0x20
        check(fontName(font) == ".SFNS-" + name.filter { $0 != " " } + "Regular" && CTFontCopyFullName(font) as String == "System Font \(name)Regular", "\(width) \(fontName(font))")
        check(CTFontCopyName(font, kCTFontStyleNameKey) as String? == "Regular" && CTFontCopyDisplayName(font) as String == "System Font Regular", name)
        check(traits(font).symbolic == 0x4000 | bits && isNear(traits(font).width, width, within: 0.001) && CTFontGetUIFontType(font).rawValue == 2, name)
        check(isNear(advance(font), wide), "\(name) \(advance(font))")
        let again = CTFontCopyFontDescriptor(font)
        check(attributes(again)?[usage] as? String == "CTFontRegularUsage" && CFEqual(CTFontCreateWithFontDescriptor(again, 0, nil), font), name)
    }
    // A width stays with another weight, size or slant, and goes with its symbolic trait.
    let narrow = with(regular, [kCTFontWidthTrait: -0.2]), bold = CTFontCreateCopyWithSymbolicTraits(narrow, 0, nil, .traitBold, .traitBold)!
    check(fontName(bold) == ".SFNS-CondensedBold" && isNear(advance(bold), 15.204) && traits(bold).symbolic == 0x4042)
    check(fontName(with(narrow, [kCTFontWeightTrait: 0.4])) == ".SFNS-CondensedBold" && fontName(with(regular, [kCTFontWidthTrait: -0.2, kCTFontWeightTrait: 0.3])) == ".SFNS-CondensedSemibold")
    check(isNear(advance(CTFontCreateCopyWithAttributes(narrow, 40, nil, nil)), 27.635) && fontName(with(narrow, [kCTFontWidthTrait: 0])) == ".SFNS-Regular")
    check(CTFontCreateCopyWithSymbolicTraits(narrow, 0, nil, [], .traitCondensed).map(fontName) == ".SFNS-Regular")
    let made = CTFontCreateCopyWithSymbolicTraits(regular, 0, nil, .traitCondensed, .traitCondensed).map(fontName)
    check(made == ".SFNS-SemiCondensedRegular" && CTFontCreateCopyWithSymbolicTraits(regular, 0, nil, .traitExpanded, .traitExpanded).map(fontName) == ".SFNS-Regular")
    let slanted = CTFontCreateCopyWithSymbolicTraits(narrow, 0, nil, .traitItalic, .traitItalic)!
    check(fontName(slanted) == ".SFNS-CondensedRegular" && isNear(advance(slanted), 13.912) && CTFontCopyName(slanted, kCTFontStyleNameKey) as String? == "Regular Italic")
    check(traits(slanted).symbolic == 0x4041 && CTFontCopyFullName(slanted) as String == "System Font Condensed Regular")
    // A weight between two that have names is between those of its width.
    let between = with(regular, [kCTFontWidthTrait: -0.2, kCTFontWeightTrait: 0.1])
    check(fontName(between).hasPrefix(".SFNS-Regular_") && isNear((CTFontCopyTraits(between) as NSDictionary)[kCTFontWeightTrait] as? CGFloat ?? 9, 0.1, within: 0.001) && isNear(advance(between), 14.121))
    // By name too, but other fonts have only the widths of their own.
    let named = descriptor([kCTFontNameAttribute: ".AppleSystemUIFont", kCTFontTraitsAttribute: [kCTFontWidthTrait: 0.2]])
    check(fontName(CTFontCreateWithFontDescriptor(named, 20, nil)) == ".SFNS-ExpandedRegular" && fontName(with(font("Menlo-Regular"), [kCTFontWidthTrait: -0.2])) == "Menlo-Regular")
}

private func checkSystemTraits() {
    func changed(_ font: CTFont, _ value: UInt32, _ mask: UInt32) -> CTFont? {
        CTFontCreateCopyWithSymbolicTraits(font, 0, nil, CTFontSymbolicTraits(rawValue: value), CTFontSymbolicTraits(rawValue: mask))
    }
    func system(_ end: String) -> CTFont { font(".AppleSystemUIFont" + end, 15) }
    // The upright fonts are made condensed, slanted and emphasized ones are of another family, and the monospaced font is another trait's. Bits:
    // 1 italic, 2 bold, 0x20 expanded, 0x40 condensed, 0x400 monospaced.
    let expected: [(end: String, value: UInt32, mask: UInt32, name: String)] = [
        ("", 0x40, 0x40, ".SFNS-SemiCondensedRegular"), ("", 0x42, 0x42, ".SFNS-SemiCondensedBold"), ("", 0x41, 0x41, ".SFNS-Regular"), ("", 0x20, 0x20, ".SFNS-Regular"),
        ("Thin", 0x42, 0x42, ".SFNS-SemiCondensedThin"), ("Heavy", 0x40, 0x42, ".SFNS-SemiCondensedHeavy"), ("Heavy", 0x41, 0x41, ".SFNS-Heavy"),
        ("Emphasized", 0x40, 0x40, ".SFCompact-Bold"), ("Emphasized", 0x40, 0x42, ".SFCompact-Regular"), ("Emphasized", 0x41, 0x41, ".SFCompact-BoldItalic"),
        ("Italic", 0x40, 0x40, ".SFCompact-RegularItalic"), ("MediumItalic", 0x40, 0x40, ".SFCompact-RegularItalic"), ("DemiItalic", 0x40, 0x40, ".SFCompact-BoldItalic"),
        ("", 0x400, 0x400, ".AppleSystemUIFontMonospaced-Regular"), ("", 0x402, 0x402, ".AppleSystemUIFontMonospaced-Semibold"), ("", 0x440, 0x440, ".SFNS-Regular"),
        ("Emphasized", 0x400, 0x402, ".AppleSystemUIFontMonospaced-Medium"), ("Thin", 0x400, 0x400, ".AppleSystemUIFontMonospaced-Light"),
        ("BlackItalic", 0x400, 0x400, ".AppleSystemUIFontMonospaced-HeavyItalic"),
        ("Monospaced-Regular", 0x40, 0x40, ".AppleSystemUIFontMonospaced-Regular"), ("Monospaced-Medium", 2, 2, ".AppleSystemUIFontMonospaced-Semibold")]
    for (end, value, mask, made) in expected { check(changed(system(end), value, mask).map(fontName) == made, "\(end) \(value) \(mask)") }

    let narrow = changed(system(""), 0x40, 0x40)!, compact = changed(system("Emphasized"), 0x40, 0x40)!
    let kinds: [(font: CTFont, type: UInt32, usage: String, family: String, style: String, full: String, shown: String, width: CGFloat, wide: CGFloat)] = [
        (narrow, 168, "CondensedRegular", ".AppleSystemUIFont", "Condensed Regular", "System Font Semi Condensed Regular", ".AppleSystemUIFontCondensed-Regular", -0.2, 57.722),
        (changed(system("Demi"), 0x40, 0x40)!, 174, "CondensedSemiBold", ".AppleSystemUIFont", "Condensed Semibold", "System Font Semi Condensed Semibold", ".AppleSystemUIFontCondensed-Semibold", -0.2, 61.414),
        (changed(system("UltraLight"), 0x40, 0x40)!, 172, "CondensedUltraLight", ".AppleSystemUIFont", "Condensed UltraLight", "System Font Semi Condensed Ultralight", ".AppleSystemUIFontCondensed-UltraLight", -0.2, 55.546),
        (compact, 142, "AlternateBold", ".AppleSystemUIFontCompact", "Bold", ".SF Compact Bold", ".SF Compact Bold", 0, 67.615),
        (changed(system("Italic"), 0x40, 0x40)!, 150, "AlternateItalic", ".AppleSystemUIFontCompact", "Regular Italic", ".SF Compact Regular Italic", ".SF Compact Regular Italic", 0, 63.982)]
    for (font, type, usage, family, style, full, shown, trait, wide) in kinds {
        check(CTFontGetUIFontType(font).rawValue == type && attributes(CTFontCopyFontDescriptor(font))?["NSCTFontUIUsageAttribute" as CFString] as? String == "CTFontSystemUI" + usage, usage)
        check(CTFontCopyFamilyName(font) as String == family && CTFontCopyName(font, kCTFontStyleNameKey) as String? == style, usage)
        check(CTFontCopyFullName(font) as String == full && CTFontCopyDisplayName(font) as String == shown, usage)
        check(isNear((CTFontCopyTraits(font) as NSDictionary)[kCTFontWidthTrait] as? CGFloat ?? 9, trait, within: 0.001) && isNear(width("Hamburg", font), wide, within: 0.002), "\(usage) \(width("Hamburg", font))")
        check(CFEqual(CTFontCreateWithFontDescriptor(CTFontCopyFontDescriptor(font), 0, nil), font), usage)
    }
    // Changed again, a narrow one has two weights and none that is slanted, and the other family stays what it is.
    check(changed(narrow, 0, 0x40).map(fontName) == ".SFNS-Regular" && changed(narrow, 2, 2).map(fontName) == ".SFNS-SemiCondensedBold" && changed(narrow, 1, 1).map(fontName) == ".SFNS-CondensedRegular")
    check(changed(changed(system("Heavy"), 0x40, 0x40)!, 0, 2).map(fontName) == ".SFNS-SemiCondensedRegular" && changed(narrow, 0x400, 0x400).map(fontName) == ".SFNS-SemiCondensedRegular")
    check(changed(compact, 0, 0x40).map(fontName) == ".SFCompact-Bold" && changed(compact, 0, 2).map(fontName) == ".SFCompact-Regular" && changed(compact, 0x400, 0x400).map(fontName) == ".AppleSystemUIFontMonospaced-Bold")
    let made = CTFontDescriptorCreateCopyWithSymbolicTraits(CTFontCopyFontDescriptor(system("Emphasized")), .traitCondensed, .traitCondensed)
    check(made.map { fontName(CTFontCreateWithFontDescriptor($0, 15, nil)) } == ".SFCompact-Bold")
}

private func checkMonospacedSystemFonts() {
    let family = ".AppleSystemUIFontMonospaced", weights: KeyValuePairs = ["Light": -0.4, "Regular": 0, "Medium": 0.23, "Semibold": 0.3, "Bold": 0.4, "Heavy": 0.56]
    for (number, (weight, trait)) in weights.enumerated() {
        for (isItalic, end) in [(false, ""), (true, "Italic")] {
            let name = "\(family)-\(weight)\(end)", font = font(name, 17), traits = CTFontCopyTraits(font) as NSDictionary
            check(fontName(font) == name && CTFontCopyFamilyName(font) as String == family && CTFontCopyFullName(font) as String == name, name)
            check(CTFontGetSymbolicTraits(font).rawValue == 0x4400 | (trait >= 0.3 ? 2 : 0) | (isItalic ? 1 : 0) && isNear(traits[kCTFontWeightTrait] as? CGFloat ?? 9, trait, within: 0.001), name)
            check(CTFontGetUIFontType(font).rawValue == UInt32(253 + number + (isItalic ? 6 : 0)) && isNear(CTFontGetSlantAngle(font), isItalic ? 12.5 : 0), name)
            check(isNear(width("iiii", font), 42.035, within: 0.002) && isNear(width("MMMM", font), 42.035, within: 0.002), name)
            check(attributes(CTFontCopyFontDescriptor(font))?["NSCTFontUIUsageAttribute" as CFString] as? String == "CTFontSystemUIMonospaced\(weight)\(end)", name)
            check(CFEqual(CTFontCreateWithFontDescriptor(CTFontCopyFontDescriptor(font), 0, nil), font), name)
        }
    }
    check(name(CTFontCreateWithFontDescriptor(descriptor([kCTFontFamilyNameAttribute: family]), 17, nil)) == family + "-Light")
    for end in ["", "-Ultralight", "-Thin", "-Black", "-Nonsense"] { check(name(font(family + end, 17)) == "Helvetica", end) }
    let regular = font(family + "-Regular", 17)
    check(CTFontCreateCopyWithSymbolicTraits(regular, 0, nil, .traitBold, .traitBold).map(fontName) == family + "-Semibold")
    check(CTFontCreateCopyWithSymbolicTraits(font(family + "-Bold", 17), 0, nil, [], .traitBold).map(fontName) == family + "-Regular")
    check(name(weighed(regular, 0.4)) == family + "-Regular")
}

private func checkTracking() {
    func system(_ size: CGFloat) -> CTFont { CTFontCreateUIFontForLanguage(.system, size, nil)! }
    // The letters of the system's font are closer or further apart by its size, in what glyphs move the pen by too.
    let widths: KeyValuePairs<CGFloat, CGFloat> = [4: 31.2891, 8: 61.4062, 10: 75.3906, 12.16: 90.1906, 12.5: 92.4072, 13: 95.7227, 17: 121.8555, 17.5: 125.3542, 20: 141.9144, 28: 199.6094, 60: 422.1680, 200: 1398.4375]
    for (size, wide) in widths {
        var glyphs = [CGGlyph](repeating: 0, count: 10)
        CTFontGetGlyphsForCharacters(system(size), Array(repeating: 0x48, count: 10), &glyphs, 10)
        let sum = CTFontGetAdvancesForGlyphs(system(size), .horizontal, glyphs, nil, 10)
        check(isNear(width("HHHHHHHHHH", system(size)), wide) && isNear(CGFloat(sum), wide), "\(size): \(sum)")
    }
    // It is beside kerning, and what is asked for.
    let font = system(17), kern = kCTKernAttributeName, track = kCTTrackingAttributeName
    let asked: [([CFString: Any], CGFloat)] = [([:], 40.8564), ([kern: 0], 44.0938), ([kern: 1], 44.8564), ([kern: -1], 36.8564), ([track: 0], 40.8564), ([track: 1], 44.8564),
                                               ([kern: 0, track: 0], 44.0938), ([kern: 0, track: 1], 48.0938)]
    for (attributes, wide) in asked { check(isNear(width("AVAV", font, attributes), wide, within: 0.002), "\(attributes): \(width("AVAV", font, attributes))") }
    // It is after what takes room, and not in another font.
    let texts: KeyValuePairs<String, CGFloat> = ["H H ": 33.0703, "HH\n": 24.3711, "H\tH": 40.1855, "a\u{200D}be\u{301}": 28.2393]
    for (text, wide) in texts { check(isNear(width(text, font), wide, within: 0.002), "\(text.debugDescription): \(width(text, font))") }
    let other = CTFontCreateForString(font, "日" as CFString, CFRange(location: 0, length: 1))
    check(isNear(width("H日H", font), 2 * width("H", font) + width("日", other), within: 0.002))
    // Carets go after it, where they are in the middle of kerning.
    func carets(_ text: String, _ attributes: [CFString: Any] = [:]) -> [CGFloat] {
        let line = CTLineCreateWithAttributedString(CFAttributedStringCreate(nil, text as CFString, attributes.merging([kCTFontAttributeName: font]) { $1 } as CFDictionary))
        return (0 ... text.utf16.count).map { CTLineGetOffsetForStringIndex(line, $0, nil) }
    }
    let places: [(String, [CFString: Any], [CGFloat])] = [("HHH", [:], [0, 12.1855, 24.3711, 36.5566]), ("HHH", [kern: 1], [0, 12.6855, 25.8711, 38.5566]), ("AVA", [:], [0, 10.4839, 20.4282, 30.9121]),
                                                          ("H H ", [:], [0, 12.1855, 16.5352, 28.7207, 33.0703]), ("HH\n", [:], [0, 12.1855, 24.3711, 24.3711])]
    for (text, attributes, expected) in places {
        let found = carets(text, attributes)
        check(zip(found, expected).allSatisfy { isNear($0, $1, within: 0.002) }, "\(text.debugDescription) \(attributes): \(found)")
    }
    // Others that have the table for it aren't.
    let hoefler = CTFontCreateWithName("HoeflerText-Regular" as CFString, 17, nil)
    check(!CTFontHasTable(hoefler, CTFontTableTag(kCTFontTableTrak)) || isNear(width("HHHH", hoefler), 58.888, within: 0.002))
}

private func checkFallback() {
    let plain = font("Helvetica", 13)
    func isKept(_ text: String, _ length: Int? = nil) -> Bool { CFEqual(CTFontCreateForString(plain, text as CFString, CFRange(location: 0, length: length ?? text.utf16.count)), plain) }
    // A font that has the first character is kept, whatever else there is.
    check(isKept("abc") && isKept("a日") && isKept("日", 0) && !isKept("日本語") && !isKept("😀"))
    check(name(CTFontCreateForString(plain, "😀" as CFString, CFRange(location: 0, length: 2))) == "AppleColorEmoji")
    let other = CTFontCreateForStringWithLanguage(plain, "ا" as CFString, CFRange(location: 0, length: 1), "ar" as CFString)
    check(CTFontGetSize(other) == 13 && !CFEqual(other, plain))
    let cascade = CTFontCopyDefaultCascadeListForLanguages(plain, ["ja"] as CFArray) as! [CTFontDescriptor]
    check(cascade.count > 3 && cascade.allSatisfy { attributes($0)?.count == 1 })
}

/// What drawing white on black covers: a box that holds everything bright.
func drawn(_ side: Int = 60, _ draw: (CGContext) -> Void) -> CGRect {
    let context = CGContext(data: nil, width: side, height: side, bitsPerComponent: 8, bytesPerRow: side * 4, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    context.setFillColor(red: 1, green: 1, blue: 1, alpha: 1)
    draw(context)
    let pixels = context.data!.assumingMemoryBound(to: UInt8.self)
    var box = CGRect.null
    for y in 0 ..< side { for x in 0 ..< side where pixels[(y * side + x) * 4] > 100 { box = box.union(CGRect(x: x, y: side - 1 - y, width: 1, height: 1)) } }
    return box
}

private func checkGlyphDrawing() {
    let plain = font("Helvetica", 20), glyph: [CGGlyph] = [36, 36]
    let one = drawn { CTFontDrawGlyphs(plain, glyph, [CGPoint(x: 10, y: 10)], 1, $0) }
    check(isNear(one, CGRect(x: 10, y: 10, width: 13, height: 14), within: 1.1))
    let two = drawn { CTFontDrawGlyphs(plain, glyph, [CGPoint(x: 10, y: 10), CGPoint(x: 30, y: 30)], 2, $0) }
    check(isNear(two, CGRect(x: 10, y: 10, width: 33, height: 34), within: 1.1))
    // A text matrix moves the places as well as the glyphs.
    let large = drawn { context in
        context.textMatrix = CGAffineTransform(scaleX: 2, y: 2)
        CTFontDrawGlyphs(plain, glyph, [CGPoint(x: 10, y: 10)], 1, context)
    }
    check(isNear(large, CGRect(x: 20, y: 20, width: 26, height: 28), within: 2.1))
    if let graphics = Optional(CTFontCopyGraphicsFont(plain, nil)) { check(name(CTFontCreateWithGraphicsFont(graphics, 9, nil, nil)) == "Helvetica") }
}

private final class ImageProvider: NSObject, CTAdaptiveImageProviding {
    var proposed: CGSize = .zero
    func image(forProposedSize size: CGSize, scaleFactor: CGFloat, imageOffset: UnsafeMutablePointer<CGPoint>, imageSize: UnsafeMutablePointer<CGSize>) -> CGImage? {
        proposed = size
        (imageOffset.pointee, imageSize.pointee) = (CGPoint(x: 5, y: 10), CGSize(width: 10, height: 10))
        let context = CGContext(data: nil, width: 10, height: 10, bitsPerComponent: 8, bytesPerRow: 40, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        context.setFillColor(red: 1, green: 1, blue: 1, alpha: 1)
        context.fill(CGRect(x: 0, y: 0, width: 10, height: 10))
        return context.makeImage()
    }
}

/// Images are drawn larger than small text, and as large as large text.
@available(macOS 15.0, *)
func checkAdaptiveImages() {
    for (size, width, side) in [(1, 1, 1.25), (6, 8, 7.5), (10, 13, 12.5), (14, 19, 17.5), (16, 21, 20), (17, 22, 20.5), (20, 23, 22), (22, 24, 23), (25, 26, 25), (26, 26, 26), (40, 40, 40)] as [(CGFloat, CGFloat, CGFloat)] {
        let box = CTFontGetTypographicBoundsForAdaptiveImageProvider(font("Helvetica", size), nil)
        check(isNear(box, CGRect(x: 0, y: -0.3125 * side, width: width, height: 1.3125 * side)), "\(size)")
    }
    let provider = ImageProvider()
    let box = drawn { CTFontDrawImageFromAdaptiveImageProviderAtPoint(font("Helvetica", 20), provider, CGPoint(x: 20, y: 20), $0) }
    check(provider.proposed == CGSize(width: 22, height: 22) && isNear(box, CGRect(x: 25, y: 27, width: 10, height: 10), within: 1.1))
}

/// A function given no font does nothing, through pointers that Swift would not pass.
private func checkNoFont() {
    typealias Number = @convention(c) (UnsafeRawPointer?) -> CGFloat
    typealias Object = @convention(c) (UnsafeRawPointer?) -> UnsafeRawPointer?
    typealias Bits = @convention(c) (UnsafeRawPointer?) -> UInt32
    typealias Matrix = @convention(c) (UnsafeRawPointer?) -> CGAffineTransform
    func function<Function>(_ name: String, _ type: Function.Type) -> Function { unsafeBitCast(dlsym(UnsafeMutableRawPointer(bitPattern: -2), name)!, to: type) }
    for name in ["CTFontGetSize", "CTFontGetAscent", "CTFontGetDescent", "CTFontGetLeading", "CTFontGetCapHeight", "CTFontGetXHeight"] {
        check(function(name, Number.self)(nil) == 0)
    }
    for name in ["CTFontCopyPostScriptName", "CTFontCopyFontDescriptor", "CTFontCopyTraits", "CTFontCopyCharacterSet", "CTFontDescriptorCopyAttributes", "CTFontDescriptorCreateWithAttributes"] {
        check(function(name, Object.self)(nil) == nil)
    }
    check(function("CTFontGetUnitsPerEm", Bits.self)(nil) == 1000 && function("CTFontGetStringEncoding", Bits.self)(nil) == 0x100)
    check(function("CTFontGetMatrix", Matrix.self)(nil) == .identity)
}

/// A name that begins with a dot is of no font that a program can ask for, whether or not a font has it: Times New Roman comes
/// for it. The names that stand for the system's fonts still make them, and so does a font's own descriptor. Observed on macOS 27.0.1.
func checkHiddenNames() {
    func name(_ font: CTFont) -> String { CTFontCopyPostScriptName(font) as String }
    let system = CTFontCreateUIFontForLanguage(.system, 12, nil)!, standIn = "TimesNewRomanPSMT"
    for hidden in [".SFNS-Regular", ".SFNS-Bold", ".NewYork-Regular", ".Keyboard", ".Nope-Regular", ".", ".Helvetica", name(system)] {
        check(name(CTFontCreateWithName(hidden as CFString, 12, nil)) == standIn, hidden)
        check(name(CTFontCreateWithNameAndOptions(hidden as CFString, 12, nil, [])) == standIn, hidden)
        let descriptor = CTFontDescriptorCreateWithNameAndSize(hidden as CFString, 12)
        check(name(CTFontCreateWithFontDescriptor(descriptor, 12, nil)) == standIn, hidden)
        let match = CTFontDescriptorCreateMatchingFontDescriptor(descriptor, nil)
        check(match.flatMap { CTFontDescriptorCopyAttribute($0, kCTFontNameAttribute) as? String } == standIn, hidden)
    }
    check(name(CTFontCreateWithName(".AppleSystemUIFont" as CFString, 12, nil)) == name(system), "the system's name")
    check(name(CTFontCreateWithName(".AppleSystemUIFontBold" as CFString, 12, nil)) == name(CTFontCreateUIFontForLanguage(.emphasizedSystem, 12, nil)!), "the bold one's name")
    check(name(CTFontCreateWithFontDescriptor(CTFontCopyFontDescriptor(system), 12, nil)) == name(system), "the system's descriptor")
    // A font that stands in for the system's has such a name. Its descriptor makes it again, and one with the same attributes doesn't.
    let other = CTFontCreateForString(system, "\u{3042}" as CFString, CFRange(location: 0, length: 1)), own = CTFontCopyFontDescriptor(other)
    guard name(other).hasPrefix(".") else { return }
    check(name(CTFontCreateWithFontDescriptor(own, 12, nil)) == name(other), "a stand-in's descriptor")
    check(name(CTFontCreateWithFontDescriptor(CTFontDescriptorCreateWithAttributes(CTFontDescriptorCopyAttributes(own)), 12, nil)) == standIn, "a stand-in's attributes")
}

/// A descriptor whose place on an axis changes is of a font's file, and keeps the places on the others.
func checkVariedDescriptors() {
    let weight = 0x7767_6874, width = 0x7764_7468
    func text(_ descriptor: CTFontDescriptor, _ key: CFString) -> String? { CTFontDescriptorCopyAttribute(descriptor, key) as? String }
    func places(_ descriptor: CTFontDescriptor) -> [Int: Double]? { CTFontDescriptorCopyAttribute(descriptor, kCTFontVariationAttribute) as? [Int: Double] }
    func moved(_ descriptor: CTFontDescriptor, _ axis: Int, _ value: CGFloat) -> CTFontDescriptor { CTFontDescriptorCreateCopyWithVariation(descriptor, axis as CFNumber, value) }
    let regular = descriptor([kCTFontNameAttribute: "Skia-Regular"]), black = descriptor([kCTFontNameAttribute: "Skia-Regular_Black"])
    guard text(regular, kCTFontFamilyNameAttribute) == "Skia" else { return }

    let twice = moved(moved(regular, weight, 2), width, 0.8), attributes = CTFontDescriptorCopyAttributes(twice) as! [CFString: Any]
    check(places(twice) == [weight: 2, width: 0.8] && attributes[kCTFontNameAttribute] == nil && attributes[kCTFontURLAttribute] != nil)
    check(text(twice, kCTFontNameAttribute) == "Skia-Regular_wght20000_wdthCCCC" && text(twice, kCTFontStyleNameAttribute) == "Weight 2 Width 0.8")
    // One of a named style starts from its places, as programs are told them.
    let narrow = moved(black, width, 0.8)
    check(places(narrow) == [weight: 3.1999, width: 0.8] && text(narrow, kCTFontNameAttribute) == "Skia-Regular_wght3332C_wdthCCCC", "\(places(narrow) ?? [:])")
    // Going where the font is changes nothing.
    check(CTFontDescriptorCopyAttributes(moved(regular, weight, 1)) == [kCTFontNameAttribute: "Skia-Regular"] as CFDictionary)

    let match = CTFontDescriptorCreateMatchingFontDescriptor(moved(regular, weight, 2), nil)!
    check(CTFontDescriptorCopyAttributes(match) == [kCTFontNameAttribute: "Skia-Regular_wght20000_wdth", kCTFontVariationAttribute: [weight: 2]] as CFDictionary)
    let start = CTFontDescriptorCreateMatchingFontDescriptor(moved(black, weight, 1), nil)!
    check(CTFontDescriptorCopyAttributes(start) == [kCTFontNameAttribute: "Skia-Regular"] as CFDictionary)
    let same = CTFontDescriptorCreateCopyWithAttributes(black, [kCTFontVariationAttribute: [:]] as CFDictionary)
    check(CTFontDescriptorCopyAttributes(CTFontDescriptorCreateMatchingFontDescriptor(same, nil)!) == [kCTFontNameAttribute: "Skia-Regular_Black"] as CFDictionary)
    // The system's font keeps its name wherever it is.
    let system = moved(CTFontCopyFontDescriptor(CTFontCreateUIFontForLanguage(.system, 13, nil)!), weight, 500), font = CTFontCreateWithFontDescriptor(system, 0, nil)
    check(CTFontCopyPostScriptName(font) as String == ".SFNS-Regular" && (CTFontCopyVariation(font) as? [Int: Double])?[weight] == 500)
}

/// A descriptor may ask a font to be drawn for a size other than its own, for none, or for its own. The font says what it was asked,
/// so do its descriptor and its copies, and it is on its axis of sizes at the nearest place to that. Observed on macOS 27.0.1.
func checkAskedOpticalSizes() {
    let axis = 0x6F70_737A
    guard let data = NSData(contentsOfFile: "/System/Library/Fonts/NewYork.ttf"), let serif = CTFontManagerCreateFontDescriptorFromData(data) else { return }
    let system = CTFontCopyFontDescriptor(CTFontCreateUIFontForLanguage(.system, 12, nil)!), plain = CTFontDescriptorCreateWithNameAndSize("Helvetica" as CFString, 12)
    func font(_ base: CTFontDescriptor, _ asked: Any, _ size: CGFloat = 14) -> CTFont {
        CTFontCreateWithFontDescriptor(CTFontDescriptorCreateCopyWithAttributes(base, [kCTFontOpticalSizeAttribute: asked] as CFDictionary), size, nil)
    }
    func spot(_ font: CTFont) -> Double? { (CTFontCopyVariation(font) as? [Int: Double])?[axis] }
    func told(_ font: CTFont) -> Any? { CTFontCopyAttribute(font, kCTFontOpticalSizeAttribute) }
    func advance(_ font: CTFont) -> CGFloat {
        var character: UniChar = 0x6E, glyph = CGGlyph(0)
        CTFontGetGlyphsForCharacters(font, &character, &glyph, 1)
        return CTFontGetAdvancesForGlyphs(font, .default, &glyph, nil, 1)
    }
    // Where each font is put for a size: the system's is made for 17 to 96 points, New York from 12.
    for (base, places) in [(system, [30: 30, 8: 17, 17: 17, 19.5: 19.5, 500: 96, 0: 17]), (serif, [30: 30, 8: 12, 17: 17, 19.5: 19.5]), (plain, [30: nil, 0: nil])] as [(CTFontDescriptor, [Double: Double?])] {
        for (asked, place) in places {
            let made = font(base, asked), twice = CTFontCreateCopyWithAttributes(made, 28, nil, nil)
            check(told(made) as? Double == asked && spot(made) == place, "asked \(asked)")
            check(CTFontDescriptorCopyAttribute(CTFontCopyFontDescriptor(made), kCTFontOpticalSizeAttribute) as? Double == asked, "asked \(asked), its descriptor")
            check(told(twice) as? Double == asked && spot(twice) == place, "asked \(asked), its copy")
        }
    }
    // The letters are as far apart as at the size asked for, and as at 12 points for one that isn't above 0.
    check(abs(advance(font(system, 30)) - 7.561) < 0.002 && abs(advance(font(system, 8)) - 8.524) < 0.002 && abs(advance(font(system, 0)) - 8.169) < 0.002, "the advances of sizes")
    for base in [system, serif, plain] {
        let none = font(base, "none"), own = font(base, "auto")
        check(told(none) as? String == "none" && spot(none) == nil && told(own) as? String == "auto", "the words")
        check(CTFontDescriptorCopyAttribute(CTFontCopyFontDescriptor(none), kCTFontOpticalSizeAttribute) as? String == "none", "none, its descriptor")
        // Any other word asks for nothing.
        for word in ["30", "bogus", ""] {
            let made = font(base, word)
            check(CTFontDescriptorCopyAttribute(CTFontCopyFontDescriptor(made), kCTFontOpticalSizeAttribute) == nil && advance(made) == advance(CTFontCreateWithFontDescriptor(base, 14, nil)), "the word \(word)")
        }
    }
    check(spot(font(serif, "auto")) == 14 && spot(font(serif, "auto", 30)) == 30, "New York")
}

/// A font with an axis for the size it is read at goes with its size, unless a program puts it elsewhere.
func checkOpticalSizes() {
    let size = 0x6F70_737A, weight = 0x7767_6874
    guard let data = NSData(contentsOfFile: "/System/Library/Fonts/NewYork.ttf"), let plain = CTFontManagerCreateFontDescriptorFromData(data) else { return }
    func font(_ descriptor: CTFontDescriptor, _ size: CGFloat) -> CTFont { CTFontCreateWithFontDescriptor(descriptor, size, nil) }
    func places(_ font: CTFont) -> [Int: Double] { CTFontCopyVariation(font) as? [Int: Double] ?? [:] }
    func told(_ font: CTFont) -> [Int: Double]? { (CTFontDescriptorCopyAttributes(CTFontCopyFontDescriptor(font)) as! [CFString: Any])[kCTFontVariationAttribute] as? [Int: Double] }
    // From 12 points on, and where the axis starts from 256.
    check([6, 12, 24.5, 100, 256, 300].map { places(font(plain, $0))[size] } == [12, 12, 24.5, 100, nil, nil])
    let small = font(plain, 20)
    check(CTFontCopyPostScriptName(small) as String == ".NewYork-Regular" && told(small) == nil)
    check(places(CTFontCreateCopyWithAttributes(small, 40, nil, nil)) == [size: 40] && places(font(CTFontCopyFontDescriptor(small), 40)) == [size: 40])

    let heavier = font(CTFontDescriptorCreateCopyWithVariation(plain, weight as CFNumber, 555), 20)
    check(places(heavier) == [size: 20, weight: 555] && told(heavier) == [weight: 555])
    check(places(CTFontCreateCopyWithAttributes(heavier, 40, nil, nil)) == [size: 40, weight: 555])

    let chosen = font(CTFontDescriptorCreateCopyWithVariation(plain, size as CFNumber, 24), 20)
    check(places(chosen) == [size: 24] && told(chosen) == [size: 24] && places(CTFontCreateCopyWithAttributes(chosen, 40, nil, nil)) == [size: 24])
}

/// A font that says nothing of its underline has one that goes by its heights.
func checkUnderlines() {
    // Heights of 457, and of 223.1 and 2.7, in points.
    for (size, whole) in [(2048, 457), (1000, 224), (12, 3)] as [(CGFloat, CGFloat)] {
        let skia = CTFontCreateWithName("Skia-Regular" as CFString, size, nil)
        guard CTFontCopyPostScriptName(skia) as String == "Skia-Regular" else { return }
        check(abs(CTFontGetUnderlineThickness(skia) - whole * 0.2361515) < 0.001, "\(CTFontGetUnderlineThickness(skia))")
        check(abs(CTFontGetUnderlinePosition(skia) + whole * 0.472303) < 0.001, "\(CTFontGetUnderlinePosition(skia))")
    }
    // A matrix's height counts before rounding: 5.4 points.
    var matrix = CGAffineTransform(scaleX: 1, y: 2)
    let tall = CTFontCreateWithName("Skia-Regular" as CFString, 12, &matrix)
    check(abs(CTFontGetUnderlineThickness(tall) - 6 * 0.2361515) < 0.001, "\(CTFontGetUnderlineThickness(tall))")
}

/// A font a matrix turns upside down, as for a context whose heights go down, has the heights it had.
func checkUpsideDown() {
    var flip = CGAffineTransform(scaleX: 1, y: -1)
    let plain = CTFontCreateWithName("Helvetica" as CFString, 100, nil), turned = CTFontCreateWithName("Helvetica" as CFString, 100, &flip)
    check(CTFontGetAscent(plain) > 70 && CTFontGetAscent(turned) == CTFontGetAscent(plain) && CTFontGetDescent(turned) == CTFontGetDescent(plain))
    check(CTFontGetLeading(turned) == 0 && CTFontGetCapHeight(turned) == CTFontGetCapHeight(plain) && CTFontGetXHeight(turned) == -CTFontGetXHeight(plain))
    // Its underline goes by its descent, of 23 points.
    check(abs(CTFontGetUnderlineThickness(turned) - 23 * 0.2361515) < 0.001 && abs(CTFontGetUnderlinePosition(turned) + 23 * 0.472303) < 0.001)
    func bounds(_ font: CTFont) -> (ascent: CGFloat, descent: CGFloat) {
        var ascent: CGFloat = 0, descent: CGFloat = 0
        let text = CFAttributedStringCreate(nil, "Ag" as CFString, [kCTFontAttributeName: font] as CFDictionary)!
        _ = CTLineGetTypographicBounds(CTLineCreateWithAttributedString(text), &ascent, &descent, nil)
        return (ascent, descent)
    }
    check(bounds(turned) == bounds(plain) && bounds(turned).ascent > 70, "\(bounds(turned))")
}

/// A font a matrix turns by more than a right angle has heights below 0 while the matrix's b and d are above 0 together, and above it after that; but
/// not the height of small letters.
func checkTurnedHeights() {
    let plain = CTFontCreateWithName("Helvetica" as CFString, 100, nil)
    for (b, d, height) in [(0.5, 0.8, 0.8), (0.9, -0.5, -0.5), (0.5, -0.9, 0.9), (-0.9, -0.5, 0.5), (-0.9, 0.5, -0.5), (0.2, 0.3, 0.3)] {
        var matrix = CGAffineTransform(a: 1, b: b, c: 0, d: d, tx: 0, ty: 0)
        let font = CTFontCreateWithName("Helvetica" as CFString, 100, &matrix)
        for (name, measure) in [("ascent", CTFontGetAscent), ("descent", CTFontGetDescent), ("capitals", CTFontGetCapHeight)] {
            check(abs(measure(font) - measure(plain) * height) < 0.001, "\(name) with \(b) \(d): \(measure(font))")
        }
        check(abs(CTFontGetXHeight(font) - CTFontGetXHeight(plain) * d) < 0.001, "\(b) \(d): \(CTFontGetXHeight(font))")
    }
}

/// Heights for lines are kept as whole parts of the font's size, and those of letters are as the font has them.
func checkKeptHeights() {
    let known: [(String, CGFloat, CGFloat, CGFloat)] = [
        ("Zapfino", 1875, 1502.502441406, 1110), ("Avenir-Book", 1000, 365.997314453, 708), ("HiraginoSans-W3", 880.001783371, 120.000243187, 766),
    ]
    for (name, ascent, descent, capHeight) in known {
        let font = CTFontCreateWithName(name as CFString, 1000, nil)
        guard CTFontCopyPostScriptName(font) as String == name else { continue }
        check(abs(CTFontGetAscent(font) - ascent) < 1e-6 && abs(CTFontGetDescent(font) - descent) < 1e-6, "\(name): \(CTFontGetAscent(font)) \(CTFontGetDescent(font))")
        check(abs(CTFontGetCapHeight(font) - capHeight) < 1e-6, "\(name): \(CTFontGetCapHeight(font))")
    }
}

/// The small letters of the system's font are taller in small text and in heavy weights, and its underline is thicker in those.
func checkVariedHeights() {
    let small = CTFontCreateUIFontForLanguage(.system, 14, nil)!, large = CTFontCreateUIFontForLanguage(.system, 64, nil)!
    let bold = CTFontCreateUIFontForLanguage(.emphasizedSystem, 64, nil)!
    check(CTFontGetXHeight(small) / 14 > CTFontGetXHeight(large) / 64 + 0.01, "\(CTFontGetXHeight(small)) \(CTFontGetXHeight(large))")
    check(CTFontGetXHeight(bold) > CTFontGetXHeight(large) && CTFontGetCapHeight(bold) == CTFontGetCapHeight(large), "\(CTFontGetXHeight(bold))")
    check(CTFontGetUnderlineThickness(bold) > CTFontGetUnderlineThickness(large) + 1, "\(CTFontGetUnderlineThickness(bold))")
}

/// Lines go to the left in a font a matrix mirrors, and nowhere in one on its side, but for the kerning that slants with it.
func checkMirroredLines() {
    func width(_ text: String, _ matrix: CGAffineTransform, kerning: Double? = nil) -> Double {
        var matrix = matrix, attributes = [kCTFontAttributeName: CTFontCreateWithName("Helvetica" as CFString, 20, &matrix)] as [CFString: Any]
        attributes[kCTKernAttributeName] = kerning
        return CTLineGetTypographicBounds(CTLineCreateWithAttributedString(CFAttributedStringCreate(nil, text as CFString, attributes as CFDictionary)!), nil, nil, nil)
    }
    let plain = CGAffineTransform.identity, side = CGAffineTransform(a: 0, b: 1, c: -1, d: 0, tx: 0, ty: 0)
    for text in ["AVAV", "Hello, world.", "\u{5D0}\u{5D1} x "] {
        check(width(text, plain) > 30 && abs(width(text, CGAffineTransform(scaleX: -1, y: 1)) + width(text, plain)) < 0.001, text)
        check(abs(width(text, CGAffineTransform(scaleX: -2, y: 1)) + 2 * width(text, plain)) < 0.001, text)
        check(width(text, side, kerning: 0) == 0 && width(text, CGAffineTransform(scaleX: 0, y: 1)) == 0, text)
    }
    let kerned = width("AVAV", plain, kerning: 0) - width("AVAV", plain)
    check(kerned > 1 && abs(width("AVAV", side) - kerned) < 0.001, "\(width("AVAV", side)) \(kerned)")
    let slanted = width("AVAV", CGAffineTransform(a: 1, b: 0, c: 0.3, d: 1, tx: 0, ty: 0))
    check(abs(width("AVAV", plain) - slanted - kerned * 0.3) < 0.001, "\(slanted)")
    // Characters are brought together until they have no room.
    check(width("AVAV", plain, kerning: -30) == 0 && width("AVAV", CGAffineTransform(scaleX: -1, y: 1), kerning: 3) == 0)
}

/// Letters fill as much of their em as in any font where the file has their curves as `hvgl`, which counts in parts of a unit.
func checkCurvesSize() {
    let font = CTFontCreateWithName("PingFangSC-Regular" as CFString, 100, nil)
    guard CTFontCopyPostScriptName(font) as String == "PingFangSC-Regular" else { return }
    var letters = Array("日H".utf16), glyphs = [CGGlyph](repeating: 0, count: 2), boxes = [CGRect](repeating: .zero, count: 2)
    check(CTFontGetGlyphsForCharacters(font, &letters, &glyphs, 2))
    CTFontGetBoundingRectsForGlyphs(font, .horizontal, glyphs, &boxes, 2)
    for (glyph, box) in zip(glyphs, boxes) {
        let path = CTFontCreatePathForGlyph(font, glyph, nil)?.boundingBoxOfPath ?? .zero
        check((65 ... 95).contains(path.height) && (50 ... 90).contains(path.width), "\(glyph): \(path)")
        check(abs(box.height - path.height) < 2 && abs(box.width - path.width) < 2, "\(glyph): \(box), \(path)")
    }
}

/// What a font says of the size it is made for: "auto" for one of the system that goes with its size, its size for another of the
/// system's own, and 0 for any other. A descriptor says nothing of it unless it was given it. Observed on macOS 27.0.1.
func checkOpticalSizeAttribute() {
    func told(_ font: CTFont) -> Any? { CTFontCopyAttribute(font, kCTFontOpticalSizeAttribute) }
    for size in [9, 12, 19.5, 20, 40] as [CGFloat] {
        let system = CTFontCreateUIFontForLanguage(.system, size, nil)!
        check(told(system) as? String == "auto" && told(CTFontCreateCopyWithAttributes(system, size * 2, nil, nil)) as? String == "auto", "\(size)")
        check(CTFontDescriptorCopyAttribute(CTFontCopyFontDescriptor(system), kCTFontOpticalSizeAttribute) == nil, "\(size)")
        check(told(CTFontCreateWithName("Helvetica" as CFString, size, nil)) as? Double == 0, "\(size)")
        for text in ["\u{3042}", "\u{6F22}"] {
            let other = CTFontCreateForString(system, text as CFString, CFRange(location: 0, length: 1))
            // Another font has them where another language is preferred.
            guard (CTFontCopyPostScriptName(other) as String).hasPrefix(".") else { continue }
            check(told(other) as? Double == Double(size), "\(size) \(text)")
        }
        // Where a program put it on the axis of sizes doesn't count.
        let moved = CTFontDescriptorCreateCopyWithAttributes(CTFontCopyFontDescriptor(system), [kCTFontVariationAttribute: [0x6F70_737A: 24]] as CFDictionary)
        check(told(CTFontCreateWithFontDescriptor(moved, size, nil)) as? Double == Double(size), "\(size)")
    }
}

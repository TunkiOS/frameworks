import CoreTextPrivate
import Foundation
import Testing
#if canImport(CoreText)
import CoreText
#endif

@Suite struct FontFeatureTests {
    @Test func aSettingNamesAFeature() {
        #expect(FontFeatures.Setting(type: 1) == nil)
        #expect(FontFeatures.Setting(selector: 1) == nil)
        #expect(FontFeatures.Setting(type: 1, selector: 2) != nil)
        #expect(FontFeatures.Setting(tag: "smcp") != nil)
    }
}

@Suite struct SystemFontNameTests {
    @Test func rolesOfNames() {
        #expect(SizedFont.systemRole(named: ".AppleSystemUIFont") == .regular)
        #expect(SizedFont.systemRole(named: ".AppleSystemUIFontBold") == .emphasized)
        #expect(SizedFont.systemRole(named: ".AppleSystemUIFontEmphasized") == .emphasized)
        #expect(SizedFont.systemRole(named: ".AppleSystemUIFontBoldItalic") == .emphasizedItalic)
        #expect(SizedFont.systemRole(named: ".AppleSystemUIFontHeavy") == nil && SizedFont.systemRole(named: "Helvetica") == nil)
    }

    @Test func otherNamesAreNotTheSystems() {
        #expect(SizedFont(systemNamed: ".AppleSystemUIFontSemibold", size: 13) == nil)
        #expect(SizedFont(systemNamed: "Helvetica", size: 13) == nil)
    }
}

@Suite struct FontCatalogTests {
    /// Something is found for any name, wherever there are fonts.
    @Test func aNameWithoutAFontHasAStandIn() throws {
        guard !FontCatalog.shared.entries.isEmpty else { return }
        #expect(FontCatalog.shared.typeface(named: "No Such Font") == nil)
        let font = try #require(SizedFont(named: "No Such Font", size: 0))
        #expect(font.size == 12)
        #expect(font.typeface == FontCatalog.shared.defaultTypeface)
    }

    @Test func registeringTwiceOrNothing() throws {
        let catalog = FontCatalog.shared
        #expect(throws: FontCatalog.RegistrationError.fileNotFound) { try catalog.register(path: "/no/such/font.ttf") }
        #expect(throws: FontCatalog.RegistrationError.notRegistered) { try catalog.unregister(path: "/no/such/font.ttf") }
        let path = NSTemporaryDirectory() + "not-a-font-\(UUID().uuidString).ttf"
        try Data("not a font".utf8).write(to: URL(fileURLWithPath: path))
        defer { try? FileManager.default.removeItem(atPath: path) }
        #expect(throws: FontCatalog.RegistrationError.unrecognizedFormat) { try catalog.register(path: path) }
    }

    @Test func variedNames() throws {
        guard let skia = FontCatalog.shared.typeface(named: "Skia-Regular"), !skia.tables.axes.isEmpty else { return }
        let weight = FontFile.tag("wght"), heavier = skia.varied([weight: 2])
        #expect(heavier.name == "Skia-Regular_wght20000_wdth")
        #expect(FontCatalog.shared.typeface(named: heavier.name) == heavier)
        #expect(heavier.style == "Weight 2 Width 1")
        #expect(heavier.displayName == "Skia Regular")
        #expect(FontCatalog.shared.typeface(named: "Skia-Regular_Black")?.fullName == "Skia Black")
        #expect(skia.varied([:]) == skia)
    }
}

#if canImport(CoreText)
/// The same questions asked of the system's Core Text.
@Suite(.enabled(if: FileManager.default.fileExists(atPath: "/System/Library/Fonts/Helvetica.ttc"))) struct SizedFontTests {
    private func pair(_ name: String, size: Double, _ matrix: FontMatrix = .identity) throws -> (SizedFont, CTFont) {
        var transform = CGAffineTransform(a: matrix.a, b: matrix.b, c: matrix.c, d: matrix.d, tx: 0, ty: 0)
        return (try #require(SizedFont(named: name, size: size, matrix: matrix)), CTFontCreateWithName(name as CFString, size, &transform))
    }

    private func isClose(_ box: GlyphBounds?, _ rect: CGRect, within: Double = 0.02) -> Bool {
        guard let box else { return rect.isEmpty }
        return abs(box.left - rect.minX) < within && abs(box.bottom - rect.minY) < within && abs(box.right - rect.maxX) < within && abs(box.top - rect.maxY) < within
    }

    static let fonts = ["Helvetica", "Helvetica-BoldOblique", "Menlo-Regular", "Georgia", "HiraginoSans-W3", "Times-Italic", "Verdana", "Skia-Regular"]
    static let matrices = [FontMatrix.identity, FontMatrix(a: 2, b: 0, c: 0.2, d: 1.5)]

    @Test(arguments: fonts, matrices) func measuresAsTheSystemDoes(name: String, matrix: FontMatrix) throws {
        let (font, system) = try pair(name, size: 13, matrix)
        #expect(font.name == CTFontCopyPostScriptName(system) as String)
        #expect(abs(font.ascent - CTFontGetAscent(system)) < 0.02)
        #expect(abs(font.descent - CTFontGetDescent(system)) < 0.02)
        #expect(abs(font.leading - CTFontGetLeading(system)) < 0.02)
        // Core Text works out what Skia doesn't give, its letters' heights and its underline; ours are near.
        let worksOut = name == "Skia-Regular" ? 0.025 * font.size * matrix.d : 0.02
        #expect(abs(font.capHeight - CTFontGetCapHeight(system)) < worksOut)
        #expect(abs(font.xHeight - CTFontGetXHeight(system)) < worksOut)
        #expect(abs(font.underlinePosition - CTFontGetUnderlinePosition(system)) < worksOut)
        #expect(isClose(font.boundingBox, CTFontGetBoundingBox(system)))
        for letter in "Ag .é&".unicodeScalars {
            var glyph = font.typeface.glyph(for: letter), unit = UniChar(letter.value), theirs = CGGlyph(0)
            CTFontGetGlyphsForCharacters(system, &unit, &theirs, 1)
            #expect(glyph == theirs, "\(letter)")
            #expect(abs(font.advance(glyph) - CTFontGetAdvancesForGlyphs(system, .default, &glyph, nil, 1)) < 0.02, "\(letter)")
            #expect(isClose(font.bounds(glyph), CTFontGetBoundingRectsForGlyphs(system, .default, &glyph, nil, 1)), "\(letter)")
            #expect(isClose(font.verticalBounds(glyph), CTFontGetBoundingRectsForGlyphs(system, .vertical, &glyph, nil, 1)), "\(letter)")
            #expect(abs(font.verticalAdvance(glyph) - CTFontGetAdvancesForGlyphs(system, .vertical, &glyph, nil, 1)) < 0.02, "\(letter)")
            // Skia's space is moved by a height none of its tables give.
            if name == "Skia-Regular", letter == " " { continue }
            var translation = CGSize.zero
            CTFontGetVerticalTranslationsForGlyphs(system, &glyph, &translation, 1)
            #expect(abs(font.verticalTranslation(glyph).x - translation.width) < 0.02 && abs(font.verticalTranslation(glyph).y - translation.height) < 0.02, "\(letter)")
            #expect(font.typeface.name(of: glyph) == CTFontCopyNameForGlyph(system, glyph) as String?, "\(letter)")
            #expect((font.outline(glyph) == nil) == (CTFontCreatePathForGlyph(system, glyph, nil) == nil), "\(letter)")
        }
    }

    @Test func verticalSpaceIsAsTallAsItIsWide() throws {
        let (font, _) = try pair("Helvetica", size: 13), space = font.typeface.glyph(for: " ")
        #expect(font.verticalAdvance(space) == font.advance(space))
        #expect(font.verticalTranslation(space) == (0, 0))
    }

    @Test(arguments: [("HiraginoSans-W3", ["uni0041.34", "uni65E5.3284", ".notdef"]), ("STHeitiSC-Light", ["gid34", ".notdef"]), ("Helvetica", ["A", "eacute"])])
    func namesOfUnnamedGlyphs(font name: String, names: [String]) throws {
        let (font, system) = try pair(name, size: 13)
        for name in names {
            let glyph = font.typeface.glyph(named: name)
            #expect(glyph == CTFontGetGlyphWithName(system, name as CFString))
            #expect(font.typeface.name(of: glyph) == name)
        }
        for name in ["uni0041", "gid34", "cid00034"] { #expect(font.typeface.glyph(named: name) == CTFontGetGlyphWithName(system, name as CFString), "\(name)") }
    }

    @Test(arguments: ["HelveticaNeue-UltraLight", "HelveticaNeue-Thin", "HelveticaNeue-Light", "HelveticaNeue", "HelveticaNeue-Medium", "HelveticaNeue-Bold"])
    func weightsOfSystemFonts(name: String) throws {
        let (font, system) = try pair(name, size: 13)
        let weight = try #require((CTFontCopyTraits(system) as NSDictionary)[kCTFontWeightTrait] as? Double)
        #expect(abs(font.traits.weight - weight) < 0.01)
    }

    @Test func pairsOfUnitsAreOneGlyph() throws {
        let (font, _) = try pair("Helvetica", size: 13)
        let found = Array("😀A".utf16).withUnsafeBufferPointer(font.glyphs)
        #expect(found.glyphs == [0, 0, 36] && !found.areAllThere)
    }

    @Test func familyNameAsFontName() {
        #expect(FontCatalog.shared.matches(FontRequest(name: "Arial")).count == 4)
        #expect(SizedFont(named: "Arial", size: 0)?.name == "ArialMT")
    }

    @Test(arguments: [("Helvetica", FontTraits.bold, FontTraits.bold), ("Arial-BoldItalicMT", 0, FontTraits.bold), ("Helvetica-Light", FontTraits.bold, FontTraits.bold),
                      ("Helvetica-Light", FontTraits.italic, FontTraits.italic), ("Verdana", FontTraits.monoSpace, FontTraits.monoSpace), ("Menlo-Regular", FontTraits.condensed, FontTraits.condensed)])
    func changesTraitsAsTheSystemDoes(name: String, value: UInt32, mask: UInt32) throws {
        let (font, system) = try pair(name, size: 9)
        let theirs = CTFontCreateCopyWithSymbolicTraits(system, 0, nil, CTFontSymbolicTraits(rawValue: value), CTFontSymbolicTraits(rawValue: mask))
        // QUIRK: a trait no face of the family has may still give a copy of the font: monospace does and condensed
        // doesn't, on macOS 27.0.1. Here neither does.
        if mask == FontTraits.monoSpace { return #expect(font.changing(traits: value, mask: mask) == nil) }
        #expect(font.changing(traits: value, mask: mask)?.name == theirs.map { CTFontCopyPostScriptName($0) as String })
    }

    @Test func otherFamilies() throws {
        let (font, _) = try pair("Helvetica-Bold", size: 9)
        #expect(font.changing(family: "Arial")?.name == "Arial-BoldMT")
        #expect(font.changing(family: "No Such Family") == nil)
    }

    @Test(arguments: ["abc", "日本語", "😀", "ا", "a日"]) func fallsBackWhereTheSystemDoes(text: String) throws {
        let (font, system) = try pair("Helvetica", size: 13)
        let theirs = CTFontCreateForString(system, text as CFString, CFRange(location: 0, length: text.utf16.count))
        #expect((font.font(for: text) == font) == (CTFontCopyPostScriptName(theirs) as String == "Helvetica"))
    }

    @Test(arguments: ["Helvetica", "ArialMT", "Menlo-Regular", "HiraginoSans-W3", "Georgia", "Zapfino"]) func encodingsAndFormats(name: String) throws {
        let (font, system) = try pair(name, size: 13)
        #expect(font.macintoshEncoding.map(UInt32.init) ?? 0x100 == CTFontGetStringEncoding(system))
        #expect(font.format == CTFontCopyAttribute(system, kCTFontFormatAttribute) as? Int)
    }
}
#endif

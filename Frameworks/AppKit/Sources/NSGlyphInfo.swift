#if os(macOS)
import Foundation
import CoreText

// A glyph info names one glyph of a font for a base string. The font's
// CoreText face decides whether a glyph number or a name exists.

@objc @implementation
extension NSGlyphInfo {
    private var glyph: CGGlyph = 0
    private var base = ""
    private var name: String?
    private var identifier: UInt = 0
    private var collection = NSCharacterCollection.identityMappingCharacterCollection
    private var fontName: String?

    @nonobjc private static func make(glyph: CGGlyph, font: NSFont?, base: String) -> NSGlyphInfo {
        let info = NSGlyphInfo()
        info.glyph = glyph
        info.base = base
        info.fontName = font?.fontName
        return info
    }

    /// The glyph, when the font has that many glyphs.
    @objc(_compatGlyphInfoWithCGGlyph:forFont:baseString:) private class func glyphInfo(cgGlyph glyph: CGGlyph, for font: NSFont, baseString string: String) -> NSGlyphInfo? {
        guard Int(glyph) < CTFontGetGlyphCount(coreTextFont(font)) else { return nil }
        return make(glyph: glyph, font: font, base: string)
    }

    /// QUIRK: 0, whatever glyph was given; the system's glyph info reads 0 here too (macOS 27.0.1), pinned by TextKitMoreTests.
    @objc var glyphID: CGGlyph { 0 }
    /// The characters the glyph stands for.
    @objc var baseString: String { base }

    /// Glyph infos are values: a copy is the object itself.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }

    /// Glyph infos archive securely.
    @objc class var supportsSecureCoding: Bool { true }

    /// Writes the glyph, the base string, the name and the character identifier.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(Int(glyph), forKey: "NSGlyph")
        coder.encode(base as NSString, forKey: "NSBaseString")
        if let name { coder.encode(name as NSString, forKey: "NSGlyphName") }
        if let fontName { coder.encode(fontName as NSString, forKey: "NSFontName") }
        coder.encode(Int(identifier), forKey: "NSCID")
        coder.encode(Int(collection.rawValue), forKey: "NSCharacterCollection")
    }

    /// Reads what encodeWithCoder: wrote.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        glyph = CGGlyph(truncatingIfNeeded: coder.decodeInteger(forKey: "NSGlyph"))
        base = coder.decodeObject(of: NSString.self, forKey: "NSBaseString") as String? ?? ""
        name = coder.decodeObject(of: NSString.self, forKey: "NSGlyphName") as String?
        fontName = coder.decodeObject(of: NSString.self, forKey: "NSFontName") as String?
        identifier = UInt(max(coder.decodeInteger(forKey: "NSCID"), 0))
        collection = NSCharacterCollection(rawValue: UInt(max(coder.decodeInteger(forKey: "NSCharacterCollection"), 0))) ?? .identityMappingCharacterCollection
        super.init()
    }

    /// An empty glyph info for the factories.
    @objc override init() { super.init() }

    /// A readable account of the glyph and its base string.
    @objc public override var description: String {
        "glyph 0x\(String(glyph, radix: 16)), font \"\(fontName ?? "")\", string \"\(base)\""
    }
}

@objc(NSGlyphInfo_Deprecated) @implementation
extension NSGlyphInfo {
    /// The glyph with the name, when the font has one.
    @objc(_compatGlyphInfoWithGlyphName:forFont:baseString:) private class func glyphInfo(glyphName: String, for font: NSFont, baseString string: String) -> NSGlyphInfo? {
        let glyph = CTFontGetGlyphWithName(coreTextFont(font), glyphName as CFString)
        guard glyph != 0 else { return nil }
        let info = make(glyph: glyph, font: font, base: string)
        info.name = glyphName
        return info
    }

    /// The glyph with the number, when the font has that many glyphs.
    @objc(_compatGlyphInfoWithGlyph:forFont:baseString:) private class func glyphInfo(glyph: NSGlyph, for font: NSFont, baseString string: String) -> NSGlyphInfo? {
        guard glyph <= UInt32(UInt16.max) else { return nil }
        return glyphInfo(cgGlyph: CGGlyph(glyph), for: font, baseString: string)
    }

    /// The glyph a character identifier of a collection names; with the identity mapping the identifier is the glyph number.
    @objc(_compatGlyphInfoWithCharacterIdentifier:collection:baseString:) private class func glyphInfo(characterIdentifier cid: UInt, collection characterCollection: NSCharacterCollection, baseString string: String) -> NSGlyphInfo? {
        let info = make(glyph: CGGlyph(truncatingIfNeeded: cid), font: nil, base: string)
        info.identifier = cid
        info.collection = characterCollection
        return info
    }

    /// The name given, if any.
    @objc var glyphName: String? { name }
    /// The character identifier given, or 0.
    @objc var characterIdentifier: UInt { identifier }
    /// The collection given, or the identity mapping.
    @objc var characterCollection: NSCharacterCollection { collection }
}

@objc @implementation
extension NSGlyphGenerator {
    /// A generator that works as every other does.
    /// QUIRK: each request makes a new generator; observed on macOS 27.0.1, pinned by TextKitMoreTests.
    @objc(sharedGlyphGenerator) class var shared: NSGlyphGenerator { NSGlyphGenerator() }

    /// Gives the storage a glyph for each UTF-16 unit, from the font of each character.
    @objc(generateGlyphsForGlyphStorage:desiredNumberOfCharacters:glyphIndex:characterIndex:)
    func generateGlyphs(for glyphStorage: any NSGlyphStorage, desiredNumberOfCharacters nChars: UInt, glyphIndex: UnsafeMutablePointer<UInt>?, characterIndex charIndex: UnsafeMutablePointer<UInt>?) {
        let text = glyphStorage.attributedString()
        let start = Int(charIndex?.pointee ?? 0)
        let count = min(Int(nChars), max(text.length - start, 0))
        guard count > 0 else { return }
        let glyphs = TextGlyphs.glyphs(of: text, in: NSRange(location: start, length: count)).map { NSGlyph($0) }
        let at = glyphIndex?.pointee ?? UInt(start)
        glyphs.withUnsafeBufferPointer { glyphStorage.insertGlyphs($0.baseAddress!, length: UInt(count), forStartingGlyphAt: at, characterIndex: UInt(start)) }
        glyphIndex?.pointee = at + UInt(count)
        charIndex?.pointee = UInt(start + count)
    }
}

/// The glyphs of attributed text: one for each UTF-16 unit, from the font of its run.
enum TextGlyphs {
    /// The font's glyph for each unit of the range; the null glyph for the second half of a surrogate pair and for units the font lacks.
    static func glyphs(of text: NSAttributedString, in range: NSRange) -> [CGGlyph] {
        var result = [CGGlyph](repeating: 0, count: range.length)
        let string = text.string as NSString
        text.enumerateAttribute(.font, in: range, options: []) { value, run, _ in
            let font = coreTextFont(value as? NSFont)
            var units = [UniChar](repeating: 0, count: run.length)
            string.getCharacters(&units, range: run)
            var glyphs = [CGGlyph](repeating: 0, count: run.length)
            CTFontGetGlyphsForCharacters(font, units, &glyphs, run.length)
            for (i, g) in glyphs.enumerated() { result[run.location - range.location + i] = g }
        }
        return result
    }
}
#endif

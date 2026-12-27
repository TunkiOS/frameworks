internal import CoreTextPrivate
import Foundation

/// What a CTGlyphInfoRef is to: a glyph to draw a string as, whatever a font has for its characters.
final class NativeGlyphInfo: NSObject {
    /// How the glyph is told.
    enum Kind: Hashable { case name(String), glyph(UInt16), identifier(UInt16, collection: UInt16) }

    let kind: Kind
    let baseString: String
    /// The glyph's name, if it is told by that.
    let name: NSString?

    init(_ kind: Kind, baseString: String) {
        (self.kind, self.baseString) = (kind, baseString)
        name = if case .name(let name) = kind { name as NSString } else { nil }
    }

    @objc(_cfTypeID) func cfTypeID() -> UInt { NativeTextTypeID.glyphInfo }
    override func isEqual(_ object: Any?) -> Bool { (object as? NativeGlyphInfo).map { kind == $0.kind && baseString == $0.baseString } ?? false }
    override var hash: Int { kind.hashValue }

    /// Which of a font's glyphs it is; nil if the font has none such.
    func glyph(in font: SizedFont) -> UInt16? {
        if case .identifier(let identifier, let collection) = kind {
            // QUIRK: a number counts, even 0, if it is the font's own or of the collection that the font's glyphs are numbered by; else the text has its
            // usual glyph. Observed on macOS 27.0.1 with fonts of each collection; checkGlyphInfoAndDelegates pins it.
            guard Int(identifier) < font.typeface.tables.glyphCount, collection == 0 || collection == font.typeface.collection else { return nil }
            return identifier
        }
        let glyph: UInt16 = switch kind {
        case .name(let name): font.typeface.glyph(named: name)
        case .glyph(let glyph): glyph
        case .identifier: 0
        }
        return glyph > 0 && Int(glyph) < font.typeface.tables.glyphCount ? glyph : nil
    }
}

/// The type of glyph infos.
@c(CTGlyphInfoGetTypeID)
public func glyphInfoTypeID() -> UInt { NativeTextTypeID.glyphInfo }

/// Tells a glyph by its name; nil if the font has none of that name.
@c(CTGlyphInfoCreateWithGlyphName)
public func createGlyphInfo(name: OpaquePointer?, _ font: OpaquePointer?, _ baseString: OpaquePointer?) -> OpaquePointer? {
    guard let name = string(name), let base = string(baseString), let font = NativeFont.of(font) else { return nil }
    let info = NativeGlyphInfo(.name(name), baseString: base)
    return info.glyph(in: font.font) == nil ? nil : retained(info)
}

/// Tells a glyph by its number; nil if the font has fewer.
@c(CTGlyphInfoCreateWithGlyph)
public func createGlyphInfo(glyph: UInt16, _ font: OpaquePointer?, _ baseString: OpaquePointer?) -> OpaquePointer? {
    guard let base = string(baseString), let font = NativeFont.of(font), Int(glyph) < font.font.typeface.tables.glyphCount else { return nil }
    return retained(NativeGlyphInfo(.glyph(glyph), baseString: base))
}

/// Tells a glyph by its number in a character collection.
@c(CTGlyphInfoCreateWithCharacterIdentifier)
public func createGlyphInfo(identifier: UInt16, _ collection: UInt16, _ baseString: OpaquePointer?) -> OpaquePointer? {
    string(baseString).flatMap { retained(NativeGlyphInfo(.identifier(identifier, collection: collection), baseString: $0)) }
}

private func kind(_ info: OpaquePointer?) -> NativeGlyphInfo.Kind? { object(info, as: NativeGlyphInfo.self)?.kind }

/// The glyph's name, if it was told by that.
@c(CTGlyphInfoGetGlyphName)
public func glyphInfoName(_ info: OpaquePointer?) -> OpaquePointer? { unretained(object(info, as: NativeGlyphInfo.self)?.name) }

/// The glyph's number, if it was told by that; else 0.
@c(CTGlyphInfoGetGlyph)
public func glyphInfoGlyph(_ info: OpaquePointer?) -> UInt16 { if case .glyph(let glyph) = kind(info) { glyph } else { 0 } }

/// The glyph's number in its collection, if it was told by that; else 0.
@c(CTGlyphInfoGetCharacterIdentifier)
public func glyphInfoIdentifier(_ info: OpaquePointer?) -> UInt16 { if case .identifier(let identifier, _) = kind(info) { identifier } else { 0 } }

/// The collection that number is of; else 0, for a font's own numbers.
@c(CTGlyphInfoGetCharacterCollection)
public func glyphInfoCollection(_ info: OpaquePointer?) -> UInt16 { if case .identifier(_, let collection) = kind(info) { collection } else { 0 } }

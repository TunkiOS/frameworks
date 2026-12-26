import Foundation
import SwiftText
import SwiftTextCatalog
import SwiftTextFont

extension FontLocation {
    /// Whether it is that of one of the fonts the system comes with.
    var isOfSystem: Bool { path?.hasPrefix("/System/Library/") ?? false }
}

/// One face of a font file, at a place on its variation axes, with what the system says of it.
/// Each is opened once, so two that are the same are the same object.
public final class Typeface: Hashable, Sendable {
    /// Where a face is.
    public typealias Location = FontLocation

    /// Where the face is.
    public let location: Location
    /// What text in it is shaped with.
    public let face: FontFace
    /// What draws its glyphs in colors, if it has that.
    let colors: ColorGlyphs?
    /// Whether it is one of the system's fonts of emoji.
    let isEmoji: Bool
    /// What measuring text asks for again and again.
    let facts: Facts

    /// Those opened so far.
    private static let known = Guarded<[FontFace: Typeface]>([:])

    private init(_ face: FontFace, at location: Location) {
        (self.location, self.face, colors) = (location, face, face.colors)
        isEmoji = Typeface.isEmoji(face.tables) && face.tables.table("sbix") != nil
        facts = Facts(face.tables, at: location)
    }

    /// The one for a face that was opened by its place; nil for another.
    static func of(_ face: FontFace) -> Typeface? {
        known { known in
            if let typeface = known[face] { return typeface }
            let typeface = FontLibrary.shared.location(of: face).map { Typeface(face, at: $0) }
            known[face] = typeface
            return typeface
        }
    }

    /// Opens a face; nil if there is none there. Places past the ends of axes are at their ends.
    public static func open(_ location: Location) -> Typeface? { FontLibrary.shared.face(at: location).flatMap(of) }

    /// The faces in a font file, with a variable font at its defaults.
    public static func faces(_ source: Location.Source) -> [Typeface] { FontLibrary.shared.faces(in: source).compactMap(of) }

    /// The faces of a font held in memory, which stays there.
    public static func faces(data: Data) -> [Typeface] { FontLibrary.shared.faces(data: data).compactMap(of) }

    /// Faces are the same only if they are one object.
    public static func == (left: Typeface, right: Typeface) -> Bool { left === right }
    /// Hashes which object it is.
    public func hash(into hasher: inout Hasher) { hasher.combine(ObjectIdentifier(self)) }

    /// The face elsewhere on its axes, with those left out where they are.
    public func varied(_ variations: [UInt32: Double]) -> Typeface {
        guard !tables.axes.isEmpty, !variations.isEmpty else { return self }
        var place = location
        for (tag, value) in variations { place.variations[tag] = value }
        return Typeface.open(place) ?? self
    }

    /// Whether it has a weight that the font doesn't name, by its place on the axis.
    var isBetweenNamedWeights: Bool { name.contains("_wght") }

    /// What its tables say.
    public var tables: FontTables { face.tables }

    /// How it differs from others of its family.
    public var traits: FontTraits {
        var traits = FontCatalog.shared.traits(of: tables, path: location.path)
        // QUIRK: emoji are of the class of symbols, though their font doesn't say so. Observed on macOS 27.0.1; checkEmoji pins it.
        if Typeface.isEmoji(tables) { traits.designClass = 12 }
        return traits
    }

    private static func isEmoji(_ tables: FontTables) -> Bool { [emojiName, interfaceEmojiName].contains(tables.postScriptName) }

    // MARK: Names

    /// Its PostScript name, which says where it is on its axes.
    public var name: String { tables.variedPostScriptName ?? tables.fullName ?? "Unknown" }
    /// Its family's name.
    public var family: String { tables.family ?? name }
    /// Its style's name.
    public var style: String { tables.style ?? "Regular" }
    /// Its family's name with its style's.
    public var fullName: String { tables.fullName ?? name }
    /// The name people are shown: a variable font's own, but at a place it names.
    public var displayName: String { tables.isVaried && tables.instanceName == nil ? tables.at([:]).fullName ?? fullName : fullName }

    // MARK: Glyphs

    /// The glyph for a character; 0 for one it hasn't.
    public func glyph(for scalar: Unicode.Scalar) -> UInt16 { face.glyph(for: scalar).flatMap { UInt16(exactly: $0) } ?? 0 }

    /// A glyph's name: the font's own, or, in one that gives none, what it draws and its number.
    // QUIRK: glyphs without names have these. Observed on macOS 27.0.1 with Hiragino Sans, whose glyphs are
    // numbered by a character collection, and Heiti SC; SizedFontTests.namesOfUnnamedGlyphs pins it.
    public func name(of glyph: UInt16) -> String? { face.name(of: UInt32(glyph)) }

    /// The glyph of a name in the face; 0 for one it hasn't.
    public func glyph(named name: String) -> UInt16 { face.glyph(named: name).flatMap { UInt16(exactly: $0) } ?? 0 }

    /// The number Core Text has for the character collection its glyphs are numbered by; nil for a face that has none.
    public var collection: UInt16? { tables.collection }

    /// The characters it has glyphs for.
    public var characters: [ClosedRange<UInt32>] { face.characters }

    /// How far a glyph moves the pen, in units.
    func advance(_ glyph: UInt16) -> Double { face.advance(of: UInt32(glyph)) }

    /// The box around what a glyph draws, in units; nil for one that draws nothing.
    // QUIRK: the box of a TrueType glyph is the one its own data gives, which may reach past the curves to their
    // controls. Observed on macOS 27.0.1 with Helvetica Bold Oblique, whose boxes are wider than its paths';
    // SizedFontTests.measuresAsTheSystemDoes pins it.
    func bounds(_ glyph: UInt16) -> GlyphBounds? { face.bounds(of: UInt32(glyph)) }

    /// Where carets go inside a ligature, in units from its origin.
    func ligatureCarets(_ glyph: UInt16) -> [Double] { face.ligatureCarets(of: UInt32(glyph)) }

    /// How far the next glyph is below one, and how far its horizontal origin is from its vertical one, in units.
    // QUIRK: what a font without a table for vertical text does depends on its kind, as `FontFace.verticalPlace(of:)` says. Observed on macOS 27.0.1 with
    // a letter and a space of each of its 500 fonts; SizedFontTests.verticalSpaceIsAsTallAsItIsWide and checkVerticalForms pin it.
    func vertical(_ glyph: UInt16) -> FontFace.VerticalPlace { face.verticalPlace(of: UInt32(glyph)) }

    /// How wide a line of vertical text is on each side of its middle, and the room asked for after it, in units.
    // QUIRK: without a table for vertical text, a line is as wide as the box around all of the face's glyphs, or as large as the font for PostScript
    // outlines and for a table of zeros. Observed on macOS 27.0.1 with its 500 fonts; checkVerticalForms pins it.
    var verticalHeights: (half: Double, gap: Double) { face.verticalHeights }

    /// The box around all of the face's glyphs, from its head table, in units.
    var boundingBox: GlyphBounds? { face.boundingBox }
}

import Foundation
private import HarfBuzzSwift
import SwiftText
import SwiftTextFont

/// One face of a font file, at a place on its variation axes: its names, its glyphs and what text is shaped with.
/// Each is opened once, so two that are the same are the same object.
public final class Typeface: Hashable, Sendable {
    /// Where a face is.
    public struct Location: Hashable, Sendable {
        /// The font's file, or the number of a font made from data.
        public enum Source: Hashable, Sendable { case file(String), data(Int) }
        /// What it is in.
        public var source: Source
        /// Which of the faces there it is.
        public var index: Int
        /// Where it is on its axes, by their tags, but for those at their defaults.
        public var variations: [UInt32: Double]

        /// A face's place.
        public init(_ source: Source, index: Int = 0, variations: [UInt32: Double] = [:]) {
            (self.source, self.index, self.variations) = (source, index, variations)
        }

        /// Whether it is one of the fonts the system comes with.
        var isOfSystem: Bool { path?.hasPrefix("/System/Library/") ?? false }

        /// The path of the font's file.
        public var path: String? { if case .file(let path) = source { path } else { nil } }
    }

    /// Where the face is.
    public let location: Location
    /// What its tables say.
    public let tables: FontTables
    /// What text in it is shaped with.
    public let face: FontFace
    /// What draws its glyphs in colors, if it has that.
    let colors: ColorGlyphs?
    /// Whether it is one of the system's fonts of emoji.
    let isEmoji: Bool

    private let glyphs: HarfBuzzFont
    private let kept = Guarded(Kept())

    /// What takes work to find out.
    private struct Kept {
        var characters: [ClosedRange<UInt32>]?
        var names: [String: UInt16]?
        var bounds: [UInt16: GlyphBounds?] = [:]
        var firstCharacters: [UInt16: UInt32]?

        /// The first character each glyph is for.
        mutating func firstCharacters(_ characters: [ClosedRange<UInt32>], _ face: Typeface) -> [UInt16: UInt32] {
            if let known = firstCharacters { return known }
            var found: [UInt16: UInt32] = [:]
            // A control or a radical only names a glyph that nothing else does.
            func isLast(_ value: UInt32) -> Bool { value < 0x20 || (0x2E80 ... 0x2FDF).contains(value) }
            for value in characters.joined().filter({ !isLast($0) }) + characters.joined().filter(isLast) {
                if let glyph = Unicode.Scalar(value).map(face.glyph), found[glyph] == nil { found[glyph] = value }
            }
            firstCharacters = found
            return found
        }
    }

    private struct Opened {
        var files: [Location.Source: FontFile] = [:]
        var faces: [Location: Typeface] = [:]
        var data: [Data] = []
    }

    private static let opened = Guarded(Opened())

    /// Opens a face; nil if there is none there. Places past the ends of axes are at their ends.
    public static func open(_ location: Location) -> Typeface? {
        opened { opened in
            if let face = opened.faces[location] { return face }
            guard let file = file(location.source, &opened), let plain = FontTables(file: file, face: location.index, variations: location.variations) else { return nil }
            // The same place, however it was asked for.
            var exact = location
            exact.variations = plain.variations
            guard let face = opened.faces[exact] ?? Typeface(exact, file: file) else { return nil }
            opened.faces[exact] = face
            opened.faces[location] = face
            return face
        }
    }

    /// The faces in a font file, with a variable font at its defaults.
    public static func faces(_ source: Location.Source) -> [Typeface] {
        guard let count = opened({ file(source, &$0)?.faceCount }) else { return [] }
        return (0 ..< count).compactMap { open(Location(source, index: $0)) }
    }

    /// The faces of a font held in memory, which stays there.
    public static func faces(data: Data) -> [Typeface] {
        guard FontFile(bytes: data) != nil else { return [] }
        let number = opened { opened -> Int in
            if let known = opened.data.firstIndex(of: data) { return known }
            opened.data.append(data)
            return opened.data.count - 1
        }
        return faces(.data(number))
    }

    /// Reads a file again the next time it is asked for, as one may be where another was.
    static func forget(path: String) {
        opened { opened in
            opened.files[.file(path)] = nil
            opened.faces = opened.faces.filter { $0.key.source != .file(path) }
        }
    }

    private static func file(_ source: Location.Source, _ opened: inout Opened) -> FontFile? {
        if let file = opened.files[source] { return file }
        let file: FontFile? = switch source {
        case .file(let path): FontFile(path: path)
        case .data(let number): opened.data.indices.contains(number) ? FontFile(bytes: opened.data[number]) : nil
        }
        opened.files[source] = file
        return file
    }

    private init?(_ location: Location, file: FontFile) {
        let named = Dictionary(uniqueKeysWithValues: location.variations.map { (FontFile.name($0.key), $0.value) })
        let opened: (HarfBuzzFace, FontFace)? = switch location.source {
        case .file(let path): try? (HarfBuzzFace(path: path, index: location.index), FontFace(path: path, index: location.index, variations: named))
        case .data: try? (HarfBuzzFace(data: file.bytes.bytes, index: location.index), FontFace(data: file.bytes.bytes, index: location.index, variations: named))
        }
        guard let (shaping, face) = opened, let glyphs = try? HarfBuzzFont(face: shaping, variations: named.mapValues(Float.init)) else { return nil }
        let units = Double(face.unitsPerEm)
        guard let tables = FontTables(file: file, face: location.index, variations: location.variations, letterHeight: { letter in
            glyphs.glyph(for: letter).flatMap { Font(face: face, size: units).outline(of: $0)?.bounds?.top } ?? 0
        }) else { return nil }
        (self.location, self.tables, self.face, self.glyphs) = (location, tables, face, glyphs)
        colors = ColorGlyphs(glyphCount: tables.glyphCount) { tables.table(FontFile.tag($0)) }
        isEmoji = [Typeface.emojiName, Typeface.interfaceEmojiName].contains(tables.postScriptName) && tables.table(FontFile.tag("sbix")) != nil
    }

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

    /// How it differs from others of its family.
    public var traits: FontTraits { tables.traits(ofSystemFont: location.isOfSystem) }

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
    public func glyph(for scalar: Unicode.Scalar) -> UInt16 { glyphs.glyph(for: scalar).flatMap { UInt16(exactly: $0) } ?? 0 }

    /// A glyph's name: the font's own, or, in one that gives none, what it draws and its number.
    public func name(of glyph: UInt16) -> String? {
        guard Int(glyph) < tables.glyphCount else { return nil }
        if let name = ownName(of: glyph) { return name }
        if glyph == 0 { return ".notdef" }
        // QUIRK: glyphs without names have these. Observed on macOS 27.0.1 with Hiragino Sans, whose glyphs are
        // numbered by a character collection, and Heiti SC; SizedFontTests.namesOfUnnamedGlyphs pins it.
        guard isNumberedByCollection else { return "gid\(glyph)" }
        let characters = characters
        guard let character = kept({ $0.firstCharacters(characters, self) })[glyph] else { return "cid\(glyph)" }
        let digits = String(character, radix: 16, uppercase: true)
        return (character > 0xFFFF ? "u" : "uni") + String(repeating: "0", count: max(4 - digits.count, 0)) + digits + ".\(glyph)"
    }

    /// The name the font gives a glyph.
    private func ownName(of glyph: UInt16) -> String? {
        // Version 3 of post says there are no names, where there are none in the outlines.
        if tables.table(FontFile.tag("CFF ")) == nil, tables.table(FontFile.tag("post"))?.u32(0) == 0x30000 { return nil }
        return glyphs.glyphName(for: UInt32(glyph))
    }

    /// Whether its glyphs have numbers of a character collection in place of names.
    public var isNumberedByCollection: Bool { tables.table(FontFile.tag("CFF ")) != nil && glyphs.glyphName(for: 1).map { $0.hasPrefix("cid") } ?? true }

    /// The number Core Text has for the character collection its glyphs are numbered by; nil for a face that has none.
    public var collection: UInt16? { tables.collection }

    /// The glyph of a name in the face; 0 for one it hasn't.
    public func glyph(named name: String) -> UInt16 {
        let known = kept { kept -> UInt16? in
            if let names = kept.names { return names[name] }
            var names: [String: UInt16] = [:]
            for glyph in 0 ..< UInt16(clamping: tables.glyphCount) {
                if let name = ownName(of: glyph), names[name] == nil { names[name] = glyph }
            }
            kept.names = names
            return names[name]
        }
        if let known { return known }
        // The number at the end of a name made for a glyph without one.
        var digits: Substring?
        if name.hasPrefix("gid") {
            digits = name.dropFirst(3)
        } else if isNumberedByCollection {
            digits = name.hasPrefix("cid") ? name.dropFirst(3) : name.hasPrefix("u") ? name.split(separator: ".").dropFirst().last : nil
        }
        return digits.flatMap { UInt16($0) }.flatMap { Int($0) < tables.glyphCount ? $0 : nil } ?? 0
    }

    /// The characters it has glyphs for.
    public var characters: [ClosedRange<UInt32>] {
        kept { kept in
            if let known = kept.characters { return known }
            var ranges: [ClosedRange<UInt32>] = [], start: UInt32?
            for value in 0 ... 0x110000 as ClosedRange<UInt32> {
                let isThere = Unicode.Scalar(value).map { glyph(for: $0) != 0 } ?? false
                if isThere { start = start ?? value } else if let first = start { ranges.append(first ... value - 1); start = nil }
            }
            kept.characters = ranges
            return ranges
        }
    }

    /// A glyph's outline at a size; nil for one that has none.
    func outline(_ glyph: UInt16, size: Double) -> [PathElement]? {
        // FreeType gives those of an hvgl table, which are of no format it scales, in its own units: 64 to a point.
        let isUnscaled = tables.table(FontFile.tag("hvgl")) != nil && tables.table(FontFile.tag("glyf")) == nil
        return Font(face: face, size: isUnscaled ? size / 64 : size).outline(of: UInt32(glyph))
    }

    /// How far a glyph moves the pen, in units.
    func advance(_ glyph: UInt16) -> Double { Int(glyph) < tables.glyphCount ? Double(glyphs.horizontalAdvance(of: UInt32(glyph))) : 0 }

    /// The box around what a glyph draws, in units; nil for one that draws nothing.
    func bounds(_ glyph: UInt16) -> GlyphBounds? {
        guard Int(glyph) < tables.glyphCount else { return nil }
        return kept { kept in
            if let known = kept.bounds[glyph] { return known }
            var bounds: GlyphBounds?
            // QUIRK: the box of a TrueType glyph is the one its own data gives, which may reach past the curves to their
            // controls. Observed on macOS 27.0.1 with Helvetica Bold Oblique, whose boxes are wider than its paths';
            // SizedFontTests.measuresAsTheSystemDoes pins it.
            if colors != nil, let box = tables.outlineBox(Int(glyph)) {
                // The box of its outline, though it may have a picture.
                bounds = box.width != 0 && box.height != 0 ? box : nil
            } else if tables.table(FontFile.tag("glyf")) != nil, let box = glyphs.extents(of: UInt32(glyph)), box.width != 0, box.height != 0 {
                bounds = GlyphBounds(left: Double(box.xBearing), bottom: Double(box.yBearing + box.height), right: Double(box.xBearing + box.width), top: Double(box.yBearing))
            } else if let outline = outline(glyph, size: Double(tables.unitsPerEm)) {
                bounds = outline.bounds
            } else if let box = glyphs.extents(of: UInt32(glyph)), box.width != 0, box.height != 0 {
                // A picture; its height is given downward from its top.
                bounds = GlyphBounds(left: Double(box.xBearing), bottom: Double(box.yBearing + min(box.height, 0)), right: Double(box.xBearing + box.width),
                                     top: Double(box.yBearing + max(box.height, 0)))
            }
            kept.bounds[glyph] = .some(bounds)
            return bounds
        }
    }

    /// Where carets go inside a ligature, in units from its origin.
    func ligatureCarets(_ glyph: UInt16) -> [Double] { glyphs.ligatureCarets(of: UInt32(glyph)).map(Double.init) }

    /// How far the next glyph is below one, and how far its horizontal origin is from its vertical one, in units.
    func vertical(_ glyph: UInt16) -> (advance: Double, x: Double, y: Double) {
        // QUIRK: what a font without a table for vertical text does depends on its kind. An empty glyph goes as far down as it would go across, and
        // isn't moved, but in a face with axes, or one with a box of no size, it is as low as the margin of others. PostScript outlines have their own
        // height and a margin at each side, and TrueType ones the font's. Observed on macOS 27.0.1 with a letter and a space of each of its 500 fonts;
        // SizedFontTests.verticalSpaceIsAsTallAsItIsWide and checkVerticalForms pin it.
        let own = tables.verticalAdvance(Int(glyph)), box = bounds(glyph), heights = tables.typographicHeights
        let units = Double(tables.unitsPerEm), isVaried = !tables.axes.isEmpty, isCompact = tables.isCompact, margin = (units / 20).rounded(.down)
        // Half of a glyph's width is a whole number of units, but in a face with axes. A face may say that its glyphs are centered already.
        let half = advance(glyph) / 2, x = tables.isCenteredForVerticalText ? 0 : -(isVaried || own == nil && isCompact ? half : half.rounded(.down))
        if let (advance, bearing) = own {
            // One of PingFang's is where it would be in its default weight.
            let isUnscaled = tables.table(FontFile.tag("hvgl")) != nil, x = isUnscaled ? -Double((tables.horizontalAdvance(Int(glyph)) ?? 0) / 2) : x
            if let origin = tables.verticalOrigin(Int(glyph)) { return (Double(advance), x, -Double(origin)) }
            guard let box else { return isUnscaled ? (Double(advance), x, -Double(heights.ascent)) : (Double(advance), 0, 0) }
            return (Double(advance), x, -(box.top + Double(bearing)))
        }
        // What a face with axes says is rounded down in parts of 65536.
        let lost = isVaried && tables.unitsPerEm & (tables.unitsPerEm - 1) != 0 ? 1.0 : 0
        if isCompact {
            let margin = units * 102 / 2048
            return (((box?.height ?? 0) + margin * 2).rounded(.down), x, -(box?.top ?? 0) - margin)
        }
        if let box, box.width > 0, box.height > 0 { return (Double(heights.ascent + heights.descent) - lost, x, -Double(heights.ascent)) }
        if isVaried { return (Double(tables.horizontalAdvance(Int(glyph)) ?? 0) - lost, x, -margin) }
        return box == nil ? (advance(glyph), 0, 0) : (advance(glyph), x, -margin)
    }

    /// How wide a line of vertical text is on each side of its middle, and the room asked for after it, in units.
    var verticalHeights: (half: Double, gap: Double) {
        // QUIRK: without a table for vertical text, a line is as wide as the box around all of the face's glyphs, or as large as the font for PostScript
        // outlines and for a table of zeros. Observed on macOS 27.0.1 with its 500 fonts; checkVerticalForms pins it.
        let vhea = tables.table(FontFile.tag("vhea"))
        if let vhea, let ascent = vhea.i16(4), let descent = vhea.i16(6), let gap = vhea.i16(8), ascent != descent { return (Double(ascent - descent) / 2, Double(gap)) }
        if vhea != nil || tables.isCompact { return (Double(tables.unitsPerEm / 2), 0) }
        // One with axes is a unit wider at each side, but for what is lost to rounding.
        let isWider = !tables.axes.isEmpty && tables.unitsPerEm & (tables.unitsPerEm - 1) == 0
        return (((boundingBox?.width ?? 0) / 2).rounded(.down) + (isWider ? 1 : 0), 0)
    }

    /// The box around all of the face's glyphs, from its head table, in units.
    var boundingBox: GlyphBounds? {
        guard let head = tables.table(FontFile.tag("head")), let left = head.i16(36), let bottom = head.i16(38), let right = head.i16(40), let top = head.i16(42) else { return nil }
        return GlyphBounds(left: Double(left), bottom: Double(bottom), right: Double(right), top: Double(top))
    }
}

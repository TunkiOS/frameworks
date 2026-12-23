import Foundation
import SwiftText

/// A face at a size, with what else a font can be made with. Measurements are in points.
public struct SizedFont: Hashable, Sendable {
    /// Which of the system's fonts it is, if it is one; those have names of their own.
    public enum SystemRole: Hashable, Sendable { case regular, emphasized, italic, emphasizedItalic }

    /// The face its glyphs are from.
    public var typeface: Typeface
    /// Its size, before its matrix.
    public var size: Double
    /// How its glyphs are changed.
    public var matrix = FontMatrix.identity
    /// The features set, but for those as the face has them.
    public var features: [FontFeatures.Setting] = []
    /// The faces to try first for what its own hasn't.
    public var cascade: [Typeface] = []
    /// Which of the system's fonts it is.
    public var systemRole: SystemRole?
    /// How far every glyph moves the pen, in a font made to be monospaced.
    public var fixedAdvance: Double?
    /// Whether it is for text set from top to bottom.
    public var isVertical = false

    /// A face at a size, 12 for one that isn't above 0.
    public init(_ typeface: Typeface, size: Double, matrix: FontMatrix = .identity) {
        (self.typeface, self.size, self.matrix) = (typeface, size > 0 ? size : SizedFont.defaultSize, matrix)
    }

    /// The size of a font made without one.
    public static let defaultSize = 12.0

    /// The font of a name, or else the one that stands in for it.
    public init?(named name: String, size: Double, matrix: FontMatrix = .identity, in catalog: FontCatalog = .shared) {
        if let system = SizedFont(systemNamed: name, size: size, in: catalog) {
            self = system
            self.matrix = matrix
            return
        }
        let face = catalog.typeface(named: name) ?? catalog.best(FontRequest(name: name)).flatMap { Typeface.open($0.location) } ?? catalog.defaultTypeface
        guard let face else { return nil }
        self.init(face, size: size, matrix: matrix)
    }

    /// One of the fonts of user interfaces.
    public init?(system role: SystemRole, size: Double, in catalog: FontCatalog = .shared) {
        guard var face = catalog.systemTypeface else { return nil }
        switch role {
        case .regular: break
        case .emphasized: face = SizedFont.changed(face, FontTraits.bold, catalog)
        case .italic: face = SizedFont.changed(face, FontTraits.italic, catalog)
        case .emphasizedItalic:
            let slanted = SizedFont.changed(face, FontTraits.italic, catalog)
            face = slanted.tables.location(named: "BoldItalic").map(slanted.varied) ?? SizedFont.changed(slanted, FontTraits.bold, catalog)
        }
        self.init(SizedFont.set(face, for: size), size: size)
        systemRole = role
    }

    /// What the names of the system's fonts begin with.
    private static let systemPrefix = ".AppleSystemUIFont"
    /// The ends of the names of its other weights, with the ends of the names their faces have.
    private static let systemWeights = ["UltraLight": "Ultralight", "Thin": "Thin", "Light": "Light", "Medium": "Medium", "Demi": "Semibold", "Heavy": "Heavy", "Black": "Black"]

    /// Which font of user interfaces a name is of; nil for a name of another font, or of another weight.
    public static func systemRole(named name: String) -> SystemRole? {
        guard name.hasPrefix(systemPrefix) else { return nil }
        return switch name.dropFirst(systemPrefix.count) {
        case "": .regular
        case "Bold", "Emphasized": .emphasized
        case "Italic": .italic
        case "BoldItalic": .emphasizedItalic
        default: nil
        }
    }

    /// The system's font of a name such as .AppleSystemUIFontHeavyItalic; nil for any other name.
    /// QUIRK: these names are of no font there is, but make the system's. Observed on macOS 27.0.1 with CTFontCreateWithName; checkSystemNames pins it.
    public init?(systemNamed name: String, size: Double, in catalog: FontCatalog = .shared) {
        let size = size > 0 ? size : SizedFont.defaultSize
        if let role = SizedFont.systemRole(named: name) {
            self.init(system: role, size: size, in: catalog)
            return
        }
        guard name.hasPrefix(SizedFont.systemPrefix) else { return nil }
        let end = String(name.dropFirst(SizedFont.systemPrefix.count)), italic = end.hasSuffix("Italic") ? "Italic" : ""
        guard let weight = SizedFont.systemWeights[String(end.dropLast(italic.count))], let regular = catalog.systemTypeface else { return nil }
        // The weights are places that the font's own file names.
        let face = italic.isEmpty ? regular : SizedFont.changed(regular, FontTraits.italic, catalog)
        guard let place = face.tables.location(named: weight + italic) else { return nil }
        self.init(SizedFont.set(face.varied(place), for: size), size: size)
    }

    /// A face made to be read at any size, set for this one.
    private static func set(_ face: Typeface, for size: Double) -> Typeface {
        guard let axis = face.tables.axes.first(where: { $0.tag == FontFile.tag("opsz") }) else { return face }
        return face.varied([axis.tag: min(max(size, axis.minimum), axis.maximum)])
    }

    private static func changed(_ face: Typeface, _ trait: UInt32, _ catalog: FontCatalog) -> Typeface {
        if trait == FontTraits.bold, face.tables.axes.contains(where: { $0.tag == FontFile.tag("wght") }) { return face.varied([FontFile.tag("wght"): 700]) }
        // The system's font is hidden, so its family isn't searched.
        if trait == FontTraits.italic, face.tables.postScriptName == ".SFNS-Regular", let slanted = catalog.typeface(named: ".SFNS-RegularItalic") { return slanted }
        return catalog.face(ofFamily: face.family, like: face.traits, setting: trait, in: trait).flatMap { Typeface.open($0.location) } ?? face
    }

    /// The font with some symbolic traits set as they are in others; nil where its family has none like that.
    public func changing(traits value: UInt32, mask: UInt32, in catalog: FontCatalog = .shared) -> SizedFont? {
        if (traits.symbolic ^ value) & mask & FontTraits.faceBits == 0 { return self }
        if systemRole != nil {
            let symbolic = traits.symbolic & ~mask | value & mask
            guard mask & value & (FontTraits.condensed | FontTraits.expanded | FontTraits.monoSpace) == 0 else { return nil }
            let isItalic = symbolic & FontTraits.italic != 0, role: SystemRole = symbolic & FontTraits.bold != 0 ? isItalic ? .emphasizedItalic : .emphasized : isItalic ? .italic : .regular
            var font = SizedFont(system: role, size: size, in: catalog)
            font?.matrix = matrix
            return font
        }
        guard let entry = catalog.face(ofFamily: typeface.family, like: traits, setting: value, in: mask), let face = Typeface.open(entry.location), face != typeface else { return nil }
        return with(face)
    }

    /// The font of another family most like this one.
    public func changing(family: String, in catalog: FontCatalog = .shared) -> SizedFont? {
        catalog.face(ofFamily: family, like: traits).flatMap { Typeface.open($0.location) }.map(with)
    }

    /// The font in another face.
    public func with(_ face: Typeface) -> SizedFont {
        var font = self
        (font.typeface, font.systemRole) = (face, nil)
        font.features = FontFeatures.settings(features, in: face.tables)
        return font
    }

    // MARK: Names and traits

    /// Its PostScript name.
    public var name: String {
        switch systemRole {
        case .regular?: ".SFNS-Regular"
        case .emphasized?: ".SFNS-Bold"
        case .italic?: ".SFNS-RegularItalic"
        case .emphasizedItalic?: ".SFNS-BoldItalic"
        case nil: systemFaceName ?? typeface.name
        }
    }

    /// How far the system's slanted fonts lean, as a trait.
    private static let systemSlant = 12.5 / 180
    /// The weights that faces of the system's font have, by the names of their places.
    private static let systemFaceWeights = ["Ultralight": -0.8, "Thin": -0.6, "Light": -0.4, "Medium": 0.23, "Semibold": 0.3, "Heavy": 0.56, "Black": 0.62]

    /// The traits of a weight of the system's font.
    /// QUIRK: they are of the name, not of the place on the axis. Observed on macOS 27.0.1 in CTFontCopyTraits; checkSystemNames pins it.
    private var systemFaceTraits: FontTraits? {
        guard let name = systemFaceName?.dropFirst(".SFNS-".count) else { return nil }
        let isItalic = name.hasSuffix("Italic")
        guard let weight = SizedFont.systemFaceWeights[String(isItalic ? name.dropLast("Italic".count) : name)] else { return nil }
        return FontTraits(symbolic: (weight >= FontTraits.boldWeight ? FontTraits.bold : 0) | (isItalic ? FontTraits.italic : 0), weight: weight, slant: isItalic ? SizedFont.systemSlant : 0)
    }

    /// Whether it is the system's font, of any weight.
    public var isSystemFont: Bool { systemRole != nil || systemFaceTraits != nil }

    /// The name of a weight of the system's font, whose names tell nothing of the size a face is set for.
    private var systemFaceName: String? {
        let prefix = ".SFNS-"
        guard typeface.tables.postScriptName?.hasPrefix(prefix) == true, let instance = typeface.tables.instanceNameAtAnySize else { return nil }
        return prefix + instance.filter { $0 != " " }
    }
    /// Its family's name.
    public var family: String { systemRole == nil ? typeface.family : ".AppleSystemUIFont" }
    /// Its style's name.
    public var style: String {
        switch systemRole {
        case .regular?: "Regular"
        case .emphasized?: "Bold"
        case .italic?: "Regular Italic"
        case .emphasizedItalic?: "Bold Italic"
        case nil: typeface.style
        }
    }
    /// Its family's name with its style's.
    public var fullName: String { systemRole == nil ? typeface.fullName : "System Font \(style)" }
    /// The name people are shown.
    public var displayName: String { systemRole == nil ? typeface.displayName : fullName }

    /// How it differs from others of its family.
    public var traits: FontTraits {
        switch systemRole {
        case .regular?: FontTraits()
        case .emphasized?: FontTraits(symbolic: FontTraits.bold, weight: 0.4)
        case .italic?: FontTraits(symbolic: FontTraits.italic, slant: SizedFont.systemSlant)
        case .emphasizedItalic?: FontTraits(symbolic: FontTraits.bold | FontTraits.italic, weight: 0.4, slant: SizedFont.systemSlant)
        case nil: systemFaceTraits ?? typeface.traits
        }
    }

    // MARK: Metrics

    /// Points in one of the face's units.
    public var scale: Double { size / Double(typeface.tables.unitsPerEm) }
    private var heightScale: Double { scale * matrix.d }

    /// How far lines go above the baseline.
    public var ascent: Double { Double(typeface.tables.metrics.ascent) * heightScale }
    /// How far lines go below the baseline.
    public var descent: Double { Double(typeface.tables.metrics.descent) * heightScale }
    /// The gap between lines.
    public var leading: Double { Double(typeface.tables.metrics.lineGap) * heightScale }
    /// How tall capital letters are.
    public var capHeight: Double { typeface.tables.metrics.capHeight * heightScale }
    /// How tall small letters are.
    public var xHeight: Double { typeface.tables.metrics.xHeight * heightScale }
    /// Where a line under text goes.
    public var underlinePosition: Double { typeface.tables.underline.map { $0.position * heightScale } ?? -size * matrix.d / 10 }
    /// How thick a line under text is.
    public var underlineThickness: Double { typeface.tables.underline.map { $0.thickness * heightScale } ?? size * matrix.d / 20 }
    /// The angle letters lean at, in degrees.
    /// QUIRK: the system's slanted fonts have an angle of 12.5, at every size and weight, where their file has -12. Observed on macOS 27.0.1; checkSystemNames pins it.
    public var slantAngle: Double { isSystemFont && traits.symbolic & FontTraits.italic != 0 ? SizedFont.systemSlant * 180 : typeface.tables.italicAngle }
    /// The box around all the glyphs.
    public var boundingBox: GlyphBounds? { typeface.boundingBox?.scaled(by: scale).applying(matrix) }

    // MARK: Glyphs

    /// How far a glyph moves the pen.
    public func advance(_ glyph: UInt16) -> Double { fixedAdvance ?? typeface.advance(glyph) * scale * matrix.a }

    /// The box around what a glyph draws, from its origin; nil for one that draws nothing.
    public func bounds(_ glyph: UInt16) -> GlyphBounds? { typeface.bounds(glyph)?.scaled(by: scale).applying(matrix) }

    /// How far down a glyph moves the pen in vertical text.
    public func verticalAdvance(_ glyph: UInt16) -> Double { typeface.vertical(glyph).advance * scale * matrix.a }

    /// How far a glyph's horizontal origin is from its vertical one.
    public func verticalTranslation(_ glyph: UInt16) -> (x: Double, y: Double) {
        let vertical = typeface.vertical(glyph), moved = matrix(vertical.x * scale, vertical.y * scale)
        return (moved.x, moved.y)
    }

    /// The box around a glyph of vertical text, in a line turned to run along the x axis.
    public func verticalBounds(_ glyph: UInt16) -> GlyphBounds? {
        guard let box = typeface.bounds(glyph) else { return nil }
        let vertical = typeface.vertical(glyph), placed = box.moved(x: vertical.x, y: vertical.y)
        return GlyphBounds(left: -placed.top, bottom: placed.left, right: -placed.bottom, top: placed.right).scaled(by: scale).applying(matrix)
    }

    /// Where carets go inside a ligature, from its origin.
    public func ligatureCarets(_ glyph: UInt16) -> [Double] { typeface.ligatureCarets(glyph).map { $0 * scale * matrix.a } }

    /// A glyph's outline; nil for one that draws nothing.
    public func outline(_ glyph: UInt16) -> [PathElement]? {
        guard Int(glyph) < typeface.tables.glyphCount, let outline = Font(face: typeface.face, size: size).outline(of: UInt32(glyph)), !outline.isEmpty else { return nil }
        return matrix == .identity ? outline : outline.map { $0.applying(matrix) }
    }

    /// Each UTF-16 unit's glyph, with a surrogate pair's at its first; 0 where the face has none.
    public func glyphs(for units: UnsafeBufferPointer<UInt16>) -> (glyphs: [UInt16], areAllThere: Bool) {
        var glyphs = [UInt16](repeating: 0, count: units.count), areAllThere = true, index = 0
        while index < units.count {
            var value = UInt32(units[index]), length = 1
            if UTF16.isLeadSurrogate(units[index]), index + 1 < units.count, UTF16.isTrailSurrogate(units[index + 1]) {
                value = 0x10000 + (value - 0xD800) << 10 + UInt32(units[index + 1]) - 0xDC00
                length = 2
            }
            glyphs[index] = Unicode.Scalar(value).map(typeface.glyph) ?? 0
            if glyphs[index] == 0 { areAllThere = false }
            index += length
        }
        return (glyphs, areAllThere)
    }

    /// The font to draw some text in: this one if it has the first character that shows, else one that has.
    public func font(for text: String, language: String? = nil, in catalog: FontCatalog = .shared) -> SizedFont {
        guard let first = text.first(where: { character in
            character.unicodeScalars.contains { !$0.properties.isDefaultIgnorableCodePoint && $0.properties.generalCategory != .control }
        }), !typeface.face.covers(first) else { return self }
        guard let face = cascade.first(where: { $0.face.covers(first) }) ?? catalog.fallback(for: first, insteadOf: typeface, language: language) else { return self }
        return SizedFont(face, size: size, matrix: matrix)
    }

    // MARK: Encoding

    /// The number of the Mac's encoding that OS/2's code pages say it is for: 0 for Roman; nil for none.
    public var macintoshEncoding: Int? {
        guard systemRole == nil, let os2 = typeface.tables.table(FontFile.tag("OS/2")), os2.u16(0) ?? 0 >= 1, let pages = os2.u32(78) else { return nil }
        // Roman is for a font that has its letters.
        let isRoman = (["z", "Ä", "œ", "∂"] as [Unicode.Scalar]).allSatisfy { typeface.glyph(for: $0) != 0 }
        // Japanese, simplified and traditional Chinese and Korean, then Roman and the rest.
        let encodings: [(bit: UInt32, number: Int)] = [(17, 1), (18, 25), (20, 2), (19, 3), (29, 0), (0, 0), (2, 7), (3, 6), (4, 35), (5, 5), (6, 4), (16, 21)]
        return encodings.first { pages & 1 << $0.bit != 0 && ($0.number != 0 || isRoman) }?.number
    }

    /// kCTFontFormatAttribute's number: 1 for PostScript outlines, 2 for OpenType's with TrueType outlines, 3 for
    /// TrueType, and 5 for pictures.
    public var format: Int {
        let tables = typeface.tables
        func has(_ tag: String) -> Bool { tables.table(FontFile.tag(tag)) != nil }
        if has("CFF ") || has("CFF2") { return 1 }
        guard has("glyf") else { return 5 }
        return ["GSUB", "GPOS", "GDEF"].contains(where: has) && tables.file.faceCount == 1 ? 2 : 3
    }
}

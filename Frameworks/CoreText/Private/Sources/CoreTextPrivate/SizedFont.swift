import Foundation
import SwiftText
import SwiftTextFont

/// A face at a size, with what else a font can be made with. Measurements are in points.
public struct SizedFont: Hashable, Sendable {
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
    /// Whether it is of the second family of the font of user interfaces, whose fonts are the same ones under other names.
    /// QUIRK: a font made by one of that family's names, or from the family, says that family and keeps it as its traits and size are
    /// changed, until it is of another design. The name it shows is its family with its style. Observed on macOS 27.0.1 with
    /// CTFontCreateWithName, CTFontCreateCopyWithSymbolicTraits and CTFontCreateWithFontDescriptor; checkCoreFamily pins it.
    public var isCore = false
    /// How wide it was asked to be as one of the system's, as a trait.
    public var systemWidth = 0.0
    /// How far every glyph moves the pen, in a font made to be monospaced.
    public var fixedAdvance: Double?
    /// Whether its face goes with its size on an axis for that, and not where a program put it.
    public internal(set) var isSetForSize = false
    /// The size it was asked to be drawn for, where a program said; nil where it goes by its own size.
    public internal(set) var opticalSize: OpticalSize?
    /// Whether it is for text set from top to bottom.
    public var isVertical = false
    /// How far apart its lines are, as a part of its size, in a font of a style of text.
    public var lineHeight: Double?

    /// A face at a size, 12 for one that isn't above 0.
    public init(_ typeface: Typeface, size: Double, matrix: FontMatrix = .identity) {
        (self.typeface, self.size, self.matrix) = (typeface, size > 0 ? size : SizedFont.defaultSize, matrix)
    }

    /// The size of a font made without one.
    public static let defaultSize = 12.0

    /// The font of a name, or else the one that stands in for it.
    public init?(named name: String, size: Double, matrix: FontMatrix = .identity, in catalog: FontCatalog = .shared) {
        if let role = SystemRole(named: name), let system = SizedFont(system: role, size: size, in: catalog) {
            self = system
            isCore = name.hasPrefix(SystemRole.coreFamily + "-") || name.hasPrefix(SystemRole.coreFamily + "Condensed-")
            self.matrix = matrix
            return
        }
        let face = catalog.typeface(named: name) ?? catalog.best(FontRequest(name: name)).flatMap { Typeface.open($0.location) } ?? catalog.defaultTypeface
        guard let face else { return nil }
        self = SizedFont(face, size: size, matrix: matrix).settingForSize()
    }

    /// The font with some symbolic traits set as they are in others; nil where its family has none like that.
    public func changing(traits value: UInt32, mask: UInt32, in catalog: FontCatalog = .shared) -> SizedFont? {
        if let systemRole {
            let changed = systemRole.changing(traits: value, mask: mask, width: systemWidth)
            if changed.role == systemRole, changed.width == systemWidth { return self }
            var font = SizedFont(system: changed.role, size: size, width: changed.width, in: catalog)
            font?.matrix = matrix
            font?.isCore = isCore
            return font
        }
        // QUIRK: a font isn't made monospaced, or anything else, and stays as it is where only that is asked for. Observed on macOS 27.0.1 with
        // CTFontCreateCopyWithSymbolicTraits and every font there is; checkCopies pins it.
        if (traits.symbolic ^ value) & mask & FontTraits.faceBits == 0 { return self }
        let mask = mask & FontTraits.faceBits & ~FontTraits.monoSpace
        if mask == 0 { return self }
        guard let entry = catalog.face(ofFamily: typeface.family, like: traits, setting: value, in: mask), var face = Typeface.open(entry.location) else {
            return placed(traits: value, mask: mask)
        }
        // QUIRK: a font between the weights that its family names stays at its weight, even where it is to be bold. Observed on macOS 27.0.1 with five
        // fonts at up to 12 weights and ten changes; checkTraitsOnAxes pins it.
        if typeface.isBetweenNamedWeights { face = face.varied(typeface.tables.variations) }
        return face == typeface ? self : with(face)
    }

    /// The font where its weight is on its axis; nil without that axis, or if that is off it.
    ///
    /// QUIRK: this is what there is where a variable font's family has no face with some traits, though it hasn't those traits either. The weight is found on
    /// the axis by the usual weights of classes, not by those of the system's fonts, so that it often is another. If it is where the font is already, there is
    /// no font; if it is the axis's default, the font stays as it is. Observed on macOS 27.0.1 with the 55
    /// named faces of variable fonts and nine changes; checkTraitsOnAxes pins it.
    private func placed(traits value: UInt32, mask: UInt32) -> SizedFont? {
        let tag = FontFile.tag("wght"), tables = typeface.tables
        guard let index = tables.axes.firstIndex(where: { $0.tag == tag }) else { return nil }
        let axis = tables.axes[index], weight = mask & FontTraits.bold == 0 ? traits.weight : value & FontTraits.bold == 0 ? 0 : 0.4
        guard let below = (0 ..< 10).last(where: { FontTraits.weight(class: Double($0 * 100)) <= weight }) else { return nil }
        let start = FontTraits.weight(class: Double(below * 100)), end = FontTraits.weight(class: Double(below * 100 + 100))
        // Places have 16 bits after the point.
        let place = ((Double(below) + (weight - start) / (end - start)) * 100 * 65536).rounded() / 65536
        guard axis.minimum ... axis.maximum ~= place else { return nil }
        if place == axis.defaultValue { return self }
        guard place != tables.location[index] else { return nil }
        var location = tables.variations
        location[tag] = place
        return with(typeface.varied(location))
    }

    /// The font of another family most like this one.
    public func changing(family: String, in catalog: FontCatalog = .shared) -> SizedFont? {
        catalog.face(ofFamily: family, like: traits).flatMap { Typeface.open($0.location) }.map(with)
    }

    /// The font in another face.
    public func with(_ face: Typeface) -> SizedFont { with(face, isSetForSize: false).settingForSize() }

    /// The font in another face, which goes with its size or doesn't.
    public func with(_ face: Typeface, isSetForSize: Bool) -> SizedFont {
        var font = self
        font.isSetForSize = isSetForSize
        (font.typeface, font.systemRole, font.systemWidth) = (face, nil, 0)
        font.features = FontFeatures.settings(features, in: face.tables)
        return font
    }

    // MARK: Names and traits

    /// Its PostScript name.
    public var name: String { systemName ?? systemFaceName ?? typeface.name }

    /// The traits of a weight of the system's font that was found by its place.
    /// QUIRK: they are of the name, not of the place on the axis. Observed on macOS 27.0.1 in CTFontCopyTraits; checkSystemNames pins it.
    private var systemFaceTraits: FontTraits? {
        guard let name = systemFaceName?.dropFirst(".SFNS-".count) else { return nil }
        let isItalic = name.hasSuffix("Italic")
        guard let weight = SystemWeight(rawValue: String(isItalic ? name.dropLast("Italic".count) : name)), weight != .regular, weight != .bold else { return nil }
        return SystemRole(weight, isItalic: isItalic).traits
    }

    /// Whether it is the system's font, of any weight.
    public var isSystemFont: Bool { systemRole != nil || systemFaceTraits != nil }

    /// The name of a weight of the system's font, whose names tell nothing of the size a face is set for.
    var systemFaceName: String? {
        let prefix = ".SFNS-"
        guard typeface.tables.postScriptName?.hasPrefix(prefix) == true, let instance = typeface.tables.instanceNameAtAnySize else { return nil }
        return prefix + instance.filter { $0 != " " }
    }
    /// The tables where the font has a name but for the size it is set for, which names don't tell; nil where its place has none.
    private var namedTables: FontTables? {
        guard isSetForSize, case let tables = typeface.tables.at(chosenLocation.variations), !tables.isVaried || tables.instanceName != nil else { return nil }
        return tables
    }
    private var placeStyle: String { typeface.traits.symbolic & FontTraits.italic != 0 ? "Regular Italic" : "Regular" }

    /// Its family's name.
    public var family: String { isOfCoreFamily ? SystemRole.coreFamily : systemRole?.family ?? (isAtUnnamedPlace ? ".SF NS" : typeface.family) }
    /// Whether it says the second family: one of another design says its own.
    public var isOfCoreFamily: Bool { isCore && systemRole.map { $0.isAdjustable || $0.isCondensed } == true }
    /// Its style's name.
    public var style: String { systemRole?.style ?? (isAtUnnamedPlace ? placeStyle : namedTables?.style ?? typeface.style) }
    /// Its family's name with its style's.
    public var fullName: String { systemFullName ?? (isAtUnnamedPlace ? ".SF NS " + placeStyle : namedTables?.fullName ?? typeface.fullName) }
    /// The name people are shown.
    public var displayName: String {
        guard isOfCoreFamily, let systemRole else { return self.systemRole?.displayName ?? typeface.displayName }
        return systemRole.isCondensed ? SystemRole.coreFamily + systemRole.displayName.dropFirst(SystemRole.prefix.count) : systemRole.fullName
    }

    /// How it differs from others of its family.
    public var traits: FontTraits { systemTraits ?? systemFaceTraits ?? placeTraits ?? typeface.traits }

    /// Its symbolic traits, with whether it is for vertical text.
    public var symbolicTraits: UInt32 { traits.symbolic | (isVertical ? FontTraits.vertical : 0) }

    // MARK: Metrics

    /// Points in one of the face's units.
    public var scale: Double { size / typeface.facts.unitsPerEm }
    /// QUIRK: a font a matrix turns upside down is as high as it was, but for its small letters, whose height is negative. Observed on macOS 27.0.1 with
    /// CTFontGetAscent, CTFontGetDescent, CTFontGetCapHeight and CTFontGetXHeight; checkUpsideDown pins it.
    /// QUIRK: one is upside down for that where the matrix's b and d are below 0 together, so that some turned fonts have heights below 0. Observed on
    /// macOS 27.0.1 with 400 matrices; checkTurnedHeights pins it.
    private var heightScale: Double { lineScale * (matrix.b + matrix.d < 0 ? -matrix.d : matrix.d) }
    private var letterScale: Double { glyphScale * matrix.d }

    /// What lines of vertical text need; nil in a font for other text.
    // QUIRK: a font made for vertical text has the heights of its lines, but its other measures are those it always has. Observed on macOS 27.0.1 with
    // seven fonts; checkVerticalFonts pins it.
    private var verticalMetrics: LineMetrics? { isVertical ? drawn.verticalMetrics : nil }

    /// How far lines go above the baseline.
    public var ascent: Double { verticalMetrics?.ascent ?? typeface.facts.heights.ascent * heightScale }
    /// How far lines go below the baseline.
    public var descent: Double { verticalMetrics?.descent ?? typeface.facts.heights.descent * heightScale }
    /// The gap between lines.
    // QUIRK: a font of a style of text has what its lines are apart beyond its own heights, which may be below 0. Observed on macOS and Mac Catalyst
    // 27.0 with CTFontGetLeading; checkTextStyleFonts pins it.
    public var leading: Double {
        if let metrics = verticalMetrics { return metrics.leading }
        return lineHeight.map { $0 * size * matrix.d - ascent - descent } ?? typeface.facts.heights.gap * heightScale
    }

    /// How far above and below the baseline the font says its glyphs may be drawn; nil for one that doesn't say.
    // QUIRK: these are OS/2's heights for clipping, whatever the font's lines are. Observed on macOS 27.0 with CTFontGetClippingMetrics for 16 fonts;
    // checkClippingMetrics pins it.
    public var clippingHeights: (ascent: Double, descent: Double)? {
        guard let os2 = typeface.tables.table(FontFile.tag("OS/2")), let ascent = os2.u16(74), let descent = os2.u16(76) else { return nil }
        return (Double(ascent) * scale, Double(descent) * scale)
    }
    /// How tall capital letters are.
    public var capHeight: Double { typeface.tables.metrics.capHeight * heightScale }
    /// How tall small letters are.
    public var xHeight: Double { typeface.tables.metrics.xHeight * letterScale }
    /// What the font says of its underline.
    /// QUIRK: that doesn't count for one that is upside down, whose underline goes by its heights. Observed on macOS 27.0.1; checkUpsideDown pins it.
    private var ownUnderline: (position: Double, thickness: Double)? { matrix.d < 0 ? nil : typeface.tables.underline }

    /// Where a line under text goes.
    /// QUIRK: twice its thickness down where the font leaves both at 0, or half the descent where it has no table for them and no matrix. Observed on
    /// macOS 27.0.1 with CTFontGetUnderlinePosition, for Skia and for edited fonts; checkUnderlines pins it.
    public var underlinePosition: Double {
        if let underline = ownUnderline { return underline.position * letterScale }
        return typeface.tables.table("post") == nil && matrix == .identity ? -descent / 2 : -2 * underlineThickness
    }
    /// How thick a line under text is.
    /// QUIRK: where the font leaves it at 0, it is this part of the descent and the gap between lines, rounded up together to whole points. Observed on
    /// macOS 27.0.1 with CTFontGetUnderlineThickness, for the same fonts at sizes from 0.5 to 2048; checkUnderlines pins it.
    public var underlineThickness: Double {
        if let underline = ownUnderline, underline.thickness != 0 { return underline.thickness * letterScale }
        // Heights are kept to a millionth, so that one that is whole isn't rounded up.
        return (descent + leading - 1e-6).rounded(.up) * 0.2361515
    }
    /// The angle letters lean at, in degrees.
    /// QUIRK: the system's slanted fonts have an angle of 12.5, at every size and weight, where their file has -12. Observed on macOS 27.0.1; checkSystemNames pins it.
    public var slantAngle: Double { isSystemFont && traits.symbolic & FontTraits.italic != 0 ? SystemRole.slant * 180 : typeface.tables.italicAngle }
    /// The box around all the glyphs.
    public var boundingBox: GlyphBounds? { typeface.boundingBox?.scaled(by: glyphScale).applying(matrix) }

    // MARK: Glyphs

    /// What draws its glyphs, without what only matters to lines of them.
    var drawn: Font {
        var font = Font(face: typeface.face, size: size, matrix: matrix)
        font.pictures = emoji.map { PictureLayout(side: $0.side, left: $0.left, bottom: $0.bottom, room: $0.room, lineSize: lineScale == scale ? size : $0.side) }
        return font
    }

    /// How far a glyph moves the pen.
    public func advance(_ glyph: UInt16) -> Double {
        if let fixedAdvance { return fixedAdvance }
        if let emoji { return typeface.advance(glyph) == 0 ? 0 : ((typeface.advance(glyph) * glyphScale + emoji.room) * matrix.a).rounded() }
        let advance = typeface.advance(glyph) * scale * matrix.a
        return advance == 0 ? 0 : advance + tracking
    }

    /// How far some glyphs move the pen, stored at each one's place among them.
    ///
    /// - Parameter advances: Room for as many as there are glyphs.
    public func getAdvances(_ glyphs: UnsafeBufferPointer<UInt16>, _ advances: UnsafeMutablePointer<Double>) {
        guard fixedAdvance == nil, emoji == nil else { return glyphs.indices.forEach { advances[$0] = advance(glyphs[$0]) } }
        let scale = scale * matrix.a, tracking = tracking
        typeface.face.getAdvances(of: glyphs, advances)
        for index in glyphs.indices {
            let advance = advances[index] * scale
            advances[index] = advance == 0 ? 0 : advance + tracking
        }
    }

    /// The box around what a glyph draws, from its origin; nil for one that draws nothing.
    public func bounds(_ glyph: UInt16) -> GlyphBounds? {
        drawn.bounds(of: UInt32(glyph))
    }

    /// How far down a glyph moves the pen in vertical text.
    public func verticalAdvance(_ glyph: UInt16) -> Double {
        // An emoji is as far from the next as it is across.
        emoji == nil ? typeface.vertical(glyph).advance * scale * matrix.a + tracking : advance(glyph)
    }

    /// How far a glyph's horizontal origin is from its vertical one.
    public func verticalTranslation(_ glyph: UInt16) -> (x: Double, y: Double) {
        let origin = drawn.verticalOrigin(of: UInt32(glyph))
        return (origin.x, origin.y)
    }

    /// The box around a glyph of vertical text, in a line turned to run along the x axis.
    public func verticalBounds(_ glyph: UInt16) -> GlyphBounds? {
        guard let box = typeface.bounds(glyph) else { return nil }
        let vertical = typeface.vertical(glyph), placed = box.moved(x: vertical.origin.x, y: vertical.origin.y)
        return GlyphBounds(left: -placed.top, bottom: placed.left, right: -placed.bottom, top: placed.right).scaled(by: scale).applying(matrix)
    }

    /// Where carets go inside a ligature, from its origin.
    public func ligatureCarets(_ glyph: UInt16) -> [Double] { typeface.ligatureCarets(glyph).map { $0 * scale * matrix.a } }

    /// A glyph's outline; nil for one that draws nothing.
    public func outline(_ glyph: UInt16) -> [PathElement]? {
        guard Int(glyph) < typeface.tables.glyphCount, let outline = drawn.outline(of: UInt32(glyph)), !outline.isEmpty else { return nil }
        return outline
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
            // QUIRK: a space stands for the tab, line ends and no-break space that a font lacks. Observed on macOS 27.0.1 with
            // every character below U+3100 in nine fonts; checkGlyphs in FontTests pins it.
            if glyphs[index] == 0, [0x09, 0x0A, 0x0D, 0xA0, 0x2028, 0x2029].contains(value) { glyphs[index] = typeface.glyph(for: " ") }
            if glyphs[index] == 0 { areAllThere = false }
            index += length
        }
        return (glyphs, areAllThere)
    }

    /// The font to draw some text in: this one if it has the first character that shows, else one that has.
    public func font(for text: String, language: String? = nil, in catalog: FontCatalog = .shared) -> SizedFont {
        func hasShown(_ character: Character) -> Bool {
            character.unicodeScalars.contains { !$0.properties.isDefaultIgnorableCodePoint && $0.properties.generalCategory != .control }
        }
        guard let first = text.first(where: hasShown) ?? text.first(where: { $0.unicodeScalars.first!.properties.generalCategory != .control }) else { return self }
        // QUIRK: a font that has the parts of a character that is one, but not the character, is only used if no other has it. Observed on macOS 27.0.1
        // with each character up to U+1FFFF in three fonts; checkFallback pins it.
        let isCovered = typeface.face.covers(first), scalars = first.unicodeScalars, isShown = hasShown(first)
        // Some spaces, hyphens and joiners stand for others.
        let isOne = scalars.count == 1 && !["\u{A0}", "\u{2010}", "\u{2011}", "\u{2028}", "\u{2029}", "\u{2060}", "\u{FEFF}"].contains(scalars.first!)
        if isCovered, !isOne || typeface.glyph(for: scalars.first!) != 0 { return self }
        guard let face = cascade.first(where: { $0.face.covers(first) }) ?? catalog.fallback(for: first, insteadOf: typeface, language: language),
              !isCovered || !isShown || face.tables.postScriptName != "LastResort" else { return self }
        return standIn(face)
    }

    /// The font that draws what this one hasn't. One that was set for the size goes with it from then on.
    func standIn(_ face: Typeface) -> SizedFont {
        var font = SizedFont(face, size: size, matrix: matrix)
        font.isVertical = isVertical
        if let axis = face.tables.axes.first(where: { $0.tag == FontFile.tag("opsz") }) {
            font.isSetForSize = face.tables.position("opsz") == min(max(size, axis.minimum), axis.maximum)
        }
        return font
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

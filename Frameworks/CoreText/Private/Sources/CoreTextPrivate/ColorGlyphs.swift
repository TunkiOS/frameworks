import Foundation

/// A glyph drawn as a picture, in one of the sizes a font has it in.
public struct GlyphPicture: Hashable, Sendable {
    /// The picture's file.
    public var data: Data
    /// How many of its pixels are as far as the font's size.
    public var pixelsPerEm: Int
    /// How far to the right of and above the left and bottom of its glyph's box it is, in its pixels.
    public var x: Int, y: Int
    /// Whether it is drawn with its left at the right.
    public var isMirrored: Bool
}

/// A glyph's outline drawn in a color, on those before it.
public struct GlyphLayer: Hashable, Sendable {
    /// A color of a palette, from 0 to 1.
    public struct Color: Hashable, Sendable {
        /// Its parts.
        public var red: Double, green: Double, blue: Double, alpha: Double
    }

    /// Whose outline it is.
    public var glyph: UInt16
    /// Its color; nil for the text's own.
    public var color: Color?
}

/// What draws a face's glyphs in colors: the pictures of sbix, and the layers of COLR's first version with CPAL's colors.
struct ColorGlyphs: Sendable {
    private let sbix: TableBytes?
    /// The sizes there are pictures in, from the smallest, with where each one's start.
    private let strikes: [(pixelsPerEm: Int, start: Int)]
    private let layers: [UInt16: [GlyphLayer]]
    private let glyphCount: Int
    /// Whether what has a picture is drawn as an outline first.
    let drawsOutlines: Bool

    /// The colors of a face; nil for one that has none.
    init?(glyphCount: Int, table: (String) -> TableBytes?) {
        self.glyphCount = glyphCount
        sbix = table("sbix")
        drawsOutlines = (sbix?.u16(2) ?? 0) & 2 != 0
        strikes = sbix.map { sbix in
            (0 ..< min(Int(sbix.u32(4) ?? 0), sbix.count / 4)).compactMap { index in
                sbix.u32(8 + index * 4).map(Int.init).flatMap { start in sbix.u16(start).map { (pixelsPerEm: $0, start: start) } }
            }.filter { $0.pixelsPerEm > 0 }.sorted { $0.pixelsPerEm < $1.pixelsPerEm }
        } ?? []
        layers = table("COLR").map { ColorGlyphs.layers($0, colors: table("CPAL").map(ColorGlyphs.palette) ?? []) } ?? [:]
        if strikes.isEmpty, layers.isEmpty { return nil }
    }

    /// A glyph's picture in the smallest size that isn't less than one asked for, else in the largest; nil for one without.
    func picture(_ glyph: UInt16, pixelsPerEm: Double) -> GlyphPicture? {
        guard let last = strikes.last else { return nil }
        return picture(glyph, in: strikes.first { Double($0.pixelsPerEm) >= pixelsPerEm } ?? last, depth: 0)
    }

    private func picture(_ glyph: UInt16, in strike: (pixelsPerEm: Int, start: Int), depth: Int) -> GlyphPicture? {
        let place = strike.start + 4 + Int(glyph) * 4
        guard let sbix, Int(glyph) < glyphCount, let from = sbix.u32(place).map(Int.init), let to = sbix.u32(place + 4).map(Int.init), to >= from + 8,
              let x = sbix.i16(strike.start + from), let y = sbix.i16(strike.start + from + 2), let kind = sbix.tag(strike.start + from + 4),
              let data = sbix.slice(strike.start + from + 8 ..< strike.start + to) else { return nil }
        switch kind {
        case "dupe", "flip":
            // The number of a glyph whose picture it has, which may be another such, but not without end.
            guard depth < 4, let other = TableBytes(data).u16(0).map(UInt16.init), var picture = picture(other, in: strike, depth: depth + 1) else { return nil }
            // QUIRK: flip, which no public description of the table has, mirrors the picture. Observed on macOS 27.0.1 with the emoji
            // that face right; checkColorGlyphs pins it.
            if kind == "flip" { picture.isMirrored.toggle() }
            return picture
        case "png ", "jpg ", "tiff": return GlyphPicture(data: data, pixelsPerEm: strike.pixelsPerEm, x: x, y: y, isMirrored: false)
        default: return nil
        }
    }

    /// The outlines a glyph is made of, from the first drawn; nil for one that is its own.
    func layers(_ glyph: UInt16) -> [GlyphLayer]? { layers[glyph] }

    private static func layers(_ colr: TableBytes, colors: [GlyphLayer.Color]) -> [UInt16: [GlyphLayer]] {
        guard let count = colr.u16(2), let glyphs = colr.u32(4).map(Int.init), let layers = colr.u32(8).map(Int.init), let layerCount = colr.u16(12) else { return [:] }
        var found: [UInt16: [GlyphLayer]] = [:]
        for index in 0 ..< count {
            let record = glyphs + index * 6
            guard let glyph = colr.u16(record), let first = colr.u16(record + 2), let own = colr.u16(record + 4), first + own <= layerCount else { continue }
            found[UInt16(glyph)] = (first ..< first + own).compactMap { layer in
                guard let glyph = colr.u16(layers + layer * 4).map(UInt16.init), let color = colr.u16(layers + layer * 4 + 2) else { return nil }
                if color == 0xFFFF { return GlyphLayer(glyph: glyph, color: nil) }
                return colors.indices.contains(color) ? GlyphLayer(glyph: glyph, color: colors[color]) : nil
            }
        }
        return found
    }

    /// The colors of a face's first palette.
    private static func palette(_ cpal: TableBytes) -> [GlyphLayer.Color] {
        guard let count = cpal.u16(2), let colors = cpal.u32(8).map(Int.init), let first = cpal.u16(12) else { return [] }
        return (0 ..< count).compactMap { index in
            let parts = (0 ..< 4).compactMap { cpal.u8(colors + (first + index) * 4 + $0) }.map { Double($0) / 255 }
            return parts.count == 4 ? GlyphLayer.Color(red: parts[2], green: parts[1], blue: parts[0], alpha: parts[3]) : nil
        }
    }
}

// MARK: Emoji

/// How large the system's emoji are in text of a size.
// QUIRK: small text has larger pictures, which are lower, and as far to the right as two fifths of the room the font's trak table asks for.
// Lines are as tall as those pictures, but in the interface's font of emoji, whose lines are as its size says. How far one moves the pen is
// a whole number of points. Observed on macOS 27.0.1 with every size from 1 to 30, and 40, 60 and 100; checkEmoji pins it.
struct EmojiLayout {
    /// The size the pictures are drawn at.
    let side: Double
    /// How far below the baseline they go.
    let bottom: Double
    /// The room at their sides, by the font's size.
    let room: Double

    init(size: Double, tracking: Double, unitsPerEm: Int) {
        // Large ones are the least bit larger than the text, which decides how some are rounded.
        side = EmojiLayout.side(size) + (size < 24 ? 0 : 0.0001)
        bottom = size <= 16 ? size / 4 : size < 24 ? 4 - (size - 16) / 8 : size / 8
        room = tracking.rounded(.down) / Double(unitsPerEm) * side
    }

    /// How large a picture is in text of a size.
    static func side(_ size: Double) -> Double { size <= 16 ? size * 1.25 : size < 24 ? 12 + size / 2 : size }

    /// How far to the right one is.
    var left: Double { room * 0.4 }
}

/// How large an image is in text of a size, and the room at each side of it.
// QUIRK: both depend on the font's size alone, and are larger for small text. Observed on macOS 27.0.1 with every size from 1 to 30, 40 and 100,
// and with three fonts; checkAdaptiveImages pins it.
public func adaptiveImageSize(inTextOf size: Double) -> (side: Double, padding: Double) {
    let side = EmojiLayout.side(size), room = side < 20 ? min(max((side - 5) / 10, 0), 1.25) : max(1.25 - (side - 20) * 0.15, 0)
    return (side, ((side + room).rounded() - side) / 2)
}

extension Typeface {
    /// The names of the fonts of emoji the system has: that of texts and that of the interface.
    static let emojiName = "AppleColorEmoji", interfaceEmojiName = ".AppleColorEmojiUI"

    /// A glyph's picture for a size in pixels; nil for one without.
    func picture(_ glyph: UInt16, pixelsPerEm: Double) -> GlyphPicture? { colors?.picture(glyph, pixelsPerEm: pixelsPerEm) }
}

extension SizedFont {
    var emoji: EmojiLayout? {
        typeface.isEmoji ? EmojiLayout(size: size, tracking: typeface.tables.tracking(at: size), unitsPerEm: typeface.tables.unitsPerEm) : nil
    }

    /// Points in one of the units that glyphs are drawn in.
    var glyphScale: Double { emoji.map { $0.side / Double(typeface.tables.unitsPerEm) } ?? scale }
    /// Points in one of the units that lines are as tall as.
    var lineScale: Double { typeface.isEmoji && typeface.tables.postScriptName == Typeface.interfaceEmojiName ? scale : glyphScale }

    /// How large the font's pictures are drawn.
    public var pictureSize: Double { emoji?.side ?? size }

    /// Whether any glyph is drawn as a picture or in colors.
    public var hasColors: Bool { typeface.colors != nil }

    /// A glyph's picture, for a font as large as some pixels, with where the left and bottom of its glyph's box are, and how far from there it is
    /// at any scale of the text; nil for one without. An emoji of vertical text has no room around it.
    // QUIRK: a font's matrix changes no picture. Observed on macOS 27.0.1 with matrices that scale, slant and flip; checkEmoji pins it.
    public func picture(_ glyph: UInt16, pixelsPerEm: Double, isCentered: Bool = false) -> (picture: GlyphPicture, corner: (x: Double, y: Double), offset: (x: Double, y: Double))? {
        guard let picture = typeface.picture(glyph, pixelsPerEm: pixelsPerEm) else { return nil }
        let box = typeface.bounds(glyph), scale = pictureSize / Double(picture.pixelsPerEm), emoji = isCentered ? nil : emoji
        return (picture, ((box?.left ?? 0) * glyphScale, (box?.bottom ?? 0) * glyphScale),
                (Double(picture.x) * scale + (emoji?.left ?? 0), Double(picture.y) * scale - (emoji?.bottom ?? 0)))
    }

    /// The outlines a glyph is made of; nil for one that is its own.
    public func layers(_ glyph: UInt16) -> [GlyphLayer]? { typeface.colors?.layers(glyph) }

    /// Whether a glyph that has a picture is also drawn as an outline.
    public var drawsOutlinesOfPictures: Bool { typeface.colors?.drawsOutlines ?? true }
}

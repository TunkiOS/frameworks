import SwiftTextFont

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

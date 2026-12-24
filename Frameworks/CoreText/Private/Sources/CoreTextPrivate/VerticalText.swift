import SwiftText
import SwiftTextFont

// Characters of vertical text are upright in a line that is turned a quarter clockwise when it is drawn. In the line, as it is measured and shown to programs,
// they are turned the other way: a character's top is to the left, and it goes as far along the line as it does down.

extension SizedFont {
    /// How far a line of vertical text goes at each side of its middle.
    var verticalMetrics: TextMetrics {
        let unit = lineScale * matrix.d, heights = typeface.verticalHeights
        return TextMetrics(ascent: heights.half * unit, descent: heights.half * unit, leading: heights.gap * unit)
    }

    /// How far down a glyph goes in a line of vertical text, which has no tracking, and where it is drawn from its place.
    func verticalForm(_ glyph: UInt16) -> (advance: Double, x: Double, y: Double) {
        // QUIRK: an emoji has only the room its picture takes. Observed on macOS 27.0.1; checkVerticalForms pins it.
        if let emoji { return (emoji.side.rounded(), -emoji.side / 2, -emoji.side) }
        let moved = verticalTranslation(glyph)
        return (typeface.vertical(glyph).advance * scale * matrix.a, moved.x, moved.y)
    }

    /// What a glyph of vertical text covers in its line.
    func verticalFormBounds(_ glyph: UInt16) -> GlyphBounds? {
        if let emoji, typeface.bounds(glyph) != nil { return GlyphBounds(left: 0, bottom: -emoji.side / 2, right: emoji.side, top: emoji.side / 2) }
        guard let box = bounds(glyph), box.width > 0 || box.height > 0 else { return nil }
        let form = verticalForm(glyph)
        return GlyphBounds(left: -box.top - form.y, bottom: box.left + form.x, right: -box.bottom - form.y, top: box.right + form.x)
    }
}

/// How characters are set in vertical text.
enum VerticalText {
    /// A run of vertical text in the parts it is shaped in, with a font's glyphs for such text, and its letters left where they are.
    // QUIRK: Arabic letters aren't joined, though those of other scripts are, and what a morx table has for horizontal text alone isn't used. Observed on
    // macOS 27.0.1 with nine fonts and four scripts whose letters join; checkVerticalForms pins it.
    static func parts(of run: StyleRun, _ units: [UInt16], _ font: SizedFont) -> [StyleRun] {
        var style = run.style
        style.features += [FontFeature("vert"), FontFeature("vrt2"), FontFeature("kern", 0)]
        if font.typeface.tables.hasOnlyHorizontalLigatures { style.features.append(FontFeature("liga", 0)) }
        let apart = ["init", "medi", "fina", "rlig", "liga"].map { FontFeature($0, 0) }
        var parts: [StyleRun] = [], start = run.range.lowerBound, isAlone = false
        for character in String(decoding: units[run.range], as: UTF16.self) {
            let end = start + character.utf16.count
            if let first = character.unicodeScalars.first, isArabic(first) {
                // Two parts of one style would be shaped as one.
                var own = style
                own.features += isAlone ? apart + [apart[0]] : apart
                parts.append(StyleRun(range: start ..< end, style: own))
                isAlone.toggle()
            } else if let last = parts.last, last.style == style {
                parts[parts.count - 1] = StyleRun(range: last.range.lowerBound ..< end, style: style)
            } else {
                parts.append(StyleRun(range: start ..< end, style: style))
            }
            start = end
        }
        return parts
    }

    private static func isArabic(_ scalar: Unicode.Scalar) -> Bool {
        [0x600 ... 0x6FF, 0x750 ... 0x77F, 0x870 ... 0x8FF, 0xFB50 ... 0xFDFF, 0xFE70 ... 0xFEFC].contains { $0.contains(scalar.value) }
    }

    /// How much further than across each character's glyphs go down, by the index the character starts at.
    static func rooms(_ parts: [StyleRun], of units: [UInt16], _ font: SizedFont, _ shaper: TextShaper) -> [Int: Double] {
        guard let first = parts.first?.range.lowerBound, let end = parts.last?.range.upperBound else { return [:] }
        let text = Array(units[first ..< end]), characters = CharacterStarts(text)
        let runs = parts.map { part in
            var style = part.style
            style.kerning = nil
            return StyleRun(range: part.range.lowerBound - first ..< part.range.upperBound - first, style: style)
        }
        var rooms: [Int: Double] = [:]
        for placed in Typesetter(StyledText(utf16: text, runs: runs), shaper: shaper).line(0 ..< text.count).runs {
            let own = placed.run.font.face == placed.run.style.font.face ? font : Faces.typeface(of: placed.run.font.face).map { SizedFont($0, size: font.size, matrix: font.matrix) } ?? font
            for glyph in placed.run.glyphs {
                // Marks have no room of their own.
                let room = glyph.advance == 0 ? 0 : own.verticalForm(UInt16(truncatingIfNeeded: glyph.id)).advance - glyph.advance
                rooms[first + characters[glyph.stringIndex], default: 0] += room
            }
        }
        return rooms
    }
}

/// Where the character that each unit of a text is in starts.
struct CharacterStarts {
    private var starts: [Int] = []

    init(_ units: some Collection<UInt16>) {
        for character in String(decoding: units, as: UTF16.self) {
            starts.append(contentsOf: repeatElement(starts.count, count: character.utf16.count))
        }
    }

    subscript(index: Int) -> Int { starts.indices.contains(index) ? starts[index] : index }
}

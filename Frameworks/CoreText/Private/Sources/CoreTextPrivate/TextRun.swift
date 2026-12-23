import SwiftText

/// The glyphs of a line that are beside one another, of one font and of one part of the text.
public struct TextRun: Sendable {
    /// A glyph in its line.
    public struct Glyph: Sendable {
        /// Which of the font's it is.
        public var id: UInt16
        /// The first character it is for, by its index in the text.
        public var stringIndex: Int
        /// How far it is to the next one's place.
        public var advance: Double
        /// Where it is drawn from its place, and from the line's start.
        public var offset: (x: Double, y: Double), position: (x: Double, y: Double)
        /// How much of the one before's advance is kerning that was split between the two.
        var kerning = 0.0
        /// How much of its advance is its font's tracking.
        var tracking = 0.0
    }

    /// The characters it is of; what stands for what was left out has those.
    public internal(set) var range: Range<Int>
    /// From left to right.
    public private(set) var glyphs: [Glyph]
    /// Which of its text's parts it is of.
    public let piece: Int
    /// Whether it stands for what was left out, and is of another text.
    public let isToken: Bool
    /// The font it is drawn in, which isn't its text's where that hasn't the characters.
    public let font: SizedFont
    public let isFallback: Bool
    public let isRightToLeft: Bool
    /// How far its font, or the room set for it, goes above and below its baseline.
    public let metrics: TextMetrics
    let baselineOffset: Double, addedAscent: Double
    /// How deeply directions are nested where it is.
    private let level: UInt8

    init(_ placed: PlacedRun, piece: Int, attributes: AttributedText.Attributes, units: [UInt16]) {
        let run = placed.run, isBox = attributes.box != nil
        level = run.level
        (range, self.piece, isToken, isRightToLeft, baselineOffset) = (run.range, piece, placed.isToken, run.isRightToLeft, attributes.baselineOffset)
        // Characters that only take room are of the text's own font.
        let typeface = isBox || run.font.face == run.style.font.face ? nil : Faces.typeface(of: run.font.face)
        let font = typeface.map { SizedFont($0, size: attributes.font.size, matrix: attributes.font.matrix) } ?? attributes.font
        (self.font, isFallback) = (font, typeface != nil)
        metrics = isBox ? attributes.metrics : font.metrics
        addedAscent = isBox ? 0 : font.addedAscent
        var x = placed.x
        glyphs = run.glyphs.map { glyph in
            defer { x += glyph.advance }
            let unit = units[glyph.stringIndex - (placed.isToken ? run.range.lowerBound : 0)]
            return Glyph(id: attributes.glyph ?? Self.glyph(for: unit, font) ?? UInt16(truncatingIfNeeded: glyph.id), stringIndex: glyph.stringIndex, advance: glyph.advance, offset: (glyph.offset.x, glyph.offset.y),
                         position: (x + glyph.offset.x, glyph.offset.y + attributes.baselineOffset))
        }
        // As it was shaped: none in another font, nor for what shows nothing.
        if !isBox, !isFallback, font.tracking != 0 {
            for index in glyphs.indices where glyphs[index].advance != 0 && units[glyphs[index].stringIndex - (placed.isToken ? run.range.lowerBound : 0)] >= 0x20 { glyphs[index].tracking = font.tracking }
        }
        for index in glyphs.indices.dropLast() where glyphs[index].offset.y == 0 && glyphs[index].advance > 0 && glyphs[index + 1].advance > 0 {
            // Kerning is part of how far a letter moves the pen, not of where the next is drawn.
            glyphs[index].advance = glyphs[index + 1].position.x - glyphs[index].position.x
            glyphs[index].offset.x = 0
            glyphs[index + 1].kerning = glyphs[index + 1].offset.x
        }
        if let last = glyphs.last, last.offset.y == 0, last.advance > 0, glyphs.count > 1 {
            glyphs[glyphs.count - 1].advance = last.advance - last.offset.x
            glyphs[glyphs.count - 1].offset.x = 0
        }
    }

    /// The glyph for a character that shows nothing; nil for others.
    private static func glyph(for unit: UInt16, _ font: SizedFont) -> UInt16? {
        // What a program puts where it draws something itself.
        if unit == 0xFFFC, font.typeface.glyph(for: "\u{FFFC}") == 0 { return font.typeface.glyph(for: " ") }
        guard unit < 0x20 else { return nil }
        let glyph = font.typeface.glyph(for: "\r")
        return glyph == 0 ? nil : glyph
    }

    /// Adds the glyphs of the run after it, if that is the same but for its script; false if not.
    mutating func append(_ next: TextRun) -> Bool {
        guard piece == next.piece, isToken == next.isToken, !isToken, level == next.level, font == next.font,
              isRightToLeft ? next.range.upperBound == range.lowerBound : range.upperBound == next.range.lowerBound else { return false }
        range = min(range.lowerBound, next.range.lowerBound) ..< max(range.upperBound, next.range.upperBound)
        glyphs += next.glyphs
        return true
    }

    /// Core Text's flags: right to left 1, its glyphs not in their characters' order 2, and drawn with a matrix 4.
    public var status: UInt32 {
        let isInOrder = zip(glyphs, glyphs.dropFirst()).allSatisfy { isRightToLeft ? $0.stringIndex >= $1.stringIndex : $0.stringIndex <= $1.stringIndex }
        return (isRightToLeft ? 1 : 0) | (isInOrder ? 0 : 2) | (font.matrix == .identity ? 0 : 4)
    }

    /// The glyphs from one on: as many as `length` says, or to the end for 0.
    public func part(_ location: Int, _ length: Int) -> Range<Int> {
        let first = min(max(location, 0), glyphs.count)
        return first ..< (length > 0 ? first + min(length, glyphs.count - first) : glyphs.count)
    }

    /// How wide some of its glyphs are.
    public func width(_ part: Range<Int>) -> Double { glyphs[part].reduce(0) { $0 + $1.advance } }

    /// What some of its glyphs, or all of them, cover from the line's start; nil if they show nothing.
    public func bounds(_ part: Range<Int>? = nil) -> GlyphBounds? {
        glyphs[part ?? glyphs.indices].reduce(nil) { all, glyph in
            guard let own = font.bounds(glyph.id), own.width > 0 || own.height > 0 else { return all }
            let moved = own.moved(x: glyph.position.x, y: glyph.position.y)
            return all?.union(moved) ?? moved
        }
    }
}

import SwiftText
import SwiftTextFont

/// A line of text, whose places are from where it is drawn: its left end on the baseline.
public final class TextLine: Sendable {
    let text: AttributedText
    let line: Line
    /// How far from where tab stops are measured it starts.
    private let offset: Double
    /// The text of what stands for what was left out.
    private let token: AttributedText?
    /// How tall its paragraph's style makes it.
    private let styled: TextMetrics?

    /// The characters it was made of; those of a line that was cut are its original's.
    public let range: Range<Int>
    /// Its runs, from left to right.
    public let runs: [TextRun]

    init(text: AttributedText, range: Range<Int>, offset: Double, line: Line, token: AttributedText? = nil, metrics: TextMetrics? = nil) {
        (self.text, self.range, self.offset, self.line, self.token, styled) = (text, range, offset, line, token, metrics)
        var runs: [TextRun] = []
        for placed in line.runs where !placed.run.glyphs.isEmpty {
            let owner = placed.isToken ? token ?? text : text, piece = placed.run.style.tag
            // What a glyph stands for after its first character is the same run.
            if owner.pieces[piece].glyph != nil, placed.run.style.box?.width == 0, let last = runs.last, last.piece == piece, last.range.upperBound == placed.run.range.lowerBound {
                runs[runs.count - 1].range = last.range.lowerBound ..< placed.run.range.upperBound
                continue
            }
            let run = TextRun(placed, piece: piece, attributes: owner.pieces[piece], units: owner.typesetter.text.units)
            if runs.last == nil || !runs[runs.count - 1].append(run) { runs.append(run) }
        }
        // Without a token, what was left out is of the run before it.
        let isCut = runs.reduce(0) { $0 + $1.range.count } < range.count
        for index in runs.indices where isCut && !runs[index].isRightToLeft && owner(runs[index]) === text {
            let start = runs[index].range.lowerBound
            runs[index].range = start ..< (runs.map(\.range.lowerBound).filter { $0 > start }.min() ?? range.upperBound)
        }
        // Ruby is only beside the whole of its text, or in a line that was cut its start.
        for piece in text.rubies.keys where range.lowerBound <= text.range(piece).lowerBound && text.range(piece).upperBound <= range.upperBound {
            guard let ruby = text.pieces[piece].ruby, let room = text.rubies[piece]?.room else { continue }
            let own = runs.indices.filter { runs[$0].piece == piece && !runs[$0].isToken }
            guard let first = own.first, let last = own.last, own.contains(where: { runs[$0].range.lowerBound == text.range(piece).lowerBound }), let glyph = runs[first].glyphs.first else { continue }
            let metrics = own.reduce(into: TextMetrics()) { $0.cover(runs[$1].metrics) }
            let whole = own.reduce(0) { $0 + runs[$1].range.count } == text.range(piece).count
            let width = whole ? own.reduce(0) { sum, run in sum + runs[run].width(runs[run].glyphs.indices) } : text.rubies[piece].map { $0.width + room.width(characters: $0.characters) } ?? 0
            let placed = ruby.placed(from: glyph.position.x - glyph.offset.x, width: width, room, metrics, isVertical: runs[first].isVertical)
            for index in own { runs[index].setRuby(placed, room, isFirst: index == first, isLast: index == last) }
        }
        self.runs = runs
        func owner(_ run: TextRun) -> AttributedText { run.isToken ? token ?? text : text }
    }

    /// How many glyphs it has.
    public var glyphCount: Int { runs.reduce(0) { $0 + $1.glyphs.count } }
    /// Its width, with the spaces at its end.
    public var width: Double { line.width }
    /// Whether its paragraph runs right to left.
    public var isRightToLeft: Bool { line.isRightToLeft }

    /// How much of its width is after what shows.
    public var trailingWhitespaceWidth: Double {
        // QUIRK: the tracking after the last character that shows counts too, but not kerning. Observed on macOS 27.0.1;
        // TextLineTests.trackingAtTheEnd pins it.
        let units = text.typesetter.text.units
        guard line.trailingWhitespaceWidth < line.width, let last = range.last(where: { !Self.isSpace(units[$0]) }) else { return line.trailingWhitespaceWidth }
        return line.trailingWhitespaceWidth + (text.attributes(at: last)?.tracking ?? 0)
    }

    private static func isSpace(_ unit: UInt16) -> Bool { Unicode.Scalar(unit)?.properties.isWhitespace ?? false }

    /// The most its runs go above and below its baseline, with how far theirs are from it; nothing for an empty line.
    public var metrics: TextMetrics { styled ?? metrics(isMoved: true, isSpaced: false) }

    /// How tall it is among other lines.
    var spacedMetrics: TextMetrics { metrics(isMoved: true, isSpaced: true) }

    private func metrics(isMoved: Bool, isSpaced: Bool) -> TextMetrics {
        runs.reduce(into: TextMetrics()) { all, run in
            let offset = isMoved ? run.baselineOffset : 0
            all.cover(TextMetrics(ascent: run.metrics.ascent + (isSpaced ? run.addedAscent : 0) + offset, descent: run.metrics.descent - offset, leading: run.metrics.leading))
        }
    }

    // MARK: Bounds

    /// Which bounds of a line are asked for.
    public struct BoundsOptions: OptionSet, Sendable {
        public let rawValue: UInt
        /// Options by their bits.
        public init(rawValue: UInt) { self.rawValue = rawValue }
        /// Without the room fonts ask for after it.
        public static let withoutLeading = BoundsOptions(rawValue: 1)
        /// Without punctuation at its ends that may be outside a column.
        public static let hangingPunctuation = BoundsOptions(rawValue: 4)
        /// What its glyphs cover.
        public static let glyphs = BoundsOptions(rawValue: 8)
        /// Without the spaces at its end.
        public static let optical = BoundsOptions(rawValue: 16)
    }

    /// The room it takes, or what its glyphs cover.
    public func bounds(_ options: BoundsOptions = []) -> GlyphBounds? {
        if options.contains(.glyphs) { return glyphBounds }
        guard !runs.isEmpty else { return nil }
        // QUIRK: these don't have the room of ruby below the text, nor then the added height of old fonts. Observed on macOS 27.0.1 with seven fonts; checkRubyLayout
        // pins it.
        let below = runs.map(\.rubyDescent).max() ?? 0
        var metrics = metrics(isMoved: false, isSpaced: below == 0), left = line.isRightToLeft ? -line.trailingWhitespaceWidth : 0, right = left + width
        metrics.descent -= below
        if options.contains(.withoutLeading) { metrics.leading = 0 }
        if options.contains(.optical) || options.contains(.hangingPunctuation) {
            if line.isRightToLeft { left += trailingWhitespaceWidth } else { right -= trailingWhitespaceWidth }
        }
        if options.contains(.hangingPunctuation) {
            let units = text.typesetter.text.units
            var shown = Array(range)
            while let last = shown.last, Self.isSpace(units[last]) { shown.removeLast() }
            // QUIRK: every one of these at an end is left out, which ones no documentation says. Observed on macOS 27.0.1 with a line that
            // starts and ends with each mark of ASCII and 28 others; TextLineTests.hangingPunctuation pins it.
            let first = shown.prefix { "\"'\u{AB}\u{BB}\u{2018}\u{2019}\u{201A}\u{201B}\u{201C}\u{201E}\u{2039}\u{203A}".utf16.contains(units[$0]) }
            let last = Set(shown.reversed().prefix { "\"',-.\u{AB}\u{BB}\u{2010}\u{2018}\u{2019}\u{201C}\u{201D}\u{2039}\u{203A}".utf16.contains(units[$0]) })
            let hidden = (width(of: Set(first)), width(of: last.subtracting(first)))
            if line.isRightToLeft { (left, right) = (left + hidden.1, right - hidden.0) } else { (left, right) = (left + hidden.0, right - hidden.1) }
        }
        return GlyphBounds(left: left, bottom: -metrics.descent - metrics.leading, right: max(left, right), top: metrics.ascent)
    }

    private func width(of characters: Set<Int>) -> Double {
        guard !characters.isEmpty else { return 0 }
        return runs.reduce(0) { sum, run in sum + run.glyphs.reduce(0) { $0 + (characters.contains($1.stringIndex) ? $1.advance : 0) } }
    }

    /// What its glyphs cover; nil if they show nothing.
    public var glyphBounds: GlyphBounds? {
        runs.compactMap { $0.bounds() }.reduce(nil) { $0?.union($1) ?? $1 }
    }

    // MARK: Carets

    /// Where a caret before a character goes: for text the way the line runs, and for text the other way.
    public func caret(at index: Int) -> (primary: Double, secondary: Double) {
        let caret = line.caret(at: index), kerning = kerning[caret.index] ?? 0
        return (caret.primary + kerning, caret.secondary + kerning)
    }

    /// How far carets are from where the line has them.
    private var kerning: [Int: Double] {
        // QUIRK: a caret is in the middle of the kerning between two letters. Observed on macOS 27.0.1 with pairs of two
        // fonts; TextLineTests.caretsInKerning pins it. The line has it there if all the kerning is in the first letter's
        // advance, but a shaper may split it between the two: then half of the second's part is too little there, and
        // too much after the second.
        var kerning: [Int: Double] = [:]
        for run in runs where !run.isRightToLeft && !run.isToken {
            for (previous, glyph) in zip(run.glyphs, run.glyphs.dropFirst()) where previous.kerning + glyph.kerning != 0 {
                kerning[glyph.stringIndex] = (previous.kerning + glyph.kerning) / 2
            }
        }
        // The line has the room before text with ruby after it, and a caret is in the middle of that, too.
        for (place, run) in runs.enumerated() where run.leading != 0 {
            let piece = runs[place...].prefix { $0.piece == run.piece && !$0.isToken }
            for glyph in piece.flatMap(\.glyphs).dropFirst() { kerning[glyph.stringIndex, default: 0] += run.leading }
            if place > 0 { kerning[run.range.lowerBound, default: 0] += run.leading / 2 }
            // At the line's end it is after all of it.
            if let end = piece.last?.range.upperBound { kerning[end, default: 0] += place + piece.count < runs.count ? run.leading / 2 : run.leading }
        }
        // A font's own tracking isn't kerning, though the line was given it as that: carets are after all of it.
        let shown = runs.filter { !$0.isToken }.flatMap { run in
            run.glyphs.indices.map { place -> (glyph: TextRun.Glyph, left: Int, right: Int) in
                // The carets at the glyph's sides are before a character and after it, which is before the next.
                let own = run.glyphs[place].stringIndex, after = run.isRightToLeft ? place - 1 : place + 1
                let next = run.glyphs.indices.contains(after) ? run.glyphs[after].stringIndex : run.range.upperBound
                return (run.glyphs[place], run.isRightToLeft ? next : own, run.isRightToLeft ? own : next)
            }
        }
        for (place, item) in shown.enumerated() where item.glyph.tracking != 0 {
            guard place + 1 < shown.count else {
                kerning[item.right, default: 0] += item.glyph.tracking
                continue
            }
            let next = shown[place + 1]
            // The line leaves a letter with marks as it is.
            if next.glyph.advance == 0, next.glyph.stringIndex >= 0, isMark(next.glyph.stringIndex) { continue }
            for index in Set([item.right, next.left]) { kerning[index, default: 0] += item.glyph.tracking / 2 }
        }
        return kerning
    }

    private func isMark(_ index: Int) -> Bool {
        let units = text.typesetter.text.units
        return Unicode.Scalar(units[index]).map { [.nonspacingMark, .enclosingMark].contains($0.properties.generalCategory) } ?? false
    }

    /// The place in the text nearest to a place in the line; nil for an empty line.
    public func index(at x: Double) -> Int? { line.runs.isEmpty ? nil : line.index(at: x) }

    /// Calls for both sides of each character, from left to right, until told to stop with true.
    public func forEachCaret(_ body: (_ x: Double, _ index: Int, _ isLeading: Bool) -> Bool) {
        let kerning = kerning
        for edge in line.caretEdges where body(edge.x + (kerning[edge.isLeading ? edge.index : edge.index + 1] ?? 0), edge.index, edge.isLeading) { return }
    }

    /// How far from a column's left side it starts, to be as far to the right as a factor from 0 to 1 says.
    public func penOffset(factor: Double, width: Double) -> Double { (width - (self.width - trailingWhitespaceWidth)) * min(max(factor, 0), 1) }

    // MARK: Changing

    /// The line with what doesn't fit a width left out at its start 0, its end 1 or its middle 2, and a token in place of that;
    /// itself if it fits, and nil if the token doesn't.
    public func truncated(width: Double, at place: UInt32, token: TextLine?) -> TextLine? {
        if self.width <= width || line.runs.contains(where: \.isToken) { return self }
        let truncation: Typesetter.Truncation = place == 0 ? .start : place == 2 ? .middle : .end
        return text.typesetter.truncatedLine(range, width: width, at: truncation, token: token?.line, offset: offset).map {
            TextLine(text: text, range: range, offset: offset, line: $0, token: token?.text)
        }
    }

    /// The line made as wide as a factor from 0 to 1 says of what it lacks. One that was cut stays as it is.
    public func justified(factor: Double, width: Double) -> TextLine {
        guard !line.runs.contains(where: \.isToken) else { return self }
        return TextLine(text: text, range: range, offset: offset, line: text.typesetter.justifiedLine(range, width: width, factor: factor, offset: offset))
    }
}

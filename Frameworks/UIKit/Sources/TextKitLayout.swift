import Foundation
import CoreText
import UIKitPrivate

// Making a layout manager's layout: lines broken by Core Text's typesetter
// at the width left in the container after the padding and the indents, one
// under the other, and the paragraphs in text blocks and tables where
// UIKitPrivate's TextBlockLayout puts them. The heights and places are those
// the system's layout manager gave on Mac Catalyst 27.0, pinned by
// TextKitTests and TextBlockLayoutTests.

/// Where a character is on its line, from the line's origin, and whether it is in text that runs right to left.
struct TextCharacterPlace {
    var left, right: CGFloat
    var rightToLeft = false
}

/// One line of the layout.
struct TextFragment {
    var range: NSRange
    var container: Int
    /// The line's rectangle, with the spacing over and under it, and the part its text uses, with the spacing under it.
    var rect: CGRect
    var used: CGRect
    /// Where the line's own origin is in its rectangle: the left end of its characters, on the baseline.
    var origin: CGPoint
    var line: CTLine
    /// The height without any spacing.
    var height: CGFloat
    var ascent: CGFloat
    var descent: CGFloat
    /// Where the white space at the end of the line starts, a break included.
    var inkEnd = 0
    /// The number of units at the end of the range that are a line break.
    var breakLength: Int
    /// How far from its start the line's tab stops are measured.
    var tabOffset: CGFloat = 0
    /// Whether it is a strip left empty at the end of a container, its text not drawn.
    var isEmptyStrip = false
    /// Whether the line ends inside a word, with a hyphen drawn after it that is no glyph of the text.
    var hyphenated = false
    /// The width the line is cut to with an ellipsis, and the end the ellipsis goes to.
    var truncation: (width: CGFloat, kind: CTLineTruncationType)?
    /// The width the words of the line are spread over.
    var justifiedWidth: CGFloat?
    /// The width of the line as it is cut.
    var cutWidth: CGFloat = 0
    /// Whether the paragraph runs right to left.
    var rightToLeft = false
    /// Where the room between the indents ends, from the line's origin. The white space at the end of the line stops there.
    var limit: CGFloat = .infinity
    /// The place of each character, for a line of a paragraph that runs right to left, one with text that does, or one that is cut.
    var ends: [Int: TextCharacterPlace]?

    /// The whole line's left and right ends, from its origin.
    private static func edges(of ends: [Int: TextCharacterPlace]) -> (left: CGFloat, right: CGFloat) {
        (ends.values.map(\.left).min() ?? 0, ends.values.map(\.right).max() ?? 0)
    }

    /// Whether some of its text runs right to left. A paragraph that runs that way may hold lines of letters alone, which do not.
    var hasRightToLeftText: Bool { ends?.values.contains(where: \.rightToLeft) ?? false }

    /// The left and right ends of a character in its container.
    func ends(of index: Int) -> (left: CGFloat, right: CGFloat) {
        let base = rect.minX + origin.x
        if let ends {
            if let found = ends[index] { return (base + found.left, base + found.right) }
            // The break ends the line on the side the paragraph runs to, or on the right of letters alone.
            let edges = TextFragment.edges(of: ends)
            let end = truncation != nil ? rightToLeft ? 0 : cutWidth : rightToLeft && hasRightToLeftText ? edges.left : edges.right
            return (base + end, base + end)
        }
        let end = NSMaxRange(range) - breakLength
        let left = CTLineGetOffsetForStringIndex(line, min(index, end), nil), right = CTLineGetOffsetForStringIndex(line, min(index + 1, end), nil)
        guard index >= inkEnd else { return (base + left, base + right) }
        return (base + min(left, limit), base + min(right, limit))
    }

    /// Where the insertion point before a character stands in its container.
    /// QUIRK: before a character that runs the paragraph's way, or follows one that runs its own way, it stands where that
    /// character begins, and before any other where the one before it ends. A line begins on the side its paragraph does. After
    /// its last character the insertion point is on the paragraph's other side, and in TextKit 2 where that character ends.
    /// TextKit 1 takes a line of letters alone in a paragraph that runs right to left as one that runs left to right.
    /// Observed with `caretRect(for:)` on Mac Catalyst 27.0, pinned by runTurnedLineTests.
    func insertionPoint(before index: Int, asTextKit2: Bool) -> CGFloat {
        guard let ends, truncation == nil else { return ends(of: index).left }
        let base = rect.minX + origin.x, edges = TextFragment.edges(of: ends)
        let turned = rightToLeft && (asTextKit2 || hasRightToLeftText)
        func beginning(_ place: TextCharacterPlace) -> CGFloat { base + (place.rightToLeft ? place.right : place.left) }
        func ending(_ place: TextCharacterPlace) -> CGFloat { base + (place.rightToLeft ? place.left : place.right) }
        guard index > range.location, let previous = ends[index - 1] else { return base + (turned ? edges.right : edges.left) }
        guard index < NSMaxRange(range) - breakLength, let here = ends[index] else {
            return asTextKit2 ? ending(previous) : base + (turned ? edges.left : edges.right)
        }
        // Inside of a glyph that is more than one character, Core Text says where one ends.
        if here.left == previous.left, here.right == previous.right { return base + CTLineGetOffsetForStringIndex(line, index, nil) }
        return here.rightToLeft == turned || here.rightToLeft == previous.rightToLeft ? beginning(here) : ending(previous)
    }

    /// The other place of the insertion point before a character next to one that runs the other way, nil elsewhere.
    func otherInsertionPoint(before index: Int) -> CGFloat? {
        guard let ends, truncation == nil, index < NSMaxRange(range) - breakLength, let here = ends[index] else { return nil }
        let turned = rightToLeft && hasRightToLeftText, base = rect.minX + origin.x
        guard (index > range.location ? ends[index - 1]?.rightToLeft ?? turned : turned) != here.rightToLeft else { return nil }
        let beginning = base + (here.rightToLeft ? here.right : here.left)
        guard insertionPoint(before: index, asTextKit2: false) == beginning else { return beginning }
        guard index > range.location, let previous = ends[index - 1] else { return nil }
        return base + (previous.rightToLeft ? previous.left : previous.right)
    }

    /// The left and right ends of some of its characters.
    func span(of part: NSRange) -> (left: CGFloat, right: CGFloat) {
        guard ends != nil else { return (ends(of: part.location).left, part.length > 0 ? ends(of: NSMaxRange(part) - 1).right : ends(of: part.location).left) }
        var left = CGFloat.infinity, right = -CGFloat.infinity
        for index in part.location..<max(NSMaxRange(part), part.location + 1) {
            let one = ends(of: index)
            (left, right) = (min(left, one.left), max(right, one.right))
        }
        return (left, right)
    }

    /// The parts of the line some of its characters cover, from left to right: several where they are of text that runs
    /// both ways, one next to the other in the text and apart on the line.
    func spans(of part: NSRange) -> [(left: CGFloat, right: CGFloat)] {
        guard part.length > 0 else { return [] }
        guard ends != nil, hasRightToLeftText else { return [span(of: part)] }
        return TextFragment.joined((part.location..<NSMaxRange(part)).map { let one = ends(of: $0); return (one.left, one.right) })
    }

    /// Spans from left to right, those that touch made one, without the empty ones.
    static func joined(_ spans: [(left: CGFloat, right: CGFloat)]) -> [(left: CGFloat, right: CGFloat)] {
        spans.filter { $0.right > $0.left }.sorted { $0.left < $1.left }.reduce(into: []) { made, span in
            guard let last = made.last, span.left <= last.right + 0.05 else { return made.append(span) }
            made[made.count - 1].right = max(last.right, span.right)
        }
    }

    /// The places of the characters of a line whose paragraph or some of whose text runs right to left, nil for any other.
    static func characterEnds(of line: CTLine, rightToLeft: Bool) -> [Int: TextCharacterPlace]? {
        let runs = CTLineGetGlyphRuns(line) as! [CTRun]
        guard rightToLeft || runs.contains(where: { CTRunGetStatus($0).contains(.rightToLeft) }) else { return nil }
        var made: [Int: TextCharacterPlace] = [:]
        for run in runs {
            let turned = CTRunGetStatus(run).contains(.rightToLeft)
            let count = CTRunGetGlyphCount(run)
            guard count > 0 else { continue }
            let all = CFRange(location: 0, length: 0), span = CTRunGetStringRange(run)
            var indices = [CFIndex](repeating: 0, count: count), places = [CGPoint](repeating: .zero, count: count), widths = [CGSize](repeating: .zero, count: count)
            CTRunGetStringIndices(run, all, &indices)
            CTRunGetPositions(run, all, &places)
            CTRunGetAdvances(run, all, &widths)
            for glyph in 0..<count {
                let (left, right) = (places[glyph].x, places[glyph].x + widths[glyph].width)
                let known = made[indices[glyph]]
                made[indices[glyph]] = TextCharacterPlace(left: min(known?.left ?? left, left), right: max(known?.right ?? right, right), rightToLeft: turned)
            }
            // A character that is no glyph's first is where the glyph it is part of is.
            var last: TextCharacterPlace?
            for index in span.location..<(span.location + span.length) {
                if let known = made[index] { last = known } else if let last { made[index] = last }
            }
        }
        return made
    }

    /// Whether a character is in a run that goes right to left.
    func runsRightToLeft(at index: Int) -> Bool {
        (CTLineGetGlyphRuns(line) as! [CTRun]).contains { run in
            let span = CTRunGetStringRange(run)
            return CTRunGetStatus(run).contains(.rightToLeft) && index >= span.location && index < span.location + span.length
        }
    }

    /// A run's glyphs with their places, their widths and the characters they start at.
    private static func glyphs(of line: CTLine) -> [(glyph: CGGlyph, x: CGFloat, width: CGFloat, index: Int)] {
        (CTLineGetGlyphRuns(line) as! [CTRun]).flatMap { run -> [(glyph: CGGlyph, x: CGFloat, width: CGFloat, index: Int)] in
            let count = CTRunGetGlyphCount(run), all = CFRange(location: 0, length: 0)
            guard count > 0 else { return [] }
            var glyphs = [CGGlyph](repeating: 0, count: count), places = [CGPoint](repeating: .zero, count: count)
            var widths = [CGSize](repeating: .zero, count: count), indices = [CFIndex](repeating: 0, count: count)
            CTRunGetGlyphs(run, all, &glyphs)
            CTRunGetPositions(run, all, &places)
            CTRunGetAdvances(run, all, &widths)
            CTRunGetStringIndices(run, all, &indices)
            return glyphs.indices.map { (glyphs[$0], places[$0].x, widths[$0].width, indices[$0]) }
        }
    }

    /// The ends of the characters of a line that is shown cut.
    /// QUIRK: the first character left out is where the ellipsis is; the others are at the end of the line, where that is
    /// what is cut, and else at the ellipsis. Observed with `location(forGlyphAt:)` on Mac Catalyst 27.0, pinned by
    /// runTextBlockLayoutTests.
    static func characterEnds(of whole: CTLine, shownAs cut: CTLine, ellipsis: CTLine, in range: NSRange, cutsEnd: Bool) -> [Int: TextCharacterPlace] {
        let all = glyphs(of: whole), shown = glyphs(of: cut)
        guard let mark = glyphs(of: ellipsis).first?.glyph, let place = shown.firstIndex(where: { $0.glyph == mark }), shown.count <= all.count else { return [:] }
        var made: [Int: TextCharacterPlace] = [:]
        for (at, glyph) in shown.enumerated() where at != place {
            made[all[at < place ? at : all.count - shown.count + at].index] = TextCharacterPlace(left: glyph.x, right: glyph.x + glyph.width)
        }
        let end = CGFloat(CTLineGetTypographicBounds(cut, nil, nil, nil)), dots = shown[place]
        var isFirst = true
        for index in range.location..<NSMaxRange(range) where made[index] == nil {
            made[index] = isFirst ? TextCharacterPlace(left: dots.x, right: dots.x + dots.width)
                : cutsEnd ? TextCharacterPlace(left: end, right: end) : TextCharacterPlace(left: dots.x, right: dots.x)
            isFirst = false
        }
        return made
    }

    /// The line as it is drawn, from the whole text prepared for Core Text and its typesetter.
    func drawn(from text: NSAttributedString, _ typesetter: CTTypesetter) -> CTLine {
        let count = range.length - breakLength
        if hyphenated {
            let ended = NSMutableAttributedString(attributedString: text.attributedSubstring(from: NSRange(location: range.location, length: count)))
            ended.append(NSAttributedString(string: "-", attributes: ended.attributes(at: count - 1, effectiveRange: nil)))
            return CTLineCreateWithAttributedString(ended)
        }
        let whole = CTTypesetterCreateLineWithOffset(typesetter, CFRange(location: range.location, length: count), Double(tabOffset))
        if let truncation { return TextFragment.cut(whole, to: truncation.width, truncation.kind, like: text, at: range.location) }
        if let justifiedWidth, let spread = CTLineCreateJustifiedLine(whole, 1, Double(justifiedWidth)) { return spread }
        return whole
    }

    /// A line cut to a width, with an ellipsis that looks like a character of the text.
    static func cut(_ line: CTLine, to width: CGFloat, _ kind: CTLineTruncationType, like text: NSAttributedString, at index: Int) -> CTLine {
        CTLineCreateTruncatedLine(line, Double(width), kind, ellipsis(like: text, at: index)) ?? line
    }

    static func ellipsis(like text: NSAttributedString, at index: Int) -> CTLine {
        CTLineCreateWithAttributedString(NSAttributedString(string: "\u{2026}", attributes: text.attributes(at: index, effectiveRange: nil)))
    }
}

/// The empty line after a line break that ends the text.
struct TextExtraLine {
    var container: Int
    var rect: CGRect
    var used: CGRect
    /// The line the insertion point of a TextKit 2 text view is on.
    var insertionLine: CGRect
}

/// The layout of a whole text.
final class TextLayoutResult {
    var fragments: [TextFragment] = []
    /// Whether the lines are in the order of their characters, which is known once all are made.
    var isInOrder = false
    var extra: TextExtraLine?
    var complete = true
    var laidOut = 0
    /// How far under the top of the empty line after the last break its baseline is.
    var extraBaseline: CGFloat = 0
    /// The rooms of the attachments.
    var attachments = TextAttachmentPlaces()
    /// The control characters that do not do what Core Text has them do.
    var controls = TextControls("", asking: nil)

    /// Text prepared for Core Text, with the rooms of its attachments and its control characters as the delegate wants them.
    func standing(in text: NSAttributedString) -> NSAttributedString { controls.standing(in: attachments.making(roomIn: text)) }
    /// The blocks of the text and where they are.
    var blocks: [NSTextBlock] = []
    var tables: [NSTextTable] = []
    var frames: [(frame: TextBlockFrame, characters: NSRange)] = []

    /// The line a character is on.
    func fragment(at index: Int) -> TextFragment? {
        guard isInOrder else { return fragments.first { NSLocationInRange(index, $0.range) } }
        var (low, high) = (0, fragments.count)
        while low < high {
            let middle = (low + high) / 2
            if NSMaxRange(fragments[middle].range) <= index { low = middle + 1 } else { high = middle }
        }
        return low < fragments.count && NSLocationInRange(index, fragments[low].range) ? fragments[low] : nil
    }

    /// The room of the block or the table a container's text starts with, and of the one it ends with.
    func outerFrames(in container: Int) -> CGRect {
        let mine = fragments.filter { $0.container == container }
        guard !frames.isEmpty, let first = mine.first?.range.location, let last = mine.last.map({ NSMaxRange($0.range) - 1 }) else { return .null }
        let outer = Set(frames.filter { $0.frame.depth == 0 && $0.frame.page == container && (NSLocationInRange(first, $0.characters) || NSLocationInRange(last, $0.characters)) }
            .map(\.characters))
        return frames.filter { frame in frame.frame.page == container && outer.contains { NSLocationInRange(frame.characters.location, $0) } }
            .reduce(CGRect.null) { $0.union(CGRect($1.frame.bounds)) }
    }

    /// Draws the backgrounds and the borders of the blocks some of the text is in, the outer ones first.
    func drawBlocks(in range: NSRange, of text: NSString, at origin: CGPoint, _ context: CGContext) {
        for (frame, characters) in frames where NSIntersectionRange(characters, range).length > 0 {
            let block: NSTextBlock
            switch frame.owner {
            case .table(let id): block = tables[id]
            case .block(let id):
                block = blocks[id]
                if let cell = block as? NSTextTableBlock, cell.table.hidesEmptyCells,
                   text.substring(with: characters).allSatisfy(\.isNewline) { continue }
            }
            func fill(_ rect: TextBlockRect, _ color: UIColor?) {
                guard let color, rect.width > 0, rect.height > 0 else { return }
                context.setFillColor(color.cgColor)
                context.fill(CGRect(rect).offsetBy(dx: origin.x, dy: origin.y))
            }
            fill(frame.bounds, block.backgroundColor)
            let strips = frame.borderStrips
            fill(strips.top, block.borderColor(ofEdge: .minYEdge))
            fill(strips.bottom, block.borderColor(ofEdge: .maxYEdge))
            fill(strips.left, block.borderColor(ofEdge: .minXEdge))
            fill(strips.right, block.borderColor(ofEdge: .maxXEdge))
        }
    }
}

extension CGRect {
    fileprivate init(_ rect: TextBlockRect) { self.init(x: rect.x, y: rect.y, width: rect.width, height: rect.height) }
}

/// The line sizes of a part of a text, as the layout manager measures its fonts.
struct TextLineRoom {
    var height, baseline, ascent, descent: CGFloat
    /// How much of the height is the leading of its fonts.
    var leading: CGFloat = 0
}

/// What a layout manager's delegate says of the lines while they are laid out. Each method answers nil where the delegate has
/// none of its own, and what it answers stands in place of what the paragraph style has.
struct TextLayoutHooks {
    private let manager: NSLayoutManager
    private let delegate: NSLayoutManagerDelegate?

    init(_ manager: NSLayoutManager) {
        self.manager = manager
        delegate = manager.delegate
    }

    func lineSpacing(after index: Int, _ rect: CGRect) -> CGFloat? {
        delegate?.layoutManager?(manager, lineSpacingAfterGlyphAt: UInt(index), withProposedLineFragmentRect: rect)
    }

    func paragraphSpacing(before index: Int, _ rect: CGRect) -> CGFloat? {
        delegate?.layoutManager?(manager, paragraphSpacingBeforeGlyphAt: UInt(index), withProposedLineFragmentRect: rect)
    }

    func paragraphSpacing(after index: Int, _ rect: CGRect) -> CGFloat? {
        delegate?.layoutManager?(manager, paragraphSpacingAfterGlyphAt: UInt(index), withProposedLineFragmentRect: rect)
    }

    /// What the delegate has control characters do, nil where it has no say.
    var controlAction: ((Int, NSLayoutManager.ControlCharacterAction) -> NSLayoutManager.ControlCharacterAction?)? {
        guard let delegate, delegate.responds(to: #selector(NSLayoutManagerDelegate.layoutManager(_:shouldUse:forControlCharacterAt:))) else { return nil }
        return { [manager] in delegate.layoutManager?(manager, shouldUse: $1, forControlCharacterAt: UInt($0)) }
    }

    /// The width the delegate gives a control character at a point of a line.
    /// QUIRK: only the width of the rectangle it answers counts, not its height nor its place, and the point leaves out the
    /// container's padding; observed on Mac Catalyst 27.0, pinned by runControlCharacterTests.
    func width(ofControl index: Int, in container: NSTextContainer, line: CGRect, at point: CGPoint) -> CGFloat {
        delegate?.layoutManager?(manager, boundingBoxForControlGlyphAt: UInt(index), for: container, proposedLineFragment: line, glyphPosition: point, characterIndex: UInt(index)).width ?? 0
    }

    func breaksByWord(before index: Int) -> Bool { delegate?.layoutManager?(manager, shouldBreakLineByWordBeforeCharacterAt: UInt(index)) ?? true }

    func hyphenates(before index: Int) -> Bool { delegate?.layoutManager?(manager, shouldBreakLineByHyphenatingBeforeCharacterAt: UInt(index)) ?? true }

    /// Has the delegate change a line's rectangles and its baseline.
    /// QUIRK: what it changes counts even when it answers no; observed on Mac Catalyst 27.0, pinned by runLayoutDelegateTests.
    func set(_ fragment: inout TextFragment, in container: NSTextContainer) {
        guard let delegate, delegate.responds(to: #selector(NSLayoutManagerDelegate.layoutManager(_:shouldSetLineFragmentRect:lineFragmentUsedRect:baselineOffset:in:forGlyphRange:))) else { return }
        var baseline = fragment.origin.y
        _ = delegate.layoutManager?(manager, shouldSetLineFragmentRect: &fragment.rect, lineFragmentUsedRect: &fragment.used, baselineOffset: &baseline, in: container, forGlyphRange: fragment.range)
        fragment.origin.y = baseline
    }
}

/// One making of a layout.
final class TextLayoutPass {
    private struct Paragraph {
        var range: NSRange
        /// The end without the line break.
        var contentsEnd: Int
        var style: NSParagraphStyle
        var rightToLeft: Bool
    }

    private let storage: NSTextStorage
    private let text: NSString
    /// The text prepared for Core Text, without the rooms that are asked for as the lines are laid.
    private let base: NSAttributedString
    private var prepared: NSAttributedString
    private var typesetter: CTTypesetter
    /// The text with no room for any of its tabs, for the lines a tab without a stop is alone on; made for the first of them.
    private var tabless: CTTypesetter?
    /// The text whose unbroken lines have no stops past their ends; made when such a line with a tab there is laid.
    private var cutTabs: CTTypesetter?
    private let containers: [NSTextContainer]
    private let hyphenation: (all: Bool, factor: Float)
    /// Whether the layout is TextKit 2's: a natural alignment goes by the way each paragraph's text runs, and the line spacing is
    /// over a line and not under it.
    /// QUIRK: observed with `NSTextLayoutManager` and with `caretRect(for:)` of a text view on Mac Catalyst 27.0, pinned by
    /// runTextKit2PlacementTests.
    private let isTextKit2: Bool
    private let hooks: TextLayoutHooks
    private let measure: (NSRange) -> TextLineRoom
    private let result: TextLayoutResult
    private var paragraphs: [Paragraph] = []
    /// What finds the hyphens in the text as it is prepared now; made again when the width of a control character changes.
    private lazy var hyphenator = TextHyphenator(prepared, typesetter: typesetter)
    /// The container text goes to now, the point under the lines in it, and their number.
    private var index = 0
    private var y: CGFloat = 0
    private var linesHere = 0
    /// Whether the empty line after the last break is as high as the last letter's.
    private let goesByLastLetter: Bool
    /// Whether the paragraphs that run right to left hold nothing that does, by where they start, for those that were looked at.
    private var letterParagraphs: [Int: Bool] = [:]
    /// The first fragment of the paragraphs in blocks being laid out.
    private var blockStart = 0

    init(storage: NSTextStorage, containers: [NSTextContainer], result: TextLayoutResult, hyphenation: (all: Bool, factor: Float), isTextKit2: Bool, goesByLastLetter: Bool, hooks: TextLayoutHooks,
         prepared standing: NSAttributedString, measure: @escaping (NSRange) -> TextLineRoom) {
        self.storage = storage
        self.containers = containers
        self.result = result
        self.hyphenation = hyphenation
        self.isTextKit2 = isTextKit2
        self.goesByLastLetter = goesByLastLetter
        self.hooks = hooks
        self.measure = measure
        // TextKit 2 was not seen to ask, and has no next container for a form feed to go to.
        result.controls = isTextKit2 ? TextControls("", asking: nil) : TextControls(storage.string as NSString, asking: hooks.controlAction)
        base = result.attachments.making(roomIn: standing)
        prepared = result.controls.standing(in: base)
        text = prepared.string as NSString
        typesetter = CTTypesetterCreateWithAttributedString(prepared)
        var location = 0
        while location < text.length {
            var end = 0, contentsEnd = 0
            text.getParagraphStart(nil, end: &end, contentsEnd: &contentsEnd, for: NSRange(location: location, length: 0))
            let style = storage.attribute(.paragraphStyle, at: location, effectiveRange: nil) as? NSParagraphStyle ?? NSParagraphStyle.default
            let range = NSRange(location: location, length: end - location)
            let rightToLeft = style.baseWritingDirection == .rightToLeft
                || style.baseWritingDirection != .leftToRight && ParagraphDirection.isRightToLeft(text.substring(with: range).unicodeScalars)
            paragraphs.append(Paragraph(range: range, contentsEnd: contentsEnd, style: style, rightToLeft: rightToLeft))
            location = end
        }
    }

    /// Lays out the text.
    func run() {
        var at = 0
        while at < paragraphs.count {
            if paragraphs[at].style.textBlocks.isEmpty {
                guard layLines(of: at) else { result.complete = false; break }
                at += 1
            } else {
                var end = at + 1
                while end < paragraphs.count, !paragraphs[end].style.textBlocks.isEmpty { end += 1 }
                guard layBlocks(at..<end) else { result.complete = false; break }
                at = end
            }
        }
        result.laidOut = result.fragments.last.map { NSMaxRange($0.range) } ?? 0
        if result.complete { addExtraLine() }
    }

    private func nextContainer() -> Bool {
        index += 1
        (y, linesHere) = (0, 0)
        return index < containers.count
    }

    /// The line after a break that ends the text.
    private func addExtraLine() {
        guard index < containers.count else { return }
        let endsInBreak = text.length == 0 || TextNavigation.kind(of: text.character(at: text.length - 1)) == .newline
        if endsInBreak {
            let style = paragraphs.last?.style
            // QUIRK: the empty line has the spacing over it that its paragraph asks for, and none under it; observed on Mac
            // Catalyst 27.0, pinned by runTextBlockLayoutTests.
            // QUIRK: in a vertical layout it is as tall as in horizontal text; observed on Mac Catalyst 27.0, pinned by runVerticalTextTests.
            // QUIRK: it goes by the font and the offset of the break alone, with the heights its paragraph asks for: 24 points after a letter of
            // 40 points and a break of 20. Under a TextKit 2 layout manager it goes by those of the character before the break, 46 points there,
            // where the last paragraph is a plain one on one line (see PlainParagraph). Observed with `extraLineFragmentRect` and
            // `typographicBounds` for 20 texts on Mac Catalyst 27.0, pinned by runLastLineTests and runRenderingSurfaceTests.
            let range: NSRange
            if let last = paragraphs.last, goesByLastLetter, last.contentsEnd == last.range.location, containers[index].layoutOrientation == .horizontal,
               let first = result.fragments.first(where: { $0.range.location >= last.range.location }) {
                // QUIRK: under a last paragraph that is empty itself it is what a text without attributes has, 14 points under the
                // paragraph's top and 14 high, whatever the font and the style are; observed for 20 and 40 points, with heights,
                // indents and spacing, on Mac Catalyst 27.0, pinned by runRenderingSurfaceTests. A text view's is as high as its font.
                let line = (height: CGFloat(14), baseline: CGFloat(11))
                y = first.rect.minY + line.height
                result.extraBaseline = line.baseline
                return addExtraLine(height: line.height, before: 0, nil)
            }
            if let last = paragraphs.last, goesByLastLetter, last.contentsEnd > last.range.location,
               result.fragments.reversed().prefix(while: { $0.range.location >= last.range.location }).count == 1,
               PlainParagraph.holds(storage, NSRange(location: last.range.location, length: last.contentsEnd - last.range.location)) {
                range = NSRange(location: last.contentsEnd - 1, length: 1)
            } else {
                range = NSRange(location: max(text.length - 1, 0), length: min(text.length, 1))
            }
            let room = measure(range), height = self.height(room, style ?? .default)
            result.extraBaseline = room.baseline + height - room.height
            let asked = text.length == 0 ? nil : hooks.paragraphSpacing(before: text.length, CGRect(x: 0, y: y, width: containers[index].laidOutWidth, height: height))
            let before = (asked ?? (text.length == 0 ? 0 : style?.paragraphSpacingBefore ?? 0)) + (isTextKit2 && text.length > 0 ? style?.lineSpacing ?? 0 : 0)
            let limit = containers[index].size.height
            // QUIRK: where it does not fit it starts the next container, without spacing, and is left out when there is none;
            // observed on Mac Catalyst 27.0, pinned by runTextBlockLayoutTests.
            // Under a TextKit 2 layout manager it is there all the same, past the container; a vertical one leaves it out. Pinned by
            // runLimitedContainerTests.
            let isVertical = containers[index].layoutOrientation == .vertical, most = Int(containers[index].maximumNumberOfLines)
            if goesByLastLetter, isVertical, most > 0, linesHere >= most { return }
            if text.length > 0, linesHere > 0, limit > 0, !goesByLastLetter || isVertical, y + before + height > limit + 0.0001 {
                guard nextContainer() else { return }
                return addExtraLine(height: height, before: 0, style)
            }
            addExtraLine(height: height, before: before, style)
        } else {
            let rect = CGRect(x: 0, y: result.fragments.last?.rect.maxY ?? 0, width: 0, height: 0)
            result.extra = TextExtraLine(container: index, rect: rect, used: rect, insertionLine: rect)
        }
    }

    /// The empty line under a spacing.
    private func addExtraLine(height: CGFloat, before: CGFloat, _ style: NSParagraphStyle?) {
        let width = containers[index].laidOutWidth
        var used = CGRect(x: 0, y: y + before, width: 2 * containers[index].lineFragmentPadding, height: height)
        if let style, width < 1e6 {
            let place = TextLinePlacement(width: 0, ink: 0, fragment: Double(width), padding: Double(containers[index].lineFragmentPadding), indent: Double(style.firstLineHeadIndent),
                                          tailIndent: Double(style.tailIndent), flush: textKitFlush(style), rightToLeft: style.baseWritingDirection == .rightToLeft)
            used.origin.x = CGFloat(place.usedStart)
        }
        // QUIRK: the insertion point of TextKit 2 starts under the paragraph spacing, and is as much taller as the line
        // spacing where the text before is more than one paragraph; observed with `caretRect(for:)` on Mac Catalyst 27.0,
        // pinned by runTurnedLineTests.
        let over = min(isTextKit2 && text.length > 0 ? style?.lineSpacing ?? 0 : 0, before)
        let line = CGRect(x: 0, y: used.minY - over, width: width, height: height + (paragraphs.count > 1 ? over : 0))
        result.extra = TextExtraLine(container: index, rect: CGRect(x: 0, y: y, width: width, height: height + before), used: used, insertionLine: line)
    }

    /// The height a paragraph's style makes of a line's.
    /// QUIRK: the leading of its fonts is not part of what the style changes, and comes under that: a line of 20-point Hiragino
    /// Sans, 20 points and a leading of 10, is 50 points high with a multiple of 2, and 25 with a maximum of 15. Observed with
    /// `lineFragmentRect(forGlyphAt:effectiveRange:)` and text line fragments for three fonts on Mac Catalyst 27.0, pinned by
    /// runLeadingStyleTests.
    private func height(_ room: TextLineRoom, _ style: NSParagraphStyle) -> CGFloat {
        var height = room.height - room.leading
        if style.lineHeightMultiple > 0 { height *= style.lineHeightMultiple }
        if style.maximumLineHeight > 0 { height = min(height, style.maximumLineHeight) }
        return max(height, style.minimumLineHeight) + room.leading
    }

    /// Lays the lines of a paragraph that is in no block, in the next containers where one is full; false when there is none.
    ///
    /// QUIRK: what starts a container after the first has none of its style's spacing over it. The delegate's stands there, unless
    /// that spacing is what moved the line on. The first line of a container is in it even when it is taller. Observed on Mac
    /// Catalyst 27.0, pinned by runTextBlockLayoutTests and runLayoutDelegateTests.
    ///
    /// QUIRK: a line goes on to the next container where it does not fit with the line spacing and the paragraph spacing under
    /// it: two lines 11 points high with 10 points under each go in a container 42 points high, and not in one of 41.9.
    /// Observed with `lineFragmentRect(forGlyphAt:effectiveRange:)` on Mac Catalyst 27.0, pinned by runLineRoomTests.
    private func layLines(of number: Int) -> Bool {
        let paragraph = paragraphs[number]
        var from = paragraph.range.location
        /// Whether the line went to this container because it did not fit the one before with its spacing.
        var movedBySpacing = false
        repeat {
            guard index < containers.count else { return false }
            let container = containers[index], width = container.laidOutWidth
            let first = from < paragraph.contentsEnd ? from : max(NSMaxRange(paragraph.range) - 1, 0)
            let guess = height(measure(NSRange(location: first, length: 1)), paragraph.style)
            let isFirst = linesHere == 0
            // The first line of a container takes what height there is.
            func room(under before: CGFloat) -> CGRect {
                let tall = isFirst && container.size.height > 0 ? min(guess, max(container.size.height - y - before, 0)) : guess
                return fragment(CGRect(x: 0, y: y + before, width: width, height: tall), at: from, paragraph, in: container)
            }
            if !isFirst, room(under: 0).isEmpty || (container.maximumNumberOfLines > 0 && linesHere >= Int(container.maximumNumberOfLines)) {
                movedBySpacing = false
                guard nextContainer() else { return false }
                continue
            }
            let bare = CGRect(x: 0, y: y, width: width, height: guess)
            var before: CGFloat = 0
            if !isFirst || from == 0 {
                before = spacing(before: from, paragraph, bare, atStart: 0)
            } else if from == paragraph.range.location, !movedBySpacing {
                before = hooks.paragraphSpacing(before: from, bare) ?? 0
            }
            let place = room(under: before)
            if place.isEmpty {
                movedBySpacing = before > 0
                guard nextContainer() else { return false }
                continue
            }
            movedBySpacing = false
            guard let next = layLine(of: number, from: from, x: place.minX, width: place.width, before: before, inBlock: false) else {
                guard nextContainer() else { return false }
                continue
            }
            from = next
            if endsContainer(before: from), !nextContainer() { return from == text.length }
        } while from < NSMaxRange(paragraph.range)
        return true
    }

    /// Whether the line that ends before a character ends the text of its container.
    /// QUIRK: a container as high as a text view's, 1e7 points, and one without a height hold the text after a form feed on
    /// their next line; observed on Mac Catalyst 27.0, pinned by runControlCharacterTests and runEndlessContainerTests.
    private func endsContainer(before character: Int) -> Bool {
        let height = containers[index].size.height
        return height > 0 && height < 1e7 && result.controls.containerBreaks.contains(character - 1)
    }

    /// Prepares the text again after a control character was given a width. Its tabs keep their room in it, whatever became of them.
    private func remake() {
        var controls = result.controls
        (controls.collapsedTabs, controls.tabRooms, controls.cutStops) = ([], [:], [:])
        prepared = controls.standing(in: base)
        typesetter = CTTypesetterCreateWithAttributedString(prepared)
        (tabless, cutTabs) = (nil, nil)
    }

    /// The typesetter of the text with no room for any of its tabs.
    private func withoutTabs() -> CTTypesetter {
        if let tabless { return tabless }
        var controls = result.controls
        controls.collapsedTabs = Set((0..<text.length).filter { text.character(at: $0) == 0x09 })
        let made = CTTypesetterCreateWithAttributedString(controls.standing(in: base))
        tabless = made
        return made
    }

    /// Asks for the widths of the control characters that come on a line, one after the other as they are reached: what is on
    /// the line before one says where it is, and whether it is on the line at all.
    private func askWidths(from: Int, end: Int, room: CGFloat, breaks: Bool, _ line: CGRect, indent: CGFloat, tabs: CGFloat) {
        var asked = result.controls.rooms.filter { $0 >= from && $0 < end }[...]
        guard !asked.isEmpty else { return }
        func set(_ width: CGFloat?, for character: Int) {
            result.controls.widths[character] = width
            remake()
        }
        // The hyphenator measures the text as it was when it was made.
        defer { hyphenator = TextHyphenator(prepared, typesetter: typesetter) }
        for character in asked { result.controls.widths[character] = nil }
        while let character = asked.popFirst() {
            set(nil, for: character)
            if breaks, character > from, from + CTTypesetterSuggestLineBreakWithOffset(typesetter, from, Double(room), Double(tabs)) < character { return }
            let before = character > from ? CGFloat(CTLineGetTypographicBounds(CTTypesetterCreateLineWithOffset(typesetter, CFRange(location: from, length: character - from), Double(tabs)), nil, nil, nil)) : 0
            set(hooks.width(ofControl: character, in: containers[index], line: line, at: CGPoint(x: indent + before, y: line.minY)), for: character)
        }
    }

    /// The spacing over a line: a paragraph's first line has what the delegate or the style asks for, and at the start of the text what is given.
    private func spacing(before character: Int, _ paragraph: Paragraph, _ rect: CGRect, atStart: CGFloat) -> CGFloat {
        let over = isTextKit2 && character > 0 ? paragraph.style.lineSpacing : 0
        guard character == paragraph.range.location else { return over }
        return over + (hooks.paragraphSpacing(before: character, rect) ?? (character == 0 ? atStart : paragraph.style.paragraphSpacingBefore))
    }

    /// The end of a line by words, where the delegate lets it break, and between any letters where it lets it nowhere.
    private func wordBreak(from: Int, room: CGFloat, limit: Int, tabs: CGFloat) -> Int {
        let tabs = Double(tabs)
        var count = min(max(CTTypesetterSuggestLineBreakWithOffset(typesetter, from, Double(room), tabs), 1), limit)
        while count < limit, !hooks.breaksByWord(before: from + count) {
            // The word before this one: the break a room without the last letter of the line has.
            let ink = count - text.trailingSpaces(in: NSRange(location: from, length: count))
            let offset = CTLineGetOffsetForStringIndex(CTTypesetterCreateLineWithOffset(typesetter, CFRange(location: from, length: count), tabs), from + max(ink - 1, 0), nil)
            let shorter = offset > 0 ? CTTypesetterSuggestLineBreakWithOffset(typesetter, from, Double(offset), tabs) : count
            guard shorter > 0, shorter < count else { return CTTypesetterSuggestClusterBreakWithOffset(typesetter, from, Double(room), tabs) }
            count = shorter
        }
        return count
    }

    /// Whether all of a paragraph that runs right to left, its break aside, is text that runs left to right.
    private func isLetters(_ paragraph: Paragraph) -> Bool {
        if let known = letterParagraphs[paragraph.range.location] { return known }
        let line = CTTypesetterCreateLine(typesetter, CFRange(location: paragraph.range.location, length: paragraph.contentsEnd - paragraph.range.location))
        let isLetters = !(CTLineGetGlyphRuns(line) as! [CTRun]).contains { CTRunGetStatus($0).contains(.rightToLeft) }
        letterParagraphs[paragraph.range.location] = isLetters
        return isLetters
    }

    /// The tabs of a line that begins a distance after the start of its stops.
    private func lineTabs(origin: CGFloat, _ style: NSParagraphStyle) -> LineTabs {
        LineTabs(stops: TabStops(style.tabStops ?? [], interval: style.defaultTabInterval, asTextKit1: !isTextKit2), typesetter: typesetter, text: prepared.string as NSString, origin: origin)
    }

    /// The room of the tabs of a line in a paragraph that runs right to left, where one has text after it too long to end at its
    /// stop, which then takes none, up to the last such. With them, where the line ends, if it does inside the text that ends at
    /// the stop of a tab.
    /// QUIRK: in TextKit 1 the text after a tab to a left stop of the style ends at the stop there, and where it is too long follows the text
    /// before the tab at once, while Core Text starts it at the stop, as the system does with one the interval makes. What counts is
    /// the part of it on the line. Observed with `location(forGlyphAt:)` on Mac Catalyst 27.0, pinned by runOverlongTabTests and
    /// runTurnedTabTests.
    private func closedTabs(from: Int, room: CGFloat, origin: CGFloat, isWhole: Bool, _ paragraph: Paragraph) -> (rooms: [Int: CGFloat], count: Int?) {
        let style = paragraph.style, stops = lineTabs(origin: origin, style).stops, end = Double(endOfStops(paragraph, room: room, origin: origin)) + 0.0001
        let tabs = (from..<paragraph.contentsEnd).filter { (prepared.string as NSString).character(at: $0) == 0x09 }
        func width(_ typesetter: CTTypesetter, _ start: Int, _ end: Int) -> CGFloat {
            start < end ? CGFloat(CTLineGetTypographicBounds(CTTypesetterCreateLineWithOffset(typesetter, CFRange(location: start, length: end - start), start == from ? Double(origin) : 0), nil, nil, nil)) : 0
        }
        // The room of every tab so far, and of those the typesetter in use was made with.
        var rooms: [Int: CGFloat] = [:], closed: [Int: CGFloat] = [:], current = typesetter
        for (number, tab) in tabs.enumerated() {
            let before = width(current, from, tab), place = Double(origin + before)
            guard let stop = stops.next(after: place), stop <= end else { break }
            let next = number + 1 < tabs.count ? tabs[number + 1] : paragraph.contentsEnd
            let after = width(current, tab + 1, next)
            let given = (style.tabStops ?? []).first { Double($0.location) > place }
            guard given?.alignment == .left, next > tab + 1, place + Double(after) > stop + 0.0001 else {
                rooms[tab] = max(width(current, from, next) - before - after, 0)
                continue
            }
            var controls = result.controls
            controls.tabRooms.merge(rooms) { $1 }
            controls.tabRooms[tab] = 0
            let trial = CTTypesetterCreateWithAttributedString(controls.standing(in: base, toBreak: true))
            var last = next
            if !isWhole, room < 1e6 {
                let count = style.lineBreakMode == .byCharWrapping ? CTTypesetterSuggestClusterBreakWithOffset(trial, from, Double(room), Double(origin))
                    : CTTypesetterSuggestLineBreakWithOffset(trial, from, Double(room), Double(origin))
                last = min(next, from + max(count, 1))
            }
            guard last > tab + 1 else { break }
            if place + Double(width(trial, tab + 1, last)) <= stop + 0.0001 { return (closed, last - from) }
            rooms[tab] = 0
            closed = rooms
            current = trial
        }
        return (closed, nil)
    }

    /// The length of a line that ends because of a tab, and whether it is as wide as its room; nil where every tab has a stop.
    /// QUIRK: a tab with no stop in the room of its line starts the next line. Where it has none there either it is alone on
    /// that line with the spaces after it, without a width, and in TextKit 2 as wide as the room. TextKit 2 leaves one that
    /// has only white space after it at the end of a paragraph that is one line, as wide as the room too. TextKit 1 does the same
    /// in a paragraph that runs right to left. Observed with `NSLayoutManager` and `NSTextLayoutManager` on Mac Catalyst 27.0, pinned
    /// by runTabStopTests and runTurnedTabTests.
    private func endForTabs(from: Int, count: Int, room: CGFloat, origin: CGFloat, _ paragraph: Paragraph) -> (count: Int, fillsRoom: Bool)? {
        let tabs = lineTabs(origin: origin, paragraph.style)
        let isWhole = isTextKit2 && from == paragraph.range.location
        if isWhole, from + count < paragraph.contentsEnd, tabs.isBlank(from + count, to: paragraph.contentsEnd) { return (paragraph.contentsEnd - from, true) }
        guard let tab = tabs.firstWithoutRoom(in: NSRange(location: from, length: count), end: endOfStops(paragraph, room: room, origin: origin)) else { return nil }
        if isWhole, tabs.isBlank(tab, to: paragraph.contentsEnd) { return (paragraph.contentsEnd - from, true) }
        guard tab == from else { return (tab - from, false) }
        if !isTextKit2 { result.controls.collapsedTabs.insert(tab) }
        return (tabs.endOfSpaces(after: tab, limit: paragraph.contentsEnd) - from, isTextKit2)
    }

    /// Where the stops of a line end, from the edge they are measured from.
    /// QUIRK: in a paragraph that runs right to left the indent is not added to the room of the line: with indents of 12 a tab goes to no
    /// stop at 56 in a room of 48. Observed with `location(forGlyphAt:)` on Mac Catalyst 27.0, pinned by runTurnedTabTests.
    private func endOfStops(_ paragraph: Paragraph, room: CGFloat, origin: CGFloat) -> CGFloat { paragraph.rightToLeft ? room : origin + room }

    /// Where the stops of a paragraph that is one unbroken line end, nil where all of its tabs have one.
    private func cut(_ paragraph: Paragraph, width: CGFloat, padding: CGFloat) -> CGFloat? {
        let style = paragraph.style, indent = style.firstLineHeadIndent
        let room = CGFloat(TextLinePlacement.room(fragment: width, padding: padding, indent: indent, tailIndent: style.tailIndent))
        let all = NSRange(location: paragraph.range.location, length: paragraph.contentsEnd - paragraph.range.location), end = endOfStops(paragraph, room: room, origin: indent)
        return room < 1e6 && lineTabs(origin: indent, style).firstWithoutRoom(in: all, end: end) != nil ? end : nil
    }

    /// Ends the stops of a paragraph that is one unbroken line with that line, and gives the typesetter of the text that has them
    /// so; nil where all its tabs have a stop. The paragraphs after it are taken to have as wide a line, so that the text is
    /// prepared again only where one has not.
    /// QUIRK: a tab past the last stop on such a line takes no room; observed with `location(forGlyphAt:)` on Mac Catalyst 27.0,
    /// pinned by runTabStopTests and runTurnedTabTests.
    private func cutTabs(of number: Int, width: CGFloat, padding: CGFloat) -> CTTypesetter? {
        let mine = cut(paragraphs[number], width: width, padding: padding)
        if mine != result.controls.cutStops[paragraphs[number].range.location]?.end {
            for paragraph in paragraphs[number...] where paragraph.style.lineBreakMode != .byWordWrapping && paragraph.style.lineBreakMode != .byCharWrapping {
                result.controls.cutStops[paragraph.range.location] = cut(paragraph, width: width, padding: padding).map {
                    TextControls.CutStops(range: paragraph.range, end: $0, style: coreTextStyle(of: paragraph.style, asTextKit1: true, endingAt: $0 + 0.0001))
                }
            }
            cutTabs = nil
        }
        guard mine != nil else { return nil }
        let made = cutTabs ?? CTTypesetterCreateWithAttributedString(result.controls.standing(in: base))
        cutTabs = made
        return made
    }

    /// The free part of a line's rectangle.
    private func fragment(_ proposed: CGRect, at character: Int, _ paragraph: Paragraph, in container: NSTextContainer) -> CGRect {
        var remaining = CGRect.zero
        return container.lineFragmentRect(forProposedRect: proposed, at: UInt(character), writingDirection: .leftToRight, remaining: &remaining)
    }

    /// Lays one line at the point the container has come to, and gives the offset the next one starts at.
    ///
    /// QUIRK: the spacing between lines and paragraphs belongs to the rectangle of the line it is next to: what comes before a
    /// paragraph is over its first line, the line spacing under every line that is not the text's last, and what comes after
    /// a paragraph under its last line where that ends in a break. A line made taller or lower keeps its text at the bottom.
    /// A paragraph that clips or truncates is one line. Observed with `NSLayoutManager` on Mac Catalyst 27.0, pinned by
    /// runTextBlockLayoutTests.
    ///
    /// QUIRK: spacing under a line reaches no further than the container: the rectangle of the first line in it, and of any in a
    /// block, ends there, and its used rectangle is as much lower. Where nothing is left of that, the line is an empty strip.
    /// Observed as `layLines`, pinned by runLineRoomTests.
    ///
    /// - Returns: nil for a line that is to go to the next container.
    private func layLine(of number: Int, from: Int, x: CGFloat, width: CGFloat, before: CGFloat, inBlock: Bool) -> Int? {
        let paragraph = paragraphs[number], style = paragraph.style
        let container = containers[index], padding = container.lineFragmentPadding
        let end = NSMaxRange(paragraph.range), contentsEnd = paragraph.contentsEnd
        let indent = from == paragraph.range.location ? style.firstLineHeadIndent : style.headIndent
        // QUIRK: tab stops are measured from the edge of the text and not from the indent of the line, except in TextKit 2 in a
        // paragraph that runs right to left; observed with `location(forGlyphAt:)` and text line fragments on Mac Catalyst 27.0,
        // pinned by runControlCharacterTests and runTurnedTabTests.
        let tabs = paragraph.rightToLeft && isTextKit2 ? 0 : indent
        let room = CGFloat(TextLinePlacement.room(fragment: width, padding: padding, indent: indent, tailIndent: style.tailIndent))
        let mode = style.lineBreakMode
        let isWhole = mode != .byWordWrapping && mode != .byCharWrapping
        let natural = height(measure(NSRange(location: min(from, max(end - 1, 0)), length: 1)), style)
        askWidths(from: from, end: contentsEnd, room: room, breaks: !isWhole && room < 1e6, CGRect(x: x, y: y + before, width: width, height: natural), indent: indent, tabs: tabs)
        var count = max(contentsEnd - from, 0)
        var hyphenated = false, fillsRoom = false
        // It may have been on a narrower line that did not fit the container before.
        if !isWhole { result.controls.collapsedTabs.remove(from) }
        let hasTabs = count > 0 && text.range(of: "\t", options: .literal, range: NSRange(location: from, length: count)).location != NSNotFound
        // The line is broken and made with the tabs that take no room in it, or as much as those before them leave, and the next one without them.
        let own = (prepared, typesetter)
        defer { (prepared, typesetter) = own }
        var closed = (rooms: [Int: CGFloat](), count: Int?.none)
        if hasTabs, paragraph.rightToLeft, !isTextKit2 {
            result.controls.tabRooms = result.controls.tabRooms.filter { $0.key < from || $0.key >= contentsEnd }
            closed = closedTabs(from: from, room: room, origin: tabs, isWhole: isWhole, paragraph)
            if !closed.rooms.isEmpty {
                result.controls.tabRooms.merge(closed.rooms) { $1 }
                prepared = result.controls.standing(in: base)
                typesetter = CTTypesetterCreateWithAttributedString(result.controls.standing(in: base, toBreak: true))
                cutTabs = nil
            }
        }
        if let ended = closed.count {
            count = ended
        } else if count > 0, !isWhole, room < 1e6 {
            let left = count
            count = mode == .byCharWrapping ? CTTypesetterSuggestClusterBreakWithOffset(typesetter, from, Double(room), Double(tabs)) : wordBreak(from: from, room: room, limit: left, tabs: tabs)
            count = min(max(count, 1), left)
            let factor = hyphenation.all || style.usesDefaultHyphenation ? 1 : CGFloat(style.hyphenationFactor > 0 ? style.hyphenationFactor : hyphenation.factor)
            if hasTabs, let end = endForTabs(from: from, count: count, room: room, origin: tabs, paragraph) {
                count = end.count
                fillsRoom = end.fillsRoom
            } else if factor > 0, count < left, mode == .byWordWrapping,
               let place = hyphenator?.lineEnd(from: from, to: from + count, limit: contentsEnd, room: room, factor: factor), hooks.hyphenates(before: place) {
                count = place - from
                hyphenated = true
            }
        }
        if count > 0, !isWhole, room >= 1e6 {
            // The typesetter is not asked for the breaks in it here.
            let broken = (prepared.string as NSString).range(of: "\u{2028}", options: .literal, range: NSRange(location: from, length: count))
            if broken.location != NSNotFound { count = NSMaxRange(broken) - from }
        }
        if count > 0, hasTabs, !isWhole, room >= 1e6, let end = endForTabs(from: from, count: count, room: room, origin: tabs, paragraph) { count = end.count }
        // What the line is made from: the text as it is, or with no room for the tabs that have no stop on the line.
        var source = closed.rooms.isEmpty ? typesetter : CTTypesetterCreateWithAttributedString(prepared)
        if count > 0, hasTabs, !isTextKit2 {
            if !isWhole, result.controls.collapsedTabs.contains(from) { source = withoutTabs() }
            if isWhole, let cut = cutTabs(of: number, width: width, padding: padding) { source = cut }
        }
        let lineEnd = from + count >= contentsEnd ? end : from + count
        let measured = measure(count > 0 ? NSRange(location: from, length: count) : NSRange(location: max(end - 1, 0), length: 1))
        let tall = height(measured, style)
        let line = CTTypesetterCreateLineWithOffset(source, CFRange(location: from, length: count), Double(tabs))
        var advance = count > 0 ? CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil)) : 0
        var ink = advance - (count > 0 ? CGFloat(CTLineGetTrailingWhitespaceWidth(line)) : 0)
        if hyphenated, let hyphenator {
            advance = hyphenator.width(NSRange(location: from, length: count), hyphenated: true)
            ink = advance
        }
        if fillsRoom { advance = room }
        // QUIRK: a paragraph with tabs that is one line is as wide in TextKit 2 as it is without its indent; observed with text
        // line fragments on Mac Catalyst 27.0, pinned by runTabStopTests.
        if isTextKit2, hasTabs, !fillsRoom, tabs != 0, from == paragraph.range.location, lineEnd == end {
            let whole = CTTypesetterCreateLine(typesetter, CFRange(location: from, length: count))
            advance = CGFloat(CTLineGetTypographicBounds(whole, nil, nil, nil))
            ink = advance - CGFloat(CTLineGetTrailingWhitespaceWidth(whole))
        }
        var made = TextFragment(range: NSRange(location: from, length: lineEnd - from), container: index, rect: .zero, used: .zero, origin: .zero, line: line,
                                height: tall, ascent: measured.ascent, descent: measured.descent, breakLength: lineEnd - from - count, hyphenated: hyphenated,
                                rightToLeft: paragraph.rightToLeft, ends: count > 0 ? TextFragment.characterEnds(of: line, rightToLeft: paragraph.rightToLeft) : nil)
        made.tabOffset = tabs
        if isWhole, mode != .byClipping, ink > room, room < 1e6 {
            let kind: CTLineTruncationType = mode == .byTruncatingHead ? .start : mode == .byTruncatingMiddle ? .middle : .end
            made.truncation = (room, kind)
            let cut = TextFragment.cut(line, to: room, kind, like: prepared, at: from)
            advance = CGFloat(CTLineGetTypographicBounds(cut, nil, nil, nil))
            ink = advance
            made.cutWidth = advance
            made.ends = TextFragment.characterEnds(of: line, shownAs: cut, ellipsis: TextFragment.ellipsis(like: prepared, at: from),
                                                   in: NSRange(location: from, length: count), cutsEnd: kind == .end)
        }
        if style.alignment == .justified, room < 1e6, lineEnd < end, !hyphenated, made.truncation == nil, !made.hasRightToLeftText {
            made.justifiedWidth = room
            ink = room
            advance = room
        }
        made.inkEnd = from + count - text.trailingSpaces(in: NSRange(location: from, length: count))
        // QUIRK: a tab at the end of a line that runs right to left is part of its text, and only the spaces after it hang past
        // that, in TextKit 1; observed with `location(forGlyphAt:)` on Mac Catalyst 27.0, pinned by runTurnedTabTests.
        if paragraph.rightToLeft, !isTextKit2, hasTabs, made.truncation == nil, made.justifiedWidth == nil, made.inkEnd < from + count,
           let tab = (made.inkEnd..<(from + count)).last(where: { text.character(at: $0) == 0x09 }), !result.controls.collapsedTabs.contains(tab) {
            made.inkEnd = tab + 1
            ink = CGFloat(CTLineGetTypographicBounds(CTTypesetterCreateLineWithOffset(source, CFRange(location: from, length: tab + 1 - from), Double(tabs)), nil, nil, nil))
        }
        // QUIRK: a line without an end is at the left, whatever its alignment and the way it runs: in TextKit 1 from a width of
        // 10,000,000 points on, and in TextKit 2 only in a container with no width. Observed on Mac Catalyst 27.0, pinned by
        // runEndlessContainerTests.
        let hasNoEnd = isTextKit2 ? container.size.width <= 0 : width >= 1e7
        let place = TextLinePlacement(width: Double(advance), ink: Double(ink), fragment: Double(width), padding: Double(padding), indent: Double(indent),
                                      tailIndent: Double(style.tailIndent), flush: hasNoEnd ? 0 : textKitFlush(style, textDirection: isTextKit2 ? paragraph.rightToLeft : nil), rightToLeft: paragraph.rightToLeft && !hasNoEnd)
        let isLast = lineEnd == text.length && made.breakLength == 0
        let proposed = CGRect(x: x, y: y, width: width, height: tall)
        // QUIRK: the text's last line has the line spacing the delegate gives under it, and not the style's; observed on Mac
        // Catalyst 27.0, pinned by runLayoutDelegateTests.
        let under = isTextKit2 ? 0 : hooks.lineSpacing(after: lineEnd - 1, proposed) ?? (isLast ? 0 : style.lineSpacing)
        let after = lineEnd == end && made.breakLength > 0 ? hooks.paragraphSpacing(after: lineEnd - 1, proposed) ?? style.paragraphSpacing : 0
        made.rect = CGRect(x: x, y: y, width: width, height: before + tall + under + after)
        made.used = CGRect(x: x + CGFloat(place.usedStart), y: y + before, width: CGFloat(place.usedWidth), height: tall + under)
        // QUIRK: the used rectangle of characters that take no room is a point wide in TextKit 1, where the line has that much left;
        // observed with `enumerateLineFragments` on Mac Catalyst 27.0, pinned by runOverlongTabTests.
        if !isTextKit2, count > 0, made.used.width == 0 {
            made.used.size.width = min(1, max(x + width - made.used.minX, 0))
            if made.used.width == 0 { made.used.origin.x = x }
        }
        made.limit = padding + indent + room - CGFloat(place.origin)
        var pen = CGFloat(place.origin)
        if paragraph.rightToLeft, made.truncation == nil, let ends = made.ends {
            // The white space at the end is on the left of the text, or past the line's origin.
            let hanging = isTextKit2 || made.inkEnd == from + count || made.justifiedWidth != nil || hasNoEnd || !isLetters(paragraph) ? 0 : advance - ink
            if hanging > 0 {
                // QUIRK: the white space at the end of a line that is not its paragraph's last is on the right of the text in
                // TextKit 1, and moves it to the left, where nothing at all in the paragraph runs right to left: not its
                // letters, and not a space or a sign at its ends. Observed with `location(forGlyphAt:)` and by drawing on Mac
                // Catalyst 27.0, pinned by runTurnedLineEndTests. (The system lets text that has no room for that run over
                // itself; here it stays at the edge.)
                pen = min(pen, max(pen - hanging, padding + indent))
                var x = ends.filter { $0.key < made.inkEnd }.values.map(\.right).max() ?? 0
                for index in made.inkEnd..<(from + count) {
                    guard let place = ends[index] else { continue }
                    made.ends?[index] = TextCharacterPlace(left: x, right: x + place.right - place.left)
                    x += place.right - place.left
                }
            }
            pen -= ends.filter { $0.key < made.inkEnd }.values.map(\.left).min() ?? 0
            if !isTextKit2, hanging <= 0, room < 1e6, made.hasRightToLeftText {
                // QUIRK: spaces at the end of a line that have no room there are at the edge of it, without a width; observed with
                // `location(forGlyphAt:)` on Mac Catalyst 27.0, pinned by runGlyphQuestionTests.
                let edge = width - padding - indent - room - pen
                for index in made.inkEnd..<max(from + count, made.inkEnd) {
                    guard let place = ends[index] else { continue }
                    made.ends?[index] = TextCharacterPlace(left: max(place.left, edge), right: max(place.right, edge), rightToLeft: place.rightToLeft)
                }
            }
        }
        made.origin = CGPoint(x: pen, y: before + tall - (measured.height - measured.baseline))
        if isTextKit2, count == 0, from == paragraph.range.location, from > 0 {
            // QUIRK: an empty paragraph's line has the line spacing over it in TextKit 2; observed with text line fragments and
            // `caretRect(for:)` on Mac Catalyst 27.0, pinned by runTurnedLineTests.
            let over = min(style.lineSpacing, before)
            made.used = CGRect(x: made.used.minX, y: made.used.minY - over, width: made.used.width, height: made.used.height + over)
            made.origin.y -= over
        }
        let over = made.rect.maxY - container.size.height
        if container.size.height > 0, over > 0.0001, under + after > 0, !isTextKit2 {
            if !inBlock, linesHere > 0 { return nil }
            made.rect.size.height = max(made.rect.height - over, 0)
            made.used.size.height -= over
            // QUIRK: where the spacing leaves nothing at all of the used rectangle, it is still a point high.
            if made.used.size.height == 0 {
                made.used.size.height = 1
            } else if made.used.size.height < 0 {
                made.used = .zero
                made.isEmptyStrip = inBlock
            }
        }
        hooks.set(&made, in: container)
        result.fragments.append(made)
        y = made.rect.maxY
        linesHere += 1
        return lineEnd
    }

    // MARK: Blocks

    /// Lays out paragraphs in blocks; false when the containers do not hold them.
    private func layBlocks(_ range: Range<Int>) -> Bool {
        guard index < containers.count else { return false }
        var blocks: [Int: TextBlockEntry] = [:], tables: [Int: TextTableStyle] = [:]
        func number(_ block: NSTextBlock) -> Int {
            if let known = result.blocks.firstIndex(where: { $0 === block }) { return known }
            result.blocks.append(block)
            return result.blocks.count - 1
        }
        func number(_ table: NSTextTable) -> Int {
            if let known = result.tables.firstIndex(where: { $0 === table }) { return known }
            result.tables.append(table)
            return result.tables.count - 1
        }
        let chains = paragraphs.indices.map { paragraph -> [Int] in
            guard range.contains(paragraph) else { return [] }
            return paragraphs[paragraph].style.textBlocks.map { block in
                let id = number(block)
                guard blocks[id] == nil else { return id }
                var cell: TextBlockEntry.Cell?
                if let block = block as? NSTextTableBlock {
                    let table = number(block.table)
                    tables[table] = TextTableStyle(block: block.table.layoutStyle, collapsesBorders: block.table.collapsesBorders)
                    cell = TextBlockEntry.Cell(table: table, row: block.startingRow, rowSpan: block.rowSpan, column: block.startingColumn, columnSpan: block.columnSpan)
                }
                blocks[id] = TextBlockEntry(style: block.layoutStyle, cell: cell)
                return id
            }
        }
        var layout = TextBlockLayout(blocks: blocks, tables: tables, paragraphs: chains)
        var lines = BlockLines(pass: self)
        blockStart = result.fragments.count
        y = CGFloat(layout.layOut(range, top: Double(y), lines: &lines))
        // Cells were laid out in the order of the text, which is the order fragments are kept in.
        for frame in layout.frames {
            let first = paragraphs[frame.paragraphs.lowerBound].range.location, last = NSMaxRange(paragraphs[frame.paragraphs.upperBound - 1].range)
            result.frames.append((frame, NSRange(location: first, length: last - first)))
        }
        return index < containers.count
    }

    /// The lines of the paragraphs in blocks, as the layout of the blocks asks for them.
    private struct BlockLines: TextBlockLineMaker {
        let pass: TextLayoutPass
        var page: Int { min(pass.index, pass.containers.count - 1) }
        var room: (left: Double, width: Double) {
            let container = pass.containers[page], padding = Double(container.lineFragmentPadding)
            return (padding, max(Double(container.laidOutWidth) - 2 * padding, 0))
        }

        mutating func layParagraph(_ index: Int, left: Double, width: Double, top: Double) -> (end: Double, lastLine: Double) {
            pass.layInBlock(index, left: CGFloat(left), width: CGFloat(width), top: CGFloat(top))
        }

        mutating func moveParagraphs(_ range: Range<Int>, by distance: Double) {
            let first = pass.paragraphs[range.lowerBound].range.location, end = NSMaxRange(pass.paragraphs[range.upperBound - 1].range)
            for at in pass.blockStart..<pass.result.fragments.count where pass.result.fragments[at].range.location >= first && pass.result.fragments[at].range.location < end {
                pass.result.fragments[at].rect.origin.y += CGFloat(distance)
                pass.result.fragments[at].used.origin.y += CGFloat(distance)
            }
        }

        /// QUIRK: a block or a row stays in a container that all of its lines start in, even when the last reaches out of it;
        /// observed for containers of 40 heights on Mac Catalyst 27.0, pinned by runTextBlockLayoutTests.
        mutating func startPage(insteadOf top: Double) -> Bool {
            // What does not fit at the top of a container either stays there and reaches out of it.
            let height = pass.containers[page].size.height
            guard height > 0, top > 0, pass.index + 1 < pass.containers.count,
                  pass.result.fragments[pass.blockStart...].contains(where: { $0.container == pass.index && $0.rect.minY >= height }) else { return false }
            return pass.nextContainer()
        }
    }

    private func layInBlock(_ number: Int, left: CGFloat, width: CGFloat, top: CGFloat) -> (end: Double, lastLine: Double) {
        let paragraph = paragraphs[number], container = containers[index], padding = container.lineFragmentPadding
        if let known = result.fragments[blockStart...].firstIndex(where: { $0.range.location >= paragraph.range.location }) { result.fragments.removeSubrange(known...) }
        y = top
        var from = paragraph.range.location
        let start = result.fragments.count
        repeat {
            // QUIRK: what of a paragraph in a block would start past the end of the container is one line without a height
            // there, which is not drawn; observed as `layLines`, pinned by runLineRoomTests.
            if container.size.height > 0, y >= container.size.height, !isTextKit2 {
                let count = paragraph.contentsEnd - from, end = NSMaxRange(paragraph.range)
                var made = TextFragment(range: NSRange(location: from, length: end - from), container: index, rect: CGRect(x: left - padding, y: y, width: width + 2 * padding, height: 0),
                                        used: .zero, origin: CGPoint(x: padding, y: 0), line: CTTypesetterCreateLine(typesetter, CFRange(location: from, length: max(count, 0))),
                                        height: 0, ascent: 0, descent: 0, breakLength: end - from - max(count, 0), rightToLeft: paragraph.rightToLeft)
                made.isEmptyStrip = true
                result.fragments.append(made)
                linesHere += 1
                break
            }
            let before = spacing(before: from, paragraph, CGRect(x: left - padding, y: y, width: width + 2 * padding, height: 1), atStart: paragraph.style.paragraphSpacingBefore)
            let proposed = CGRect(x: left - padding, y: y + before, width: width + 2 * padding, height: 1)
            var room = fragment(proposed, at: from, paragraph, in: container)
            if room.isEmpty { room = proposed }
            from = layLine(of: number, from: from, x: room.minX, width: room.width, before: before, inBlock: true) ?? NSMaxRange(paragraph.range)
        } while from < NSMaxRange(paragraph.range)
        // The block ends under the last line that is not an empty strip.
        let shown = result.fragments[start...].last { !$0.isEmptyStrip }
        return (Double(y), Double(shown?.used.maxY ?? y))
    }
}

extension NSString {
    /// The number of spaces and tabs at the end of a range.
    fileprivate func trailingSpaces(in range: NSRange) -> Int {
        var end = NSMaxRange(range)
        while end > range.location, [0x20, 0x09].contains(character(at: end - 1)) { end -= 1 }
        return NSMaxRange(range) - end
    }
}

/// Where the lines of a paragraph go in their room: 0 for the left, 1 for the right.
/// QUIRK: a natural alignment follows the writing direction the paragraph style names, and the user's own
/// (`defaultWritingDirection(forLanguage:)`) when it names none, whatever way the text runs; a justified paragraph's last line
/// does as well. In a text view with its TextKit 2 layout manager it goes by the text. Observed with Latin and Hebrew text on
/// Mac Catalyst 27.0, pinned by runWritingDirectionTests.
/// - Parameter textDirection: whether the paragraph's text runs right to left, where that decides.
func textKitFlush(_ style: NSParagraphStyle, textDirection: Bool? = nil) -> Double {
    switch style.alignment {
    case .left: return 0
    case .center: return 0.5
    case .right: return 1
    default:
        if let textDirection { return textDirection ? 1 : 0 }
        let direction = style.baseWritingDirection == .natural ? NSParagraphStyle.defaultWritingDirection(forLanguage: nil) : style.baseWritingDirection
        return direction == .rightToLeft ? 1 : 0
    }
}

extension NSTextBlock {
    /// Members that take a layer and an edge. The layout runs on systems older than iOS 27, whose SDK first names these.
    private typealias ReadWidth = @convention(c) (AnyObject, Selector, Int, CGRectEdge) -> CGFloat
    private typealias ReadType = @convention(c) (AnyObject, Selector, Int, CGRectEdge) -> Int

    /// The width of a layer at an edge.
    private func length(of layer: Layer, _ edge: CGRectEdge) -> TextBlockLength {
        let width = NSSelectorFromString("widthForLayer:rectEdge:"), type = NSSelectorFromString("widthValueTypeForLayer:rectEdge:")
        return TextBlockLength(Double(unsafeBitCast(method(for: width), to: ReadWidth.self)(self, width, layer.rawValue, edge)),
                               isPercentage: unsafeBitCast(method(for: type), to: ReadType.self)(self, type, layer.rawValue, edge) == ValueType.percentage.rawValue)
    }

    /// The color of the border at an edge.
    fileprivate func borderColor(ofEdge edge: CGRectEdge) -> UIColor? {
        let selector = NSSelectorFromString("borderColorForRectEdge:")
        typealias ReadColor = @convention(c) (AnyObject, Selector, CGRectEdge) -> Unmanaged<UIColor>?
        return unsafeBitCast(method(for: selector), to: ReadColor.self)(self, selector, edge)?.takeUnretainedValue()
    }

    /// The block's sizes, as the layout of blocks takes them.
    fileprivate var layoutStyle: TextBlockStyle {
        func edges(_ layer: Layer) -> TextBlockEdges<TextBlockLength> {
            TextBlockEdges(left: length(of: layer, .minXEdge), top: length(of: layer, .minYEdge), right: length(of: layer, .maxXEdge), bottom: length(of: layer, .maxYEdge))
        }
        return TextBlockStyle(width: TextBlockLength(Double(contentWidth), isPercentage: contentWidthValueType == .percentage),
                              height: TextBlockLength(Double(value(for: .height)), isPercentage: valueType(for: .height) == .percentage),
                              padding: edges(.padding), border: edges(.border), margin: edges(.margin),
                              alignment: verticalAlignment == .middle ? .middle : verticalAlignment == .bottom ? .bottom : .top)
    }
}

extension NSTextContainer {
    /// The width lines are laid out in.
    /// QUIRK: lines in a container with no width, or a negative one, are 10,000,000 points wide, as they are in a wider one;
    /// observed on Mac Catalyst 27.0, pinned by runEndlessContainerTests.
    fileprivate var laidOutWidth: CGFloat { size.width > 0 ? min(size.width, 1e7) : 1e7 }
}

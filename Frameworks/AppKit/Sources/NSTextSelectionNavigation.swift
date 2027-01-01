#if os(macOS)
import Foundation

// Selection navigation works on the text and lines of its data source. For
// a TextKit 2 layout manager it reads them straight from the layout
// manager inside it; for another data source it gathers the text through
// the data source's substrings and has no lines, so moves by line go by
// paragraph. Black-box facts below were read from macOS 27.0.1's
// navigation over a TextKit 2 layout manager and are pinned by
// TextKit2Tests.

/// The text of a navigation's data source, with its lines when it has them.
struct NavigationText {
    let text: NSString
    let manager: NSTextLayoutManager?

    init(_ manager: NSTextLayoutManager) {
        self.manager = manager
        text = manager.documentText
    }

    init(source: any NSTextSelectionDataSource) {
        if let manager = source as AnyObject as? NSTextLayoutManager {
            self.init(manager)
        } else {
            let gathered = NSMutableString()
            source.enumerateSubstrings(from: source.documentRange.location, options: .byComposedCharacterSequences) { substring, _, _, _ in
                if let substring { gathered.append(substring) }
            }
            self.init(text: gathered)
        }
    }

    private init(text: NSString) {
        self.text = text
        manager = nil
    }

    var length: Int { text.length }

    /// A line: its range, the length of the break it ends in, and its rectangle.
    struct Line {
        var range: NSRange
        var breakLength: Int
        var rect: CGRect
    }

    /// The length of the line break the range ends in.
    func breakLength(of range: NSRange) -> Int {
        guard range.length > 0 else { return 0 }
        var start = 0, end = 0, contentsEnd = 0
        text.getParagraphStart(&start, end: &end, contentsEnd: &contentsEnd, for: NSRange(location: NSMaxRange(range) - 1, length: 0))
        return NSMaxRange(range) == end ? end - contentsEnd : 0
    }

    /// The line holding the offset; the last line for the end of the text. Paragraphs stand for lines when there is no layout.
    func line(at offset: Int) -> Line? {
        guard let manager, let container = manager.textContainer else {
            let range = text.paragraphRange(for: NSRange(location: min(offset, length), length: 0))
            return Line(range: range, breakLength: breakLength(of: range), rect: .zero)
        }
        let layout = manager.layout
        layout.ensureLayout(for: container)
        let glyphs = Int(layout.numberOfGlyphs)
        if offset >= length, layout.extraLineFragmentTextContainer != nil {
            return Line(range: NSRange(location: length, length: 0), breakLength: 0, rect: layout.extraLineFragmentRect)
        }
        guard glyphs > 0 else { return nil }
        var lineRange = NSRange()
        let rect = layout.lineFragmentRect(forGlyphAt: UInt(min(offset, glyphs - 1)), effectiveRange: &lineRange)
        let chars = layout.characterRange(forGlyphRange: lineRange, actualGlyphRange: nil)
        return Line(range: chars, breakLength: breakLength(of: chars), rect: rect)
    }

    /// Every line, top to bottom.
    func lines() -> [Line] {
        var result: [Line] = []
        var at = 0
        while at < length, let line = line(at: at), line.range.length > 0 {
            result.append(line)
            at = NSMaxRange(line.range)
        }
        if let last = line(at: length), last.range.length == 0 { result.append(last) }
        return result
    }

    /// The line at the height; the first above all lines and the last below them.
    func line(atY y: CGFloat) -> Line? {
        let all = lines()
        if let found = all.first(where: { y >= $0.rect.minY && y < $0.rect.maxY }) { return found }
        guard let first = all.first else { return nil }
        return y < first.rect.minY ? first : all.last
    }

    /// The caret's distance from the container's left edge at the offset.
    func x(of offset: Int) -> CGFloat {
        guard let manager, let container = manager.textContainer, let line = line(at: offset) else { return 0 }
        let layout = manager.layout
        if line.range.length == 0 { return line.rect.minX + container.lineFragmentPadding }
        if offset < NSMaxRange(line.range) - line.breakLength || (offset < NSMaxRange(line.range) && offset < length) && offset == line.range.location {
            return line.rect.minX + layout.location(forGlyphAt: UInt(offset)).x
        }
        let before = NSRange(location: line.range.location, length: max(min(offset, NSMaxRange(line.range) - line.breakLength) - line.range.location, 0))
        if before.length == 0 { return line.rect.minX + container.lineFragmentPadding }
        return layout.boundingRect(forGlyphRange: before, in: container).maxX
    }

    /// The edge between characters on the line nearest the distance.
    func nearestOffset(on line: Line, x: CGFloat) -> Int {
        var best = line.range.location
        var distance = CGFloat.infinity
        var at = line.range.location
        let end = NSMaxRange(line.range) - line.breakLength
        while true {
            let gap = abs(self.x(of: at) - x)
            if gap < distance { distance = gap; best = at }
            if at >= end { break }
            at = NSMaxRange(text.rangeOfComposedCharacterSequence(at: at))
        }
        return best
    }

    /// The edge nearest the point.
    func nearestOffset(at point: CGPoint) -> Int {
        guard let line = line(atY: point.y) else { return 0 }
        return nearestOffset(on: line, x: point.x)
    }

    /// The character whose glyph covers the point.
    func coveredOffset(at point: CGPoint) -> Int {
        guard let line = line(atY: point.y) else { return 0 }
        let end = NSMaxRange(line.range) - line.breakLength
        var at = line.range.location
        while at < end {
            let next = NSMaxRange(text.rangeOfComposedCharacterSequence(at: at))
            if point.x < x(of: next) || next >= end { return at }
            at = next
        }
        return min(at, max(length - 1, 0))
    }

    /// The composed character at the offset, or an empty range at the end.
    func character(at offset: Int) -> NSRange {
        offset < length ? text.rangeOfComposedCharacterSequence(at: offset) : NSRange(location: length, length: 0)
    }

    /// The word holding the offset, or the character there when it is in no word.
    func word(at offset: Int) -> NSRange {
        let paragraph = text.paragraphRange(for: NSRange(location: min(offset, length), length: 0))
        var found: NSRange?
        text.enumerateSubstrings(in: paragraph, options: [.byWords, .substringNotRequired]) { _, range, _, stop in
            if NSLocationInRange(offset, range) { found = range; stop.pointee = true }
        }
        return found ?? character(at: offset)
    }

    /// The words of the text.
    func words() -> [NSRange] {
        var result: [NSRange] = []
        text.enumerateSubstrings(in: NSRange(location: 0, length: length), options: [.byWords, .substringNotRequired]) { _, range, _, _ in result.append(range) }
        return result
    }

    /// The sentence holding the offset, with what follows it.
    func sentence(at offset: Int) -> NSRange {
        var found: NSRange?
        text.enumerateSubstrings(in: NSRange(location: 0, length: length), options: [.bySentences, .substringNotRequired]) { _, _, enclosing, stop in
            if NSLocationInRange(offset, enclosing) { found = enclosing; stop.pointee = true }
        }
        return found ?? text.paragraphRange(for: NSRange(location: min(offset, length), length: 0))
    }

    /// The unit of the granularity holding the offset.
    func unit(_ granularity: NSTextSelection.Granularity, at offset: Int) -> NSRange? {
        switch granularity {
        case .character: return character(at: offset)
        case .word: return word(at: offset)
        case .paragraph: return text.paragraphRange(for: NSRange(location: min(offset, length), length: 0))
        case .line: return line(at: offset)?.range
        case .sentence: return sentence(at: offset)
        @unknown default: return nil
        }
    }

    /// Where a move of one unit of the destination from the offset lands, and whether it ends a line.
    func move(from offset: Int, forward: Bool, destination: NSTextSelectionNavigation.Destination) -> (offset: Int, endOfLine: Bool) {
        switch destination {
        case .character:
            if forward { return (offset < length ? NSMaxRange(text.rangeOfComposedCharacterSequence(at: offset)) : length, false) }
            return (offset > 0 ? text.rangeOfComposedCharacterSequence(at: offset - 1).location : 0, false)
        case .word:
            if forward { return (words().first { NSMaxRange($0) > offset }.map { NSMaxRange($0) } ?? length, false) }
            return (words().last { $0.location < offset }?.location ?? 0, false)
        case .line:
            guard var line = line(at: offset) else { return (forward ? length : 0, false) }
            if forward {
                var end = NSMaxRange(line.range) - line.breakLength
                if end <= offset, NSMaxRange(line.range) < length, let next = self.line(at: NSMaxRange(line.range)) {
                    line = next
                    end = NSMaxRange(line.range) - line.breakLength
                }
                return (max(end, offset), line.breakLength == 0 && end < length)
            }
            if line.range.location == offset, offset > 0, let previous = self.line(at: offset - 1) { line = previous }
            return (line.range.location, false)
        case .paragraph:
            var start = 0, end = 0, contentsEnd = 0
            if forward {
                text.getParagraphStart(&start, end: &end, contentsEnd: &contentsEnd, for: NSRange(location: min(offset, length), length: 0))
                if contentsEnd <= offset, end < length {
                    text.getParagraphStart(&start, end: &end, contentsEnd: &contentsEnd, for: NSRange(location: end, length: 0))
                }
                return (contentsEnd, false)
            }
            text.getParagraphStart(&start, end: &end, contentsEnd: &contentsEnd, for: NSRange(location: min(offset, length), length: 0))
            if start == offset, offset > 0 {
                text.getParagraphStart(&start, end: &end, contentsEnd: &contentsEnd, for: NSRange(location: offset - 1, length: 0))
            }
            return (start, false)
        case .sentence:
            if forward { return (offset < length ? NSMaxRange(sentence(at: offset)) : length, false) }
            let current = sentence(at: max(offset - 1, 0))
            return (current.location, false)
        case .container, .document:
            return (forward ? length : 0, false)
        @unknown default:
            return (offset, false)
        }
    }

    /// The offset one line up or down at the distance across, or the start or end of the text past the first or last line.
    func vertical(from offset: Int, down: Bool, x: CGFloat?) -> Int {
        let all = lines()
        guard let index = all.lastIndex(where: { NSLocationInRange(offset, $0.range) || ($0.range.length == 0 && $0.range.location == offset) })
                ?? (offset >= length ? all.indices.last : nil) else { return down ? length : 0 }
        let target = down ? index + 1 : index - 1
        guard all.indices.contains(target) else { return down ? length : 0 }
        return nearestOffset(on: all[target], x: x ?? self.x(of: offset))
    }
}

@objc @implementation
extension NSTextSelectionNavigation {
    private var nonContiguous = true
    private var rotates = false

    /// A navigation over nothing: a selection moves nowhere.
    @objc override init() { super.init() }

    /// A navigation over the data source.
    @objc(initWithDataSource:) init(dataSource: any NSTextSelectionDataSource) {
        textSelectionDataSource = dataSource
        super.init()
    }

    /// The data source, not retained.
    @objc private(set) weak var textSelectionDataSource: (any NSTextSelectionDataSource)?

    @objc var allowsNonContiguousRanges: Bool {
        get { nonContiguous }
        set { nonContiguous = newValue }
    }

    @objc var rotatesCoordinateSystemForLayoutOrientation: Bool {
        get { rotates }
        set { rotates = newValue }
    }

    /// Nothing is kept from the layout between calls.
    @objc func flushLayoutCache() {}

    /// The text of the data source.
    @nonobjc private final var source: NavigationText? { textSelectionDataSource.map { NavigationText(source: $0) } }

    /// QUIRK: a move forward by line stops at the end of the line, before its line break, with upstream affinity; moves up from the first line and down from the last go to the start and end of the text. Observed on macOS 27.0.1, pinned by TextKit2Tests.
    @objc(destinationSelectionForTextSelection:direction:destination:extending:confined:)
    func destinationSelection(for textSelection: NSTextSelection, direction: NSTextSelectionNavigation.Direction, destination: NSTextSelectionNavigation.Destination,
                              extending: Bool, confined: Bool) -> NSTextSelection? {
        guard let text = source, let first = textSelection.textRanges.first else { return nil }
        let ranges = textSelection.textRanges.map { characterRange(of: $0) }
        let start = ranges.map(\.location).min() ?? characterRange(of: first).location
        let end = ranges.map { NSMaxRange($0) }.max() ?? start
        let forward: Bool
        let vertical: Bool
        switch direction {
        case .forward, .right: forward = true; vertical = false
        case .backward, .left: forward = false; vertical = false
        case .down: forward = true; vertical = true
        case .up: forward = false; vertical = true
        @unknown default: return nil
        }
        var affinity = NSTextSelection.Affinity.downstream
        let moved: Int
        let from = forward ? end : start
        if vertical && (destination == .character || destination == .line) {
            moved = text.vertical(from: from, down: forward, x: nil)
        } else if !extending && destination == .character && start != end {
            moved = from
        } else {
            let step = text.move(from: from, forward: forward, destination: destination)
            moved = step.offset
            if destination == .line && forward { affinity = .upstream }
        }
        let range: NSRange
        if extending {
            let low = forward ? start : min(moved, end)
            let high = forward ? max(moved, start) : end
            range = NSRange(location: min(low, high), length: abs(high - low))
        } else {
            range = NSRange(location: moved, length: 0)
        }
        let made = NSTextSelection(range: textRange(range), affinity: affinity, granularity: .character)
        made.typingAttributes = textSelection.typingAttributes
        return made
    }

    /// An insertion point at the edge nearest the point, or with the extend modifier each anchor grown to it.
    @objc(textSelectionsInteractingAtPoint:inContainerAtLocation:anchors:modifiers:selecting:bounds:)
    func textSelections(interactingAt point: CGPoint, inContainerAt containerLocation: any NSTextLocation, anchors: [NSTextSelection],
                        modifiers: NSTextSelectionNavigation.Modifier, selecting: Bool, bounds: CGRect) -> [NSTextSelection] {
        guard let text = source else { return [] }
        let offset = text.nearestOffset(at: point)
        if modifiers.contains(.extend), !anchors.isEmpty {
            return anchors.map { anchor in
                let anchorRange = anchor.textRanges.first.map { characterRange(of: $0) } ?? NSRange(location: offset, length: 0)
                let range = offset < anchorRange.location ? NSRange(location: offset, length: NSMaxRange(anchorRange) - offset)
                    : NSRange(location: anchorRange.location, length: offset - anchorRange.location)
                return NSTextSelection(range: textRange(range), affinity: .downstream, granularity: anchor.granularity)
            }
        }
        return [NSTextSelection(range: textRange(NSRange(location: offset, length: 0)), affinity: .downstream, granularity: .character)]
    }

    /// QUIRK: a character is grown to the one after an insertion point, and a word to the character when the point is outside any word; observed on macOS 27.0.1, pinned by TextKit2Tests.
    @objc(textSelectionForSelectionGranularity:enclosingTextSelection:)
    func textSelection(for selectionGranularity: NSTextSelection.Granularity, enclosing textSelection: NSTextSelection) -> NSTextSelection {
        guard let text = source else { return textSelection }
        let grown = textSelection.textRanges.map { range -> NSTextRange in
            let chars = characterRange(of: range)
            guard let head = text.unit(selectionGranularity, at: chars.location) else { return range }
            let tailOffset = chars.length > 0 ? NSMaxRange(chars) - 1 : chars.location
            let tail = text.unit(selectionGranularity, at: tailOffset) ?? head
            return AppKit.textRange(NSUnionRange(head, tail))
        }
        return NSTextSelection(grown, affinity: textSelection.affinity, granularity: selectionGranularity)
    }

    @objc(textSelectionForSelectionGranularity:enclosingPoint:inContainerAtLocation:)
    func textSelection(for selectionGranularity: NSTextSelection.Granularity, enclosing point: CGPoint, inContainerAt location: any NSTextLocation) -> NSTextSelection? {
        guard let text = source, text.length > 0, let unit = text.unit(selectionGranularity, at: text.coveredOffset(at: point)) else { return nil }
        return NSTextSelection(range: textRange(unit), affinity: .downstream, granularity: selectionGranularity)
    }

    @objc(resolvedInsertionLocationForTextSelection:writingDirection:)
    func resolvedInsertionLocation(for textSelection: NSTextSelection, writingDirection: NSTextSelectionNavigation.WritingDirection) -> (any NSTextLocation)? {
        textSelection.textRanges.first?.location
    }

    /// QUIRK: deleting forward by word from an insertion point removes up to the end of the next word; observed on macOS 27.0.1, pinned by TextKit2Tests.
    @objc(deletionRangesForTextSelection:direction:destination:allowsDecomposition:)
    func deletionRanges(for textSelection: NSTextSelection, direction: NSTextSelectionNavigation.Direction, destination: NSTextSelectionNavigation.Destination,
                        allowsDecomposition: Bool) -> [NSTextRange] {
        let nonEmpty = textSelection.textRanges.filter { !$0.isEmpty }
        if !nonEmpty.isEmpty { return nonEmpty }
        guard let text = source, let first = textSelection.textRanges.first else { return [] }
        let offset = textOffset(of: first.location)
        let forward = direction == .forward || direction == .right || direction == .down
        if !forward && destination == .character && allowsDecomposition && offset > 0 {
            return [textRange(NSRange(location: offset - 1, length: 1))]
        }
        let moved = text.move(from: offset, forward: forward, destination: destination).offset
        let range = NSRange(location: min(offset, moved), length: abs(moved - offset))
        return range.length > 0 ? [textRange(range)] : []
    }
}
#endif

import Foundation
import CoreText
import UIKitPrivate

// Layout is made lazily, for the whole text, when something asks for a
// position or a size, and dropped when the text or a container changes.
// Lines are broken by CoreText's typesetter at the width left in the
// container after the padding. The heights and positions follow what the
// system's layout manager gave for the fonts tried on Mac Catalyst 27.0,
// pinned by TextKitTests. There is one glyph for each UTF-16 unit of text.

/// One line of the layout.
private struct Fragment {
    var range: NSRange
    var container: Int
    var rect: CGRect
    var used: CGRect
    /// Where the text starts in the line's rectangle, and where its baseline is.
    var location: CGPoint
    var line: CTLine
    var ascent: CGFloat
    var descent: CGFloat
    /// The number of units at the end of the range that are a line break.
    var breakLength: Int
    /// Whether the line ends inside a word, with a hyphen drawn after it that is no glyph of the text.
    var hyphenated = false
}

private struct ExtraLine {
    var container: Int
    var rect: CGRect
    var used: CGRect
}

private final class Layout {
    var fragments: [Fragment] = []
    var extra: ExtraLine?
    var complete = true
    var laidOut = 0
    /// The rooms of the attachments.
    var attachments = TextAttachmentPlaces()
}

@objc @implementation
extension NSLayoutManager {
    private weak var delegateObject: (any NSLayoutManagerDelegate)?
    private var containers: [NSTextContainer] = []
    @nonobjc private var layoutCache: Layout?
    private var leading = true
    private var invisibles = false
    private var controls = false
    private var hyphenates = false
    private var nonContiguous = false
    private var background = true
    private var screenFonts = false
    private var hyphenation: Float = 0
    /// What the glyph, temporary attribute and text block members keep.
    @nonobjc final let extras = LayoutManagerExtras()
    /// What a text view says of its attachments: the bounds of one shown as a view, and whether one is.
    @nonobjc final var attachmentViewBounds: ((NSTextAttachment, Int, CGRect) -> CGRect?)?
    @nonobjc final var showsAttachmentView: ((NSTextAttachment) -> Bool)?
    /// Attributes put over the text's own as it is drawn; they do not change the layout.
    @nonobjc final var drawnAttributes: ((NSMutableAttributedString) -> Void)?
    /// Whether lines are measured as TextKit 2 measures them, for a text view that still has its TextKit 2 layout
    /// manager: a system font's descent is rounded to the nearest whole point at every size.
    @nonobjc final var measuresAsTextKit2 = false {
        didSet { if measuresAsTextKit2 != oldValue { dropLayout() } }
    }

    /// A layout manager with no text.
    @objc override init() { super.init() }

    /// Reads nothing: the text system is rebuilt by its owner.
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init() }

    // MARK: Settings kept for the program

    /// Layout managers archive securely.
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }
    /// Writes nothing.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {}

    // MARK: Text and containers

    /// The text; read and set through `textStorage` (UnretainedReferences.m).
    @objc(_compatManagerTextStorage) private weak var storageRef: NSTextStorage? { didSet { dropLayout() } }

    /// The containers.
    @objc var textContainers: [NSTextContainer] { containers }

    /// Adds a container at the end.
    @objc(addTextContainer:) func addTextContainer(_ container: NSTextContainer) { insertTextContainer(container, at: UInt(containers.count)) }

    /// Adds a container at the position.
    @objc(insertTextContainer:atIndex:) func insertTextContainer(_ container: NSTextContainer, at index: UInt) {
        containers.insert(container, at: min(Int(index), containers.count))
        container.layoutManager = self
        dropLayout()
    }

    /// Removes the container.
    @objc(removeTextContainerAtIndex:) func removeTextContainer(at index: UInt) {
        guard containers.indices.contains(Int(index)) else { return }
        let container = containers.remove(at: Int(index))
        if container.layoutManager === self { container.layoutManager = nil }
        dropLayout()
    }

    /// A container's size changed.
    @objc(textContainerChangedGeometry:) func textContainerChangedGeometry(_ container: NSTextContainer) { containerGeometryChanged(container, from: container.size) }

    @nonobjc final func containerGeometryChanged(_ container: NSTextContainer, from old: CGSize) {
        dropLayout()
        if old != container.size { delegate?.layoutManager?(self, textContainer: container, didChangeGeometryFrom: old) }
    }

    /// The delegate.
    @objc weak var delegate: (any NSLayoutManagerDelegate)? {
        get { delegateObject }
        set { delegateObject = newValue }
    }

    // MARK: Settings, kept as set

    @objc var showsInvisibleCharacters: Bool { get { invisibles } set { invisibles = newValue } }
    @objc var showsControlCharacters: Bool { get { controls } set { controls = newValue } }
    @objc var usesDefaultHyphenation: Bool { get { hyphenates } set { hyphenates = newValue } }
    @objc var usesFontLeading: Bool { get { leading } set { leading = newValue; dropLayout() } }
    @objc var allowsNonContiguousLayout: Bool { get { nonContiguous } set { nonContiguous = newValue } }
    @objc var hasNonContiguousLayout: Bool { false }

    // MARK: Invalidation

    @nonobjc final func dropLayout() {
        extras.layoutDropped()
        guard layoutCache != nil else { return }
        layoutCache = nil
        delegate?.layoutManagerDidInvalidateLayout?(self)
    }

    /// Drops the layout.
    @objc(invalidateGlyphsForCharacterRange:changeInLength:actualCharacterRange:)
    func invalidateGlyphs(forCharacterRange charRange: NSRange, changeInLength delta: Int, actualCharacterRange actualCharRange: NSRangePointer?) {
        actualCharRange?.pointee = charRange
        dropLayout()
    }

    /// Drops the layout.
    @objc(invalidateLayoutForCharacterRange:actualCharacterRange:)
    func invalidateLayout(forCharacterRange charRange: NSRange, actualCharacterRange actualCharRange: NSRangePointer?) {
        actualCharRange?.pointee = charRange
        dropLayout()
    }

    /// Asks for nothing: a container here is not tied to a view, so the view that shows the text redraws itself.
    @objc(invalidateDisplayForCharacterRange:) func invalidateDisplay(forCharacterRange charRange: NSRange) {}

    /// Asks for nothing, as for a character range.
    @objc(invalidateDisplayForGlyphRange:) func invalidateDisplay(forGlyphRange glyphRange: NSRange) { invalidateDisplay(forCharacterRange: glyphRange) }

    /// Takes an edit of the text into the layout.
    @objc(processEditingForTextStorage:edited:range:changeInLength:invalidatedRange:)
    func processEditing(for textStorage: NSTextStorage, edited editMask: NSTextStorage.EditActions, range newCharRange: NSRange, changeInLength delta: Int,
                        invalidatedRange invalidatedCharRange: NSRange) {
        if editMask.contains(.editedCharacters) { extras.textEdited(range: newCharRange, changeInLength: delta) }
        dropLayout()
        invalidateDisplay(forCharacterRange: invalidatedCharRange)
    }

    @objc(ensureGlyphsForCharacterRange:) func ensureGlyphs(forCharacterRange charRange: NSRange) {}
    @objc(ensureGlyphsForGlyphRange:) func ensureGlyphs(forGlyphRange glyphRange: NSRange) {}
    @objc(ensureLayoutForCharacterRange:) func ensureLayout(forCharacterRange charRange: NSRange) { _ = layout() }
    @objc(ensureLayoutForGlyphRange:) func ensureLayout(forGlyphRange glyphRange: NSRange) { _ = layout() }
    @objc(ensureLayoutForTextContainer:) func ensureLayout(for container: NSTextContainer) { _ = layout() }
    @objc(ensureLayoutForBoundingRect:inTextContainer:) func ensureLayout(forBoundingRect bounds: CGRect, in container: NSTextContainer) { _ = layout() }

    // MARK: Making the layout

    /// The height and baseline of the line of the fonts in the range: their tallest rise and deepest fall in whole
    /// points, as drawn text has them, and under those the largest leading of the fonts, as it is.
    /// QUIRK: a line of 12-point Times New Roman is 14.51 points tall (11, 3 and its leading of 0.51) with its baseline
    /// 11 down, where drawn text gives it 14; observed with `lineFragmentRect(forGlyphAt:effectiveRange:)`,
    /// `usedRect(for:)` and `location(forGlyphAt:)` for 60 fonts at 28 sizes on Mac Catalyst 27.0, pinned by
    /// FontMetricsTests.
    /// QUIRK: a text view that still has its TextKit 2 layout manager gives a line of the 10-point system font 12 points
    /// (its descent of 2.11 rounded down), and 13 once its TextKit 1 layout manager has been asked for; observed with
    /// `sizeThatFits(_:)` before and after reading `layoutManager` on Mac Catalyst 27.0, pinned by FontMetricsTests.
    @nonobjc private final func metrics(in range: NSRange, of storage: NSTextStorage, attachments: [Int: CGRect] = [:]) -> (height: CGFloat, baseline: CGFloat, ascent: CGFloat, descent: CGFloat) {
        var room = FontLine(ascent: 0, descent: 0)
        var leading: CGFloat = 0, ascent: CGFloat = 0, descent: CGFloat = 0
        func take(_ font: UIFont) {
            room = room.joined(with: measuresAsTextKit2 ? font.textKit2Line : font.drawnLine)
            leading = max(leading, font.leading)
            ascent = max(ascent, font.ascender); descent = max(descent, -font.descender)
        }
        if range.length == 0 || storage.length == 0 {
            take(textKitDefaultFont())
        } else {
            storage.enumerateAttribute(.font, in: range, options: []) { value, _, _ in take(value as? UIFont ?? textKitDefaultFont()) }
            // QUIRK: a line is as tall as the attachment above the baseline and below it, where that is more than its
            // fonts, and the baseline moves with it; observed with pictures of several heights and offsets on Mac
            // Catalyst 27.0, pinned by runTextAttachmentLayoutTests.
            for (index, bounds) in attachments where NSLocationInRange(index, range) {
                room = room.joined(with: FontLine(ascent: Double(max(bounds.maxY, 0)), descent: Double(max(-bounds.minY, 0))))
            }
        }
        return (CGFloat(room.height) + leading, CGFloat(room.ascent), ascent, descent)
    }

    @nonobjc private final func layout() -> Layout {
        if let layoutCache { return layoutCache }
        let result = Layout()
        layoutCache = result
        guard let storage = textStorage, !containers.isEmpty else { return result }
        let text = storage.string as NSString
        let length = text.length
        for (index, attachment) in textAttachments(in: storage) {
            let line = CGRect(x: 0, y: 0, width: containers[0].size.width - 2 * containers[0].lineFragmentPadding, height: .greatestFiniteMagnitude)
            result.attachments.bounds[index] = attachmentViewBounds?(attachment, index, line)
                ?? attachment.attachmentBounds(for: containers[0], proposedLineFragment: line, glyphPosition: .zero, characterIndex: UInt(index))
        }
        let prepared = result.attachments.making(roomIn: textKitPrepared(storage))
        let typesetter = CTTypesetterCreateWithAttributedString(prepared)
        var hyphenator: TextHyphenator?
        var seeksHyphenator = true
        var index = 0, y: CGFloat = 0, linesHere = 0, location = 0
        var lastHeight: CGFloat = 0
        func nextContainer() -> Bool {
            index += 1; y = 0; linesHere = 0
            return index < containers.count
        }
        paragraphs: while location < length {
            var start = 0, end = 0, contentsEnd = 0
            text.getParagraphStart(&start, end: &end, contentsEnd: &contentsEnd, for: NSRange(location: location, length: 0))
            let style = storage.attribute(.paragraphStyle, at: location, effectiveRange: nil) as? NSParagraphStyle ?? NSParagraphStyle.default
            if start > 0 && location == start { y += style.paragraphSpacingBefore }
            var from = location
            repeat {
                let container = containers[index]
                let padding = container.lineFragmentPadding
                let indent = from == start ? style.firstLineHeadIndent : style.headIndent
                let guess = from < contentsEnd ? NSRange(location: from, length: contentsEnd - from) : NSRange(location: from, length: 0)
                var measured = metrics(in: from < contentsEnd ? NSRange(location: from, length: 1) : NSRange(location: max(end - 1, 0), length: 1), of: storage)
                var height = measured.height
                if style.lineHeightMultiple > 0 { height *= style.lineHeightMultiple }
                if style.maximumLineHeight > 0 { height = min(height, style.maximumLineHeight) }
                height = max(height, style.minimumLineHeight)
                var remainingRect = CGRect.zero
                let fragmentRect = container.lineFragmentRect(forProposedRect: CGRect(x: 0, y: y, width: container.size.width, height: height), at: UInt(from),
                                                              writingDirection: .leftToRight, remaining: &remainingRect)
                let overflowing = fragmentRect.isEmpty || (container.maximumNumberOfLines > 0 && linesHere >= Int(container.maximumNumberOfLines))
                if overflowing && !(linesHere == 0 && !fragmentRect.isEmpty) {
                    if !nextContainer() { result.complete = false; break paragraphs }
                    continue
                }
                let room = max(fragmentRect.width - 2 * padding - indent - max(style.tailIndent > 0 ? 0 : -style.tailIndent, 0), 1)
                var count = guess.length
                var hyphenated = false
                if count > 0 && container.size.width < 1e6 && style.lineBreakMode != .byClipping {
                    count = style.lineBreakMode == .byCharWrapping ? CTTypesetterSuggestClusterBreak(typesetter, from, Double(room))
                                                                   : CTTypesetterSuggestLineBreak(typesetter, from, Double(room))
                    count = min(max(count, 1), guess.length)
                    let factor = hyphenates || style.usesDefaultHyphenation ? 1 : CGFloat(style.hyphenationFactor > 0 ? style.hyphenationFactor : hyphenation)
                    if factor > 0, count < guess.length, style.lineBreakMode == .byWordWrapping {
                        if seeksHyphenator { hyphenator = TextHyphenator(prepared, typesetter: typesetter); seeksHyphenator = false }
                        if let end = hyphenator?.lineEnd(from: from, to: from + count, limit: contentsEnd, room: room, factor: factor) {
                            count = end - from
                            hyphenated = true
                        }
                    }
                }
                let lineEnd = from + count >= contentsEnd ? end : from + count
                let range = NSRange(location: from, length: lineEnd - from)
                if count > 0 { measured = metrics(in: NSRange(location: from, length: count), of: storage, attachments: result.attachments.bounds) }
                var h = measured.height
                if style.lineHeightMultiple > 0 { h *= style.lineHeightMultiple }
                if style.maximumLineHeight > 0 { h = min(h, style.maximumLineHeight) }
                h = max(h, style.minimumLineHeight)
                let line = CTTypesetterCreateLine(typesetter, CFRange(location: from, length: count))
                var advance = count > 0 ? CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil)) : 0
                if hyphenated, let hyphenator { advance = hyphenator.width(NSRange(location: from, length: count), hyphenated: true) }
                var shift: CGFloat = 0
                let free = max(fragmentRect.width - 2 * padding - indent - advance, 0)
                if style.alignment == .center { shift = free / 2 } else if style.alignment == .right { shift = free }
                let rect = CGRect(x: fragmentRect.minX, y: y, width: fragmentRect.width, height: h)
                let used = CGRect(x: fragmentRect.minX + shift, y: y, width: advance + 2 * padding + indent, height: h)
                result.fragments.append(Fragment(range: range, container: index, rect: rect, used: used,
                                                 location: CGPoint(x: padding + indent + shift, y: measured.baseline), line: line,
                                                 ascent: measured.ascent, descent: measured.descent, breakLength: lineEnd - from - count, hyphenated: hyphenated))
                lastHeight = h
                y += h + style.lineSpacing
                linesHere += 1
                from = lineEnd
                result.laidOut = lineEnd
            } while from < end
            y += style.paragraphSpacing
            location = end
        }
        if result.complete && index < containers.count {
            let endsInBreak = length == 0 || { let last = text.character(at: length - 1); return TextNavigation.kind(of: last) == .newline }()
            let container = containers[index]
            if endsInBreak {
                let height = lastHeight > 0 ? lastHeight : metrics(in: NSRange(location: 0, length: 0), of: storage).height
                let padding = container.lineFragmentPadding
                result.extra = ExtraLine(container: index, rect: CGRect(x: 0, y: y, width: container.size.width, height: height),
                                         used: CGRect(x: 0, y: y, width: 2 * padding, height: height))
            } else {
                result.extra = ExtraLine(container: index, rect: CGRect(x: 0, y: result.fragments.last.map { $0.rect.maxY } ?? 0, width: 0, height: 0),
                                         used: CGRect(x: 0, y: result.fragments.last.map { $0.rect.maxY } ?? 0, width: 0, height: 0))
            }
        }
        for (i, container) in containers.enumerated() where result.fragments.contains(where: { $0.container == i }) {
            delegate?.layoutManager?(self, didCompleteLayoutFor: container, atEnd: result.complete && !result.fragments.contains { $0.container > i })
        }
        return result
    }

    @nonobjc private final func fragment(at glyph: Int) -> Fragment? {
        layout().fragments.first { NSLocationInRange(glyph, $0.range) }
    }

    // MARK: Glyphs

    @objc var numberOfGlyphs: UInt { UInt(extras.stream?.count ?? textStorage?.length ?? 0) }
    @nonobjc private final var glyphCount: Int { textStorage?.length ?? 0 }
    @objc(characterIndexForGlyphAtIndex:) func characterIndexForGlyph(at glyphIndex: UInt) -> UInt {
        guard let stream = extras.stream else { return glyphIndex }
        return Int(glyphIndex) < stream.count ? UInt(stream[Int(glyphIndex)].character) : UInt(glyphCount)
    }
    @objc(glyphIndexForCharacterAtIndex:) func glyphIndexForCharacter(at charIndex: UInt) -> UInt {
        guard let stream = extras.stream else { return charIndex }
        return UInt(stream.firstIndex { $0.character >= Int(charIndex) } ?? stream.count)
    }
    @objc(isValidGlyphIndex:) func isValidGlyphIndex(_ glyphIndex: UInt) -> Bool { glyphIndex < numberOfGlyphs }

    @objc(getFirstUnlaidCharacterIndex:glyphIndex:) func getFirstUnlaidCharacterIndex(_ charIndex: UnsafeMutablePointer<UInt>?, glyphIndex: UnsafeMutablePointer<UInt>?) {
        let done = UInt(layout().laidOut)
        charIndex?.pointee = done
        glyphIndex?.pointee = done
    }
    @objc func firstUnlaidCharacterIndex() -> UInt { UInt(layout().laidOut) }
    @objc func firstUnlaidGlyphIndex() -> UInt { UInt(layout().laidOut) }

    // MARK: Positions

    @objc(textContainerForGlyphAtIndex:effectiveRange:) func textContainer(forGlyphAt glyphIndex: UInt, effectiveRange: NSRangePointer?) -> NSTextContainer? {
        if let recorded = extras.containers.last(where: { NSLocationInRange(Int(glyphIndex), $0.range) }) { effectiveRange?.pointee = recorded.range; return recorded.container }
        guard let f = fragment(at: Int(glyphIndex)) else { return nil }
        let all = layout().fragments.filter { $0.container == f.container }
        if let first = all.first, let last = all.last { effectiveRange?.pointee = NSRange(location: first.range.location, length: NSMaxRange(last.range) - first.range.location) }
        return containers[f.container]
    }

    @objc(textContainerForGlyphAtIndex:effectiveRange:withoutAdditionalLayout:) func textContainer(forGlyphAt glyphIndex: UInt, effectiveRange: NSRangePointer?, withoutAdditionalLayout flag: Bool) -> NSTextContainer? {
        textContainer(forGlyphAt: glyphIndex, effectiveRange: effectiveRange)
    }

    /// The union of the used rectangles of the lines and the extra line in the container.
    @objc(usedRectForTextContainer:) func usedRect(for container: NSTextContainer) -> CGRect {
        guard let index = containers.firstIndex(of: container) else { return .zero }
        let l = layout()
        var rect = CGRect.null
        for f in l.fragments where f.container == index { rect = rect.union(f.used) }
        if let extra = l.extra, extra.container == index, !extra.used.isEmpty { rect = rect.union(extra.used) }
        return rect.isNull ? .zero : rect
    }

    @objc(lineFragmentRectForGlyphAtIndex:effectiveRange:) func lineFragmentRect(forGlyphAt glyphIndex: UInt, effectiveRange: NSRangePointer?) -> CGRect {
        if let recorded = extras.lines.last(where: { NSLocationInRange(Int(glyphIndex), $0.range) }) { effectiveRange?.pointee = recorded.range; return recorded.rect }
        if let f = fragment(at: Int(glyphIndex)) { effectiveRange?.pointee = f.range; return f.rect }
        if Int(glyphIndex) == glyphCount, let extra = layout().extra { effectiveRange?.pointee = NSRange(location: Int(glyphIndex), length: 0); return extra.rect }
        return .zero
    }

    @objc(lineFragmentRectForGlyphAtIndex:effectiveRange:withoutAdditionalLayout:) func lineFragmentRect(forGlyphAt glyphIndex: UInt, effectiveRange: NSRangePointer?, withoutAdditionalLayout flag: Bool) -> CGRect {
        lineFragmentRect(forGlyphAt: glyphIndex, effectiveRange: effectiveRange)
    }

    @objc(lineFragmentUsedRectForGlyphAtIndex:effectiveRange:) func lineFragmentUsedRect(forGlyphAt glyphIndex: UInt, effectiveRange: NSRangePointer?) -> CGRect {
        if let recorded = extras.lines.last(where: { NSLocationInRange(Int(glyphIndex), $0.range) }) { effectiveRange?.pointee = recorded.range; return recorded.used }
        if let f = fragment(at: Int(glyphIndex)) { effectiveRange?.pointee = f.range; return f.used }
        if Int(glyphIndex) == glyphCount, let extra = layout().extra { effectiveRange?.pointee = NSRange(location: Int(glyphIndex), length: 0); return extra.used }
        return .zero
    }

    @objc(lineFragmentUsedRectForGlyphAtIndex:effectiveRange:withoutAdditionalLayout:) func lineFragmentUsedRect(forGlyphAt glyphIndex: UInt, effectiveRange: NSRangePointer?, withoutAdditionalLayout flag: Bool) -> CGRect {
        lineFragmentUsedRect(forGlyphAt: glyphIndex, effectiveRange: effectiveRange)
    }

    @objc var extraLineFragmentRect: CGRect { extras.extraLine?.rect ?? layout().extra?.rect ?? .zero }
    @objc var extraLineFragmentUsedRect: CGRect { extras.extraLine?.used ?? layout().extra?.used ?? .zero }
    @objc var extraLineFragmentTextContainer: NSTextContainer? {
        if let recorded = extras.extraLine { return recorded.container }
        guard let extra = layout().extra, !extra.rect.isEmpty || extra.used.width > 0 else { return nil }
        return containers[extra.container]
    }

    /// The point where the glyph starts: its offset in the line from the line's text start, and the baseline.
    @objc(locationForGlyphAtIndex:) func location(forGlyphAt index: UInt) -> CGPoint {
        let glyphIndex = Int(index)
        if let recorded = extras.locations[glyphIndex] { return recorded }
        guard let f = fragment(at: glyphIndex) else { return .zero }
        let offset = CTLineGetOffsetForStringIndex(f.line, glyphIndex, nil)
        // QUIRK: an attachment's point is at its lower edge, not on the baseline; observed on Mac Catalyst 27.0, pinned by
        // runTextAttachmentLayoutTests.
        let below = layout().attachments.bounds[glyphIndex]?.minY ?? 0
        return CGPoint(x: f.location.x + offset - lineStartOffset(f), y: f.location.y - below)
    }

    /// The offset in a line's typesetter coordinates of the line's own first unit.
    @nonobjc private final func lineStartOffset(_ f: Fragment) -> CGFloat { CTLineGetOffsetForStringIndex(f.line, f.range.location, nil) }

    @objc(glyphRangeForCharacterRange:actualCharacterRange:) func glyphRange(forCharacterRange charRange: NSRange, actualCharacterRange actualCharRange: NSRangePointer?) -> NSRange {
        actualCharRange?.pointee = charRange
        return charRange
    }

    @objc(characterRangeForGlyphRange:actualGlyphRange:) func characterRange(forGlyphRange glyphRange: NSRange, actualGlyphRange: NSRangePointer?) -> NSRange {
        actualGlyphRange?.pointee = glyphRange
        return glyphRange
    }

    @objc(glyphRangeForTextContainer:) func glyphRange(for container: NSTextContainer) -> NSRange {
        guard let index = containers.firstIndex(of: container) else { return NSRange(location: 0, length: 0) }
        let mine = layout().fragments.filter { $0.container == index }
        guard let first = mine.first, let last = mine.last else { return NSRange(location: 0, length: 0) }
        return NSRange(location: first.range.location, length: NSMaxRange(last.range) - first.range.location)
    }

    /// The rectangle around the glyphs.
    /// QUIRK: on every line but the last it reaches to the container's width less the padding, and from the second line it begins at the padding; a range that ends the text after a line break takes in the extra line, whose rectangle begins at the container's left edge; observed on macOS 27.0.1 through AppKit's class of the same name, not yet on Mac Catalyst (AppKit's LayoutManagerTests pins it).
    @objc(boundingRectForGlyphRange:inTextContainer:) func boundingRect(forGlyphRange glyphRange: NSRange, in container: NSTextContainer) -> CGRect {
        guard let index = containers.firstIndex(of: container) else { return .zero }
        let l = layout()
        var rect = CGRect.null
        let padding = container.lineFragmentPadding
        let mine = l.fragments.filter { $0.container == index && NSIntersectionRange($0.range, glyphRange).length > 0 }
        for (n, f) in mine.enumerated() {
            let from = max(glyphRange.location, f.range.location), to = min(NSMaxRange(glyphRange), NSMaxRange(f.range))
            let base = f.rect.minX + f.location.x - lineStartOffset(f)
            var left = base + CTLineGetOffsetForStringIndex(f.line, from, nil)
            var right = base + CTLineGetOffsetForStringIndex(f.line, min(to, NSMaxRange(f.range) - f.breakLength), nil)
            if n > 0 && from == f.range.location { left = f.rect.minX + padding }
            if n < mine.count - 1 || (f.breakLength > 0 && to > NSMaxRange(f.range) - f.breakLength) { right = f.rect.maxX - padding }
            rect = rect.union(CGRect(x: left, y: f.rect.minY, width: max(right - left, 0), height: f.rect.height))
        }
        if let extra = l.extra, extra.container == index, extra.rect.height > 0, NSMaxRange(glyphRange) >= glyphCount, glyphRange.length > 0 || glyphCount == 0 {
            rect = rect.union(CGRect(x: 0, y: extra.rect.minY, width: 0, height: extra.rect.height))
        }
        if rect.isNull { return glyphCount == 0 ? CGRect(x: padding, y: 0, width: 0, height: l.extra?.rect.height ?? 0) : .zero }
        return rect
    }

    @objc(glyphRangeForBoundingRect:inTextContainer:) func glyphRange(forBoundingRect bounds: CGRect, in container: NSTextContainer) -> NSRange {
        guard let index = containers.firstIndex(of: container) else { return NSRange(location: 0, length: 0) }
        let hit = layout().fragments.filter { $0.container == index && $0.rect.intersects(bounds) }
        guard let first = hit.first, let last = hit.last else { return NSRange(location: 0, length: 0) }
        return NSRange(location: first.range.location, length: NSMaxRange(last.range) - first.range.location)
    }

    @objc(glyphRangeForBoundingRectWithoutAdditionalLayout:inTextContainer:) func glyphRange(forBoundingRectWithoutAdditionalLayout bounds: CGRect, in container: NSTextContainer) -> NSRange {
        glyphRange(forBoundingRect: bounds, in: container)
    }

    /// The line the point is in: the one whose rectangle holds it, the first above and the last below the lines.
    @nonobjc private final func fragment(at point: CGPoint, in container: NSTextContainer) -> Fragment? {
        guard let index = containers.firstIndex(of: container) else { return nil }
        let mine = layout().fragments.filter { $0.container == index }
        return mine.first { point.y < $0.rect.maxY } ?? mine.last
    }

    @objc(glyphIndexForPoint:inTextContainer:fractionOfDistanceThroughGlyph:) func glyphIndex(for point: CGPoint, in container: NSTextContainer, fractionOfDistanceThroughGlyph partialFraction: UnsafeMutablePointer<CGFloat>?) -> UInt {
        guard let f = fragment(at: point, in: container) else { partialFraction?.pointee = 0; return 0 }
        let base = f.rect.minX + f.location.x - lineStartOffset(f)
        var at = CTLineGetStringIndexForPosition(f.line, CGPoint(x: point.x - base, y: 0))
        if at == kCFNotFound { at = f.range.location }
        let last = max(NSMaxRange(f.range) - 1, f.range.location)
        // CoreText gives the nearest caret position; the glyph is the one the point falls in.
        if at > f.range.location, base + CTLineGetOffsetForStringIndex(f.line, at, nil) > point.x { at -= 1 }
        at = min(max(at, f.range.location), last)
        let near = base + CTLineGetOffsetForStringIndex(f.line, at, nil), far = base + CTLineGetOffsetForStringIndex(f.line, at + 1, nil)
        partialFraction?.pointee = far > near ? min(max((point.x - near) / (far - near), 0), 1) : 0
        return UInt(at)
    }

    @objc(glyphIndexForPoint:inTextContainer:) func glyphIndex(for point: CGPoint, in container: NSTextContainer) -> UInt {
        glyphIndex(for: point, in: container, fractionOfDistanceThroughGlyph: nil)
    }

    /// The character of the glyph under the point, and how far through that glyph the point is.
    /// QUIRK: this is the glyph under the point, not the nearest insertion point, so past the end of a line it is the line's last character
    /// (its space or line break included) with a fraction of 1; observed on Mac Catalyst 27.0 with "Hello world foo" in a 60 point wide container, pinned by TextKitTests.
    @objc(characterIndexForPoint:inTextContainer:fractionOfDistanceBetweenInsertionPoints:) func characterIndex(for point: CGPoint, in container: NSTextContainer, fractionOfDistanceBetweenInsertionPoints partialFraction: UnsafeMutablePointer<CGFloat>?) -> UInt {
        characterIndexForGlyph(at: glyphIndex(for: point, in: container, fractionOfDistanceThroughGlyph: partialFraction))
    }

    // MARK: Fonts

    // MARK: Drawing

    /// Fills the background color of the text, the origin of the container at the point.
    @objc(drawBackgroundForGlyphRange:atPoint:) func drawBackground(forGlyphRange glyphsToShow: NSRange, at origin: CGPoint) {
        guard let storage = textStorage, let context = GraphicsContexts.current else { return }
        for f in layout().fragments where NSIntersectionRange(f.range, glyphsToShow).length > 0 {
            let part = NSIntersectionRange(f.range, glyphsToShow)
            storage.enumerateAttribute(TextKeys.backgroundColor, in: part, options: []) { value, run, _ in
                guard let color = value as? UIColor else { return }
                let base = f.rect.minX + f.location.x - lineStartOffset(f)
                let left = base + CTLineGetOffsetForStringIndex(f.line, run.location, nil)
                let right = base + CTLineGetOffsetForStringIndex(f.line, min(NSMaxRange(run), NSMaxRange(f.range) - f.breakLength), nil)
                context.setFillColor(color.cgColor)
                context.fill(CGRect(x: origin.x + left, y: origin.y + f.rect.minY, width: right - left, height: f.rect.height))
            }
        }
    }

    /// Draws the text, the origin of the container at the point.
    @objc(drawGlyphsForGlyphRange:atPoint:) func drawGlyphs(forGlyphRange glyphsToShow: NSRange, at origin: CGPoint) {
        guard let storage = textStorage else { return }
        let attachments = layout().attachments
        var drawn: NSAttributedString = storage
        if let drawnAttributes {
            let changed = NSMutableAttributedString(attributedString: storage)
            drawnAttributes(changed)
            drawn = changed
        }
        let whole = attachments.making(roomIn: textKitPrepared(drawn))
        var text = TextLayout()
        for f in layout().fragments where NSIntersectionRange(f.range, glyphsToShow).length > 0 {
            let count = f.range.length - f.breakLength
            guard count > 0 else { continue }
            var content = whole.attributedSubstring(from: NSRange(location: f.range.location, length: count))
            if f.hyphenated {
                let ended = NSMutableAttributedString(attributedString: content)
                ended.append(NSAttributedString(string: "-", attributes: content.attributes(at: count - 1, effectiveRange: nil)))
                content = ended
            }
            let line = CTLineCreateWithAttributedString(content)
            text.lines.append(TextLine(line: line, x: f.rect.minX + f.location.x, top: f.rect.minY, ascent: f.ascent, descent: f.descent.rounded(),
                                       height: f.rect.height, width: f.used.width))
        }
        upright(at: CGPoint(x: origin.x, y: origin.y)) { render(text, top: 0, context: $0) }
        for (index, attachment) in textAttachments(in: storage) where NSLocationInRange(index, glyphsToShow) && !(showsAttachmentView?(attachment) ?? false) {
            guard let f = fragment(at: index), let bounds = attachments.bounds[index] else { continue }
            let place = location(forGlyphAt: UInt(index))
            let frame = CGRect(x: origin.x + f.rect.minX + place.x, y: origin.y + f.rect.minY + place.y - bounds.height, width: bounds.width, height: bounds.height)
            (attachment.image(forBounds: bounds, textContainer: containers[f.container], characterIndex: UInt(index)))?.draw(in: frame)
        }
    }

    // MARK: Glyphs and drawing

    /// Whether suspicious text limits layout.
    @objc var limitsLayoutForSuspiciousContents: Bool {
        get { extras.limitsSuspicious }
        set { extras.limitsSuspicious = newValue }
    }

    // MARK: Glyphs

    @objc(setGlyphs:properties:characterIndexes:font:forGlyphRange:)
    func setGlyphs(_ glyphs: UnsafePointer<CGGlyph>, properties props: UnsafePointer<NSLayoutManager.GlyphProperty>, characterIndexes charIndexes: UnsafePointer<UInt>, font aFont: UIFont, forGlyphRange glyphRange: NSRange) {
        var list = materializedGlyphs()
        let range = NSIntersectionRange(glyphRange, NSRange(location: 0, length: list.count))
        let made = (0..<glyphRange.length).map { i in
            GlyphEntry(glyph: glyphs[i], character: Int(charIndexes[i]), property: props[i], notShown: props[i].contains(.controlCharacter) || props[i].contains(.null))
        }
        list.replaceSubrange(range.location..<NSMaxRange(range), with: made)
        extras.stream = list
    }

    @objc(CGGlyphAtIndex:isValidIndex:) func cgGlyph(at glyphIndex: UInt, isValidIndex: UnsafeMutablePointer<ObjCBool>?) -> CGGlyph {
        let entry = glyphEntry(at: Int(glyphIndex))
        isValidIndex?.pointee = ObjCBool(entry != nil)
        return entry?.glyph ?? 0
    }

    @objc(CGGlyphAtIndex:) func cgGlyph(at glyphIndex: UInt) -> CGGlyph { glyphEntry(at: Int(glyphIndex))?.glyph ?? 0 }

    @objc(propertyForGlyphAtIndex:) func propertyForGlyph(at glyphIndex: UInt) -> NSLayoutManager.GlyphProperty {
        glyphEntry(at: Int(glyphIndex))?.property ?? []
    }

    @objc(getGlyphsInRange:glyphs:properties:characterIndexes:bidiLevels:)
    func getGlyphs(in glyphRange: NSRange, glyphs glyphBuffer: UnsafeMutablePointer<CGGlyph>?, properties props: UnsafeMutablePointer<NSLayoutManager.GlyphProperty>?,
                   characterIndexes charIndexBuffer: UnsafeMutablePointer<UInt>?, bidiLevels bidiLevelBuffer: UnsafeMutablePointer<UInt8>?) -> UInt {
        let range = NSIntersectionRange(glyphRange, NSRange(location: 0, length: Int(numberOfGlyphs)))
        for i in 0..<range.length {
            guard let entry = glyphEntry(at: range.location + i) else { continue }
            glyphBuffer?[i] = entry.glyph
            props?[i] = entry.property
            charIndexBuffer?[i] = UInt(entry.character)
            bidiLevelBuffer?[i] = entry.bidiLevel
        }
        return UInt(range.length)
    }

    @objc(setNotShownAttribute:forGlyphAtIndex:) func setNotShownAttribute(_ flag: Bool, forGlyphAt glyphIndex: UInt) {
        changeGlyph(at: Int(glyphIndex)) { $0.notShown = flag }
    }

    @objc(setDrawsOutsideLineFragment:forGlyphAtIndex:) func setDrawsOutsideLineFragment(_ flag: Bool, forGlyphAt glyphIndex: UInt) {
        changeGlyph(at: Int(glyphIndex)) { $0.drawsOutside = flag }
    }

    @objc(setAttachmentSize:forGlyphRange:) func setAttachmentSize(_ attachmentSize: CGSize, forGlyphRange glyphRange: NSRange) {
        for index in glyphRange.location..<NSMaxRange(glyphRange) { changeGlyph(at: index) { $0.attachmentSize = attachmentSize } }
    }

    @objc(notShownAttributeForGlyphAtIndex:) func notShownAttribute(forGlyphAt glyphIndex: UInt) -> Bool { glyphEntry(at: Int(glyphIndex))?.notShown ?? false }

    @objc(drawsOutsideLineFragmentForGlyphAtIndex:) func drawsOutsideLineFragment(forGlyphAt glyphIndex: UInt) -> Bool { glyphEntry(at: Int(glyphIndex))?.drawsOutside ?? false }

    @objc(attachmentSizeForGlyphAtIndex:) func attachmentSize(forGlyphAt glyphIndex: UInt) -> CGSize {
        if let size = glyphEntry(at: Int(glyphIndex))?.attachmentSize, size.width >= 0 { return size }
        return layout().attachments.bounds[Int(glyphIndex)]?.size ?? CGSize(width: -1, height: -1)
    }

    @objc(truncatedGlyphRangeInLineFragmentForGlyphAtIndex:) func truncatedGlyphRange(inLineFragmentForGlyphAt glyphIndex: UInt) -> NSRange {
        NSRange(location: NSNotFound, length: 0)
    }

    /// QUIRK: a tab ends the run before it and starts no run of its own: in "Hello world<tab>x<newline>" the glyph at 3 gives {0, 11}; observed on macOS 27.0.1 through AppKit's class of the same name, not yet on Mac Catalyst (AppKit's LayoutManagerGlyphTests pins it).
    @objc(rangeOfNominallySpacedGlyphsContainingIndex:) func range(ofNominallySpacedGlyphsContaining index: UInt) -> NSRange {
        let glyphIndex = Int(index)
        var lineRange = NSRange()
        _ = lineFragmentRect(forGlyphAt: index, effectiveRange: &lineRange)
        guard let storage = textStorage, lineRange.length > 0 else { return NSRange(location: glyphIndex, length: 0) }
        let text = storage.string as NSString
        func stops(_ i: Int) -> Bool { let u = text.character(at: i); return u == 0x09 || u == 0x0a || u == 0x0d || u == 0x2028 || u == 0x2029 }
        var start = glyphIndex
        while start > lineRange.location && !stops(start - 1) { start -= 1 }
        var end = glyphIndex
        while end < NSMaxRange(lineRange) && !stops(end) { end += 1 }
        return NSRange(location: start, length: end - start)
    }

    @objc(fractionOfDistanceThroughGlyphForPoint:inTextContainer:) func fractionOfDistanceThroughGlyph(for point: CGPoint, in container: NSTextContainer) -> CGFloat {
        var fraction: CGFloat = 0
        _ = glyphIndex(for: point, in: container, fractionOfDistanceThroughGlyph: &fraction)
        return fraction
    }

    @objc(getLineFragmentInsertionPointsForCharacterAtIndex:alternatePositions:inDisplayOrder:positions:characterIndexes:)
    func getLineFragmentInsertionPoints(forCharacterAt charIndex: UInt, alternatePositions aFlag: Bool, inDisplayOrder dFlag: Bool,
                                        positions: UnsafeMutablePointer<CGFloat>?, characterIndexes charIndexes: UnsafeMutablePointer<UInt>?) -> UInt {
        var lineRange = NSRange()
        let rect = lineFragmentRect(forGlyphAt: charIndex, effectiveRange: &lineRange)
        guard lineRange.length > 0, let container = textContainer(forGlyphAt: charIndex, effectiveRange: nil) else { return 0 }
        let last = NSMaxRange(lineRange) - (lineEndsInBreak(lineRange) ? 1 : 0)
        var count = 0
        for index in lineRange.location...last {
            let x: CGFloat
            if index < NSMaxRange(lineRange) {
                x = rect.minX + location(forGlyphAt: UInt(index)).x + (lineFragmentUsedRect(forGlyphAt: UInt(index), effectiveRange: nil).minX - rect.minX)
            } else {
                x = boundingRect(forGlyphRange: NSRange(location: lineRange.location, length: index - lineRange.location), in: container).maxX
            }
            positions?[count] = x
            charIndexes?[count] = UInt(index)
            count += 1
        }
        return UInt(count)
    }

    @objc(enumerateLineFragmentsForGlyphRange:usingBlock:)
    func enumerateLineFragments(forGlyphRange glyphRange: NSRange, using block: @escaping (CGRect, CGRect, NSTextContainer, NSRange, UnsafeMutablePointer<ObjCBool>) -> Void) {
        var glyph = glyphRange.location
        let end = min(NSMaxRange(glyphRange), Int(numberOfGlyphs))
        var stop: ObjCBool = false
        while glyph < end && !stop.boolValue {
            var lineRange = NSRange()
            let rect = lineFragmentRect(forGlyphAt: UInt(glyph), effectiveRange: &lineRange)
            guard lineRange.length > 0, let container = textContainer(forGlyphAt: UInt(glyph), effectiveRange: nil) else { break }
            let used = lineFragmentUsedRect(forGlyphAt: UInt(glyph), effectiveRange: nil)
            block(rect, used, container, lineRange, &stop)
            glyph = NSMaxRange(lineRange)
        }
    }

    @objc(enumerateEnclosingRectsForGlyphRange:withinSelectedGlyphRange:inTextContainer:usingBlock:)
    func enumerateEnclosingRects(forGlyphRange glyphRange: NSRange, withinSelectedGlyphRange selectedRange: NSRange, in textContainer: NSTextContainer,
                                 using block: @escaping (CGRect, UnsafeMutablePointer<ObjCBool>) -> Void) {
        var stop: ObjCBool = false
        for rect in enclosingRects(forGlyphRange: glyphRange, in: textContainer) {
            block(rect, &stop)
            if stop.boolValue { break }
        }
    }

    // MARK: What a typesetter records

    @objc(setTextContainer:forGlyphRange:) func setTextContainer(_ container: NSTextContainer, forGlyphRange glyphRange: NSRange) {
        extras.containers.removeAll { NSIntersectionRange($0.range, glyphRange).length > 0 }
        extras.containers.append((glyphRange, container))
    }

    @objc(setLineFragmentRect:forGlyphRange:usedRect:) func setLineFragmentRect(_ fragmentRect: CGRect, forGlyphRange glyphRange: NSRange, usedRect: CGRect) {
        extras.lines.removeAll { NSIntersectionRange($0.range, glyphRange).length > 0 }
        extras.lines.append(RecordedLine(range: glyphRange, rect: fragmentRect, used: usedRect))
    }

    @objc(setExtraLineFragmentRect:usedRect:textContainer:) func setExtraLineFragmentRect(_ fragmentRect: CGRect, usedRect: CGRect, textContainer container: NSTextContainer) {
        extras.extraLine = (fragmentRect, usedRect, container)
    }

    @objc(setLocation:forStartOfGlyphRange:) func setLocation(_ location: CGPoint, forStartOfGlyphRange glyphRange: NSRange) {
        extras.locations[glyphRange.location] = location
    }

    // MARK: Temporary attributes

    @nonobjc private final var temporaryStore: NSMutableAttributedString { extras.temporaryAttributes(length: textStorage?.length ?? 0) }

    /// Clamps a range to the text.
    @nonobjc private final func clamped(_ range: NSRange) -> NSRange {
        NSIntersectionRange(range, NSRange(location: 0, length: textStorage?.length ?? 0))
    }

    // UIKit's layout manager has no temporary attributes; the TextKit 2 layout
    // manager kept over this one keeps its rendering attributes with these.

    @nonobjc final func setTemporaryAttributes(_ attrs: [NSAttributedString.Key: Any], forCharacterRange charRange: NSRange) {
        let range = clamped(charRange)
        guard range.length > 0 else { return }
        temporaryStore.setAttributes(attrs, range: range)
        invalidateDisplay(forCharacterRange: range)
    }

    @nonobjc final func addTemporaryAttributes(_ attrs: [NSAttributedString.Key: Any], forCharacterRange charRange: NSRange) {
        let range = clamped(charRange)
        guard range.length > 0 else { return }
        temporaryStore.addAttributes(attrs, range: range)
        invalidateDisplay(forCharacterRange: range)
    }

    @nonobjc final func addTemporaryAttribute(_ attrName: NSAttributedString.Key, value: Any, forCharacterRange charRange: NSRange) {
        addTemporaryAttributes([attrName: value], forCharacterRange: charRange)
    }

    @nonobjc final func removeTemporaryAttribute(_ attrName: NSAttributedString.Key, forCharacterRange charRange: NSRange) {
        let range = clamped(charRange)
        guard range.length > 0 else { return }
        temporaryStore.removeAttribute(attrName, range: range)
        invalidateDisplay(forCharacterRange: range)
    }

    @nonobjc final func temporaryAttributes(atCharacterIndex index: UInt, longestEffectiveRange range: NSRangePointer?, in rangeLimit: NSRange) -> [NSAttributedString.Key: Any] {
        let store = temporaryStore
        let location = Int(index)
        guard location < store.length else { return [:] }
        return store.attributes(at: location, longestEffectiveRange: range, in: NSIntersectionRange(rangeLimit, NSRange(location: 0, length: store.length)))
    }

    // MARK: Drawing

    @objc(showCGGlyphs:positions:count:font:textMatrix:attributes:inContext:)
    func showCGGlyphs(_ glyphs: UnsafePointer<CGGlyph>, positions: UnsafePointer<CGPoint>, count glyphCount: Int, font: UIFont, textMatrix: CGAffineTransform,
                      attributes: [NSAttributedString.Key: Any], in CGContext: CGContext) {
        guard glyphCount > 0 else { return }
        CGContext.saveGState()
        CGContext.setFillColor((attributes[.foregroundColor] as? UIColor ?? UIColor.black).cgColor)
        CGContext.textMatrix = textMatrix
        CTFontDrawGlyphs(coreTextFont(font), glyphs, positions, glyphCount, CGContext)
        CGContext.restoreGState()
    }

    @objc(fillBackgroundRectArray:count:forCharacterRange:color:)
    func fillBackgroundRectArray(_ rectArray: UnsafePointer<CGRect>, count rectCount: UInt, forCharacterRange charRange: NSRange, color: UIColor) {
        guard let context = GraphicsContexts.current else { return }
        context.setFillColor(color.cgColor)
        for i in 0..<Int(rectCount) { context.fill(rectArray[i]) }
    }

    /// The left and right of the glyphs in their line, in the container.
    @nonobjc private final func span(of glyphRange: NSRange, lineGlyphRange: NSRange) -> (left: CGFloat, right: CGFloat)? {
        guard let container = textContainer(forGlyphAt: UInt(glyphRange.location), effectiveRange: nil) else { return nil }
        var part = NSIntersectionRange(glyphRange, lineGlyphRange)
        if lineEndsInBreak(lineGlyphRange), NSMaxRange(part) == NSMaxRange(lineGlyphRange) { part.length = max(part.length - 1, 0) }
        guard part.length > 0 else { return nil }
        let box = boundingRect(forGlyphRange: part, in: container)
        return (box.minX, box.minX + boundingRect(forGlyphRange: part, in: container).width)
    }

    /// The font of the first glyph of the range.
    @nonobjc private final func font(at glyphIndex: Int) -> UIFont {
        let index = characterIndexForGlyph(at: UInt(glyphIndex))
        return textStorage?.attribute(.font, at: Int(index), effectiveRange: nil) as? UIFont ?? textKitDefaultFont()
    }

    /// Draws a rule along the glyphs, `drop` below the baseline, in the color of the attribute or the text.
    @nonobjc private final func drawRule(_ style: NSUnderlineStyle, colorKey: NSAttributedString.Key, glyphRange: NSRange, baselineOffset: CGFloat, drop: CGFloat,
                                         lineRect: CGRect, lineGlyphRange: NSRange, origin: CGPoint) {
        guard style.rawValue != 0, let span = span(of: glyphRange, lineGlyphRange: lineGlyphRange), let storage = textStorage else { return }
        let index = Int(characterIndexForGlyph(at: UInt(glyphRange.location)))
        let face = coreTextFont(font(at: glyphRange.location))
        let color = (storage.attribute(colorKey, at: index, effectiveRange: nil) as? UIColor ?? storage.attribute(.foregroundColor, at: index, effectiveRange: nil) as? UIColor ?? .black).cgColor
        let thickness = max(CTFontGetUnderlineThickness(face), 0.5)
        let baseline = lineRect.minY + baselineOffset
        upright(at: CGPoint(x: origin.x, y: origin.y)) { inner in
            rule(inner, style: style.rawValue, color: color, x: span.left, top: -(baseline + drop), width: span.right - span.left, thickness: thickness)
        }
    }

    @objc(drawUnderlineForGlyphRange:underlineType:baselineOffset:lineFragmentRect:lineFragmentGlyphRange:containerOrigin:)
    func drawUnderline(forGlyphRange glyphRange: NSRange, underlineType underlineVal: NSUnderlineStyle, baselineOffset: CGFloat, lineFragmentRect lineRect: CGRect,
                       lineFragmentGlyphRange lineGlyphRange: NSRange, containerOrigin: CGPoint) {
        let face = coreTextFont(font(at: glyphRange.location))
        drawRule(underlineVal, colorKey: TextKeys.underlineColor, glyphRange: glyphRange, baselineOffset: baselineOffset, drop: (-CTFontGetUnderlinePosition(face)).rounded(.up),
                 lineRect: lineRect, lineGlyphRange: lineGlyphRange, origin: containerOrigin)
    }

    @objc(underlineGlyphRange:underlineType:lineFragmentRect:lineFragmentGlyphRange:containerOrigin:)
    func underlineGlyphRange(_ glyphRange: NSRange, underlineType underlineVal: NSUnderlineStyle, lineFragmentRect lineRect: CGRect, lineFragmentGlyphRange lineGlyphRange: NSRange,
                             containerOrigin: CGPoint) {
        drawUnderline(forGlyphRange: glyphRange, underlineType: underlineVal, baselineOffset: location(forGlyphAt: UInt(glyphRange.location)).y, lineFragmentRect: lineRect,
                      lineFragmentGlyphRange: lineGlyphRange, containerOrigin: containerOrigin)
    }

    @objc(drawStrikethroughForGlyphRange:strikethroughType:baselineOffset:lineFragmentRect:lineFragmentGlyphRange:containerOrigin:)
    func drawStrikethrough(forGlyphRange glyphRange: NSRange, strikethroughType strikethroughVal: NSUnderlineStyle, baselineOffset: CGFloat, lineFragmentRect lineRect: CGRect,
                           lineFragmentGlyphRange lineGlyphRange: NSRange, containerOrigin: CGPoint) {
        let face = coreTextFont(font(at: glyphRange.location))
        drawRule(strikethroughVal, colorKey: TextKeys.strikethroughColor, glyphRange: glyphRange, baselineOffset: baselineOffset, drop: -(CTFontGetXHeight(face) / 2).rounded(.up),
                 lineRect: lineRect, lineGlyphRange: lineGlyphRange, origin: containerOrigin)
    }

    @objc(strikethroughGlyphRange:strikethroughType:lineFragmentRect:lineFragmentGlyphRange:containerOrigin:)
    func strikethroughGlyphRange(_ glyphRange: NSRange, strikethroughType strikethroughVal: NSUnderlineStyle, lineFragmentRect lineRect: CGRect, lineFragmentGlyphRange lineGlyphRange: NSRange,
                                 containerOrigin: CGPoint) {
        drawStrikethrough(forGlyphRange: glyphRange, strikethroughType: strikethroughVal, baselineOffset: location(forGlyphAt: UInt(glyphRange.location)).y, lineFragmentRect: lineRect,
                          lineFragmentGlyphRange: lineGlyphRange, containerOrigin: containerOrigin)
    }

    // MARK: Invalidation, deprecated forms

}

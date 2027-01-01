import Foundation
import CoreText
import UIKitPrivate

// Layout is made lazily, for the whole text, when something asks for a
// position or a size, and dropped when the text or a container changes
// (TextKitLayout.swift makes it). There is one glyph for each UTF-16 unit of
// text.

@objc @implementation
extension NSLayoutManager {
    private weak var delegateObject: (any NSLayoutManagerDelegate)?
    private var containers: [NSTextContainer] = []
    @nonobjc private var layoutCache: TextLayoutResult?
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
        didSet {
            guard measuresAsTextKit2 != oldValue || placesAsTextKit2 != measuresAsTextKit2 else { return }
            placesAsTextKit2 = measuresAsTextKit2
            dropLayout()
        }
    }

    /// Whether lines are placed as TextKit 2 places them, for the layout under a TextKit 2 layout manager, unless a text view
    /// that has none any more uses it.
    @nonobjc final var placesAsTextKit2 = false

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
    /// points, as drawn text has them, the fall with the font's leading, as it is.
    /// QUIRK: a line of 12-point Times New Roman is 14.51 points tall (11, 3 and its leading of 0.51) with its baseline
    /// 11 down, where drawn text gives it 14; observed with `lineFragmentRect(forGlyphAt:effectiveRange:)`,
    /// `usedRect(for:)` and `location(forGlyphAt:)` for 60 fonts at 28 sizes on Mac Catalyst 27.0, pinned by
    /// FontMetricsTests.
    /// QUIRK: the leading counts with the fall of its own font: a line of Helvetica (19, 5) and Hiragino Sans (18, 2 and a
    /// leading of 10) of 20 points is 31 tall. Observed as above, pinned by runStandInLineTests.
    /// QUIRK: the font that stands in for a character another lacks, which the text storage gives it, has its own height: a Han
    /// character alone in 20-point Helvetica has a line 28 points tall, as PingFang SC has, and a letter of Helvetica one of 24.
    /// Where the storage keeps the first font under `NSOriginalFont`, and in TextKit 2, string drawing and a text view, the line is as
    /// high as that one. Observed with `lineFragmentRect(forGlyphAt:effectiveRange:)` for 40 characters in 16 fonts on Mac Catalyst 27.0,
    /// pinned by runStandInLineTests and runFixedStorageTests.
    /// QUIRK: text raised or lowered by its `baselineOffset` makes its line so much higher, over the baseline or under it: 29 points instead
    /// of 24 for a letter of 20-point Menlo beside one raised by 5. In TextKit 2 raised text needs so much less under the baseline too, and a line
    /// that is raised whole stays 24 high. The break at a line's end takes no part. Observed as above and with `typographicBounds`, pinned by
    /// runRaisedLineTests.
    /// QUIRK: a text view that still has its TextKit 2 layout manager gives a line of the 10-point system font 12 points
    /// (its descent of 2.11 rounded down), and 13 once its TextKit 1 layout manager has been asked for; observed with
    /// `sizeThatFits(_:)` before and after reading `layoutManager` on Mac Catalyst 27.0, pinned by FontMetricsTests.
    @nonobjc private final func metrics(in range: NSRange, of storage: NSTextStorage, attachments: [Int: CGRect] = [:]) -> TextLineRoom {
        var room = FontLine(ascent: 0, descent: 0)
        var withoutLeading = room
        var ascent: CGFloat = 0, descent: CGFloat = 0
        let turned = turnedText
        // QUIRK: the line of nothing but a break is as tall as in horizontal text, and its point at its lower edge; observed on Mac
        // Catalyst 27.0, pinned by runVerticalTextTests.
        let isEmpty = range.length == 0 || range.length == 1 && TextNavigation.kind(of: (storage.string as NSString).character(at: range.location)) == .newline
        func take(_ font: UIFont, verticalForms: Bool, raise: Double = 0) {
            let line = measuresAsTextKit2 ? font.textKit2Line : font.drawnLine, leading = usesFontLeading ? Double(font.leading) : 0
            func taken(_ leading: Double) -> FontLine {
                isEmpty && !placesAsTextKit2 ? FontLine(ascent: line.ascent, descent: line.descent + leading).raised(by: raise, lessUnder: true)
                    : turned.room(of: font, line: line, leading: leading, verticalForms: verticalForms, raisedBy: raise).line
            }
            room = room.joined(with: taken(leading))
            withoutLeading = withoutLeading.joined(with: taken(0))
            if placesAsTextKit2, turned.isVertical || verticalForms || raise != 0 {
                ascent = max(ascent, CGFloat(taken(0).ascent)); descent = max(descent, CGFloat(taken(0).descent))
            } else {
                ascent = max(ascent, font.ascender); descent = max(descent, -font.descender)
            }
        }
        if range.length == 0 || storage.length == 0 {
            take(textKitDefaultFont(), verticalForms: false)
        } else {
            let forms = NSAttributedString.Key(kCTVerticalFormsAttributeName as String)
            enumerateLineFonts(of: storage, in: range) { font, part in
                storage.enumerateAttribute(forms, in: part, options: []) { asked, part, _ in
                    // A font for vertical text that stands in for another has its own measures.
                    let isVertical = turned.goesByVerticalMeasures(asked), own = storage.attribute(.font, at: part.location, effectiveRange: nil) as? UIFont
                    let font = (isVertical && own?.coreTextFont.verticalRise != nil ? own : font) ?? textKitDefaultFont()
                    storage.enumerateAttribute(TextKeys.baselineOffset, in: part, options: []) { value, part, _ in
                        let raise = (value as? NSNumber)?.doubleValue ?? 0
                        let isBreak = raise != 0 && !isEmpty && part.length == 1 && TextNavigation.kind(of: (storage.string as NSString).character(at: part.location)) == .newline
                        take(font, verticalForms: isVertical, raise: isBreak ? 0 : raise)
                    }
                }
            }
            // QUIRK: a line is as tall as the attachment above the baseline and below it, where that is more than its
            // fonts, and the baseline moves with it; observed with pictures of several heights and offsets on Mac
            // Catalyst 27.0, pinned by runTextAttachmentLayoutTests.
            for (index, bounds) in attachments where NSLocationInRange(index, range) {
                let taken = FontLine(ascent: Double(max(bounds.maxY, 0)), descent: Double(max(-bounds.minY, 0)))
                room = room.joined(with: taken)
                withoutLeading = withoutLeading.joined(with: taken)
            }
        }
        let baseline = isEmpty && range.length > 0 && turned.isVertical && !placesAsTextKit2 ? room.height : room.ascent
        return TextLineRoom(height: CGFloat(room.height), baseline: CGFloat(baseline), ascent: ascent, descent: descent, leading: CGFloat(room.height - withoutLeading.height))
    }

    /// How the characters stand in the lines.
    @nonobjc private final var turnedText: TurnedText { TurnedText(in: containers, isTextKit2: placesAsTextKit2) }

    /// The text as Core Text is to see it.
    @nonobjc final func prepared(_ text: NSAttributedString) -> NSAttributedString {
        let prepared = textKitPrepared(text, asTextKit1: !placesAsTextKit2)
        return turnedText.marked(prepared, from: text)
    }

    @nonobjc final func layout() -> TextLayoutResult {
        if let layoutCache { return layoutCache }
        let result = TextLayoutResult()
        layoutCache = result
        guard let storage = textStorage, !containers.isEmpty else { return result }
        for (index, attachment) in textAttachments(in: storage) {
            let line = CGRect(x: 0, y: 0, width: containers[0].size.width - 2 * containers[0].lineFragmentPadding, height: .greatestFiniteMagnitude)
            result.attachments.bounds[index] = attachmentViewBounds?(attachment, index, line)
                ?? attachment.attachmentBounds(for: containers[0], proposedLineFragment: line, glyphPosition: .zero, characterIndex: UInt(index))
        }
        TextLayoutPass(storage: storage, containers: containers, result: result, hyphenation: (hyphenates, hyphenation), isTextKit2: placesAsTextKit2,
                       goesByLastLetter: placesAsTextKit2 && !measuresAsTextKit2, hooks: TextLayoutHooks(self), prepared: prepared(storage)) { [unowned self] range in
            metrics(in: range, of: storage, attachments: result.attachments.bounds)
        }.run()
        result.isInOrder = zip(result.fragments, result.fragments.dropFirst()).allSatisfy { NSMaxRange($0.range) <= $1.range.location }
        for (i, container) in containers.enumerated() where result.fragments.contains(where: { $0.container == i }) {
            delegate?.layoutManager?(self, didCompleteLayoutFor: container, atEnd: result.complete && !result.fragments.contains { $0.container > i })
        }
        return result
    }

    @nonobjc final func fragment(at glyph: Int) -> TextFragment? { layout().fragment(at: glyph) }

    // MARK: Glyphs

    /// How many containers, characters and glyphs there are.
    @objc(_compatDescription) private func compatDescription() -> String {
        String(format: "<%@: 0x%lx>\n    %ld containers, text backing has %ld characters\n    Currently holding %ld glyphs.\n",
               NSStringFromClass(type(of: self)) as NSString, unsafeBitCast(self, to: Int.self), containers.count, textStorage?.length ?? 0, Int(numberOfGlyphs))
    }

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
        if let effectiveRange { effectiveRange.pointee = self.glyphRange(for: containers[f.container]) }
        return containers[f.container]
    }

    @objc(textContainerForGlyphAtIndex:effectiveRange:withoutAdditionalLayout:) func textContainer(forGlyphAt glyphIndex: UInt, effectiveRange: NSRangePointer?, withoutAdditionalLayout flag: Bool) -> NSTextContainer? {
        textContainer(forGlyphAt: glyphIndex, effectiveRange: effectiveRange)
    }

    /// The union of the used rectangles of the lines and the extra line in the container.
    /// QUIRK: a block or a table is counted with the room of its layers where the container's text starts or ends with it, and
    /// by its lines alone between other text; observed on Mac Catalyst 27.0, pinned by runTextBlockLayoutTests.
    /// QUIRK: in a text view that scrolls, and sets no number of lines, each line counts with the whole width it could take,
    /// unless some of the text is in blocks: `ab` in a container 110 points wide takes all of them, and 22.04 once scrolling is
    /// off. Observed on Mac Catalyst 27.0, pinned by runScrollingTextUsedRectTests.
    @objc(usedRectForTextContainer:) func usedRect(for container: NSTextContainer) -> CGRect {
        guard let index = containers.firstIndex(of: container) else { return .zero }
        let l = layout()
        var rect = CGRect.null
        let countsRoom = container.showingView?.isScrollEnabled == true && container.maximumNumberOfLines == 0 && l.frames.isEmpty
        for f in l.fragments where f.container == index {
            rect = rect.union(countsRoom ? CGRect(x: f.rect.minX, y: f.used.minY, width: f.rect.width, height: f.used.height) : f.used)
        }
        rect = rect.union(l.outerFrames(in: index))
        if let extra = l.extra, extra.container == index, extra.used.height > 0 { rect = rect.union(extra.used) }
        return rect.isNull ? .zero : rect
    }

    /// How far from the start of the line at a character its tab stops are measured.
    @nonobjc final func tabOffset(ofLineAt character: Int) -> CGFloat { fragment(at: character)?.tabOffset ?? 0 }

    /// The characters of each line and where it starts and ends from top to bottom.
    @nonobjc final func lineRanges() -> [(range: NSRange, top: CGFloat, bottom: CGFloat)] { layout().fragments.map { ($0.range, $0.used.minY, $0.used.maxY) } }

    /// The lines of a container that string drawing with blocks in the text shows, and their room from the corner: those that
    /// start above the bottom, the first in any case, and at most a number of them (0 for any).
    /// QUIRK: a block counts with its layers and its width only where all of its lines are shown; observed with `boundingRect`,
    /// the bounds of a drawing context and labels on Mac Catalyst 27.0, pinned by runTextBlockLayoutTests.
    @nonobjc final func blockText(in container: NSTextContainer, bottom: CGFloat, lines: Int, isCut: Bool = false) -> (glyphs: NSRange, size: CGSize) {
        let l = layout()
        guard let index = containers.firstIndex(of: container) else { return (NSRange(location: 0, length: 0), .zero) }
        let mine = l.fragments.filter { $0.container == index }
        let count = min(mine.prefix { $0.rect.minY < bottom }.count, lines > 0 ? lines : mine.count)
        let shown = mine.prefix(max(count, 1))
        guard let first = shown.first, let last = shown.last else { return (NSRange(location: 0, length: 0), .zero) }
        let glyphs = NSRange(location: first.range.location, length: NSMaxRange(last.range) - first.range.location)
        let blocks = l.frames.filter { $0.frame.page == index && $0.frame.depth == 0 && NSIntersectionRange($0.characters, glyphs).length == $0.characters.length && !(isCut && NSMaxRange($0.characters) == NSMaxRange(glyphs)) }
        let hasTable = blocks.contains { if case .table = $0.frame.owner { return true } else { return false } }
        var used = shown.reduce(CGRect.null) { $0.union($1.used) }
        if shown.count == l.fragments.count, !isCut {
            used = used.union(l.outerFrames(in: index))
            if let extra = l.extra, extra.container == index { used = used.union(extra.used) }
        }
        let right = blocks.map { CGFloat($0.frame.bounds.maxX) }.max() ?? 0, end = blocks.map { CGFloat($0.frame.bounds.maxY) }.max() ?? 0
        return (glyphs, CGSize(width: hasTable && blocks.isEmpty ? container.size.width : max(used.maxX, right), height: max(used.maxY, end)))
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
        // QUIRK: an attachment's point is at its lower edge, not on the baseline; observed on Mac Catalyst 27.0, pinned by
        // runTextAttachmentLayoutTests.
        let below = layout().attachments.bounds[glyphIndex]?.minY ?? 0
        if !measuresAsTextKit2, f.breakLength == f.range.length, f.range.length > 0 {
            // QUIRK: a break alone on its line is at the line's lower edge; observed on Mac Catalyst 27.0, pinned by runGlyphQuestionTests.
            return CGPoint(x: f.ends(of: glyphIndex).left - f.rect.minX, y: f.used.maxY - f.rect.minY)
        }
        if !measuresAsTextKit2, !placesAsTextKit2, extras.stream == nil, defaultGlyph(at: glyphIndex)?.property == .null {
            // QUIRK: a character that is part of the glyph before it is where that ends; observed as the glyph at the same place.
            var last = glyphIndex
            while last + 1 < NSMaxRange(f.range) - f.breakLength, defaultGlyph(at: last + 1)?.property == .null { last += 1 }
            let end = f.ends(of: last)
            return CGPoint(x: (f.ends?[last]?.rightToLeft == true ? end.left : end.right) - f.rect.minX, y: f.origin.y + drop(ofGlyphAt: glyphIndex, in: f) - below)
        }
        return CGPoint(x: f.ends(of: glyphIndex).left - f.rect.minX, y: f.origin.y + drop(ofGlyphAt: glyphIndex, in: f) - below)
    }

    /// How far the baseline of a character is below the line's, or the middle of its line of vertical text.
    @nonobjc private final func drop(ofGlyphAt index: Int, in f: TextFragment) -> CGFloat {
        guard !placesAsTextKit2, index < NSMaxRange(f.range) - f.breakLength, let storage = textStorage, index < storage.length else { return 0 }
        let raise = CGFloat((storage.attribute(TextKeys.baselineOffset, at: index, effectiveRange: nil) as? NSNumber)?.doubleValue ?? 0)
        guard turnedText.isVertical else { return -raise }
        for run in CTLineGetGlyphRuns(f.line) as! [CTRun] {
            let range = CTRunGetStringRange(run)
            if index >= range.location, index < range.location + range.length { return TurnedText.drop(of: CTRunGetAttributes(run) as NSDictionary) - raise }
        }
        return -raise
    }

    /// The rectangle of the line a character is on, and where the insertion point before it stands in the container, or after the
    /// line's last character for the offset under it.
    /// QUIRK: the insertion point is as tall as its line's rectangle, the spacing over and under it included, and only as tall as the
    /// text in a text view with its TextKit 2 layout manager; observed with `caretRect(for:)` on Mac Catalyst 27.0, pinned by
    /// runWritingDirectionTests.
    @nonobjc final func insertionLine(at index: Int, after: Bool = false) -> (line: CGRect, x: CGFloat)? {
        guard let f = fragment(at: index) else { return nil }
        var line = f.rect
        if measuresAsTextKit2 { (line.origin.y, line.size.height) = (f.used.minY, f.used.height) }
        return (line, f.insertionPoint(before: after ? index + 1 : index, asTextKit2: measuresAsTextKit2))
    }

    /// The start of the letter with marks, or of the picture of several characters, a place in the text is in the middle of, and
    /// otherwise the place.
    @nonobjc final func startOfCharacter(at index: Int) -> Int {
        guard let string = textStorage?.string as NSString?, index > 0, index < string.length else { return index }
        return string.rangeOfComposedCharacterSequence(at: index).location
    }

    /// The place in the text whose insertion point is nearest to a point in a container, for the text view that shows it.
    /// QUIRK: on the line that is at the height of the point, the end of the text before its break counts too, though on a line the
    /// text goes on from it has the place of the next line's start. The first of several is taken where they stand alike. Over the
    /// lines is the start of the container's text, and under them its end: the empty line after a last break if that is there, and before the
    /// break of its last line if the text goes on in another container. Observed with `closestPosition(to:)` on Mac Catalyst 27.0, pinned by
    /// runTextViewInputTests and runLinkedTextTests.
    @nonobjc final func insertionIndex(nearestTo point: CGPoint, in container: NSTextContainer) -> Int {
        let l = layout(), count = textStorage?.length ?? 0
        guard let index = containers.firstIndex(of: container) else { return 0 }
        let mine = l.fragments.filter { $0.container == index }
        let holdsExtraLine = extraLineFragmentRect.height > 0 && (extras.extraLine.map { $0.container === container } ?? (l.extra?.container == index))
        if holdsExtraLine, mine.isEmpty || point.y >= extraLineFragmentRect.minY { return count }
        guard let first = mine.first, let last = mine.last else { return count }
        guard point.y >= first.rect.minY else { return first.range.location }
        guard let f = mine.first(where: { point.y < $0.rect.maxY }), point.y < usedRect(for: container).maxY else {
            // A last line the container cuts stands for all the text after it, and in TextKit 2 so does any.
            let cuts = ![.byWordWrapping, .byCharWrapping].contains(container.lineBreakMode) && last.breakLength == 0 && l.fragments.last?.container == index
            let holdsRest = measuresAsTextKit2 || cuts
            return holdsExtraLine || holdsRest ? count : NSMaxRange(last.range) - last.breakLength
        }
        let end = NSMaxRange(f.range) - f.breakLength
        var nearest = (index: f.range.location, distance: CGFloat.infinity)
        for index in f.range.location...max(end, f.range.location) where index == end || startOfCharacter(at: index) == index {
            let distance = abs(f.insertionPoint(before: index, asTextKit2: measuresAsTextKit2) - point.x)
            if distance < nearest.distance { nearest = (index, distance) }
        }
        return nearest.index
    }

    /// The rectangle of the empty line after a break that ends the text, for the insertion point there.
    @nonobjc final var extraInsertionLine: CGRect {
        guard extras.extraLine == nil, measuresAsTextKit2, let extra = layout().extra else { return extraLineFragmentRect }
        return extra.insertionLine
    }

    @objc(glyphRangeForCharacterRange:actualCharacterRange:) func glyphRange(forCharacterRange charRange: NSRange, actualCharacterRange actualCharRange: NSRangePointer?) -> NSRange {
        var whole = wholeGlyphs(charRange)
        // QUIRK: no characters in the middle of a glyph's are at its end; observed on Mac Catalyst 27.0, pinned by runGlyphQuestionTests.
        if whole.length == 0, extras.stream == nil { while whole.location > 0, defaultGlyph(at: whole.location)?.property == .null { whole.location += 1 } }
        actualCharRange?.pointee = whole
        return whole
    }

    @objc(characterRangeForGlyphRange:actualGlyphRange:) func characterRange(forGlyphRange glyphRange: NSRange, actualGlyphRange: NSRangePointer?) -> NSRange {
        let whole = wholeGlyphs(glyphRange)
        actualGlyphRange?.pointee = whole
        return whole
    }

    @objc(glyphRangeForTextContainer:) func glyphRange(for container: NSTextContainer) -> NSRange {
        guard let index = containers.firstIndex(of: container) else { return NSRange(location: 0, length: 0) }
        let mine = layout().fragments.filter { $0.container == index }
        guard let first = mine.first, let last = mine.last else { return NSRange(location: 0, length: 0) }
        return NSRange(location: first.range.location, length: NSMaxRange(last.range) - first.range.location)
    }

    /// The rectangle around the glyphs.
    /// QUIRK: on every line but the last it reaches to the container's width less the padding, and from the second line it begins at the padding; a range that ends the text after a line break takes in the extra line, whose rectangle begins at the container's left edge; observed on macOS 27.0.1 through AppKit's class of the same name, not yet on Mac Catalyst (AppKit's LayoutManagerTests pins it).
    /// QUIRK: glyphs that are said to draw outside of their line take the whole box of their font, and a range without glyphs is where the insertion
    /// point is; observed on Mac Catalyst 27.0, pinned by runGlyphQuestionTests. Of a range over several containers each has the part that is in it; pinned by
    /// runLinkedTextTests.
    @objc(boundingRectForGlyphRange:inTextContainer:) func boundingRect(forGlyphRange glyphRange: NSRange, in container: NSTextContainer) -> CGRect {
        guard glyphRange.length > 0 else { return emptyBounds(at: glyphRange.location, in: container) ?? .zero }
        var rect = lineRect(forGlyphRange: glyphRange, in: container)
        guard extras.stream == nil, !rect.isEmpty else { return rect }
        let mine = NSIntersectionRange(glyphRange, self.glyphRange(for: container))
        guard mine.length > 0 else { return rect }
        var line = NSRange()
        let first = lineFragmentRect(forGlyphAt: UInt(mine.location), effectiveRange: &line), padding = container.lineFragmentPadding
        if NSMaxRange(line) < NSMaxRange(mine), first.width > 2 * padding { rect = rect.union(CGRect(x: first.minX + padding, y: rect.minY, width: first.width - 2 * padding, height: rect.height)) }
        return rect.union(inkBounds(ofGlyphsIn: mine))
    }

    /// The rectangle around the lines' parts glyphs are on.
    @nonobjc final func lineRect(forGlyphRange glyphRange: NSRange, in container: NSTextContainer) -> CGRect {
        guard let index = containers.firstIndex(of: container) else { return .zero }
        let l = layout()
        var rect = lineBounds(forGlyphRange: glyphRange, in: container).reduce(CGRect.null) { $0.union($1) }
        if let extra = l.extra, extra.container == index, extra.rect.height > 0, NSMaxRange(glyphRange) >= glyphCount, glyphRange.length > 0 || glyphCount == 0 {
            rect = rect.union(CGRect(x: 0, y: extra.rect.minY, width: 0, height: extra.rect.height))
        }
        if rect.isNull { return glyphCount == 0 ? CGRect(x: container.lineFragmentPadding, y: 0, width: 0, height: l.extra?.rect.height ?? 0) : .zero }
        return rect
    }

    /// The part of glyphs on each line of a container they run over. Lines the glyphs go on from or to are taken to their edge.
    /// QUIRK: that is so at the end of a container too, where they go on in the next, but not at the start of the next. Observed with
    /// `enumerateEnclosingRects(forGlyphRange:withinSelectedGlyphRange:in:using:)` on Mac Catalyst 27.0, pinned by runLinkedTextTests.
    @nonobjc final func lineBounds(forGlyphRange glyphRange: NSRange, in container: NSTextContainer) -> [CGRect] {
        guard let index = containers.firstIndex(of: container) else { return [] }
        let padding = container.lineFragmentPadding
        let mine = layout().fragments.filter { $0.container == index && NSIntersectionRange($0.range, glyphRange).length > 0 }
        return mine.enumerated().map { n, f in
            let goesOn = NSMaxRange(glyphRange) > NSMaxRange(f.range)
            let from = max(glyphRange.location, f.range.location), to = min(NSMaxRange(glyphRange), NSMaxRange(f.range))
            var (left, right) = f.span(of: NSRange(location: from, length: to - from))
            let hasBreak = f.breakLength > 0 && to > NSMaxRange(f.range) - f.breakLength
            if f.rightToLeft, f.hasRightToLeftText || measuresAsTextKit2 {
                // QUIRK: a line that runs right to left reaches to the left where the text goes on, but for a break alone. In
                // TextKit 1 one of letters alone reaches to the right, and in TextKit 2 a break that is followed by more takes
                // the room beside the text. Observed on Mac Catalyst 27.0, pinned by runTurnedLineTests.
                let isBreakAlone = from >= NSMaxRange(f.range) - f.breakLength
                if !isBreakAlone, goesOn || hasBreak { left = f.rect.minX + padding }
                if isBreakAlone, goesOn, measuresAsTextKit2 { (left, right) = (f.rect.minX + padding, f.span(of: f.range).left) }
            } else {
                if n > 0 { left = f.rect.minX + padding }
                if goesOn || hasBreak { right = f.rect.maxX - padding }
            }
            return CGRect(x: left, y: f.rect.minY, width: max(right - left, 0), height: f.rect.height)
        }
    }

    /// One rectangle of a selection.
    struct SelectionPart {
        var rect: CGRect
        /// Whether it holds the first and the last of the glyphs selected.
        var holdsStart = false, holdsEnd = false
        /// Whether its paragraph runs right to left.
        var rightToLeft = false
    }

    /// What a selection of glyphs covers in a container, line by line and on each from left to right: one rectangle for
    /// all the glyphs that are next to each other on the line.
    /// QUIRK: on a line with text that runs right to left TextKit 2 gives the room beside the text a break is selected with
    /// a rectangle of its own, and TextKit 1 one with the text next to it. Observed with `selectionRects(for:)` and
    /// `enumerateEnclosingRects(forGlyphRange:withinSelectedGlyphRange:in:using:)` on Mac Catalyst 27.0, pinned by
    /// runSelectionPartTests.
    @nonobjc final func selectionParts(forGlyphRange glyphRange: NSRange, in container: NSTextContainer) -> [[SelectionPart]] {
        guard let index = containers.firstIndex(of: container) else { return [] }
        let padding = container.lineFragmentPadding
        let mine = layout().fragments.filter { $0.container == index && NSIntersectionRange($0.range, glyphRange).length > 0 }
        return zip(mine, lineBounds(forGlyphRange: glyphRange, in: container)).enumerated().map { n, line in
            let (f, whole) = line, isFirst = n == 0, isLast = n == mine.count - 1
            let goesOn = NSMaxRange(glyphRange) > NSMaxRange(f.range)
            let textEnd = NSMaxRange(f.range) - f.breakLength
            let from = max(glyphRange.location, f.range.location), to = min(NSMaxRange(glyphRange), NSMaxRange(f.range))
            guard f.hasRightToLeftText, f.truncation == nil, from < textEnd else {
                return [SelectionPart(rect: whole, holdsStart: isFirst, holdsEnd: isLast, rightToLeft: f.rightToLeft)]
            }
            let all = f.span(of: NSRange(location: f.range.location, length: textEnd - f.range.location))
            let edges = (left: f.rect.minX + padding, right: f.rect.maxX - padding), hasBreak = to > textEnd
            var spans = f.spans(of: NSRange(location: from, length: min(to, textEnd) - from))
            if !isFirst, !(f.rightToLeft && measuresAsTextKit2) {
                spans.append(f.rightToLeft ? (all.right, edges.right) : (edges.left, all.left))
            }
            var rest: (left: CGFloat, right: CGFloat)?
            if goesOn || hasBreak {
                let beside = f.rightToLeft ? (left: edges.left, right: all.left) : (left: all.right, right: edges.right)
                if measuresAsTextKit2, hasBreak { rest = beside } else { spans.append(beside) }
            }
            spans = TextFragment.joined(spans)
            if let rest, rest.right > rest.left { f.rightToLeft ? spans.insert(rest, at: 0) : spans.append(rest) }
            func holds(_ span: (left: CGFloat, right: CGFloat), _ character: Int) -> Bool {
                if character >= textEnd { return f.rightToLeft ? span.left == spans.first?.left : span.right == spans.last?.right }
                let place = f.ends(of: character), middle = (place.left + place.right) / 2
                return middle >= span.left && middle <= span.right
            }
            return spans.map { span in
                SelectionPart(rect: CGRect(x: span.left, y: f.rect.minY, width: span.right - span.left, height: f.rect.height),
                              holdsStart: isFirst && holds(span, from), holdsEnd: isLast && holds(span, to - 1), rightToLeft: f.rightToLeft)
            }
        }
    }

    @objc(glyphRangeForBoundingRect:inTextContainer:) func glyphRange(forBoundingRect bounds: CGRect, in container: NSTextContainer) -> NSRange {
        guard let index = containers.firstIndex(of: container) else { return NSRange(location: 0, length: 0) }
        let fragments = layout().fragments, reach = placesAsTextKit2 || extras.stream != nil ? 0 : inkReach
        func isHit(_ at: Int) -> Bool {
            guard fragments[at].container == index else { return false }
            let rect = fragments[at].rect
            if rect.intersects(bounds) { return true }
            // What its glyphs draw outside of the line is looked at only where that can be in the rectangle.
            guard reach > 0, rect.minY - reach <= bounds.maxY, rect.maxY + reach >= bounds.minY else { return false }
            return rect.union(inkBounds(ofGlyphsIn: fragments[at].range)).intersects(bounds)
        }
        guard let first = fragments.indices.first(where: isHit), let last = fragments.indices.last(where: isHit) else { return NSRange(location: 0, length: 0) }
        return NSRange(location: fragments[first].range.location, length: NSMaxRange(fragments[last].range) - fragments[first].range.location)
    }

    @objc(glyphRangeForBoundingRectWithoutAdditionalLayout:inTextContainer:) func glyphRange(forBoundingRectWithoutAdditionalLayout bounds: CGRect, in container: NSTextContainer) -> NSRange {
        glyphRange(forBoundingRect: bounds, in: container)
    }

    /// The line the point is in: the one whose rectangle holds it, the first above and the last below the lines.
    @nonobjc private final func fragment(at point: CGPoint, in container: NSTextContainer) -> TextFragment? {
        guard let index = containers.firstIndex(of: container) else { return nil }
        let mine = layout().fragments.filter { $0.container == index }
        return mine.first { point.y < $0.rect.maxY } ?? mine.last
    }

    @objc(glyphIndexForPoint:inTextContainer:fractionOfDistanceThroughGlyph:) func glyphIndex(for point: CGPoint, in container: NSTextContainer, fractionOfDistanceThroughGlyph partialFraction: UnsafeMutablePointer<CGFloat>?) -> UInt {
        guard let f = fragment(at: point, in: container) else { partialFraction?.pointee = 0; return 0 }
        let base = f.rect.minX + f.origin.x
        let last = max(NSMaxRange(f.range) - 1, f.range.location)
        if !measuresAsTextKit2, !placesAsTextKit2 {
            // QUIRK: over the lines is their first glyph, and under them the end of their last one; observed on Mac Catalyst 27.0,
            // pinned by runGlyphQuestionTests.
            let mine = layout().fragments.filter { $0.container == f.container }
            if let first = mine.first, point.y < first.rect.minY { partialFraction?.pointee = 0; return UInt(first.range.location) }
            if let end = mine.last, point.y >= end.rect.maxY, end.range.length > 0 {
                partialFraction?.pointee = 1
                return UInt(wholeGlyphs(NSRange(location: NSMaxRange(end.range) - 1, length: 1)).location)
            }
        }
        if let ends = f.ends {
            // In text that runs both ways the glyph is the one whose place holds the point, or the nearest to it.
            func distance(_ index: Int) -> CGFloat { ends[index].map { max(base + $0.left - point.x, point.x - base - $0.right, 0) } ?? .infinity }
            let at = (f.range.location...last).min { distance($0) < distance($1) } ?? f.range.location
            let (left, right) = f.ends(of: at)
            let part = right > left ? min(max((point.x - left) / (right - left), 0), 1) : 0
            partialFraction?.pointee = f.runsRightToLeft(at: at) ? 1 - part : part
            return UInt(at)
        }
        var at = CTLineGetStringIndexForPosition(f.line, CGPoint(x: point.x - base, y: 0))
        if at == kCFNotFound { at = f.range.location }
        // CoreText gives the nearest caret position; the glyph is the one the point falls in.
        if at > f.range.location, base + CTLineGetOffsetForStringIndex(f.line, at, nil) > point.x { at -= 1 }
        at = min(max(at, f.range.location), last)
        if !measuresAsTextKit2, !placesAsTextKit2, extras.stream == nil {
            // QUIRK: a point past the text of a line that ends in a break is at the end of the break, which has no width; observed on
            // Mac Catalyst 27.0, pinned by runGlyphQuestionTests.
            if at >= NSMaxRange(f.range) - f.breakLength { partialFraction?.pointee = 1; return UInt(at) }
            let whole = wholeGlyphs(NSRange(location: at, length: 1))
            if whole.length > 1 {
                let (near, far) = (f.ends(of: whole.location).left, f.ends(of: NSMaxRange(whole) - 1).right)
                partialFraction?.pointee = far > near ? min(max((point.x - near) / (far - near), 0), 1) : 0
                return UInt(whole.location)
            }
        }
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

    /// Draws the backgrounds and borders of the text's blocks and tables, and over them the background color of the text, the
    /// origin of the container at the point. The color fills a line's whole rectangle, up to the end of the line where the
    /// text it is on goes on in the next.
    /// QUIRK: the margin of a block has its background too, and an edge without a color has no border; observed by drawing into
    /// a bitmap on Mac Catalyst 27.0, pinned by runTextBlockLayoutTests.
    @objc(drawBackgroundForGlyphRange:atPoint:) func drawBackground(forGlyphRange glyphsToShow: NSRange, at origin: CGPoint) {
        guard let storage = textStorage, let context = GraphicsContexts.current else { return }
        layout().drawBlocks(in: glyphsToShow, of: storage.string as NSString, at: origin, context)
        for f in layout().fragments where NSIntersectionRange(f.range, glyphsToShow).length > 0 {
            let part = NSIntersectionRange(f.range, glyphsToShow)
            storage.enumerateAttribute(TextKeys.backgroundColor, in: part, options: []) { value, run, _ in
                guard let color = value as? UIColor else { return }
                var (left, right) = f.span(of: run)
                let end = NSMaxRange(run)
                if end == NSMaxRange(f.range), f.breakLength > 0 || end < storage.length && storage.attribute(TextKeys.backgroundColor, at: end, effectiveRange: nil) as? UIColor == color {
                    let padding = containers[f.container].lineFragmentPadding
                    if f.rightToLeft { left = min(left, f.rect.minX + padding) } else { right = max(right, f.rect.maxX - padding) }
                }
                context.setFillColor(color.cgColor)
                // Text of both directions can leave room between its parts.
                var spans = f.spans(of: run)
                if spans.count < 2 { spans = [(left, right)] } else {
                    if left < spans[0].left { spans[0].left = left }
                    if right > spans[spans.count - 1].right { spans[spans.count - 1].right = right }
                }
                // QUIRK: a pixel the background reaches is filled whole; observed on Mac Catalyst 27.0, pinned by runSelectionPartTests.
                for span in spans {
                    let part = CGRect(x: origin.x + span.left, y: origin.y + f.rect.minY, width: span.right - span.left, height: f.rect.height)
                    context.fill(context.convertToUserSpace(context.convertToDeviceSpace(part).insetBy(dx: 0.001, dy: 0.001).integral))
                }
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
        let whole = layout().standing(in: prepared(drawn))
        let typesetter = CTTypesetterCreateWithAttributedString(whole)
        var text = TextLayout()
        for f in layout().fragments where NSIntersectionRange(f.range, glyphsToShow).length > 0 && f.range.length > f.breakLength && !f.isEmptyStrip {
            text.lines.append(TextLine(line: f.drawn(from: whole, typesetter), x: f.rect.minX + f.origin.x, top: f.used.minY, ascent: f.ascent, descent: f.descent.rounded(),
                                       height: f.height, origin: placesAsTextKit2 ? nil : f.rect.minY + f.origin.y - f.used.minY, width: f.used.width))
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

    @objc(rangeOfNominallySpacedGlyphsContainingIndex:) func range(ofNominallySpacedGlyphsContaining index: UInt) -> NSRange {
        var lineRange = NSRange()
        _ = lineFragmentRect(forGlyphAt: index, effectiveRange: &lineRange)
        return lineRange.length > 0 ? nominalRange(at: Int(index), in: lineRange) : NSRange(location: Int(index), length: 0)
    }

    @objc(fractionOfDistanceThroughGlyphForPoint:inTextContainer:) func fractionOfDistanceThroughGlyph(for point: CGPoint, in container: NSTextContainer) -> CGFloat {
        var fraction: CGFloat = 0
        _ = glyphIndex(for: point, in: container, fractionOfDistanceThroughGlyph: &fraction)
        return fraction
    }

    @objc(getLineFragmentInsertionPointsForCharacterAtIndex:alternatePositions:inDisplayOrder:positions:characterIndexes:)
    func getLineFragmentInsertionPoints(forCharacterAt charIndex: UInt, alternatePositions aFlag: Bool, inDisplayOrder dFlag: Bool,
                                        positions: UnsafeMutablePointer<CGFloat>?, characterIndexes charIndexes: UnsafeMutablePointer<UInt>?) -> UInt {
        // QUIRK: a letter with its marks has one insertion point. The alternate ones are only those where text that runs the other way
        // starts or ends, on the other side of it. Observed on Mac Catalyst 27.0, pinned by runGlyphQuestionTests.
        guard let f = fragment(at: Int(charIndex)), let text = textStorage?.string as NSString? else { return 0 }
        let textEnd = NSMaxRange(f.range) - f.breakLength
        var made: [(character: Int, x: CGFloat)] = [], index = f.range.location
        while index <= textEnd {
            let usual = f.insertionPoint(before: index, asTextKit2: false)
            if !aFlag {
                made.append((index, usual))
            } else if let other = f.otherInsertionPoint(before: index) {
                made.append((index, other))
            }
            index = index < textEnd ? NSMaxRange(text.rangeOfComposedCharacterSequence(at: index)) : textEnd + 1
        }
        if dFlag {
            let turned = f.rightToLeft && f.hasRightToLeftText
            made.sort { $0.x != $1.x ? $0.x < $1.x : turned ? $0.character > $1.character : $0.character < $1.character }
        }
        for (place, each) in made.enumerated() {
            positions?[place] = each.x
            charIndexes?[place] = UInt(each.character)
        }
        return UInt(made.count)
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
        extras.forgetInk()
        extras.lines.removeAll { NSIntersectionRange($0.range, glyphRange).length > 0 }
        extras.lines.append(RecordedLine(range: glyphRange, rect: fragmentRect, used: usedRect))
    }

    @objc(setExtraLineFragmentRect:usedRect:textContainer:) func setExtraLineFragmentRect(_ fragmentRect: CGRect, usedRect: CGRect, textContainer container: NSTextContainer) {
        extras.extraLine = (fragmentRect, usedRect, container)
    }

    @objc(setLocation:forStartOfGlyphRange:) func setLocation(_ location: CGPoint, forStartOfGlyphRange glyphRange: NSRange) {
        extras.forgetInk()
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
        let box = lineRect(forGlyphRange: part, in: container)
        return (box.minX, box.maxX)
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

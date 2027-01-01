#if os(macOS)
import Foundation
import CoreText
import AppKitPrivate

// Layout is made lazily, for the whole text, when something asks for a
// position or a size, and dropped when the text or a container changes.
// Lines are broken by CoreText's typesetter at the width left in the
// container after the padding. The heights and positions follow what the
// system's layout manager gave for the fonts tried (macOS 27.0.1), pinned by
// LayoutManagerTests. There is one glyph for each UTF-16 unit of text.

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
    /// How far from the start of its tab stops the line begins.
    var tabOffset: CGFloat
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
    private var attachmentScaling = NSImageScaling.scaleNone
    private var heldTypesetter: NSTypesetter?
    private var behavior = defaultBehavior
    private var screenFonts = false
    private var hyphenation: Float = 0
    /// What the glyph, temporary attribute and text block members keep.
    @nonobjc final let extras = LayoutManagerExtras()

    /// A layout manager with no text.
    @objc override init() { super.init() }

    /// Reads a layout manager from an archive: its text and containers, which it is given to, and "NSLMFlags".
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        if coder.containsValue(forKey: "NSLMFlags") {
            let flags = coder.archivedFlags("NSLMFlags")
            background = flags & 4 != 0
            invisibles = flags & 8 != 0
            controls = flags & 0x10 != 0
            leading = flags & 0x40 != 0
            nonContiguous = flags & 0x80 != 0
        }
        hyphenation = coder.decodeFloat(forKey: "NSHyphenationFactor")
        hyphenates = coder.decodeBool(forKey: "NSUsesDefaultHyphenation")
        containers = (coder.decodeObject(of: [NSArray.self, NSTextContainer.self], forKey: "NSTextContainers") as? NSArray)?
            .compactMap { $0 as? NSTextContainer } ?? []
        for container in containers { container.layoutManager = self }
        if let storage = coder.decodeObject(of: NSTextStorage.self, forKey: "NSTextStorage") { storage.addLayoutManager(self) }
    }

    // MARK: Settings kept for the program

    /// How attachments are scaled.
    @objc var defaultAttachmentScaling: NSImageScaling {
        get { attachmentScaling }
        set { attachmentScaling = newValue }
    }
    /// The typesetter, the shared one unless set.
    @objc var typesetter: NSTypesetter {
        get { heldTypesetter ?? NSATSTypesetter.shared }
        set { heldTypesetter = newValue }
    }
    /// The behavior.
    @objc var typesetterBehavior: NSLayoutManager.TypesetterBehavior {
        get { behavior }
        set { behavior = newValue }
    }
    /// The first container's text view, behind firstTextView and textViewForBeginningOfSelection.
    @objc(_compatManagerFirstTextView) private weak var firstViewRef: NSTextView?

    /// Follows the first container's text view.
    @nonobjc private final func refreshTextViews() {
        let view = containers.first?.textView
        firstViewRef = view
    }
    /// Whether screen fonts are used.
    /// QUIRK: no by default; observed on macOS 27.0.1, pinned by TextKitTests.
    @objc var usesScreenFonts: Bool {
        get { screenFonts }
        set { screenFonts = newValue }
    }
    /// The font itself.
    @objc(substituteFontForFont:) func substituteFont(for originalFont: NSFont) -> NSFont { originalFont }
    /// Zero.
    @objc(intAttribute:forGlyphAtIndex:) func intAttribute(_ attributeTag: Int, forGlyphAt glyphIndex: UInt) -> Int { glyphEntry(at: Int(glyphIndex))?.flags[attributeTag] ?? 0 }
    /// The hyphenation factor.
    @objc var hyphenationFactor: Float {
        get { hyphenation }
        set { hyphenation = newValue }
    }

    /// Layout managers archive securely.
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }
    /// Writes the text, the containers and the settings.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        var flags: UInt32 = 0x22
        if background { flags |= 4 }
        if invisibles { flags |= 8 }
        if controls { flags |= 0x10 }
        if leading { flags |= 0x40 }
        if nonContiguous { flags |= 0x80 }
        coder.encodeFlags(flags, forKey: "NSLMFlags")
        if hyphenation != 0 { coder.encode(hyphenation, forKey: "NSHyphenationFactor") }
        if hyphenates { coder.encode(true, forKey: "NSUsesDefaultHyphenation") }
        coder.encode(containers, forKey: "NSTextContainers")
        coder.encodePresent(storageRef, forKey: "NSTextStorage")
    }

    // MARK: Text and containers

    /// The text; read and set through `textStorage` (UnretainedReferences.m).
    @objc(_compatManagerTextStorage) private weak var storageRef: NSTextStorage? { didSet { dropLayout() } }

    /// Another text storage takes the place of the text.
    @objc(replaceTextStorage:) func replaceTextStorage(_ newTextStorage: NSTextStorage) {
        if let old = textStorage { old.removeLayoutManager(self) }
        newTextStorage.addLayoutManager(self)
    }

    /// The containers.
    @objc var textContainers: [NSTextContainer] { containers }

    /// Adds a container at the end.
    @objc(addTextContainer:) func addTextContainer(_ container: NSTextContainer) { insertTextContainer(container, at: UInt(containers.count)) }

    /// Adds a container at the position.
    @objc(insertTextContainer:atIndex:) func insertTextContainer(_ container: NSTextContainer, at index: UInt) {
        containers.insert(container, at: min(Int(index), containers.count))
        container.layoutManager = self
        refreshTextViews()
        dropLayout()
    }

    /// Removes the container.
    @objc(removeTextContainerAtIndex:) func removeTextContainer(at index: UInt) {
        guard containers.indices.contains(Int(index)) else { return }
        let container = containers.remove(at: Int(index))
        if container.layoutManager === self { container.layoutManager = nil }
        refreshTextViews()
        dropLayout()
    }

    /// A container's size changed.
    @objc(textContainerChangedGeometry:) func textContainerChangedGeometry(_ container: NSTextContainer) { containerGeometryChanged(container, from: container.size) }

    /// A container's text view changed.
    @objc(textContainerChangedTextView:) func textContainerChangedTextView(_ container: NSTextContainer) {
        refreshTextViews()
        dropLayout()
    }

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
    @objc var backgroundLayoutEnabled: Bool { get { background } set { background = newValue } }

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

    /// Redraws the text views of the containers.
    @objc(invalidateDisplayForCharacterRange:) func invalidateDisplay(forCharacterRange charRange: NSRange) {
        for container in containers { container.textView?.needsDisplay = true }
    }

    /// Redraws the text views of the containers.
    @objc(invalidateDisplayForGlyphRange:) func invalidateDisplay(forGlyphRange glyphRange: NSRange) { invalidateDisplay(forCharacterRange: glyphRange) }

    /// Takes an edit of the text into the layout.
    @objc(processEditingForTextStorage:edited:range:changeInLength:invalidatedRange:)
    func processEditing(for textStorage: NSTextStorage, edited editMask: NSTextStorageEditActions, range newCharRange: NSRange, changeInLength delta: Int,
                        invalidatedRange invalidatedCharRange: NSRange) {
        if editMask.contains(.editedCharacters) { extras.textEdited(range: newCharRange, changeInLength: delta) }
        dropLayout()
        invalidateDisplay(forCharacterRange: invalidatedCharRange)
        for container in containers { container.textView?.tile() }
    }

    @objc(ensureGlyphsForCharacterRange:) func ensureGlyphs(forCharacterRange charRange: NSRange) {}
    @objc(ensureGlyphsForGlyphRange:) func ensureGlyphs(forGlyphRange glyphRange: NSRange) {}
    @objc(ensureLayoutForCharacterRange:) func ensureLayout(forCharacterRange charRange: NSRange) { _ = layout() }
    @objc(ensureLayoutForGlyphRange:) func ensureLayout(forGlyphRange glyphRange: NSRange) { _ = layout() }
    @objc(ensureLayoutForTextContainer:) func ensureLayout(for container: NSTextContainer) { _ = layout() }
    @objc(ensureLayoutForBoundingRect:inTextContainer:) func ensureLayout(forBoundingRect bounds: NSRect, in container: NSTextContainer) { _ = layout() }

    // MARK: Making the layout

    /// The height and baseline of the tallest of the fonts in the range.
    @nonobjc private final func metrics(in range: NSRange, of storage: NSTextStorage) -> (height: CGFloat, baseline: CGFloat, ascent: CGFloat, descent: CGFloat) {
        var height: CGFloat = 0, below: CGFloat = 0, ascent: CGFloat = 0, descent: CGFloat = 0
        func take(_ font: NSFont) {
            let h = CGFloat(LineMetrics.lineHeight(ascent: font.ascender, descent: -font.descender, size: font.pointSize))
            let b = CGFloat(LineMetrics.baselineOffset(lineHeight: Double(h), descent: -font.descender))
            height = max(height, b) ; below = max(below, h - b)
            ascent = max(ascent, font.ascender); descent = max(descent, -font.descender)
        }
        if range.length == 0 || storage.length == 0 {
            take(NSFont.userFont(ofSize: 12)!)
        } else {
            storage.enumerateAttribute(.font, in: range, options: []) { value, _, _ in take(value as? NSFont ?? NSFont.userFont(ofSize: 12)!) }
        }
        return (height + below, height, ascent, descent)
    }

    @nonobjc private final func layout() -> Layout {
        if let layoutCache { return layoutCache }
        let result = Layout()
        layoutCache = result
        guard let storage = textStorage, !containers.isEmpty else { return result }
        let text = storage.string as NSString
        let length = text.length
        let typesetter = CTTypesetterCreateWithAttributedString(prepared(storage, inLayoutManager: true))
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
                let fragmentRect = container.lineFragmentRect(forProposedRect: CGRect(x: 0, y: y, width: container.size.width > 0 ? container.size.width : 1e7, height: height), at: UInt(from),
                                                              writingDirection: .leftToRight, remaining: &remainingRect)
                let overflowing = fragmentRect.isEmpty || (container.maximumNumberOfLines > 0 && linesHere >= Int(container.maximumNumberOfLines))
                if overflowing && !(linesHere == 0 && !fragmentRect.isEmpty) {
                    if !nextContainer() { result.complete = false; break paragraphs }
                    continue
                }
                let room = max(fragmentRect.width - 2 * padding - indent - max(style.tailIndent > 0 ? 0 : -style.tailIndent, 0), 1)
                var count = guess.length
                if count > 0 && container.size.width < 1e6 && style.lineBreakMode != .byClipping {
                    count = style.lineBreakMode == .byCharWrapping ? CTTypesetterSuggestClusterBreak(typesetter, from, Double(room))
                                                                   : CTTypesetterSuggestLineBreak(typesetter, from, Double(room))
                    count = min(max(count, 1), guess.length)
                }
                let tabs = LineTabs(stops: TabStops(style, inLayoutManager: true), typesetter: typesetter, text: text, origin: indent)
                var isTab = false
                if count > 0, style.lineBreakMode != .byClipping, let less = tabs.countWithoutRoom(from: from, count: count, room: room) { (count, isTab) = less }
                let lineEnd = from + count >= contentsEnd ? end : from + count
                let range = NSRange(location: from, length: lineEnd - from)
                if count > 0 { measured = metrics(in: NSRange(location: from, length: count), of: storage) }
                var h = measured.height
                if style.lineHeightMultiple > 0 { h *= style.lineHeightMultiple }
                if style.maximumLineHeight > 0 { h = min(h, style.maximumLineHeight) }
                h = max(h, style.minimumLineHeight)
                let line = tabs.line(from: from, count: count)
                let advance = isTab ? tabs.widthOfTab(at: from, count: count) : count > 0 ? CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil)) : 0
                var shift: CGFloat = 0
                // QUIRK: a line as wide as one in a container without a width, 10,000,000 points, is at the left whatever its
                // alignment; observed on macOS 27.0, pinned by TabLayoutTests.
                let free = fragmentRect.width >= 1e7 ? 0 : max(fragmentRect.width - 2 * padding - indent - advance, 0)
                if style.alignment == .center { shift = free / 2 } else if style.alignment == .right { shift = free }
                let rect = CGRect(x: fragmentRect.minX, y: y, width: fragmentRect.width, height: h)
                let used = CGRect(x: fragmentRect.minX + shift, y: y, width: min(advance + 2 * padding + indent, fragmentRect.width - shift), height: h)
                result.fragments.append(Fragment(range: range, container: index, rect: rect, used: used,
                                                 location: CGPoint(x: padding + indent + shift, y: measured.baseline), line: line,
                                                 ascent: measured.ascent, descent: measured.descent, breakLength: lineEnd - from - count, tabOffset: indent))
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
    @objc(usedRectForTextContainer:) func usedRect(for container: NSTextContainer) -> NSRect {
        guard let index = containers.firstIndex(of: container) else { return .zero }
        let l = layout()
        var rect = CGRect.null
        for f in l.fragments where f.container == index { rect = rect.union(f.used) }
        if let extra = l.extra, extra.container == index, !extra.used.isEmpty { rect = rect.union(extra.used) }
        return rect.isNull ? .zero : rect
    }

    @objc(lineFragmentRectForGlyphAtIndex:effectiveRange:) func lineFragmentRect(forGlyphAt glyphIndex: UInt, effectiveRange: NSRangePointer?) -> NSRect {
        if let recorded = extras.lines.last(where: { NSLocationInRange(Int(glyphIndex), $0.range) }) { effectiveRange?.pointee = recorded.range; return recorded.rect }
        if let f = fragment(at: Int(glyphIndex)) { effectiveRange?.pointee = f.range; return f.rect }
        if Int(glyphIndex) == glyphCount, let extra = layout().extra { effectiveRange?.pointee = NSRange(location: Int(glyphIndex), length: 0); return extra.rect }
        return .zero
    }

    @objc(lineFragmentRectForGlyphAtIndex:effectiveRange:withoutAdditionalLayout:) func lineFragmentRect(forGlyphAt glyphIndex: UInt, effectiveRange: NSRangePointer?, withoutAdditionalLayout flag: Bool) -> NSRect {
        lineFragmentRect(forGlyphAt: glyphIndex, effectiveRange: effectiveRange)
    }

    @objc(lineFragmentUsedRectForGlyphAtIndex:effectiveRange:) func lineFragmentUsedRect(forGlyphAt glyphIndex: UInt, effectiveRange: NSRangePointer?) -> NSRect {
        if let recorded = extras.lines.last(where: { NSLocationInRange(Int(glyphIndex), $0.range) }) { effectiveRange?.pointee = recorded.range; return recorded.used }
        if let f = fragment(at: Int(glyphIndex)) { effectiveRange?.pointee = f.range; return f.used }
        if Int(glyphIndex) == glyphCount, let extra = layout().extra { effectiveRange?.pointee = NSRange(location: Int(glyphIndex), length: 0); return extra.used }
        return .zero
    }

    @objc(lineFragmentUsedRectForGlyphAtIndex:effectiveRange:withoutAdditionalLayout:) func lineFragmentUsedRect(forGlyphAt glyphIndex: UInt, effectiveRange: NSRangePointer?, withoutAdditionalLayout flag: Bool) -> NSRect {
        lineFragmentUsedRect(forGlyphAt: glyphIndex, effectiveRange: effectiveRange)
    }

    @objc var extraLineFragmentRect: NSRect { extras.extraLine?.rect ?? layout().extra?.rect ?? .zero }
    @objc var extraLineFragmentUsedRect: NSRect { extras.extraLine?.used ?? layout().extra?.used ?? .zero }
    @objc var extraLineFragmentTextContainer: NSTextContainer? {
        if let recorded = extras.extraLine { return recorded.container }
        guard let extra = layout().extra, !extra.rect.isEmpty || extra.used.width > 0 else { return nil }
        return containers[extra.container]
    }

    /// The point where the glyph starts: its offset in the line from the line's text start, and the baseline.
    @objc(locationForGlyphAtIndex:) func location(forGlyphAt index: UInt) -> NSPoint {
        let glyphIndex = Int(index)
        if let recorded = extras.locations[glyphIndex] { return recorded }
        guard let f = fragment(at: glyphIndex) else { return .zero }
        let offset = CTLineGetOffsetForStringIndex(f.line, glyphIndex, nil)
        return NSPoint(x: f.location.x + offset - lineStartOffset(f), y: f.location.y)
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
    /// QUIRK: on every line but the last it reaches to the container's width less the padding, and from the second line it begins at the padding; a range that ends the text after a line break takes in the extra line, whose rectangle begins at the container's left edge; observed on macOS 27.0.1 with Helvetica 12 text, pinned by LayoutManagerTests.
    @objc(boundingRectForGlyphRange:inTextContainer:) func boundingRect(forGlyphRange glyphRange: NSRange, in container: NSTextContainer) -> NSRect {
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

    @objc(glyphRangeForBoundingRect:inTextContainer:) func glyphRange(forBoundingRect bounds: NSRect, in container: NSTextContainer) -> NSRange {
        guard let index = containers.firstIndex(of: container) else { return NSRange(location: 0, length: 0) }
        let hit = layout().fragments.filter { $0.container == index && $0.rect.intersects(bounds) }
        guard let first = hit.first, let last = hit.last else { return NSRange(location: 0, length: 0) }
        return NSRange(location: first.range.location, length: NSMaxRange(last.range) - first.range.location)
    }

    @objc(glyphRangeForBoundingRectWithoutAdditionalLayout:inTextContainer:) func glyphRange(forBoundingRectWithoutAdditionalLayout bounds: NSRect, in container: NSTextContainer) -> NSRange {
        glyphRange(forBoundingRect: bounds, in: container)
    }

    /// The line the point is in: the one whose rectangle holds it, the first above and the last below the lines.
    @nonobjc private final func fragment(at point: CGPoint, in container: NSTextContainer) -> Fragment? {
        guard let index = containers.firstIndex(of: container) else { return nil }
        let mine = layout().fragments.filter { $0.container == index }
        return mine.first { point.y < $0.rect.maxY } ?? mine.last
    }

    @objc(glyphIndexForPoint:inTextContainer:fractionOfDistanceThroughGlyph:) func glyphIndex(for point: NSPoint, in container: NSTextContainer, fractionOfDistanceThroughGlyph partialFraction: UnsafeMutablePointer<CGFloat>?) -> UInt {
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

    @objc(glyphIndexForPoint:inTextContainer:) func glyphIndex(for point: NSPoint, in container: NSTextContainer) -> UInt {
        glyphIndex(for: point, in: container, fractionOfDistanceThroughGlyph: nil)
    }

    /// The insertion point nearest the point: the index of the glyph after it, which may be the end of a line but not after its line break.
    @objc(characterIndexForPoint:inTextContainer:fractionOfDistanceBetweenInsertionPoints:) func characterIndex(for point: NSPoint, in container: NSTextContainer, fractionOfDistanceBetweenInsertionPoints partialFraction: UnsafeMutablePointer<CGFloat>?) -> UInt {
        guard let f = fragment(at: point, in: container) else { return 0 }
        let base = f.rect.minX + f.location.x - lineStartOffset(f)
        var at = CTLineGetStringIndexForPosition(f.line, CGPoint(x: point.x - base, y: 0))
        if at == kCFNotFound { at = f.range.location }
        at = min(max(at, f.range.location), NSMaxRange(f.range) - f.breakLength)
        partialFraction?.pointee = 0
        return UInt(at)
    }

    // MARK: Fonts

    @objc(defaultLineHeightForFont:) func defaultLineHeight(for theFont: NSFont) -> CGFloat {
        CGFloat(LineMetrics.lineHeight(ascent: theFont.ascender, descent: -theFont.descender, size: theFont.pointSize))
    }

    @objc(defaultBaselineOffsetForFont:) func defaultBaselineOffset(for theFont: NSFont) -> CGFloat {
        CGFloat(LineMetrics.baselineOffset(lineHeight: Double(defaultLineHeight(for: theFont)), descent: -theFont.descender))
    }

    // MARK: Drawing

    /// Fills the background color of the text, the origin of the container at the point.
    @objc(drawBackgroundForGlyphRange:atPoint:) func drawBackground(forGlyphRange glyphsToShow: NSRange, at origin: NSPoint) {
        guard let storage = textStorage, let context = NSGraphicsContext.current else { return }
        for f in layout().fragments where NSIntersectionRange(f.range, glyphsToShow).length > 0 {
            let part = NSIntersectionRange(f.range, glyphsToShow)
            storage.enumerateAttribute(.backgroundColor, in: part, options: []) { value, run, _ in
                guard let color = value as? NSColor else { return }
                let base = f.rect.minX + f.location.x - lineStartOffset(f)
                let left = base + CTLineGetOffsetForStringIndex(f.line, run.location, nil)
                let right = base + CTLineGetOffsetForStringIndex(f.line, min(NSMaxRange(run), NSMaxRange(f.range) - f.breakLength), nil)
                context.cgContext.setFillColor(color.cgColor)
                context.cgContext.fill(CGRect(x: origin.x + left, y: origin.y + f.rect.minY, width: right - left, height: f.rect.height))
            }
        }
    }

    /// Draws the text, the origin of the container at the point.
    @objc(drawGlyphsForGlyphRange:atPoint:) func drawGlyphs(forGlyphRange glyphsToShow: NSRange, at origin: NSPoint) {
        guard let storage = textStorage else { return }
        let typesetter = CTTypesetterCreateWithAttributedString(prepared(storage, inLayoutManager: true))
        var text = TextLayout()
        for f in layout().fragments where NSIntersectionRange(f.range, glyphsToShow).length > 0 {
            let count = f.range.length - f.breakLength
            guard count > 0 else { continue }
            let line = CTTypesetterCreateLineWithOffset(typesetter, CFRange(location: f.range.location, length: count), Double(f.tabOffset))
            text.lines.append(TextLine(line: line, x: f.rect.minX + f.location.x, top: f.rect.minY, ascent: f.ascent, descent: f.descent.rounded(),
                                       height: f.rect.height, width: f.used.width))
        }
        let flipped = NSGraphicsContext.current?.isFlipped ?? false
        upright(at: CGPoint(x: origin.x, y: origin.y)) { render(text, top: flipped ? 0 : 0, context: $0) }
    }
}
#endif

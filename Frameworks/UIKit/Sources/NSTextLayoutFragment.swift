import Foundation
import CoreText

// The layout of one element of TextKit 2: its lines, read from the lines
// the TextKit 2 layout manager's own layout manager made for the element's
// range. A fragment made by a program and not given to a layout manager
// has no lines and no frame. Black-box facts below were checked on
// Mac Catalyst 27.0 and are pinned by TextKitTests.

@objc @implementation
extension NSTextLayoutFragment {
    private var range: NSTextRange
    private var lines: [NSTextLineFragment] = []
    private var frame = CGRect.zero
    private var layoutState: NSTextLayoutFragment.State = .none
    private var queue: OperationQueue?

    /// A fragment of the element's range, or of the whole element when nil.
    @objc(initWithTextElement:range:) init(textElement: NSTextElement, range rangeInElement: NSTextRange?) {
        self.textElement = textElement
        range = rangeInElement ?? textElement.elementRange ?? NSTextRange(location: TextOffsetLocation.at(0))
        super.init()
    }

    /// Reads nothing: a fragment is made again from its element.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        range = NSTextRange(location: TextOffsetLocation.at(0))
        super.init()
    }

    /// Writes nothing.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {}

    /// Layout fragments archive securely.
    @objc class var supportsSecureCoding: Bool { true }

    /// The layout manager that lays the fragment out; behind textLayoutManager.
    @objc(_compatFragmentLayoutManager) private weak var managerRef: NSTextLayoutManager?

    /// The element, not retained.
    @objc private(set) weak var textElement: NSTextElement?

    @objc var rangeInElement: NSTextRange { range }
    @objc var textLineFragments: [NSTextLineFragment] { lines }
    @objc var state: NSTextLayoutFragment.State { layoutState }
    @objc var layoutFragmentFrame: CGRect { frame }
    @objc var leadingPadding: CGFloat { 0 }
    @objc var trailingPadding: CGFloat { 0 }
    @objc var topMargin: CGFloat { 0 }
    @objc var bottomMargin: CGFloat { 0 }
    @objc var textAttachmentViewProviders: [NSTextAttachmentViewProvider] { [] }

    @objc var layoutQueue: OperationQueue? {
        get { queue }
        set { queue = newValue }
    }

    /// Joins the layout manager that will lay the fragment out.
    @nonobjc final func attach(to manager: NSTextLayoutManager) {
        managerRef = manager
    }

    /// Forgets the lines; the next request lays the fragment out again.
    @objc func invalidateLayout() {
        lines = []
        frame = .zero
        layoutState = .none
    }

    /// Ends the fragment's range with its last line, for a container that ends the text there.
    @nonobjc final func endWithLastLine() {
        let all = characterRange(of: range)
        guard let last = lines.last, NSMaxRange(last.characterRange) < all.length else { return }
        range = NSTextRange(location: range.location, end: TextOffsetLocation.at(all.location + NSMaxRange(last.characterRange))) ?? range
    }

    /// Has no lines and no size, at a height.
    @nonobjc final func standEmpty(at y: CGFloat) { frame = CGRect(x: 0, y: y, width: 0, height: 0) }

    /// Whether the line ends in a line break.
    @nonobjc final func endsInBreak(_ line: NSTextLineFragment) -> Bool {
        let range = line.characterRange
        guard range.length > 0 else { return false }
        let unit = (line.attributedString.string as NSString).character(at: NSMaxRange(range) - 1)
        return unit == 0x0a || unit == 0x0d || unit == 0x2028 || unit == 0x2029
    }

    /// Reads the lines of the element's range from the layout manager inside the TextKit 2 layout manager.
    /// QUIRK: when the document ends in a line break, the last fragment gets an empty line after its others; observed on Mac Catalyst 27.0, pinned by TextKitTests.
    @nonobjc final func layOut() {
        guard let manager = managerRef, let container = manager.textContainer, let element = textElement else { return }
        let layout = manager.layout
        let chars = characterRange(of: range)
        let paragraph = (element as? NSTextParagraph)?.attributedString ?? layout.textStorage.map { $0.attributedSubstring(from: chars) } ?? NSAttributedString()
        let padding = container.lineFragmentPadding
        var made: [NSTextLineFragment] = []
        var box = CGRect.null
        var top: CGFloat?
        if chars.length > 0 {
            let glyphs = layout.glyphRange(forCharacterRange: chars, actualCharacterRange: nil)
            layout.ensureLayout(forGlyphRange: glyphs)
            // QUIRK: a line's bounds leave the spacing over and under it out, and the fragment's frame has it; a line's own left edge
            // is measured from the fragment's. Observed on Mac Catalyst 27.0, pinned by runTextKit2PlacementTests.
            layout.enumerateLineFragments(forGlyphRange: glyphs) { rect, used, _, lineGlyphs, _ in
                let lineChars = layout.characterRange(forGlyphRange: lineGlyphs, actualGlyphRange: nil)
                let local = NSRange(location: lineChars.location - chars.location, length: lineChars.length)
                let line = NSTextLineFragment(attributedString: paragraph, range: local)
                let origin = top ?? rect.minY
                top = origin
                let baseline = layout.location(forGlyphAt: UInt(lineGlyphs.location)).y + rect.minY - used.minY
                line.place(bounds: CGRect(x: used.minX + padding, y: used.minY - origin, width: used.width - 2 * padding, height: used.height), glyphOrigin: CGPoint(x: 0, y: baseline),
                           tabOffset: layout.tabOffset(ofLineAt: lineGlyphs.location), in: container)
                made.append(line)
                box = box.union(CGRect(x: used.minX + padding, y: rect.minY, width: used.width - 2 * padding, height: rect.height))
            }
        }
        let documentEnd = layout.textStorage?.length ?? 0
        if NSMaxRange(chars) == documentEnd, layout.extraLineFragmentTextContainer === container {
            let rect = layout.extraLineFragmentRect, used = layout.extraLineFragmentUsedRect
            let origin = top ?? rect.minY
            top = origin
            let line = NSTextLineFragment(attributedString: paragraph, range: NSRange(location: paragraph.length, length: 0))
            line.place(bounds: CGRect(x: used.minX + padding, y: used.minY - origin, width: 0, height: used.height), glyphOrigin: CGPoint(x: 0, y: layout.layout().extraBaseline))
            made.append(line)
            box = box.union(CGRect(x: used.minX + padding, y: rect.minY, width: 0, height: rect.height))
        }
        for line in made { line.moveBounds(by: -box.minX) }
        lines = made
        // QUIRK: the one line that a container is too low for keeps its height, and the fragment has the container's; observed on Mac
        // Catalyst 27.0, pinned by runLimitedContainerTests.
        if made.count == 1, box.minY == 0, container.size.height > 0 { box.size.height = min(box.height, container.size.height) }
        frame = box.isNull ? .zero : box
        layoutState = .layoutAvailable
        manager.renderingAttributesValidator?(manager, self)
    }

    /// The line at the height in the fragment, or with no exact match the nearest one.
    @objc(textLineFragmentForVerticalOffset:requiresExactMatch:)
    func textLineFragment(forVerticalOffset verticalOffset: CGFloat, requiresExactMatch: Bool) -> NSTextLineFragment? {
        if let found = lines.first(where: { verticalOffset >= $0.typographicBounds.minY && verticalOffset < $0.typographicBounds.maxY }) { return found }
        guard !requiresExactMatch, let first = lines.first, let last = lines.last else { return nil }
        if verticalOffset < first.typographicBounds.minY { return first }
        return verticalOffset >= last.typographicBounds.maxY && verticalOffset < frame.height + last.typographicBounds.height ? last : nil
    }

    /// The line holding the location; at a line's start the line before it when upstream.
    @objc(textLineFragmentForTextLocation:isUpstreamAffinity:)
    func textLineFragment(for textLocation: any NSTextLocation, isUpstreamAffinity: Bool) -> NSTextLineFragment? {
        let local = textOffset(of: textLocation) - textOffset(of: range.location)
        guard local >= 0 else { return nil }
        for (n, line) in lines.enumerated() {
            let chars = line.characterRange
            if isUpstreamAffinity && n > 0 && local == chars.location { return lines[n - 1] }
            if NSLocationInRange(local, chars) || (chars.length == 0 && chars.location == local) { return line }
        }
        if let last = lines.last, local == NSMaxRange(last.characterRange) { return last }
        return nil
    }

    /// The fragment's lines with room for glyphs that reach past them.
    /// QUIRK: every line has room for the box of its fonts, which takes in their largest glyph, out to whole points: a letter of
    /// 14 point Menlo reaches from 8 points before it to 11 after its start. A line of plain blanks has none. What a shadow or an
    /// underline adds is not counted. Observed on Mac Catalyst 27.0, pinned by runRenderingSurfaceTests.
    @objc var renderingSurfaceBounds: CGRect {
        var box = CGRect(origin: .zero, size: frame.size)
        for line in lines { box = box.union(line.typographicBounds) }
        guard managerRef?.textContainer?.layoutOrientation != .vertical else { return box }
        let isAlone = lines.filter { $0.characterRange.length > 0 }.count == 1
        for line in lines {
            guard let reach = PlainParagraph.surface(of: line, isAlone: isAlone) else { continue }
            let left = min(box.minX, reach.minX.rounded(.down)), top = min(box.minY, reach.minY.rounded(.down))
            let right = max(box.maxX, reach.maxX.rounded(.up)), bottom = max(box.maxY, reach.maxY.rounded(.up))
            box = CGRect(x: left, y: top, width: right - left, height: bottom - top)
        }
        return box
    }

    /// Draws the lines from the point, the fragment's origin.
    @objc(drawAtPoint:inContext:) func draw(at point: CGPoint, in context: CGContext) {
        for line in lines { line.draw(at: point, in: context) }
    }

    /// The rectangle of the attachment at the location, in the fragment's coordinates; zero when there is none.
    @objc(frameForTextAttachmentAtLocation:) func frameForTextAttachment(at location: any NSTextLocation) -> CGRect {
        guard let manager = managerRef, let container = manager.textContainer, let storage = manager.layout.textStorage else { return .zero }
        let offset = textOffset(of: location)
        guard offset < storage.length, storage.attribute(TextKeys.attachment, at: offset, effectiveRange: nil) != nil else { return .zero }
        let box = manager.layout.lineRect(forGlyphRange: NSRange(location: offset, length: 1), in: container)
        return box.offsetBy(dx: -frame.minX, dy: -frame.minY)
    }
}

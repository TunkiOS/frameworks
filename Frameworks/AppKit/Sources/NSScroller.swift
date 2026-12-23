#if os(macOS)
import AppKitPrivate
import Foundation

/// What a scroller keeps besides a control's state.
final class ScrollerState {
    var knobProportion: CGFloat = 0
    var value: CGFloat = 0
    var style = NSScroller.Style.legacy
    var knobStyle = NSScroller.KnobStyle.default
    var arrowsPosition = NSScroller.ArrowPosition(rawValue: 0)!
    var tint = NSControlTint.defaultControlTint
    var hitPart = NSScroller.Part.noPart
    /// The scroll view the scroller scrolls; not retained.
    weak var scrollView: NSScrollView?
    /// Where a drag of the knob began, along the scroller, and the value then.
    var dragStart: (point: CGFloat, value: CGFloat)?
}

@objc @implementation
extension NSScroller {
    @nonobjc final let scrollerState = ScrollerState()

    /// The size the scroller is drawn at; a change redraws it.
    @objc public override var controlSize: NSControl.ControlSize {
        get { super.controlSize }
        set {
            super.controlSize = newValue
            needsDisplay = true
        }
    }

    // QUIRK: a new scroller is disabled, in the legacy style, with its knob
    // proportion and value at 0 and no usable parts. Observed by reading a
    // new 15 by 200 scroller on macOS 27.0.1; pinned by ScrollViewTests.
    @objc(initWithFrame:) override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        isEnabled = false
    }

    @objc override init() {
        super.init()
        isEnabled = false
    }

    /// Makes a scroller from an archive; it starts disabled, as a new one does.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        isEnabled = false
        applyArchivedScrollerState(coder)
    }

    @objc(compatibleWithOverlayScrollers) class var isCompatibleWithOverlayScrollers: Bool {
        @objc(isCompatibleWithOverlayScrollers) get { true }
    }

    @objc(scrollerWidthForControlSize:scrollerStyle:)
    class func scrollerWidth(for controlSize: NSControl.ControlSize, scrollerStyle: NSScroller.Style) -> CGFloat {
        CGFloat(ScrollerWidth.width(controlSize: Int(controlSize.rawValue), style: scrollerStyle.rawValue))
    }

    @objc class var preferredScrollerStyle: NSScroller.Style { .overlay }

    @objc var scrollerStyle: NSScroller.Style {
        get { scrollerState.style }
        set { scrollerState.style = newValue; needsDisplay = true }
    }

    @objc var knobStyle: NSScroller.KnobStyle {
        get { scrollerState.knobStyle }
        set { scrollerState.knobStyle = newValue; needsDisplay = true }
    }

    @objc var knobProportion: CGFloat {
        get { scrollerState.knobProportion }
        set { scrollerState.knobProportion = min(max(newValue, 0), 1); needsDisplay = true }
    }

    @objc public override var doubleValue: Double {
        get { Double(scrollerState.value) }
        set { scrollerState.value = CGFloat(min(max(newValue, 0), 1)); needsDisplay = true }
    }

    @objc public override var floatValue: Float {
        get { Float(scrollerState.value) }
        set { doubleValue = Double(newValue) }
    }

    @objc var usableParts: NSScroller.UsableParts { isEnabled ? .allScrollerParts : .noScrollerParts }
    @objc var hitPart: NSScroller.Part { scrollerState.hitPart }

    @objc func checkSpaceForParts() {}

    /// The knob and slot as they stand.
    @nonobjc final var knob: ScrollerKnob {
        ScrollerKnob(bounds: bounds.viewRect, proportion: Double(scrollerState.knobProportion), value: Double(scrollerState.value))
    }

    @objc(rectForPart:) func rect(for partCode: NSScroller.Part) -> NSRect {
        NSRect(knob.rect(forPart: ScrollerPartCode(rawValue: Int(partCode.rawValue)) ?? .none))
    }

    @objc(testPart:) func testPart(_ point: NSPoint) -> NSScroller.Part {
        guard isEnabled else { return .noPart }
        return NSScroller.Part(rawValue: UInt(knob.part(at: convert(point, from: nil).viewPoint).rawValue)) ?? .noPart
    }

    @objc func drawKnob() {}
    @objc(drawKnobSlotInRect:highlight:) func drawKnobSlot(in slotRect: NSRect, highlight flag: Bool) {}

    @objc(trackKnob:) func trackKnob(with event: NSEvent) { followDrag(event) }

    @objc(flipped) public override var isFlipped: Bool { @objc(isFlipped) get { true } }

    // MARK: Mouse

    @objc(mouseDown:) public override func mouseDown(with event: NSEvent) {
        guard isEnabled else { return }
        let point = convert(event.locationInWindow, from: nil)
        let geometry = knob
        let part = geometry.part(at: point.viewPoint)
        scrollerState.hitPart = NSScroller.Part(rawValue: UInt(part.rawValue)) ?? .noPart
        if part != .knob {
            // A click in the slot moves the knob there.
            scrollerState.value = CGFloat(geometry.value(clickingAt: point.viewPoint))
            moved()
        }
        scrollerState.dragStart = (geometry.vertical ? point.y : point.x, scrollerState.value)
    }

    @objc(mouseDragged:) public override func mouseDragged(with event: NSEvent) { followDrag(event) }

    /// The knob follows the mouse from where the drag began.
    @nonobjc private final func followDrag(_ event: NSEvent) {
        guard let start = scrollerState.dragStart else { return }
        let point = convert(event.locationInWindow, from: nil)
        let geometry = knob
        scrollerState.value = CGFloat(geometry.value(from: Double(start.value), draggedBy: Double((geometry.vertical ? point.y : point.x) - start.point)))
        moved()
    }

    @objc(mouseUp:) public override func mouseUp(with event: NSEvent) { scrollerState.dragStart = nil }

    @nonobjc private final func moved() {
        needsDisplay = true
        scrollerState.scrollView?.scrollerMoved(self)
        _ = sendAction(action, to: target)
    }

    // MARK: Drawing

    /// The knob: a rounded bar, darker on a light appearance.
    @objc(drawRect:) public override func draw(_ dirtyRect: NSRect) {
        guard isEnabled, scrollerState.knobProportion < 1 else { return }
        let rect = NSRect(knob.knobRect).insetBy(dx: 1, dy: 1)
        guard rect.width > 0, rect.height > 0 else { return }
        NSColor(white: 0, alpha: 0.35).setFill()
        let radius = min(rect.width, rect.height) / 2
        NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius).fill()
    }

    /// Writes what `init(coder:)` reads.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        writeScrollerState(coder)
    }
}

@objc(NSDeprecated) @implementation
extension NSScroller {
    @objc class func scrollerWidth() -> CGFloat { CGFloat(ScrollerWidth.width(controlSize: 0, style: 0)) }

    @objc(scrollerWidthForControlSize:) class func scrollerWidth(for controlSize: NSControl.ControlSize) -> CGFloat {
        CGFloat(ScrollerWidth.width(controlSize: Int(controlSize.rawValue), style: 0))
    }

    @objc(setFloatValue:knobProportion:) func setFloatValue(_ value: Float, knobProportion proportion: CGFloat) {
        doubleValue = Double(value)
        knobProportion = proportion
    }

    @objc var arrowsPosition: NSScroller.ArrowPosition {
        get { scrollerState.arrowsPosition }
        set { scrollerState.arrowsPosition = newValue }
    }

    @objc var controlTint: NSControlTint {
        get { scrollerState.tint }
        set { scrollerState.tint = newValue }
    }

    @objc(highlight:) func highlight(_ flag: Bool) {}
    @objc(trackScrollButtons:) func trackScrollButtons(with event: NSEvent) {}
    @objc func drawParts() {}
    @objc(drawArrow:highlight:) func drawArrow(_ whichArrow: NSScroller.Arrow, highlight flag: Bool) {}
}
#endif

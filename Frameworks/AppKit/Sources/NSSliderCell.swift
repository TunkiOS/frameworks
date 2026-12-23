#if os(macOS)
import AppKitPrivate
import Foundation

/// The number an object stands for, as a slider reads it: a number as itself, text by its leading digits, anything else 0.
private func sliderNumber(_ value: Any?) -> Double {
    switch value {
    case let number as NSNumber: return number.doubleValue
    case let text as String: return (text as NSString).doubleValue
    default: return 0
    }
}

/// The rectangle of the layout as a Cocoa rectangle.
private func cocoaRect(_ rect: SliderRect) -> NSRect {
    NSRect(x: rect.x, y: rect.y, width: rect.width, height: rect.height)
}

// A slider's cell: the value, its range and tick marks. The geometry follows
// the cell's control view, as the system's does.

@objc @implementation
extension NSSliderCell {
    private var sliderLow = 0.0
    private var sliderHigh = 1.0
    private var sliderTicks = 0
    private var sliderSnaps = false
    /// The numbers behind the cell, gathered.
    @nonobjc private final var sliderScale: SliderScale {
        get { SliderScale(minValue: sliderLow, maxValue: sliderHigh, tickCount: sliderTicks, snapsToTicks: sliderSnaps) }
        set { sliderLow = newValue.minValue; sliderHigh = newValue.maxValue; sliderTicks = newValue.tickCount; sliderSnaps = newValue.snapsToTicks }
    }
    private var sliderAltIncrement = 0.0
    private var sliderKind = NSSlider.SliderType.linear
    /// -1 while the orientation follows the shape of the control view, otherwise 0 or 1.
    private var sliderVerticalSetting = -1
    private var sliderTickPosition = NSSlider.TickMarkPosition.below
    private var sliderKnobLength: CGFloat = 20

    /// Makes a slider cell from an archive.
    @objc(initWithCoder:) public required init(coder: NSCoder) {
        super.init(coder: coder)
        setUpSlider()
        applyArchivedSliderState(coder)
    }

    /// Makes a slider cell.
    @objc override init() {
        super.init()
        setUpSlider()
    }

    /// Makes a slider cell; the text is not shown.
    @objc(initTextCell:) override init(textCell string: String) {
        super.init(textCell: string)
        setUpSlider()
    }

    /// Makes a slider cell; the image is not shown.
    @objc(initImageCell:) override init(imageCell image: NSImage?) {
        super.init(imageCell: image)
        setUpSlider()
    }

    /// QUIRK: a new slider cell holds the number 0 and is still a null cell, sends its action on a press, a release and while dragged, and is continuous; observed on macOS 27.0.1, pinned by ValueControlTests.
    private func setUpSlider() {
        objectValue = NSNumber(value: 0.0)
        type = .nullCellType
        isContinuous = true
        _ = sendAction(on: [.leftMouseDown, .leftMouseUp, .leftMouseDragged])
    }

    /// A slider is followed until the button goes up.
    @objc public override class var prefersTrackingUntilMouseUp: Bool { true }

    // MARK: Value

    /// The value is a number inside the range, held to a tick mark when the cell asks.
    @objc public override var objectValue: Any? {
        get { super.objectValue }
        set {
            super.objectValue = NSNumber(value: sliderScale.stored(sliderNumber(newValue)))
            type = .nullCellType
        }
    }

    /// Text is read as a number.
    @objc public override var stringValue: String {
        get { super.stringValue }
        set { objectValue = newValue }
    }

    /// The range's lowest value; the value is brought into the new range.
    @objc var minValue: Double {
        get { sliderScale.minValue }
        set {
            sliderScale.minValue = newValue
            objectValue = NSNumber(value: sliderScale.clamped(doubleValue))
        }
    }

    /// The range's highest value; the value is brought into the new range.
    @objc var maxValue: Double {
        get { sliderScale.maxValue }
        set {
            sliderScale.maxValue = newValue
            objectValue = NSNumber(value: sliderScale.clamped(doubleValue))
        }
    }

    /// The step of an arrow key with the option key held.
    @objc var altIncrementValue: Double {
        get { sliderAltIncrement }
        set { sliderAltIncrement = newValue }
    }

    /// The shape.
    @objc var sliderType: NSSlider.SliderType {
        get { sliderKind }
        set { sliderKind = newValue }
    }

    // MARK: Geometry

    /// The bounds of the control view.
    private var area: CGRect { controlView?.bounds ?? .zero }

    /// Whether the track runs up and down.
    @objc(vertical) var isVertical: Bool {
        @objc(isVertical) get { sliderVerticalSetting >= 0 ? sliderVerticalSetting == 1 : area.height > area.width }
        set { sliderVerticalSetting = newValue ? 1 : 0 }
    }

    /// The knob's length along the track.
    @objc var knobThickness: CGFloat { sliderKnobLength }

    /// Sets the knob's length.
    @objc(setKnobThickness:) func setKnobThickness(_ thickness: CGFloat) { sliderKnobLength = thickness }

    /// The value one key step up (1) or down (-1) from the current one.
    @nonobjc final func keyStepValue(direction: Int) -> Double {
        sliderScale.keyStep(from: doubleValue, direction: direction, altIncrement: sliderAltIncrement, circular: sliderKind == .circular)
    }

    @nonobjc private final func layout(flipped: Bool) -> SliderLayout {
        SliderLayout(bounds: SliderRect(x: area.minX, y: area.minY, width: area.width, height: area.height), isVertical: isVertical, knobThickness: sliderKnobLength, isFlipped: flipped)
    }

    /// The area of the track: the bounds of the control view.
    @objc var trackRect: NSRect { area }

    /// The knob's rectangle for the value.
    @objc(knobRectFlipped:) func knobRect(flipped: Bool) -> NSRect {
        cocoaRect(layout(flipped: flipped).knobRect(atFraction: sliderScale.fraction(of: doubleValue)))
    }

    /// The track bar's rectangle.
    @objc(barRectFlipped:) func barRect(flipped: Bool) -> NSRect { cocoaRect(layout(flipped: flipped).barRect) }

    // MARK: Tick marks

    /// The number of tick marks.
    @objc var numberOfTickMarks: Int {
        get { sliderScale.tickCount }
        set { sliderScale.tickCount = max(newValue, 0) }
    }

    /// The side the tick marks are on.
    @objc var tickMarkPosition: NSSlider.TickMarkPosition {
        get { sliderTickPosition }
        set { sliderTickPosition = newValue }
    }

    /// Whether the value is held to a tick mark.
    @objc var allowsTickMarkValuesOnly: Bool {
        get { sliderScale.snapsToTicks }
        set { sliderScale.snapsToTicks = newValue }
    }

    /// The value of a tick mark.
    @objc(tickMarkValueAtIndex:) func tickMarkValue(at index: Int) -> Double { sliderScale.tickValue(at: index) }

    /// The rectangle of a tick mark, in the control view's own orientation.
    @objc(rectOfTickMarkAtIndex:) func rectOfTickMark(at index: Int) -> NSRect {
        cocoaRect(layout(flipped: controlView?.isFlipped ?? true).tickRect(atFraction: sliderScale.fraction(of: sliderScale.tickValue(at: index))))
    }

    /// The index of the tick mark whose rectangle has the point, or NSNotFound.
    @objc(indexOfTickMarkAtPoint:) func indexOfTickMark(at point: NSPoint) -> Int {
        (0..<sliderScale.tickCount).first { rectOfTickMark(at: $0).contains(point) } ?? Int.max
    }

    /// The tick mark value nearest a value.
    @objc(closestTickMarkValueToValue:) func closestTickMarkValue(toValue value: Double) -> Double {
        sliderScale.closestTickValue(to: value)
    }

    // MARK: Drawing

    /// Whether the control view counts from the top.
    private var drawsFlipped: Bool { controlView?.isFlipped ?? true }

    /// The bar, the tick marks and the knob, in that order.
    @objc(drawInteriorWithFrame:inView:) public override func drawInterior(withFrame cellFrame: NSRect, in controlView: NSView) {
        drawBar(inside: barRect(flipped: controlView.isFlipped), flipped: controlView.isFlipped)
        if sliderScale.tickCount > 0 { drawTickMarks() }
        drawKnob()
    }

    /// A round knob, or a dot on a circular slider, filled white and outlined.
    @objc(drawKnob:) func drawKnob(_ knobRect: NSRect) {
        guard knobRect.width > 0, knobRect.height > 0 else { return }
        if sliderKind == .circular {
            let dot = NSRect(x: knobRect.midX - 2, y: knobRect.midY - 2, width: 4, height: 4)
            (isEnabled ? NSColor.secondaryLabelColor : NSColor.tertiaryLabelColor).setFill()
            NSBezierPath(ovalIn: dot).fill()
            return
        }
        let radius = min(knobRect.width, knobRect.height) / 2
        let knob = NSBezierPath(roundedRect: knobRect.insetBy(dx: 0.5, dy: 0.5), xRadius: radius, yRadius: radius)
        NSColor.white.setFill()
        knob.fill()
        NSColor.tertiaryLabelColor.setStroke()
        knob.lineWidth = 1
        knob.stroke()
    }

    /// The knob where the value puts it.
    @objc func drawKnob() { drawKnob(knobRect(flipped: drawsFlipped)) }

    /// A rounded bar, filled with the accent color (or the slider's fill color) from the minimum's end to the knob; a circular slider is a ring.
    @objc(drawBarInside:flipped:) func drawBar(inside rect: NSRect, flipped: Bool) {
        guard rect.width > 0, rect.height > 0 else { return }
        if sliderKind == .circular {
            let side = min(area.width, area.height)
            let circle = NSRect(x: area.midX - side / 2, y: area.midY - side / 2, width: side, height: side).insetBy(dx: 1, dy: 1)
            NSColor.white.setFill()
            NSBezierPath(ovalIn: circle).fill()
            NSColor.tertiaryLabelColor.setStroke()
            NSBezierPath(ovalIn: circle).stroke()
            return
        }
        let radius = min(rect.width, rect.height) / 2
        NSColor.quaternaryLabelColor.setFill()
        NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius).fill()
        let knob = knobRect(flipped: flipped)
        var filled = rect
        if isVertical {
            if flipped {
                filled.origin.y = knob.midY
                filled.size.height = rect.maxY - knob.midY
            } else {
                filled.size.height = knob.midY - rect.minY
            }
        } else {
            filled.size.width = knob.midX - rect.minX
        }
        guard filled.width > 0, filled.height > 0 else { return }
        let fill = isEnabled ? ((controlView as? NSSlider)?.trackFillColor ?? NSColor.controlAccentColor) : NSColor.tertiaryLabelColor
        fill.setFill()
        NSBezierPath(roundedRect: filled, xRadius: radius, yRadius: radius).fill()
    }

    /// A small square for each tick mark.
    @objc func drawTickMarks() {
        NSColor.secondaryLabelColor.setFill()
        for index in 0..<sliderScale.tickCount { NSRectFill(rectOfTickMark(at: index)) }
    }

    // MARK: Tracking

    /// A slider is followed with the mouse.
    @objc public override var _compatTracksMouse: Bool { true }

    private func moveKnob(to point: NSPoint) {
        let fraction = layout(flipped: controlView?.isFlipped ?? true).fraction(at: point.x, y: point.y)
        objectValue = NSNumber(value: sliderScale.value(atFraction: fraction))
    }

    /// The knob goes to the point where the mouse went down.
    @objc public override func startTracking(at startPoint: NSPoint, in controlView: NSView) -> Bool {
        moveKnob(to: startPoint)
        return true
    }

    /// The knob follows the mouse.
    @objc public override func continueTracking(last lastPoint: NSPoint, current currentPoint: NSPoint, in controlView: NSView) -> Bool {
        moveKnob(to: currentPoint)
        return true
    }

    /// Writes what `init(coder:)` reads.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        writeSliderCellState(coder)
    }
}
#endif

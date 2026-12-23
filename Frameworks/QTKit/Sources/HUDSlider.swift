// A slider drawn over a movie. No header declares it: its methods and what they do were
// observed in the system's framework, on macOS 27.0.1.
import AppKit
import QTKitPrivate

/// The slider's cell: a value between two ends, and a knob on a track 10 points high.
@objc(QTHUDSliderCell)
public class QTHUDSliderCell: NSActionCell {
    // `NSCell` copies a cell's memory, so what is stored here has nothing to retain.
    final var scale = ControlScale()
    /// How far the pointer is from the middle of the knob it holds.
    private final var grip = 0.0
    /// The value where the knob was dragged to, when it isn't the cell's yet.
    private final var dragged = Double.nan
    private final var tracks = false

    var track: ControlTrack { .slider }
    var height: Double { ControlTrack.sliderHeight }
    var keyStep: Double { scale.keyStep }
    /// Fractions of the track that are lighter, two for each range.
    var highlights: [NSNumber] { [] }

    public override init() {
        super.init()
        prepare()
    }

    public override init(textCell string: String) {
        super.init(textCell: string)
        prepare()
    }

    public override init(imageCell image: NSImage?) {
        super.init(imageCell: image)
        prepare()
    }

    public required init(coder: NSCoder) {
        super.init(coder: coder)
        scale = ControlScale(value: coder.decodeDouble(forKey: "QTHUDSliderCellCurrentValueKey"),
                             minimum: coder.decodeDouble(forKey: "QTHUDSliderCellMinValueKey"),
                             maximum: coder.decodeDouble(forKey: "QTHUDSliderCellMaxValueKey"))
    }

    private func prepare() {
        isBordered = false
        isContinuous = false
    }

    public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        coder.encode(scale.value, forKey: "QTHUDSliderCellCurrentValueKey")
        coder.encode(scale.minimum, forKey: "QTHUDSliderCellMinValueKey")
        coder.encode(scale.maximum, forKey: "QTHUDSliderCellMaxValueKey")
    }

    public override class var prefersTrackingUntilMouseUp: Bool { true }

    // MARK: The value

    /// The lower end. The value is never less.
    @objc public dynamic var minValue: Double {
        get { scale.minimum }
        set { change { $0.setMinimum(newValue) } }
    }

    /// The upper end. The value is never more, unless the lower end is above it.
    @objc public dynamic var maxValue: Double {
        get { scale.maximum }
        set { change { $0.setMaximum(newValue) } }
    }

    final func change(_ body: (inout ControlScale) -> Void) {
        let old = scale
        body(&scale)
        if scale != old { redraw() }
    }

    private func redraw() { (controlView as? NSControl)?.updateCell(self) }

    public override var doubleValue: Double {
        get { scale.value }
        set { change { $0.set(newValue) } }
    }
    public override var floatValue: Float {
        get { Float(scale.value) }
        set { doubleValue = Double(newValue) }
    }
    public override var intValue: Int32 {
        get { Int32(clamping: integerValue) }
        set { doubleValue = Double(newValue) }
    }
    public override var integerValue: Int {
        get { Int(exactly: scale.value.rounded(.towardZero)) ?? (scale.value < 0 ? .min : .max) }
        set { doubleValue = Double(newValue) }
    }
    public override var stringValue: String {
        get { NSNumber(value: scale.value).stringValue }
        set { doubleValue = (newValue as NSString).doubleValue }
    }
    public override var objectValue: Any? {
        get { NSNumber(value: scale.value) }
        set { doubleValue = (newValue as? NSNumber)?.doubleValue ?? (newValue as? NSString)?.doubleValue ?? 0 }
    }

    // MARK: Places

    /// Where the knob is for a value.
    @objc(knobRectAtValue:withFrame:inView:)
    public func knobRect(atValue value: Double, withFrame frame: NSRect, in view: NSView?) -> NSRect {
        NSRect(track.knob(at: value, on: scale, in: MovieRect(frame)))
    }

    /// The part of the frame a click can move the knob in.
    @objc(mouseTrackingRectWithFrame:inView:)
    public func mouseTrackingRect(withFrame frame: NSRect, in view: NSView?) -> NSRect { NSRect(track.clickArea(in: MovieRect(frame))) }

    /// The middle of the knob for a value.
    @objc(pointAtValue:withFrame:inView:)
    public func point(atValue value: Double, withFrame frame: NSRect, in view: NSView?) -> NSPoint {
        let point = track.point(at: value, on: scale, in: MovieRect(frame))
        return NSPoint(x: point.x, y: point.y)
    }

    /// The value at a place, which can be beyond the ends.
    @objc(valueAtPoint:withFrame:inView:)
    public func value(at point: NSPoint, withFrame frame: NSRect, in view: NSView?) -> Double {
        track.value(atX: point.x, on: scale, in: MovieRect(frame))
    }

    public override func cellSize(forBounds rect: NSRect) -> NSSize { NSSize(width: rect.width, height: height) }

    // MARK: The mouse

    /// Whether the user is dragging the knob.
    @objc public var isTrackingMouse: Bool { tracks }

    @objc(startTrackingAt:inRect:ofView:)
    public func startTracking(at point: NSPoint, in rect: NSRect, of view: NSView) -> Bool {
        let holdsKnob = knobRect(atValue: scale.value, withFrame: rect, in: view).contains(point)
        grip = holdsKnob ? point.x - self.point(atValue: scale.value, withFrame: rect, in: view).x : 0
        if !holdsKnob { drag(to: point, in: rect, of: view) }
        return true
    }

    @objc(continueTracking:at:inRect:ofView:)
    public func continueTracking(_ last: NSPoint, at point: NSPoint, in rect: NSRect, of view: NSView) -> Bool {
        drag(to: point, in: rect, of: view)
        return true
    }

    @objc(stopTracking:at:inRect:ofView:mouseIsUp:)
    public func stopTracking(_ last: NSPoint, at point: NSPoint, in rect: NSRect, of view: NSView, mouseIsUp: Bool) {
        if mouseIsUp { doubleValue = value(at: NSPoint(x: point.x - grip, y: point.y), withFrame: rect, in: view) }
        (dragged, grip) = (.nan, 0)
        view.needsDisplay = true
    }

    public override func startTracking(at point: NSPoint, in view: NSView) -> Bool { startTracking(at: point, in: view.bounds, of: view) }
    public override func continueTracking(last: NSPoint, current: NSPoint, in view: NSView) -> Bool {
        continueTracking(last, at: current, in: view.bounds, of: view)
    }
    public override func stopTracking(last: NSPoint, current: NSPoint, in view: NSView, mouseIsUp: Bool) {
        stopTracking(last, at: current, in: view.bounds, of: view, mouseIsUp: mouseIsUp)
    }

    /// Moves the knob. The value follows at once only in a continuous cell.
    private func drag(to point: NSPoint, in rect: NSRect, of view: NSView) {
        let value = value(at: NSPoint(x: point.x - grip, y: point.y), withFrame: rect, in: view)
        if isContinuous { doubleValue = value } else { dragged = scale.limited(value) }
        view.needsDisplay = true
    }

    public override func trackMouse(with event: NSEvent, in rect: NSRect, of view: NSView, untilMouseUp: Bool) -> Bool {
        func place(_ event: NSEvent) -> NSPoint { view.convert(event.locationInWindow, from: nil) }
        func tell(if old: Double) { if isContinuous, scale.value != old { send(in: view) } }
        guard isEnabled else { return false }
        tracks = true
        defer { tracks = false }
        var last = place(event), old = scale.value
        guard startTracking(at: last, in: rect, of: view) else { return false }
        tell(if: old)
        while let next = view.window?.nextEvent(matching: [.leftMouseDragged, .leftMouseUp]) {
            let point = place(next)
            old = scale.value
            if next.type == .leftMouseUp {
                stopTracking(last, at: point, in: rect, of: view, mouseIsUp: true)
                if isContinuous { tell(if: old) } else { send(in: view) }
                return true
            }
            if !continueTracking(last, at: point, in: rect, of: view) { break }
            tell(if: old)
            last = point
        }
        return false
    }

    private func send(in view: NSView?) {
        if let control = view as? NSControl { control.sendAction(action, to: target) }
    }

    /// A slider is hit in its frame, whatever part of it that is.
    public override func hitTest(for event: NSEvent, in rect: NSRect, of view: NSView) -> NSCell.HitResult {
        rect.contains(view.convert(event.locationInWindow, from: nil)) ? [.contentArea, .trackableArea] : []
    }

    // MARK: The keyboard

    /// Changes the value as a user does, and sends the action.
    final func move(to value: Double) {
        doubleValue = value
        send(in: controlView)
    }

    @objc public func moveLeft(_ sender: Any?) { move(to: scale.value - keyStep) }
    @objc public func moveDown(_ sender: Any?) { move(to: scale.value - keyStep) }
    @objc public func moveRight(_ sender: Any?) { move(to: scale.value + keyStep) }
    @objc public func moveUp(_ sender: Any?) { move(to: scale.value + keyStep) }
    /// Page keys go to the ends.
    @objc public func pageDown(_ sender: Any?) { move(to: scale.minimum) }
    @objc public func pageUp(_ sender: Any?) { move(to: scale.maximum) }

    // MARK: Drawing

    public override func draw(withFrame frame: NSRect, in view: NSView) { drawInterior(withFrame: frame, in: view) }

    public override func drawInterior(withFrame frame: NSRect, in view: NSView) {
        guard let context = NSGraphicsContext.current else { return }
        let shown = dragged.isNaN ? scale.value : dragged, isDragging = tracks || !dragged.isNaN
        var options: [String: Any] = [
            "QTUIIsFlippedKey": view.isFlipped,
            "QTUIStateKey": !isEnabled ? "QTUIStateDisabled" : isDragging ? "QTUIStatePressed" : "QTUIStateActive",
            "QTUIWidgetSliderDrawOutlineKey": isBordered,
            "QTUIWidgetSliderHighlightedRangesKey": highlights,
        ]
        // The track is lower in its place than a slider's, and has a knob of its own size.
        options["QTUIWidgetKey"] = "QTUIWidgetSlider"
        options["QTUIWidgetSliderNoIndicatorKey"] = true
        drawHUD(frame, context.cgContext, options as NSDictionary)
        options["QTUIWidgetKey"] = "QTUIWidgetSliderThumb"
        drawHUD(knobRect(atValue: shown, withFrame: frame, in: view), context.cgContext, options as NSDictionary)
    }

    // MARK: Accessibility

    private static let settable: Set<NSAccessibility.Attribute> = [.value, .focused]

    public override func accessibilityAttributeNames() -> [NSAccessibility.Attribute] {
        let own: [NSAccessibility.Attribute] = [.value, .minValue, .maxValue, .orientation]
        return super.accessibilityAttributeNames().filter { !own.contains($0) } + own
    }

    public override func accessibilityAttributeValue(_ attribute: NSAccessibility.Attribute) -> Any? {
        switch attribute {
        case .role: NSAccessibility.Role.slider
        case .roleDescription: NSAccessibility.Role.slider.description(with: nil)
        case .value: scale.value
        case .minValue: scale.minimum
        case .maxValue: scale.maximum
        case .orientation: NSAccessibility.OrientationValue.horizontal
        default: super.accessibilityAttributeValue(attribute)
        }
    }

    public override func accessibilityIsAttributeSettable(_ attribute: NSAccessibility.Attribute) -> Bool { Self.settable.contains(attribute) }

    public override func accessibilitySetValue(_ value: Any?, forAttribute attribute: NSAccessibility.Attribute) {
        guard attribute == .value, let value = value as? NSNumber else { return super.accessibilitySetValue(value, forAttribute: attribute) }
        move(to: value.doubleValue)
    }

    public override func accessibilityActionNames() -> [NSAccessibility.Action] { [.decrement, .increment] }
    public override func accessibilityActionDescription(_ action: NSAccessibility.Action) -> String? { action.description }

    public override func accessibilityPerformAction(_ action: NSAccessibility.Action) {
        switch action {
        case .decrement: moveLeft(nil)
        case .increment: moveRight(nil)
        default: super.accessibilityPerformAction(action)
        }
    }
}

/// A slider drawn over a movie.
@objc(QTHUDSlider)
public class QTHUDSlider: NSControl {
    public override class var cellClass: AnyClass? {
        get { QTHUDSliderCell.self }
        set {}
    }

    private var slider: QTHUDSliderCell? { cell as? QTHUDSliderCell }

    public override var acceptsFirstResponder: Bool { isEnabled }
    public override var intrinsicContentSize: NSSize { NSSize(width: NSView.noIntrinsicMetric, height: slider?.height ?? 0) }

    /// The lower end.
    @objc public dynamic var minValue: Double {
        get { slider?.minValue ?? 0 }
        set { slider?.minValue = newValue }
    }

    /// The upper end.
    @objc public dynamic var maxValue: Double {
        get { slider?.maxValue ?? 0 }
        set { slider?.maxValue = newValue }
    }

    /// Whether the track has an outline.
    @objc(bordered) public dynamic var isBordered: Bool {
        @objc(isBordered) get { slider?.isBordered ?? false }
        @objc(setBordered:) set { slider?.isBordered = newValue }
    }

    public override func mouseDown(with event: NSEvent) {
        if slider?.trackMouse(with: event, in: bounds, of: self, untilMouseUp: true) != true { super.mouseDown(with: event) }
    }

    public override func keyDown(with event: NSEvent) { interpretKeyEvents([event]) }
    public override func moveLeft(_ sender: Any?) { slider?.moveLeft(sender) }
    public override func moveRight(_ sender: Any?) { slider?.moveRight(sender) }
    public override func moveUp(_ sender: Any?) { slider?.moveUp(sender) }
    public override func moveDown(_ sender: Any?) { slider?.moveDown(sender) }
    public override func pageUp(_ sender: Any?) { slider?.pageUp(sender) }
    public override func pageDown(_ sender: Any?) { slider?.pageDown(sender) }
}

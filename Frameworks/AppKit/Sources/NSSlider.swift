#if os(macOS)
import Foundation

// A slider is a control over a slider cell. Pressing on the track moves the
// knob there; dragging moves it on, and the action goes out on the press, on
// the drag and on the release.

@objc @implementation
extension NSSlider {
    private var sliderNeutral = 0.0
    private var sliderFill: NSColor?
    private var sliderProminence = NSTintProminence.automatic
    private var sliderMinimumAccessory: NSSliderAccessory?
    private var sliderMaximumAccessory: NSSliderAccessory?

    private var sliderCell: NSSliderCell? { cell as? NSSliderCell }

    /// A slider with a target and an action.
    @objc(sliderWithTarget:action:) class func slider(target: Any?, action: Selector?) -> Self {
        let slider = (self as NSObject.Type).init() as! Self
        slider.target = target as AnyObject?
        slider.action = action
        return slider
    }

    /// A slider with a value, a range, a target and an action.
    @objc(sliderWithValue:minValue:maxValue:target:action:) class func slider(value: Double, minValue: Double, maxValue: Double, target: Any?, action: Selector?) -> Self {
        let slider = (self as NSObject.Type).init() as! Self
        slider.minValue = minValue
        slider.maxValue = maxValue
        slider.doubleValue = value
        slider.target = target as AnyObject?
        slider.action = action
        return slider
    }

    /// The lowest value.
    @objc var minValue: Double {
        get { sliderCell?.minValue ?? 0 }
        set { sliderCell?.minValue = newValue; needsDisplay = true }
    }
    /// The highest value.
    @objc var maxValue: Double {
        get { sliderCell?.maxValue ?? 1 }
        set { sliderCell?.maxValue = newValue; needsDisplay = true }
    }
    /// The value a slider that fills from the middle starts from; kept as set.
    @objc var neutralValue: Double {
        get { sliderNeutral }
        set { sliderNeutral = newValue; needsDisplay = true }
    }
    /// The step of an arrow key with the option key held.
    @objc var altIncrementValue: Double {
        get { sliderCell?.altIncrementValue ?? 0 }
        set { sliderCell?.altIncrementValue = newValue }
    }
    /// The shape.
    @objc var sliderType: NSSlider.SliderType {
        get { sliderCell?.sliderType ?? .linear }
        set { sliderCell?.sliderType = newValue; needsDisplay = true }
    }
    /// Whether the track runs up and down.
    @objc(vertical) var isVertical: Bool {
        @objc(isVertical) get { sliderCell?.isVertical ?? false }
        set { sliderCell?.isVertical = newValue; needsDisplay = true }
    }
    /// The knob's length along the track.
    @objc var knobThickness: CGFloat { sliderCell?.knobThickness ?? 20 }

    /// Sets the knob's length.
    @objc(setKnobThickness:) func setKnobThickness(_ thickness: CGFloat) {
        sliderCell?.setKnobThickness(thickness)
        needsDisplay = true
    }
    /// The color of the filled part of the track.
    @objc var trackFillColor: NSColor? {
        get { sliderFill }
        set { sliderFill = newValue; needsDisplay = true }
    }

    /// How strongly the filled part of the track shows its tint.
    @objc var tintProminence: NSTintProminence {
        get { sliderProminence }
        set { sliderProminence = newValue; needsDisplay = true }
    }

    /// The accessory at the minimum's end, which its behavior acts on the slider through.
    @objc private var minimumValueAccessory: NSSliderAccessory? {
        get { sliderMinimumAccessory }
        set {
            sliderMinimumAccessory?.attachedSlider = nil
            sliderMinimumAccessory = newValue
            newValue?.attachedSlider = self
            newValue?.isAtMinimum = true
        }
    }
    /// The accessory at the maximum's end.
    @objc private var maximumValueAccessory: NSSliderAccessory? {
        get { sliderMaximumAccessory }
        set {
            sliderMaximumAccessory?.attachedSlider = nil
            sliderMaximumAccessory = newValue
            newValue?.attachedSlider = self
            newValue?.isAtMinimum = false
        }
    }

    /// A slider takes the click that brings its window forward.
    @objc(acceptsFirstMouse:) public override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    /// The number of tick marks.
    @objc var numberOfTickMarks: Int {
        get { sliderCell?.numberOfTickMarks ?? 0 }
        set { sliderCell?.numberOfTickMarks = newValue; needsDisplay = true }
    }
    /// The side the tick marks are on.
    @objc var tickMarkPosition: NSSlider.TickMarkPosition {
        get { sliderCell?.tickMarkPosition ?? .below }
        set { sliderCell?.tickMarkPosition = newValue; needsDisplay = true }
    }
    /// Whether the value is held to a tick mark.
    @objc var allowsTickMarkValuesOnly: Bool {
        get { sliderCell?.allowsTickMarkValuesOnly ?? false }
        set { sliderCell?.allowsTickMarkValuesOnly = newValue }
    }
    /// The value of a tick mark.
    @objc(tickMarkValueAtIndex:) func tickMarkValue(at index: Int) -> Double { sliderCell?.tickMarkValue(at: index) ?? 0 }
    /// The rectangle of a tick mark.
    @objc(rectOfTickMarkAtIndex:) func rectOfTickMark(at index: Int) -> NSRect { sliderCell?.rectOfTickMark(at: index) ?? .zero }
    /// The index of the tick mark at a point, or NSNotFound.
    @objc(indexOfTickMarkAtPoint:) func indexOfTickMark(at point: NSPoint) -> Int { sliderCell?.indexOfTickMark(at: point) ?? Int.max }
    /// The tick mark value nearest a value.
    @objc(closestTickMarkValueToValue:) func closestTickMarkValue(toValue value: Double) -> Double {
        sliderCell?.closestTickMarkValue(toValue: value) ?? value
    }
    // MARK: Keys

    /// Moves the value by a key step and sends the action; a disabled slider does not move.
    @nonobjc private final func step(_ direction: Int) {
        guard isEnabled, let cell = sliderCell else { return }
        cell.doubleValue = cell.keyStepValue(direction: direction)
        needsDisplay = true
        _ = sendAction(action, to: target)
    }

    /// Moves the value to an end and sends the action.
    /// QUIRK: pageUp: takes a slider to its maximum and pageDown: to its minimum, sending the action; observed on macOS 27.0.1, pinned by ValueControlTests.
    @nonobjc private final func jump(toMaximum: Bool) {
        guard isEnabled, let cell = sliderCell else { return }
        cell.doubleValue = toMaximum ? cell.maxValue : cell.minValue
        needsDisplay = true
        _ = sendAction(action, to: target)
    }

    /// One step up.
    @objc(moveUp:) public override func moveUp(_ sender: Any?) { step(1) }
    /// One step up.
    @objc(moveRight:) public override func moveRight(_ sender: Any?) { step(1) }
    /// One step down.
    @objc(moveDown:) public override func moveDown(_ sender: Any?) { step(-1) }
    /// One step down.
    @objc(moveLeft:) public override func moveLeft(_ sender: Any?) { step(-1) }
    /// To the maximum.
    @objc(pageUp:) public override func pageUp(_ sender: Any?) { jump(toMaximum: true) }
    /// To the minimum.
    @objc(pageDown:) public override func pageDown(_ sender: Any?) { jump(toMaximum: false) }

    /// The arrow keys step the value and the page keys take it to an end; other keys go up the responder chain.
    @objc(keyDown:) public override func keyDown(with event: NSEvent) {
        guard let key = event.charactersIgnoringModifiers?.unicodeScalars.first else {
            super.keyDown(with: event)
            return
        }
        switch key.value {
        case 0xF700, 0xF703: step(1)
        case 0xF701, 0xF702: step(-1)
        case 0xF72C: jump(toMaximum: true)
        case 0xF72D: jump(toMaximum: false)
        default: super.keyDown(with: event)
        }
    }
}
#endif

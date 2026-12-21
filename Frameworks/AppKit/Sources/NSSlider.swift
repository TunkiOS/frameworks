#if os(macOS)
import Foundation

// A slider is a control over a slider cell. Pressing on the track moves the
// knob there; dragging moves it on, and the action goes out on the press, on
// the drag and on the release.

@objc @implementation
extension NSSlider {
    private var sliderNeutral = 0.0
    private var sliderFill: NSColor?

    private var sliderCell: NSSliderCell? { cell as? NSSliderCell }

    /// A slider with a target and an action.
    @objc(sliderWithTarget:action:) class func slider(target: Any?, action: Selector?) -> NSSlider {
        let slider = NSSlider(frame: .zero)
        slider.target = target as AnyObject?
        slider.action = action
        return slider
    }

    /// A slider with a value, a range, a target and an action.
    @objc(sliderWithValue:minValue:maxValue:target:action:) class func slider(value: Double, minValue: Double, maxValue: Double, target: Any?, action: Selector?) -> NSSlider {
        let slider = NSSlider(frame: .zero)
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
}
#endif

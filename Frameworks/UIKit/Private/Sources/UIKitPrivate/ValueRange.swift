/// A value kept between a minimum and a maximum, the way sliders and
/// steppers keep theirs.
///
/// Moving one limit past the other takes the other limit along, and the
/// value is brought back inside the range after every change.
public struct ValueRange<Value: BinaryFloatingPoint>: Equatable {
    /// The lowest value.
    public private(set) var minimum: Value
    /// The highest value.
    public private(set) var maximum: Value
    /// The value, always between the limits.
    public private(set) var value: Value

    /// Makes a range with a value, brought inside it.
    public init(minimum: Value, maximum: Value, value: Value) {
        self.minimum = minimum
        self.maximum = Swift.max(minimum, maximum)
        self.value = minimum
        setValue(value)
    }

    /// Sets the value; one outside the range takes the nearest limit, and NaN the maximum.
    /// QUIRK: a slider, a stepper and a progress view given NaN take their maximum; observed on Mac Catalyst 27.0 through UISlider.value, UIStepper.value and UIProgressView.progress, pinned by runValueControlTests.
    public mutating func setValue(_ newValue: Value) {
        value = newValue.isNaN ? maximum : Swift.min(Swift.max(newValue, minimum), maximum)
    }

    /// Sets the minimum; a maximum below it is raised to it.
    /// QUIRK: a minimum above the maximum raises the maximum, and the value, to it; observed on Mac Catalyst 27.0 through UISlider and UIStepper, pinned by runValueControlTests.
    public mutating func setMinimum(_ newMinimum: Value) {
        minimum = newMinimum
        if maximum < newMinimum { maximum = newMinimum }
        setValue(value)
    }

    /// Sets the maximum; a minimum above it is lowered to it.
    public mutating func setMaximum(_ newMaximum: Value) {
        maximum = newMaximum
        if minimum > newMaximum { minimum = newMaximum }
        setValue(value)
    }

    /// How far along the range the value is, from 0 to 1; 0 for an empty range.
    public var fraction: Value {
        let span = maximum - minimum
        return span > 0 ? (value - minimum) / span : 0
    }

    /// The value at a fraction of the range, the fraction kept between 0 and 1.
    public func value(atFraction fraction: Value) -> Value {
        minimum + (maximum - minimum) * Swift.min(Swift.max(fraction, 0), 1)
    }

    /// The value one step up (direction 1) or down (-1). A step past an end
    /// stops at that end, or, when the range wraps, goes to the other end.
    public func stepped(by step: Value, direction: Int, wraps: Bool) -> Value {
        let next = value + step * Value(direction)
        if next > maximum { return wraps ? minimum : maximum }
        if next < minimum { return wraps ? maximum : minimum }
        return next
    }

    /// Whether a step in a direction would change the value or wrap it.
    public func canStep(direction: Int, wraps: Bool) -> Bool {
        wraps || (direction > 0 ? value < maximum : value > minimum)
    }
}

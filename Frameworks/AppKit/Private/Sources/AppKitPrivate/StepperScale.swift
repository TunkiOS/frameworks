import Foundation

/// The numbers behind a stepper: a range, the step, and what happens at the ends.
public struct StepperScale: Equatable {
    /// The lowest value.
    public var minValue: Double
    /// The highest value.
    public var maxValue: Double
    /// How much one step changes the value.
    public var increment: Double
    /// Whether stepping past an end continues from the other end.
    public var wraps: Bool

    /// Makes a scale; a new stepper's range is 0 to 59, which fits minutes and seconds.
    /// QUIRK: a new NSStepper counts from 0 to 59 in steps of 1 and wraps; observed on macOS 27.0.1, pinned by ValueControlTests.
    public init(minValue: Double = 0, maxValue: Double = 59, increment: Double = 1, wraps: Bool = true) {
        self.minValue = minValue
        self.maxValue = maxValue
        self.increment = increment
        self.wraps = wraps
    }

    /// The value brought into the range.
    public func clamped(_ value: Double) -> Double {
        min(max(value.isNaN ? minValue : value, minValue), maxValue)
    }

    /// The value one step up (direction 1) or down (-1), wrapping or stopping at an end.
    public func stepped(_ value: Double, direction: Int) -> Double {
        let next = value + increment * Double(direction)
        if next > maxValue { return wraps ? minValue : maxValue }
        if next < minValue { return wraps ? maxValue : minValue }
        return next
    }
}

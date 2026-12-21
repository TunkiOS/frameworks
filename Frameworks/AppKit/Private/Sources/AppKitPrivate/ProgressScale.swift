import Foundation

/// The numbers behind a progress indicator: a range and a value kept inside it.
public struct ProgressScale: Equatable {
    /// The value of an empty bar.
    public var minValue: Double
    /// The value of a full bar.
    public var maxValue: Double

    /// Makes a scale; a progress indicator starts at 0 to 100.
    public init(minValue: Double = 0, maxValue: Double = 100) {
        self.minValue = minValue
        self.maxValue = maxValue
    }

    /// The value brought into the range.
    public func clamped(_ value: Double) -> Double {
        min(max(value.isNaN ? minValue : value, minValue), maxValue)
    }

    /// How full the bar is, from 0 to 1.
    public func fraction(of value: Double) -> Double {
        let span = maxValue - minValue
        return span <= 0 ? 0 : min(max((value - minValue) / span, 0), 1)
    }
}

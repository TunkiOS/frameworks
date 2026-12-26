// Absolute time, which counts the ticks of the machine's clock, nanoseconds, and durations: milliseconds, or microseconds
// where they are negative.

public struct ClockRate: Equatable, Sendable {

    /// A tick is `numerator` / `denominator` nanoseconds.
    public var numerator: UInt64
    public var denominator: UInt64

    public init(numerator: UInt64, denominator: UInt64) {
        self.numerator = numerator
        self.denominator = denominator
    }

    private static func scale(_ value: UInt64, _ numerator: UInt64, _ denominator: UInt64) -> UInt64 {
        let product = value.multipliedFullWidth(by: numerator)
        guard product.high < denominator else { return .max }
        return denominator.dividingFullWidth(product).quotient
    }

    /// Ticks as nanoseconds, rounded down, the largest number for more than there are.
    public func nanoseconds(ticks: UInt64) -> UInt64 { Self.scale(ticks, numerator, denominator) }
    public func ticks(nanoseconds: UInt64) -> UInt64 { Self.scale(nanoseconds, denominator, numerator) }
}

public enum DurationMath {

    public static let forever: Int32 = .max

    public static func nanoseconds(_ duration: Int32) -> UInt64 {
        duration >= 0 ? UInt64(duration) * 1_000_000 : UInt64(duration.magnitude) * 1000
    }

    /// Nanoseconds as microseconds, a negative duration, or as milliseconds where those are too many; the longest
    /// duration for more than there are.
    public static func duration(nanoseconds: UInt64) -> Int32 {
        if let microseconds = Int32(exactly: nanoseconds / 1000) { return -microseconds }
        return Int32(clamping: nanoseconds / 1_000_000)
    }

    public static func subtract(_ a: UInt64, _ b: UInt64) -> UInt64 { a > b ? a - b : 0 }
}

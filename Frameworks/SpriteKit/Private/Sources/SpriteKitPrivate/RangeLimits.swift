import SpriteGraph

/// The limits of a range as SpriteKit's `SKRange` builds them, in doubles with the largest
/// finite value standing for no limit.
public struct RangeLimits: Equatable, Sendable {
    /// The smallest allowed value.
    public var lower: Double
    /// The largest allowed value.
    public var upper: Double

    /// Limits that stop nothing.
    public static let none = RangeLimits(lower: -Double.greatestFiniteMagnitude, upper: Double.greatestFiniteMagnitude)

    /// Limits from a lower and an upper value.
    public init(lower: Double, upper: Double) {
        self.lower = lower
        self.upper = upper
    }

    /// At least `lower`.
    public static func lowerOnly(_ lower: Double) -> RangeLimits { RangeLimits(lower: lower, upper: none.upper) }

    /// At most `upper`.
    public static func upperOnly(_ upper: Double) -> RangeLimits { RangeLimits(lower: none.lower, upper: upper) }

    /// Exactly `value`.
    public static func constant(_ value: Double) -> RangeLimits { RangeLimits(lower: value, upper: value) }

    /// Within `variance` of `value`.
    public static func around(_ value: Double, variance: Double) -> RangeLimits {
        RangeLimits(lower: value - variance, upper: value + variance)
    }

    /// The engine's range, with the largest finite values as infinities.
    public var engine: ConstraintRange {
        ConstraintRange(lowerLimit: lower <= RangeLimits.none.lower ? -.infinity : Float(lower),
                        upperLimit: upper >= RangeLimits.none.upper ? .infinity : Float(upper))
    }
}

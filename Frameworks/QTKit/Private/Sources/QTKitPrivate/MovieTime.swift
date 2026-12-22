/// A time as QTKit keeps it: a count of units, of which `scale` make a second.
///
/// Indefinite times have no value. A time with no scale, or a negative one, counts as
/// indefinite when it is compared or computed with.
public struct MovieTime: Sendable {
    public var value: Int64
    public var scale: Int64
    public var isIndefinite: Bool

    /// The time with no value.
    public static let indefinite = MovieTime(uncheckedValue: 0, scale: 1, isIndefinite: true)
    public static let zero = MovieTime(uncheckedValue: 0, scale: 1, isIndefinite: false)

    /// Units a second for times made from a floating-point count of seconds: microseconds.
    public static let intervalScale: Int64 = 1_000_000

    public init(uncheckedValue value: Int64, scale: Int64, isIndefinite: Bool) {
        self.value = value
        self.scale = scale
        self.isIndefinite = isIndefinite
    }

    /// A time of `value` units. Without a scale, no units are the time zero, and any other
    /// count is indefinite.
    public init(value: Int64, scale: Int64) {
        self = scale == 0 ? (value == 0 ? .zero : .indefinite) : MovieTime(uncheckedValue: value, scale: scale, isIndefinite: false)
    }

    /// The time nearest to a count of seconds, in microseconds.
    public init(seconds: Double) {
        let units = (seconds * Double(Self.intervalScale)).rounded()
        guard units.isFinite else { self = .indefinite; return }
        self.init(value: Int64(exactly: units) ?? (units < 0 ? .min : .max), scale: Self.intervalScale)
    }

    /// Whether the time can be computed with.
    public var isNumeric: Bool { !isIndefinite && scale > 0 }

    /// The time in seconds, or nil when it has none.
    public var seconds: Double? {
        guard !isIndefinite, scale != 0 else { return nil }
        return Double(value) / Double(scale)
    }

    /// The same moment counted in units of another scale, to the nearest unit.
    public func scaled(to newScale: Int64) -> MovieTime {
        guard isNumeric, newScale > 0 else { return .indefinite }
        guard newScale != scale else { return self }
        return MovieTime(value: Self.divide(Int128(value) * Int128(newScale), by: Int128(scale)), scale: newScale)
    }

    /// The sum, in units of the left time.
    public static func + (left: MovieTime, right: MovieTime) -> MovieTime { left.combined(with: right, sign: 1) }

    /// The difference, in units of the left time.
    public static func - (left: MovieTime, right: MovieTime) -> MovieTime { left.combined(with: right, sign: -1) }

    private func combined(with other: MovieTime, sign: Int128) -> MovieTime {
        guard isNumeric, other.isNumeric else { return .indefinite }
        let converted = Int128(other.scaled(to: scale).value) * sign
        return MovieTime(value: Int64(clamping: Int128(value) + converted), scale: scale)
    }

    /// Rounds to the nearest whole number, halves away from zero, and keeps it in range.
    static func divide(_ dividend: Int128, by divisor: Int128) -> Int64 {
        let half = divisor / 2
        return Int64(clamping: (dividend + (dividend < 0 ? -half : half)) / divisor)
    }
}

/// Times are ordered by the moment they name, whatever their scales. Indefinite times are
/// equal to one another and later than every other.
extension MovieTime: Comparable {
    public static func == (left: MovieTime, right: MovieTime) -> Bool { left.order(to: right) == 0 }
    public static func < (left: MovieTime, right: MovieTime) -> Bool { left.order(to: right) < 0 }

    /// -1, 0 or 1 as this time is before, at or after another.
    public func order(to other: MovieTime) -> Int {
        switch (isNumeric, other.isNumeric) {
        case (false, false): return 0
        case (false, true): return 1
        case (true, false): return -1
        case (true, true):
            let left = Int128(value) * Int128(other.scale), right = Int128(other.value) * Int128(scale)
            return left < right ? -1 : left > right ? 1 : 0
        }
    }
}

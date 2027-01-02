// A cubic Bézier timing curve from (0, 0) to (1, 1): the progress of a
// value against the progress of time, shaped by two control points. The
// named curves of `UIViewAnimationCurve` are such curves.

public struct TimingCurve: Equatable, Sendable {
    public var x1: Double, y1: Double, x2: Double, y2: Double

    public init(_ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double) {
        (self.x1, self.y1, self.x2, self.y2) = (x1, y1, x2, y2)
    }

    /// The curves of `UIViewAnimationCurve`: ease in and out 0, ease in 1, ease out 2, linear 3.
    /// Control points observed through `UICubicTimingParameters` on Mac Catalyst 27.0.
    public static func named(_ curve: Int) -> TimingCurve {
        switch curve {
        case 1: return TimingCurve(0.42, 0, 1, 1)
        case 2: return TimingCurve(0, 0, 0.58, 1)
        case 3: return TimingCurve(0, 0, 1, 1)
        default: return TimingCurve(0.42, 0, 0.58, 1)
        }
    }

    /// The curve the system uses when none is named: a quick start that eases out.
    public static let systemDefault = TimingCurve(0.25, 0.1, 0.25, 1)

    /// A coordinate of the curve at parameter `t`, for control values `a` and `b`.
    private static func bezier(_ t: Double, _ a: Double, _ b: Double) -> Double {
        let u = 1 - t
        return 3 * u * u * t * a + 3 * u * t * t * b + t * t * t
    }

    private static func slope(_ t: Double, _ a: Double, _ b: Double) -> Double {
        let u = 1 - t
        return 3 * u * u * a + 6 * u * t * (b - a) + 3 * t * t * (1 - b)
    }

    /// The value's progress when the time's progress is `x`, both from 0 to 1.
    public func value(at x: Double) -> Double {
        let x = min(max(x, 0), 1)
        if x == 0 || x == 1 { return x }
        // The parameter whose x is the one asked for: Newton's method, then halving if it strays.
        var t = x
        for _ in 0..<8 {
            let error = TimingCurve.bezier(t, x1, x2) - x
            if abs(error) < 1e-9 { return TimingCurve.bezier(t, y1, y2) }
            let d = TimingCurve.slope(t, x1, x2)
            guard abs(d) > 1e-9 else { break }
            t -= error / d
        }
        var low = 0.0, high = 1.0
        t = x
        for _ in 0..<60 {
            let found = TimingCurve.bezier(t, x1, x2)
            if abs(found - x) < 1e-9 { break }
            if found < x { low = t } else { high = t }
            t = (low + high) / 2
        }
        return TimingCurve.bezier(t, y1, y2)
    }

    /// The time's progress when the value's progress is `value`, for a curve that never goes back.
    public func time(at value: Double) -> Double {
        var low = 0.0, high = 1.0
        guard value > 0 else { return 0 }
        guard value < 1 else { return 1 }
        for _ in 0..<50 {
            let middle = (low + high) / 2
            if self.value(at: middle) < value { low = middle } else { high = middle }
        }
        return (low + high) / 2
    }
}

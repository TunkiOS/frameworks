import Foundation

// A cubic Bezier from (0, 0) to (1, 1) as an easing curve.

public struct BezierCurve {
    public var x1, y1, x2, y2: Double

    public init(x1: Double, y1: Double, x2: Double, y2: Double) {
        (self.x1, self.y1, self.x2, self.y2) = (x1, y1, x2, y2)
    }

    /// The control points of the standard curve with a name; nil for a name that is not one.
    public static func named(_ name: String) -> BezierCurve? {
        switch name {
        case "linear": return BezierCurve(x1: 0, y1: 0, x2: 1, y2: 1)
        case "easeIn": return BezierCurve(x1: 0.42, y1: 0, x2: 1, y2: 1)
        case "easeOut": return BezierCurve(x1: 0, y1: 0, x2: 0.58, y2: 1)
        case "easeInEaseOut": return BezierCurve(x1: 0.42, y1: 0, x2: 0.58, y2: 1)
        case "default": return BezierCurve(x1: 0.25, y1: 0.1, x2: 0.25, y2: 1)
        default: return nil
        }
    }

    /// One coordinate of the curve at the parameter `s`, for control values `p1` and `p2`.
    private func coordinate(_ s: Double, _ p1: Double, _ p2: Double) -> Double {
        let u = 1 - s
        return 3 * u * u * s * p1 + 3 * u * s * s * p2 + s * s * s
    }

    /// The slope of one coordinate at `s`.
    private func slope(_ s: Double, _ p1: Double, _ p2: Double) -> Double {
        let u = 1 - s
        return 3 * u * u * p1 + 6 * u * s * (p2 - p1) + 3 * s * s * (1 - p2)
    }

    /// The curve's y where its x is `t`. Newton's method finds the
    /// parameter for `t`, with bisection for where the slope is too flat.
    public func value(at t: Double) -> Double {
        if x1 == y1, x2 == y2 { return t }
        if t <= 0 { return 0 }
        if t >= 1 { return 1 }
        var s = t
        for _ in 0..<8 {
            let error = coordinate(s, x1, x2) - t
            if abs(error) < 1e-12 { return coordinate(s, y1, y2) }
            let d = slope(s, x1, x2)
            if abs(d) < 1e-6 { break }
            s -= error / d
            if s < 0 || s > 1 { break }
        }
        var low = 0.0, high = 1.0
        s = t
        for _ in 0..<60 {
            if coordinate(s, x1, x2) < t { low = s } else { high = s }
            s = (low + high) / 2
        }
        return coordinate(s, y1, y2)
    }
}

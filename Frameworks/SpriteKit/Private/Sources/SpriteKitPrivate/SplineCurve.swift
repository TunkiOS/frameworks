import SpriteCore

/// Turns a run of points into the cubic segments of a smooth curve through all of them.
public enum SplineCurve {
    /// One cubic segment, from the previous point to `end`.
    public struct Segment: Equatable, Sendable {
        public var control1: Vector2
        public var control2: Vector2
        public var end: Vector2
    }

    /// Segments of a Catmull-Rom curve through the points; one fewer than there are points.
    /// The curve leaves the first point and reaches the last as if each were repeated.
    public static func segments(through points: [Vector2]) -> [Segment] {
        guard points.count > 1 else { return [] }
        func point(_ index: Int) -> Vector2 { points[min(max(index, 0), points.count - 1)] }
        return (0..<(points.count - 1)).map { index in
            let before = point(index - 1), start = point(index), end = point(index + 1), after = point(index + 2)
            return Segment(control1: start + (end - before) / 6, control2: end - (after - start) / 6, end: end)
        }
    }
}

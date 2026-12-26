import Foundation

/// The outline of a rectangle with rounded corners, as Core Animation draws a layer's bounds: corners that are arcs of a
/// circle, or continuous ones, which begin to bend farther out along the sides and ease into the arc.
public struct CornerOutline: Equatable, Sendable {
    /// A point of the outline.
    public struct Point: Equatable, Sendable {
        public var x: Double, y: Double
        public init(_ x: Double, _ y: Double) { self.x = x; self.y = y }
    }

    /// A corner's radii along the horizontal and the vertical side.
    public struct Radius: Equatable, Sendable {
        public var x: Double, y: Double
        public init(_ x: Double, _ y: Double) { self.x = x; self.y = y }
        /// The same radius both ways.
        public init(_ both: Double) { self.init(both, both) }

        /// The radius of the outline that runs `inset` inside this one's.
        public func inset(by inset: Double) -> Radius { Radius(max(x - inset, 0), max(y - inset, 0)) }
        /// Whether the corner is square.
        public var isSquare: Bool { x <= 0 || y <= 0 }
    }

    /// One corner: a point for a square one, else ten points, the ends of three cubic curves with the control points
    /// between them, on the way round from the corner's first side to its second.
    public var corners: [[Point]]

    /// How far along its sides a continuous corner reaches, in radii.
    public static let continuousReach = 1.528665

    /// A continuous corner of radius 1 about the corner at the origin, from the vertical side to the horizontal one.
    ///
    /// QUIRK: the curve is not documented. These are the control points a program is given for a rounded rectangle's
    /// path by UIKit's `UIBezierPath(roundedRect:cornerRadius:)`, and an outline filled from them differs from a
    /// continuous layer drawn with `renderInContext:` by at most one level in 255 at any pixel; both observed through
    /// the public API on Mac Catalyst and macOS 27.0, pinned by runCornerCurveTests.
    private static let continuous: [Point] = half([(0, continuousReach), (0, 1.088493), (0, 0.868407), (0.074911, 0.631494), (0.169060, 0.372824)])

    /// The same ten points for a quarter of a circle, cut where the continuous corner's pieces meet.
    private static let circular: [Point] = {
        // The angles, from the vertical side, at which the pieces end; the middle one is symmetric.
        let first = 21.7 * Double.pi / 180, quarter = Double.pi / 2
        let ends = [0, first, quarter - first, quarter]
        var points = [Point(0, 1)]
        for (from, to) in zip(ends, ends.dropFirst()) {
            // The length of the tangents of a cubic that stands for an arc.
            let pull = 4.0 / 3 * tan((to - from) / 4)
            points.append(Point(1 - cos(from) + pull * sin(from), 1 - sin(from) - pull * cos(from)))
            points.append(Point(1 - cos(to) - pull * sin(to), 1 - sin(to) + pull * cos(to)))
            points.append(Point(1 - cos(to), 1 - sin(to)))
        }
        return points
    }()

    /// The points of a corner that is symmetric about its diagonal, from the first five.
    private static func half(_ points: [(Double, Double)]) -> [Point] {
        points.map { Point($0.0, $0.1) } + points.reversed().map { Point($0.1, $0.0) }
    }

    /// The outline of a rectangle. `radii` are those of the corners at the smallest x and y, the largest x and smallest
    /// y, the largest x and y, and the smallest x and largest y; none is larger than half the shorter side.
    ///
    /// A continuous corner whose side is too short for its whole reach (half the side) turns, along that side, by as
    /// much into the arc of a circle, which it is once the radius is half the side.
    ///
    /// QUIRK: that is how layers look on screen; `renderInContext:` lets the curves of a tight rectangle cross.
    /// Observed by rendering layers with CARenderer on macOS 27.0, pinned by runCornerCurveTests.
    public init(x: Double, y: Double, width: Double, height: Double, radii: [Radius], continuous: Bool) {
        let limit = max(min(width, height) / 2, 0)
        corners = (0..<4).map { index in
            let right = index == 1 || index == 2, bottom = index >= 2
            func place(_ point: Point) -> Point {
                Point(right ? x + width - point.x : x + point.x, bottom ? y + height - point.y : y + point.y)
            }
            let radius = Radius(min(radii[index].x, limit), min(radii[index].y, limit))
            guard !radius.isSquare else { return [place(Point(0, 0))] }
            func share(_ side: Double, _ radius: Double) -> Double {
                continuous ? min(max((side / 2 / radius - 1) / (Self.continuousReach - 1), 0), 1) : 0
            }
            let across = share(width, radius.x), down = share(height, radius.y)
            let points = (0..<10).map { step -> Point in
                let part = step < 5 ? down : across
                let arc = Self.circular[step], long = Self.continuous[step]
                return place(Point((arc.x + (long.x - arc.x) * part) * radius.x, (arc.y + (long.y - arc.y) * part) * radius.y))
            }
            // Clockwise where y grows downward: up the left side, along the top, down the right, back along the bottom.
            return index == 0 || index == 2 ? points : points.reversed()
        }
    }
}

// Geometry for compositing layers: the outline of a rectangle with rounded
// corners, circular or continuous, and the flat map that stands for a
// transform with depth.

/// One corner of a rounded rectangle, as a cubic curve from where the
/// rounding leaves one side to where it meets the next.
public struct CornerCurve: Equatable {
    public var start: (x: Double, y: Double)
    public var control1: (x: Double, y: Double)
    public var control2: (x: Double, y: Double)
    public var end: (x: Double, y: Double)

    public static func == (a: CornerCurve, b: CornerCurve) -> Bool {
        a.start == b.start && a.control1 == b.control1 && a.control2 == b.control2 && a.end == b.end
    }
}

public enum RoundedOutline {
    /// How much farther than the radius a continuous corner starts to bend.
    public static let continuousReach = 1.528
    /// Where the control points of a continuous corner sit, as a fraction of
    /// the way from the corner to where the curve starts.
    public static let continuousControl = 0.32
    /// The tangent length of a quarter circle drawn as one cubic, per unit radius.
    public static let circularControl = 0.5523

    /// The four corners of a rectangle, clockwise from the top left in a
    /// y-down space (min x, min y first), each nil when it is square. `masked`
    /// holds the corners that round, in that order. A continuous corner
    /// begins bending farther along each side than a circular one and eases
    /// into the curve, as long as the sides leave room for it.
    public static func corners(x: Double, y: Double, width: Double, height: Double, radius: Double,
                               continuous: Bool, masked: [Bool] = [true, true, true, true]) -> [CornerCurve?] {
        let limit = min(width, height) / 2
        let r = max(0, min(radius, limit))
        guard r > 0 else { return [nil, nil, nil, nil] }
        let reach = continuous ? min(r * continuousReach, limit) : r
        let pull = continuous ? reach * continuousControl : r * (1 - circularControl)
        // Each corner: the corner point, then unit directions back along the
        // side coming in and on along the side going out.
        let points: [((Double, Double), (Double, Double), (Double, Double))] = [
            ((x, y), (0, 1), (1, 0)),
            ((x + width, y), (-1, 0), (0, 1)),
            ((x + width, y + height), (0, -1), (-1, 0)),
            ((x, y + height), (1, 0), (0, -1)),
        ]
        return points.enumerated().map { index, corner in
            guard masked.indices.contains(index), masked[index] else { return nil }
            let ((cx, cy), (ix, iy), (ox, oy)) = corner
            return CornerCurve(start: (cx + ix * reach, cy + iy * reach),
                               control1: (cx + ix * pull, cy + iy * pull),
                               control2: (cx + ox * pull, cy + oy * pull),
                               end: (cx + ox * reach, cy + oy * reach))
        }
    }
}

public enum DepthFlattening {
    /// The affine map (a, b, c, d, tx, ty) that a 4-by-4 transform, given row
    /// by row as m11...m44, gives the plane z = 0 when seen from the front:
    /// the one that takes the origin and the two unit points where the
    /// transform with its perspective divide takes them, fitted about a point
    /// (the anchor) over a rectangle of a size. Nil when a point lands behind
    /// the eye.
    public static func affine(_ m: [Double], aboutX ox: Double, y oy: Double, width: Double, height: Double) -> [Double]? {
        guard m.count == 16 else { return nil }
        func project(_ x: Double, _ y: Double) -> (Double, Double)? {
            let w = x * m[3] + y * m[7] + m[15]
            guard w > 1e-9 else { return nil }
            return ((x * m[0] + y * m[4] + m[12]) / w, (x * m[1] + y * m[5] + m[13]) / w)
        }
        let w = max(width, 1), h = max(height, 1)
        // Fit through the point and two points half the rectangle away, so
        // that the error is spread over it rather than piled on one corner.
        guard let centre = project(ox, oy), let right = project(ox + w / 2, oy), let down = project(ox, oy + h / 2) else { return nil }
        let a = (right.0 - centre.0) / (w / 2), b = (right.1 - centre.1) / (w / 2)
        let c = (down.0 - centre.0) / (h / 2), d = (down.1 - centre.1) / (h / 2)
        return [a, b, c, d, centre.0 - a * ox - c * oy, centre.1 - b * ox - d * oy]
    }

    /// Whether a 4-by-4 transform, row by row, moves nothing out of the plane.
    public static func isPlanar(_ m: [Double]) -> Bool {
        m.count == 16 && m[2] == 0 && m[3] == 0 && m[6] == 0 && m[7] == 0
            && m[8] == 0 && m[9] == 0 && m[10] == 1 && m[11] == 0 && m[14] == 0 && m[15] == 1
    }
}

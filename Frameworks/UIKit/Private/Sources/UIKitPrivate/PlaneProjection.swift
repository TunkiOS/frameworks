/// What a 4-by-4 transform with its perspective divide does to the points of a flat layer, as a 3-by-3 matrix that acts
/// on row vectors (x, y, 1).
public struct PlaneProjection: Equatable, Sendable {
    /// The matrix, row by row.
    public var m: [Double]

    /// The projection of the plane z = 0 by a transform, given row by row as m11...m44, onto the plane it is seen in.
    public init(transform t: [Double]) {
        precondition(t.count == 16)
        m = [t[0], t[1], t[3], t[4], t[5], t[7], t[12], t[13], t[15]]
    }

    /// The projection of a matrix.
    public init(matrix: [Double]) {
        precondition(matrix.count == 9)
        m = matrix
    }

    /// The projection that scales and then moves.
    public init(scale: Double, x: Double, y: Double) {
        m = [scale, 0, 0, 0, scale, 0, x, y, 1]
    }

    /// The divisor at a point: the distance from the eye, as a share of the eye's own. Not positive behind the eye.
    public func depth(_ x: Double, _ y: Double) -> Double { x * m[2] + y * m[5] + m[8] }

    /// Where a point is seen; nil when it is behind the eye.
    public func project(_ x: Double, _ y: Double) -> (x: Double, y: Double)? {
        let w = depth(x, y)
        guard w > 1e-6 else { return nil }
        return ((x * m[0] + y * m[3] + m[6]) / w, (x * m[1] + y * m[4] + m[7]) / w)
    }

    /// The affine map (a, b, c, d, tx, ty) the projection is, when parallel lines stay parallel in it; nil otherwise,
    /// and when all of it is behind the eye.
    public var affine: [Double]? {
        guard m[2] == 0, m[5] == 0, m[8] > 1e-6 else { return nil }
        return [m[0], m[1], m[3], m[4], m[6], m[7]].map { $0 / m[8] }
    }

    /// Whether everything is behind the eye.
    public func hides(x: Double, y: Double, width: Double, height: Double) -> Bool {
        [(x, y), (x + width, y), (x, y + height), (x + width, y + height)].allSatisfy { depth($0.0, $0.1) <= 1e-6 }
    }

    /// Whether the layer's back is seen at a point.
    public func showsBack(at x: Double, _ y: Double) -> Bool {
        let w = depth(x, y)
        // The sign of the derivative's determinant at the point.
        let a = m[0] * w - (x * m[0] + y * m[3] + m[6]) * m[2], b = m[1] * w - (x * m[1] + y * m[4] + m[7]) * m[2]
        let c = m[3] * w - (x * m[0] + y * m[3] + m[6]) * m[5], d = m[4] * w - (x * m[1] + y * m[4] + m[7]) * m[5]
        return a * d - b * c < 0
    }

    /// This projection, then another.
    public func then(_ o: PlaneProjection) -> PlaneProjection {
        var result = [Double](repeating: 0, count: 9)
        for row in 0..<3 {
            for column in 0..<3 { result[row * 3 + column] = (0..<3).reduce(0) { $0 + m[row * 3 + $1] * o.m[$1 * 3 + column] } }
        }
        return PlaneProjection(matrix: result)
    }

    /// The projection back; nil when the plane is seen from its edge.
    public var inverse: PlaneProjection? {
        let cofactors = [m[4] * m[8] - m[5] * m[7], m[2] * m[7] - m[1] * m[8], m[1] * m[5] - m[2] * m[4],
                         m[5] * m[6] - m[3] * m[8], m[0] * m[8] - m[2] * m[6], m[2] * m[3] - m[0] * m[5],
                         m[3] * m[7] - m[4] * m[6], m[1] * m[6] - m[0] * m[7], m[0] * m[4] - m[1] * m[3]]
        let determinant = m[0] * cofactors[0] + m[1] * cofactors[3] + m[2] * cofactors[6]
        guard abs(determinant) > 1e-12 else { return nil }
        return PlaneProjection(matrix: cofactors.map { $0 / determinant })
    }

    /// The smallest rectangle around what is seen of a rectangle, within limits that also bound what comes too near the
    /// eye. Nil when nothing is seen.
    public func bounds(x: Double, y: Double, width: Double, height: Double,
                       within limits: (x: Double, y: Double, width: Double, height: Double)) -> (x: Double, y: Double, width: Double, height: Double)? {
        let corners = [(x, y), (x + width, y), (x, y + height), (x + width, y + height)]
        let seen = corners.compactMap { project($0.0, $0.1) }
        guard !seen.isEmpty else { return nil }
        guard seen.count == 4 else { return limits }
        let left = max(seen.map(\.x).min()!, limits.x), right = min(seen.map(\.x).max()!, limits.x + limits.width)
        let top = max(seen.map(\.y).min()!, limits.y), bottom = min(seen.map(\.y).max()!, limits.y + limits.height)
        return left < right && top < bottom ? (left, top, right - left, bottom - top) : nil
    }

    /// Draws a picture of premultiplied RGBA pixels, rows from the top, as this projection of its pixels shows it in a
    /// picture of another size. Each pixel mixes the four nearest of the source, and there is nothing outside of that.
    public func draw(_ source: UnsafeBufferPointer<UInt8>, width: Int, height: Int, into size: (width: Int, height: Int)) -> [UInt8] {
        var result = [UInt8](repeating: 0, count: size.width * size.height * 4)
        guard width > 0, height > 0, source.count >= width * height * 4, let back = inverse else { return result }
        result.withUnsafeMutableBufferPointer { out in
            for row in 0..<size.height {
                for column in 0..<size.width {
                    let x = Double(column) + 0.5, y = Double(row) + 0.5
                    let w = back.depth(x, y)
                    // The divisor on the way back is one over the depth, so that it is negative behind the eye.
                    guard w > 0 else { continue }
                    let u = (x * back.m[0] + y * back.m[3] + back.m[6]) / w - 0.5, v = (x * back.m[1] + y * back.m[4] + back.m[7]) / w - 0.5
                    guard u > -1, v > -1, u < Double(width), v < Double(height) else { continue }
                    let left = Int(u.rounded(.down)), top = Int(v.rounded(.down))
                    let across = u - Double(left), down = v - Double(top)
                    let at = (row * size.width + column) * 4
                    for channel in 0..<4 {
                        func value(_ column: Int, _ row: Int) -> Double {
                            column >= 0 && row >= 0 && column < width && row < height ? Double(source[(row * width + column) * 4 + channel]) : 0
                        }
                        let upper = value(left, top) * (1 - across) + value(left + 1, top) * across
                        let lower = value(left, top + 1) * (1 - across) + value(left + 1, top + 1) * across
                        out[at + channel] = UInt8((upper * (1 - down) + lower * down).rounded())
                    }
                }
            }
        }
        return result
    }
}

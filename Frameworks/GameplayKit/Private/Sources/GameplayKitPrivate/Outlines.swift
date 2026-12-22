/// The outer edges of the connected parts of a mask, as polygons with corners on the corners of pixels, going from the x axis to
/// the y axis. Corners nearer than a tolerance to the line without them are left out.
public func outlines(of mask: [Bool], width: Int, height: Int, tolerance: Float) -> [[SIMD2<Float>]] {
    guard width > 0, height > 0, mask.count >= width * height else { return [] }
    func isFilled(_ x: Int, _ y: Int) -> Bool { x >= 0 && y >= 0 && x < width && y < height && mask[y * width + x] }
    var isDone = Array(repeating: false, count: width * height), result: [[SIMD2<Float>]] = []
    for start in 0..<(width * height) where mask[start] && !isDone[start] {
        // Everything that is connected by sides is one part.
        var open = [start]
        isDone[start] = true
        while let pixel = open.popLast() {
            let (x, y) = (pixel % width, pixel / width)
            for (x, y) in [(x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)] where isFilled(x, y) && !isDone[y * width + x] {
                isDone[y * width + x] = true
                open.append(y * width + x)
            }
        }
        // Along the edge with the part on the left, from the lower left corner of its first pixel, which nothing is below.
        var corner = SIMD2(start % width, start / width), direction = SIMD2(1, 0), corners: [SIMD2<Int>] = []
        let first = corner
        repeat {
            corners.append(corner)
            corner = corner &+ direction
            let left = SIMD2(-direction.y, direction.x)
            func pixel(_ side: SIMD2<Int>) -> Bool {
                // The pixel ahead of the corner, on a side of the way.
                let doubled = corner &* 2 &+ direction &+ side
                return isFilled((doubled.x - 1) / 2, (doubled.y - 1) / 2) && doubled.x > 0 && doubled.y > 0
            }
            if !pixel(left) { direction = left } else if pixel(SIMD2(0, 0) &- left) { direction = SIMD2(0, 0) &- left }
        } while corner != first || direction != SIMD2(1, 0)
        let polygon = simplified(corners.map { SIMD2(Float($0.x), Float($0.y)) }, tolerance: tolerance)
        if polygon.count > 2 { result.append(polygon) }
    }
    return result
}

/// A closed polygon without the corners that change it by less than a tolerance: the Ramer-Douglas-Peucker algorithm.
func simplified(_ polygon: [SIMD2<Float>], tolerance: Float) -> [SIMD2<Float>] {
    guard let first = polygon.first else { return [] }
    func distance(_ point: SIMD2<Float>, _ a: SIMD2<Float>, _ b: SIMD2<Float>) -> Float {
        let line = b - a, square = (line * line).sum(), offset = point - a
        let part = square > 0 ? min(max((offset * line).sum() / square, 0), 1) : 0
        let rest = offset - line * part
        return (rest * rest).sum().squareRoot()
    }
    let closed = polygon + [first]
    // Both ends of the first line are kept: the first corner, and the one that is farthest from it.
    let far = polygon.indices.max { distance(polygon[$0], first, first) < distance(polygon[$1], first, first) }!
    var kept: Set = [0, far], open = [(0, far), (far, polygon.count)]
    while let (start, end) = open.popLast() {
        guard end > start + 1 else { continue }
        let worst = (start + 1..<end).max { distance(closed[$0], closed[start], closed[end]) < distance(closed[$1], closed[start], closed[end]) }!
        guard distance(closed[worst], closed[start], closed[end]) > max(tolerance, 1e-4) else { continue }
        kept.insert(worst)
        open += [(start, worst), (worst, end)]
    }
    return kept.sorted().map { polygon[$0] }
}

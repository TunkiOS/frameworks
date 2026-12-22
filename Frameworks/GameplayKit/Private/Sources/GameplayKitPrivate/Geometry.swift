import Foundation

public typealias Point = SIMD2<Float>

func turn(_ a: Point, _ b: Point) -> Float { a.x * b.y - a.y * b.x }
private func length(_ a: Point) -> Float { (a * a).sum().squareRoot() }
/// Twice the area of a polygon, positive if its points go from the x axis to the y axis.
private func area(_ polygon: [Point]) -> Float {
    polygon.indices.reduce(0) { $0 + turn(polygon[$1], polygon[($1 + 1) % polygon.count]) }
}

/// A polygon with its edges moved out by a radius, and its points in the same order.
public func outline(of polygon: [Point], radius: Float) -> [Point] {
    guard polygon.count > 2 else { return polygon }
    let sign: Float = area(polygon) < 0 ? -1 : 1
    func normal(_ start: Point, _ end: Point) -> Point {
        let edge = end - start, length = length(edge)
        return length > 0 ? Point(edge.y, -edge.x) / length * sign : .zero
    }
    return polygon.indices.map { index in
        let point = polygon[index]
        let before = normal(polygon[(index + polygon.count - 1) % polygon.count], point), after = normal(point, polygon[(index + 1) % polygon.count])
        // The corner of the moved edges is where both are the radius away.
        let sum = before + after, scale = 1 + (before * after).sum()
        return point + (scale > 1e-3 ? sum / scale : after) * radius
    }
}

public func contains(_ polygon: [Point], _ point: Point) -> Bool {
    var isInside = false
    for index in polygon.indices {
        let a = polygon[index], b = polygon[(index + 1) % polygon.count]
        if (a.y > point.y) != (b.y > point.y), point.x < (b.x - a.x) * (point.y - a.y) / (b.y - a.y) + a.x { isInside.toggle() }
    }
    return isInside
}

private func distance(_ point: Point, toEdge a: Point, _ b: Point) -> Float {
    let line = b - a, square = (line * line).sum()
    let part = square > 0 ? min(max(((point - a) * line).sum() / square, 0), 1) : 0
    return length(point - a - line * part)
}

/// Where the line from one point to another meets the edges of a polygon, as parts of its length.
private func crossings(_ polygon: [Point], _ start: Point, _ end: Point) -> [Float] {
    let line = end - start
    return polygon.indices.compactMap { index in
        let a = polygon[index], edge = polygon[(index + 1) % polygon.count] - a, scale = turn(line, edge)
        guard abs(scale) > 1e-12 else { return nil }
        let part = turn(a - start, edge) / scale, other = turn(a - start, line) / scale
        return (0...1).contains(part) && (0...1).contains(other) ? part : nil
    }
}

/// Whether the line between two points goes through the inside of a polygon. Along an edge it does not.
public func blocks(_ polygon: [Point], from start: Point, to end: Point) -> Bool {
    let parts = ([0, 1] + crossings(polygon, start, end)).sorted()
    return zip(parts, parts.dropFirst()).contains { before, after in
        let middle = start + (end - start) * ((before + after) / 2)
        return contains(polygon, middle) && !polygon.indices.contains { distance(middle, toEdge: polygon[$0], polygon[($0 + 1) % polygon.count]) < 1e-4 }
    }
}

/// How far it is to a polygon in a direction, 0 from inside, or nil if it is not there.
func distance(from start: Point, along direction: Point, to polygon: [Point]) -> Float? {
    if contains(polygon, start) { return 0 }
    let far = polygon.map { length($0 - start) }.max() ?? 0
    return crossings(polygon, start, start + direction * far).min().map { $0 * far }
}

/// The smallest polygon without dents around points.
private func hull(_ points: [Point]) -> [Point] {
    let sorted = points.sorted { ($0.x, $0.y) < ($1.x, $1.y) }
    func half(_ points: [Point]) -> [Point] {
        var result: [Point] = []
        for point in points {
            while result.count > 1, turn(result[result.count - 1] - result[result.count - 2], point - result[result.count - 1]) <= 0 { result.removeLast() }
            result.append(point)
        }
        return result.dropLast()
    }
    return half(sorted) + half(sorted.reversed())
}

private func overlap(_ a: [Point], _ b: [Point]) -> Bool {
    a.contains { contains(b, $0) } || b.contains { contains(a, $0) }
        || a.indices.contains { !crossings(b, a[$0], a[($0 + 1) % a.count]).isEmpty }
}

/// The triangles, as three points each, of a rectangle without holes in it. Holes that overlap count as one, without dents.
public func triangulate(minimum: Point, maximum: Point, holes: [[Point]]) -> [(Point, Point, Point)] {
    let margin = (maximum - minimum) * 1e-4
    var holes = holes.filter { $0.count > 2 }.map { hole in hole.map { $0.clamped(lowerBound: minimum + margin, upperBound: maximum - margin) } }
    holes = holes.filter { abs(area($0)) > 1e-6 }
    var index = 0
    while index < holes.count {
        if let other = holes.indices.first(where: { $0 > index && overlap(holes[index], holes[$0]) }) {
            holes[index] = hull(holes[index] + holes.remove(at: other))
            index = 0
        } else {
            index += 1
        }
    }
    // Holes go the other way around, and each is joined with the outside by a line to a point that sees it.
    holes = holes.map { area($0) > 0 ? $0.reversed() : $0 }
    var ring = [minimum, Point(maximum.x, minimum.y), maximum, Point(minimum.x, maximum.y)]
    var left = holes
    while !left.isEmpty {
        var best: (hole: Int, from: Int, to: Int, length: Float)?
        for (hole, points) in left.enumerated() {
            for (to, inner) in points.enumerated() {
                for (from, outer) in ring.enumerated() {
                    let distance = length(inner - outer)
                    if let best, best.length <= distance { continue }
                    guard !left.contains(where: { blocks($0, from: outer, to: inner) }), opens(ring, at: from, to: inner) else { continue }
                    let isFree = ring.indices.allSatisfy { index in
                        let a = ring[index], b = ring[(index + 1) % ring.count]
                        return a == outer || b == outer || !crosses(outer, inner, a, b)
                    }
                    if isFree { best = (hole, from, to, distance) }
                }
            }
        }
        guard let best else { break }
        let points = left.remove(at: best.hole)
        ring.replaceSubrange(best.from...best.from, with: [ring[best.from]] + points[best.to...] + points[...best.to] + [ring[best.from]])
    }
    return clipEars(ring)
}

/// Whether the inside of a ring is toward a point from one of its corners.
private func opens(_ ring: [Point], at index: Int, to point: Point) -> Bool {
    let corner = ring[index], before = ring[(index + ring.count - 1) % ring.count] - corner, after = ring[(index + 1) % ring.count] - corner
    let direction = point - corner
    if turn(after, before) > 0 { return turn(after, direction) > 0 && turn(direction, before) > 0 }
    return !(turn(before, direction) >= 0 && turn(direction, after) >= 0)
}

private func crosses(_ a: Point, _ b: Point, _ c: Point, _ d: Point) -> Bool {
    turn(b - a, c - a) * turn(b - a, d - a) < 0 && turn(d - c, a - c) * turn(d - c, b - c) < 0
}

private func clipEars(_ ring: [Point]) -> [(Point, Point, Point)] {
    var ring = ring, triangles: [(Point, Point, Point)] = []
    while ring.count > 3 {
        let count = ring.count
        // The ear with the widest smallest angle makes the best triangles.
        var best: (index: Int, quality: Float)?
        for index in 0..<count {
            let a = ring[(index + count - 1) % count], b = ring[index], c = ring[(index + 1) % count], doubled = turn(b - a, c - b)
            guard doubled > 1e-9 else { continue }
            let isEar = !ring.contains { point in
                point != a && point != b && point != c && turn(b - a, point - a) >= 0 && turn(c - b, point - b) >= 0 && turn(a - c, point - c) >= 0
            }
            guard isEar else { continue }
            let longest = max(length(b - a), length(c - b), length(a - c)), quality = doubled / (longest * longest)
            if best == nil || quality > best!.quality { best = (index, quality) }
        }
        // What is left has no area.
        guard let best else {
            guard let flat = (0..<count).first(where: { abs(turn(ring[$0] - ring[($0 + count - 1) % count], ring[($0 + 1) % count] - ring[$0])) <= 1e-9 }) else { break }
            ring.remove(at: flat)
            continue
        }
        triangles.append((ring[(best.index + count - 1) % count], ring[best.index], ring[(best.index + 1) % count]))
        ring.remove(at: best.index)
    }
    if ring.count == 3, turn(ring[1] - ring[0], ring[2] - ring[1]) > 1e-9 { triangles.append((ring[0], ring[1], ring[2])) }
    return triangles
}

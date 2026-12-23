import Foundation

/// The smallest convex solid around some points, for asking whether two touch.
public struct ConvexSolid: Sendable {

    public var points: [Vector3]

    public init(_ points: [Vector3]) { self.points = points }

    /// The point furthest in a direction.
    func support(_ direction: Vector3) -> Vector3 {
        var best = Vector3.zero, most = -Double.infinity
        for point in points {
            let value = point.dot(direction)
            if value > most { (best, most) = (point, value) }
        }
        return best
    }

    /// The point in the middle of the points.
    public var center: Vector3 { points.isEmpty ? .zero : points.reduce(.zero, +) / Double(points.count) }

    /// How two solids lie: how far apart they are, or, below zero, about how deep one is in the other; the direction
    /// from the second to the first; and the nearest point of the second.
    public struct Separation: Equatable, Sendable {
        public var distance: Double
        public var normal: Vector3
        public var point: Vector3
    }

    /// How this solid lies to another.
    public func separation(from other: ConvexSolid) -> Separation? {
        guard !points.isEmpty, !other.points.isEmpty else { return nil }
        // The nearest point to the origin of the differences between the two, found by always taking the vertex
        // furthest the other way.
        typealias Corner = (difference: Vector3, own: Vector3)
        func corner(_ direction: Vector3) -> Corner {
            let a = support(direction), b = other.support(-direction)
            return (a - b, b)
        }
        var direction = center - other.center
        if direction.length < 1e-9 { direction = Vector3(0, 1, 0) }
        var simplex = [corner(-direction)]
        var nearest = simplex[0].difference
        for _ in 0..<64 {
            guard nearest.length > 1e-7 else { return overlap(other) }
            let next = corner(-nearest)
            if nearest.dot(nearest) - nearest.dot(next.difference) <= 1e-9 * nearest.dot(nearest) { break }
            if simplex.contains(where: { ($0.difference - next.difference).length < 1e-10 }) { break }
            simplex.append(next)
            let (weights, kept) = Self.nearestWeights(simplex.map(\.difference))
            if kept.count == 4 { return overlap(other) }
            simplex = kept.map { simplex[$0] }
            nearest = zip(simplex, weights).reduce(.zero) { $0 + $1.0.difference * $1.1 }
        }
        let (weights, kept) = Self.nearestWeights(simplex.map(\.difference))
        let point = zip(kept, weights).reduce(Vector3.zero) { $0 + simplex[$1.0].own * $1.1 }
        return Separation(distance: nearest.length, normal: nearest.normalized, point: point)
    }

    /// How deep the solids are in each other, the least over many directions.
    private func overlap(_ other: ConvexSolid) -> Separation {
        var best = Separation(distance: -.infinity, normal: Vector3(0, 1, 0), point: other.center)
        let count = 512
        var directions = [Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, -1, 0), Vector3(0, 0, 1), Vector3(0, 0, -1)]
        for i in 0..<count {
            let y = 1 - 2 * (Double(i) + 0.5) / Double(count)
            let r = (1 - y * y).squareRoot(), angle = Double(i) * 2.399963229728653
            directions.append(Vector3(cos(angle) * r, y, sin(angle) * r))
        }
        for direction in directions {
            let top = other.support(direction)
            let depth = support(-direction).dot(direction) - top.dot(direction)
            if depth > best.distance { best = Separation(distance: depth, normal: direction, point: top) }
        }
        return best
    }

    /// The part of the way along a move at which this solid first touches another; nil if it doesn't.
    public func sweep(by move: Vector3, against other: ConvexSolid) -> (fraction: Double, contact: Separation)? {
        let length = move.length
        var fraction = 0.0
        for _ in 0..<64 {
            let moved = ConvexSolid(points.map { $0 + move * fraction })
            guard let gap = moved.separation(from: other) else { return nil }
            if gap.distance <= 1e-4 { return (fraction, gap) }
            // How fast the gap closes, at most.
            let closing = -move.dot(gap.normal)
            guard length > 0, closing > 1e-12 else { return nil }
            fraction += gap.distance / closing
            if fraction > 1 { return nil }
        }
        return nil
    }

    /// The weights of the corners of a simplex that make its nearest point to the origin, and which corners they are.
    static func nearestWeights(_ p: [Vector3]) -> (weights: [Double], kept: [Int]) {
        var best: (weights: [Double], kept: [Int]) = ([1], [0]), least = Double.infinity
        // Every face, edge and corner is tried; there are at most fifteen.
        for mask in 1..<(1 << p.count) {
            let kept = p.indices.filter { mask >> $0 & 1 == 1 }
            guard let weights = barycentric(kept.map { p[$0] }), weights.allSatisfy({ $0 >= -1e-12 }) else { continue }
            let point = zip(kept, weights).reduce(Vector3.zero) { $0 + p[$1.0] * $1.1 }
            let distance = kept.count == 4 ? 0 : point.dot(point)
            if distance < least - 1e-15 { (best, least) = ((weights, kept), distance) }
        }
        return best
    }

    /// The weights that put the affine hull of some points nearest the origin.
    private static func barycentric(_ p: [Vector3]) -> [Double]? {
        guard p.count > 1 else { return [1] }
        let edges = p.dropFirst().map { $0 - p[0] }
        let n = edges.count
        var rows = (0..<n).map { i in (0..<n).map { edges[i].dot(edges[$0]) } + [-p[0].dot(edges[i])] }
        for i in 0..<n {
            guard let pivot = (i..<n).max(by: { abs(rows[$0][i]) < abs(rows[$1][i]) }), abs(rows[pivot][i]) > 1e-14 else { return nil }
            rows.swapAt(i, pivot)
            for j in 0..<n where j != i {
                let factor = rows[j][i] / rows[i][i]
                for k in i...n { rows[j][k] -= factor * rows[i][k] }
            }
        }
        let weights = (0..<n).map { rows[$0][n] / rows[$0][$0] }
        return [1 - weights.reduce(0, +)] + weights
    }
}

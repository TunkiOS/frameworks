import Foundation

/// Makes triangles, or outlines, of polygons with any contours (`GLUtesselator`).
///
/// The contours are laid in a plane and cut where they meet, so that edges only touch at their ends. What is inside is known for
/// each edge by counting the contours around a point next to it. The edges between inside and outside make loops, and those are
/// cut into triangles, ear by ear.
public struct Tessellator {
    public struct Vertex: Equatable, Sendable {
        public var place: [Double]
        /// What the program knows it by.
        public var data: Int

        public init(_ place: [Double], data: Int) {
            self.place = place
            self.data = data
        }
    }

    /// Which numbers of contours around a point are inside, by the numbers of GLU.
    public enum Rule: Int32, Sendable {
        case odd = 100130, nonzero, positive, negative, twoOrMore

        func contains(_ winding: Int) -> Bool {
            switch self {
            case .odd: winding & 1 != 0
            case .nonzero: winding != 0
            case .positive: winding > 0
            case .negative: winding < 0
            case .twoOrMore: abs(winding) >= 2
            }
        }
    }

    @frozen public enum Output: Equatable, Sendable {
        case begin(Primitive.Mode), edgeFlag(Bool), vertex(Int), end
    }

    /// Two contours met where neither has a vertex, and the program makes none.
    public struct NeedsCombining: Error {}

    /// Makes a vertex of up to four others, each with its weight, and gives its data.
    public typealias Combine = (_ place: [Double], _ from: [(data: Int, weight: Float)]) -> Int

    public var rule = Rule.odd
    public var isBoundaryOnly = false
    /// Whether the program wants to know which edges are the polygon's. It gets no fans then.
    public var hasEdgeFlags = false
    /// What the polygon faces. All zeros for one that is made of the contours.
    public var normal: [Double] = [0, 0, 0]

    public init() {}

    public func tessellate(_ contours: [[Vertex]], combine: Combine?) throws(NeedsCombining) -> [Output] {
        let normal = normal == [0, 0, 0] ? Self.normal(of: contours) : normal
        if contours.count == 1, let simple = fan(contours[0], normal) { return simple }
        var plane = Plane(normal: normal, combine: combine)
        for contour in contours { plane.add(contour) }
        try plane.cut()
        if isBoundaryOnly { return plane.loops(rule).flatMap { outline($0.map { plane.data[$0] }) } }
        let triangles = Filling.triangles(plane.boundary(rule), plane.points)
        if triangles.isEmpty { return [] }
        var out = [Output.begin(.triangles)], flag: Bool?
        for corner in triangles {
            if hasEdgeFlags, flag != corner.isEdge {
                flag = corner.isEdge
                out.append(.edgeFlag(corner.isEdge))
            }
            out.append(.vertex(plane.data[corner.point]))
        }
        return out + [.end]
    }

    private func outline(_ data: [Int]) -> [Output] { [.begin(.lineLoop)] + data.map { .vertex($0) } + [.end] }

    /// The direction from which most of the contours go counterclockwise.
    private static func normal(of contours: [[Vertex]]) -> [Double] {
        var sum = [0.0, 0, 0], largest = [0.0, 0, 0], length = 0.0, size = 0.0
        for contour in contours where contour.count > 2 {
            let origin = contour[0].place
            for (a, b) in zip(contour.dropFirst(), contour.dropFirst(2)) {
                let part = cross(zip(a.place, origin).map { $0 - $1 }, zip(b.place, origin).map { $0 - $1 })
                sum = zip(sum, part).map { $0 + $1 }
                let its = part.reduce(0) { $0 + $1 * $1 }
                size = max(size, its)
                if its > length { (largest, length) = (part, its) }
            }
        }
        // What is left of a figure eight is only rounding.
        if sum.reduce(0, { $0 + $1 * $1 }) > size * 1e-20 { return sum }
        return length > 0 ? largest : [0, 0, 1]
    }

    /// The most common case: one contour, all of which can be seen from its first vertex. It is a fan as it is. Nil for others.
    private func fan(_ contour: [Vertex], _ normal: [Double]) -> [Output]? {
        guard contour.count > 2 else { return [] }
        let axes = Plane.axes(normal)
        let points = contour.map { Point($0.place[axes.0] * axes.sign, $0.place[axes.1]) }
        var direction = 0.0, swept = 0.0
        for index in 1..<points.count - 1 {
            let a = points[index] - points[0], b = points[index + 1] - points[0]
            let turn = a.cross(b)
            if turn == 0 {
                // Back on itself, or past the first vertex.
                if a.dot(b) < 0 { return nil }
                continue
            }
            if direction == 0 { direction = turn.sign == .minus ? -1 : 1 }
            if turn * direction < 0 { return nil }
            swept += abs(atan2(turn, a.dot(b)))
        }
        if direction == 0 { return [] }
        guard swept < 2 * .pi - 1e-9 else { return nil }
        guard rule.contains(Int(direction)) else { return [] }
        let data = contour.map(\.data), ordered = direction > 0 ? data : [data[0]] + data.dropFirst().reversed()
        if isBoundaryOnly { return outline(ordered) }
        guard hasEdgeFlags else { return [.begin(.triangleFan)] + ordered.map { .vertex($0) } + [.end] }
        var out = [Output.begin(.triangles)], flag: Bool?
        func add(_ index: Int, _ isEdge: Bool) {
            if flag != isEdge { out.append(.edgeFlag(isEdge)) }
            flag = isEdge
            out.append(.vertex(ordered[index]))
        }
        for index in 1..<ordered.count - 1 {
            add(0, index == 1)
            add(index, true)
            add(index + 1, index + 2 == ordered.count)
        }
        return out + [.end]
    }
}

struct Point: Hashable {
    var x: Double, y: Double

    init(_ x: Double, _ y: Double) { (self.x, self.y) = (x + 0, y + 0) }

    static func - (a: Point, b: Point) -> Point { Point(a.x - b.x, a.y - b.y) }
    func cross(_ other: Point) -> Double { x * other.y - y * other.x }
    func dot(_ other: Point) -> Double { x * other.x + y * other.y }
    /// Twice the area of a triangle, more than 0 if it goes counterclockwise.
    static func area(_ a: Point, _ b: Point, _ c: Point) -> Double { (b - a).cross(c - a) }
}

/// Contours in a plane, and what is left of them when they are cut where they meet.
private struct Plane {
    let combine: Tessellator.Combine?
    let axes: (Int, Int, sign: Double)
    private(set) var points: [Point] = []
    private(set) var data: [Int] = []
    private var places: [[Double]] = []
    private var edges: [(from: Int, to: Int)] = []
    /// The vertices at each point.
    private var together: [Point: [Int]] = [:]

    init(normal: [Double], combine: Tessellator.Combine?) {
        self.combine = combine
        axes = Self.axes(normal)
    }

    /// The two coordinates that are kept: those across the direction that the polygon faces most.
    static func axes(_ normal: [Double]) -> (Int, Int, sign: Double) {
        let most = (0..<3).max { abs(normal[$0]) < abs(normal[$1]) }!
        return ((most + 1) % 3, (most + 2) % 3, normal[most] < 0 ? -1 : 1)
    }

    mutating func add(_ contour: [Tessellator.Vertex]) {
        var indices: [Int] = []
        for vertex in contour {
            let point = Point(vertex.place[axes.0] * axes.sign, vertex.place[axes.1])
            if let last = indices.last, points[last] == point { continue }
            points.append(point)
            data.append(vertex.data)
            places.append(vertex.place)
            together[point, default: []].append(points.count - 1)
            indices.append(points.count - 1)
        }
        if indices.count > 1, points[indices[0]] == points[indices.last!] { indices.removeLast() }
        guard indices.count > 2 else { return }
        for (index, from) in indices.enumerated() { edges.append((from, indices[(index + 1) % indices.count])) }
    }

    private mutating func vertex(at place: [Double], _ point: Point, data made: Int) -> Int {
        points.append(point)
        places.append(place)
        data.append(made)
        together[point] = [points.count - 1]
        return points.count - 1
    }

    /// One vertex for all that are at the same point.
    private mutating func merge() {
        var changed: [Int: Int] = [:]
        let used = Set(edges.flatMap { [$0.from, $0.to] })
        for (_, all) in together.sorted(by: { $0.value[0] < $1.value[0] }) {
            let indices = all.filter(used.contains)
            guard indices.count > 1 else { continue }
            let first = indices[0]
            if let combine {
                let some = indices.prefix(4)
                data[first] = combine(places[first], some.map { (data[$0], 1 / Float(some.count)) })
            }
            for index in indices.dropFirst() { changed[index] = first }
        }
        if changed.isEmpty { return }
        edges = edges.map { (changed[$0.from] ?? $0.from, changed[$0.to] ?? $0.to) }.filter { $0.from != $0.to }
    }

    /// Cuts edges until they only touch at their ends.
    mutating func cut() throws(Tessellator.NeedsCombining) {
        merge()
        guard let first = points.first else { return }
        var low = first, high = first
        for point in points {
            low = Point(min(low.x, point.x), min(low.y, point.y))
            high = Point(max(high.x, point.x), max(high.y, point.y))
        }
        let near = max(high.x - low.x, high.y - low.y) * 1e-12
        // A cut moves an edge by a rounding, which can make it meet another one. More than a few rounds never help.
        for _ in 0..<8 where try !cutOnce(near) { break }
    }

    private mutating func cutOnce(_ near: Double) throws(Tessellator.NeedsCombining) -> Bool {
        let order = edges.indices.sorted { left(edges[$0]) < left(edges[$1]) }
        var cuts: [Int: Set<Int>] = [:]
        // A crossing can be where there is a vertex already, whether from the program or made for other edges.
        var known = Set(edges.flatMap { [$0.from, $0.to] }).sorted()
        for (position, one) in order.enumerated() {
            let a = edges[one].from, b = edges[one].to
            let right = max(points[a].x, points[b].x), top = max(points[a].y, points[b].y), bottom = min(points[a].y, points[b].y)
            for other in order[(position + 1)...] {
                let c = edges[other].from, d = edges[other].to
                if left(edges[other]) > right + near { break }
                if min(points[c].y, points[d].y) > top + near || max(points[c].y, points[d].y) < bottom - near { continue }
                var touches = false
                for (edge, end) in [(one, c), (one, d), (other, a), (other, b)] where lies(end, on: edges[edge], near) {
                    cuts[edge, default: []].insert(end)
                    touches = true
                }
                if touches || a == c || a == d || b == c || b == d { continue }
                guard let (s, t) = crossing(a, b, c, d) else { continue }
                let point = Point(points[a].x + (points[b].x - points[a].x) * s, points[a].y + (points[b].y - points[a].y) * s)
                let index: Int
                if let same = known.first(where: { abs(points[$0].x - point.x) <= near && abs(points[$0].y - point.y) <= near }) {
                    index = same
                } else {
                    guard let combine else { throw Tessellator.NeedsCombining() }
                    let from = [(a, (1 - s) / 2), (b, s / 2), (c, (1 - t) / 2), (d, t / 2)]
                    let place = (0..<3).map { axis in from.reduce(0) { $0 + places[$1.0][axis] * $1.1 } }
                    let its = combine(place, from.map { (data[$0.0], Float($0.1)) })
                    index = vertex(at: place, point, data: its)
                    known.append(index)
                }
                cuts[one, default: []].insert(index)
                cuts[other, default: []].insert(index)
            }
        }
        if cuts.isEmpty { return false }
        var out: [(from: Int, to: Int)] = []
        for (index, edge) in edges.enumerated() {
            let start = points[edge.from], along = points[edge.to] - start
            let stops = (cuts[index] ?? []).sorted { (points[$0] - start).dot(along) < (points[$1] - start).dot(along) }
            var from = edge.from
            for stop in stops + [edge.to] where stop != from {
                out.append((from, stop))
                from = stop
            }
        }
        edges = out
        return true
    }

    private func left(_ edge: (from: Int, to: Int)) -> Double { min(points[edge.from].x, points[edge.to].x) }

    /// Whether a point is on an edge, and not one of its ends.
    private func lies(_ point: Int, on edge: (from: Int, to: Int), _ near: Double) -> Bool {
        if point == edge.from || point == edge.to { return false }
        let along = points[edge.to] - points[edge.from], to = points[point] - points[edge.from]
        let length = along.dot(along).squareRoot(), part = to.dot(along) / length
        return part > near && part < length - near && abs(along.cross(to)) <= near * length
    }

    private func crossing(_ a: Int, _ b: Int, _ c: Int, _ d: Int) -> (Double, Double)? {
        let first = points[b] - points[a], second = points[d] - points[c], between = points[c] - points[a]
        let sine = first.cross(second)
        if sine == 0 { return nil }
        let s = between.cross(second) / sine, t = between.cross(first) / sine
        return s > 0 && s < 1 && t > 0 && t < 1 ? (s, t) : nil
    }

    /// The edges of what is inside, which is at their left.
    func boundary(_ rule: Tessellator.Rule) -> [(Int, Int)] {
        struct Pair: Hashable { var low: Int, high: Int }
        var net: [Pair: Int] = [:], order: [Pair] = []
        for edge in edges {
            let pair = Pair(low: min(edge.from, edge.to), high: max(edge.from, edge.to))
            if net[pair] == nil { order.append(pair) }
            net[pair, default: 0] += edge.from < edge.to ? 1 : -1
        }
        let kept = order.compactMap { pair in net[pair]! == 0 ? nil : (pair.low, pair.high, net[pair]!) }
        return kept.indices.compactMap { index in
            let edge = kept[index], left = winding(leftOf: index, kept)
            let isLeft = rule.contains(left), isRight = rule.contains(left - edge.2)
            return isLeft == isRight ? nil : isLeft ? (edge.0, edge.1) : (edge.1, edge.0)
        }
    }

    /// The outlines of what is inside, which is at their left.
    func loops(_ rule: Tessellator.Rule) -> [[Int]] {
        let edges = boundary(rule), starts = edges.map(\.0)
        var leaving: [Int: [Int]] = [:]
        for edge in edges { leaving[edge.0, default: []].append(edge.1) }
        var out: [[Int]] = []
        for start in starts {
            while let next = leaving[start]?.popLast() {
                var loop = [start], before = start, here = next
                while here != start || leaving[here]?.isEmpty == false && !closes(before, here, loop, leaving) {
                    guard let choices = leaving[here], !choices.isEmpty else { break }
                    // The one that keeps the inside in one piece: the first clockwise from where the loop came.
                    let back = points[before] - points[here]
                    let index = choices.indices.min { clockwise(back, points[choices[$0]] - points[here]) < clockwise(back, points[choices[$1]] - points[here]) }!
                    loop.append(here)
                    before = here
                    here = leaving[here]!.remove(at: index)
                }
                if loop.count > 2 { out.append(loop) }
            }
        }
        return out
    }

    /// Whether a loop that is at its start again goes on as it began.
    private func closes(_ before: Int, _ here: Int, _ loop: [Int], _ leaving: [Int: [Int]]) -> Bool {
        let back = points[before] - points[here], first = clockwise(back, points[loop[1]] - points[here])
        return leaving[here]!.allSatisfy { first <= clockwise(back, points[$0] - points[here]) }
    }

    private func clockwise(_ from: Point, _ to: Point) -> Double {
        let angle = -atan2(from.cross(to), from.dot(to))
        return angle > 0 ? angle : angle + 2 * .pi
    }

    /// How often the contours go around a point just left of an edge. A line from its middle meets them on the way out.
    private func winding(leftOf index: Int, _ edges: [(Int, Int, Int)]) -> Int {
        let a = points[edges[index].0], b = points[edges[index].1]
        let middle = Point((a.x + b.x) / 2, (a.y + b.y) / 2)
        // The line goes across the edge: along x for a steep one, along y for others. Turned, the second is the first.
        let isSteep = abs(b.y - a.y) >= abs(b.x - a.x)
        func turned(_ point: Point) -> Point { isSteep ? point : Point(point.y, -point.x) }
        let start = turned(middle)
        var count = 0
        for (other, edge) in edges.enumerated() where other != index {
            let c = turned(points[edge.0]), d = turned(points[edge.1])
            guard (c.y <= start.y) != (d.y <= start.y) else { continue }
            let side = Point.area(c, d, start)
            // Only what is at the right of the middle. Upward it adds, downward it takes away.
            if d.y > c.y, side > 0 { count += edge.2 } else if d.y < c.y, side < 0 { count -= edge.2 }
        }
        // That was at the right of the edge if it goes down there, or without its own part if it goes up.
        return turned(b).y > turned(a).y ? count + edges[index].2 : count
    }
}

/// Fills what is inside of edges with triangles.
enum Filling {
    struct Corner: Equatable {
        var point: Int
        /// Whether the edge to the triangle's next corner is one of the given ones.
        var isEdge: Bool
    }

    private struct Edge: Hashable { var from: Int, to: Int }

    /// Three corners for each triangle, counterclockwise. The inside is at the left of the edges, which only touch at their ends.
    ///
    /// Each edge gets a triangle at its left, with the corner that it sees under the widest angle. The triangle's other two sides
    /// are then edges of what is left, until nothing is. Holes, and corners that touch, need no care of their own.
    static func triangles(_ edges: [(Int, Int)], _ points: [Point]) -> [Corner] {
        let given = Set(edges.map { Edge(from: $0.0, to: $0.1) })
        var walls = edges.map { Edge(from: $0.0, to: $0.1) }
        var open = given, next = 0
        var seen: Set<Int> = []
        let corners = edges.map(\.0).filter { seen.insert($0).inserted }
        var out: [Corner] = []
        // More triangles than these fit on no plane. Only edges that rounding has crossed could ask for them.
        let most = 3 * (2 * corners.count + edges.count)
        while next < walls.count, out.count < most {
            let edge = walls[next]
            next += 1
            guard open.remove(edge) != nil, let third = apex(edge.from, edge.to, corners, walls, points) else { continue }
            let sides = [edge, Edge(from: edge.to, to: third), Edge(from: third, to: edge.from)]
            for side in sides {
                out.append(Corner(point: side.from, isEdge: given.contains(side)))
                if side == edge || open.remove(side) != nil { continue }
                let other = Edge(from: side.to, to: side.from)
                walls.append(other)
                open.insert(other)
            }
        }
        return out
    }

    private static func apex(_ from: Int, _ to: Int, _ corners: [Int], _ walls: [Edge], _ points: [Point]) -> Int? {
        let a = points[from], b = points[to]
        var best: Int?, narrowest = Double.infinity
        for corner in corners where corner != from && corner != to {
            let c = points[corner], area = Point.area(a, b, c)
            guard area > 0 else { continue }
            // The cotangent of the angle at the corner: the smaller, the wider.
            let angle = (a - c).dot(b - c) / area
            guard angle < narrowest, sees(from, corner, walls, points), sees(to, corner, walls, points) else { continue }
            (best, narrowest) = (corner, angle)
        }
        return best
    }

    /// Whether no wall is across the way between two corners.
    private static func sees(_ one: Int, _ other: Int, _ walls: [Edge], _ points: [Point]) -> Bool {
        let a = points[one], b = points[other]
        return walls.allSatisfy { wall in
            if wall.from == one || wall.from == other || wall.to == one || wall.to == other { return true }
            let c = points[wall.from], d = points[wall.to]
            if max(c.x, d.x) < min(a.x, b.x) || min(c.x, d.x) > max(a.x, b.x) || max(c.y, d.y) < min(a.y, b.y) || min(c.y, d.y) > max(a.y, b.y) { return true }
            let first = Point.area(a, b, c), second = Point.area(a, b, d), third = Point.area(c, d, a), fourth = Point.area(c, d, b)
            return !((first > 0) != (second > 0) && first != 0 && second != 0 && (third > 0) != (fourth > 0) && third != 0 && fourth != 0)
        }
    }
}

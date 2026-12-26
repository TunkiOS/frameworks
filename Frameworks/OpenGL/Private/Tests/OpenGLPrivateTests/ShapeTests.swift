import Foundation
import Testing
import OpenGLPrivate

@Suite struct TessellatorTests {
    /// The area of the triangles, and whether each goes counterclockwise.
    private func measure(_ contours: [[(Double, Double)]], rule: Tessellator.Rule = .odd, flags: Bool = false) throws -> (area: Double, isLeft: Bool, triangles: Int, combined: Int) {
        var tessellator = Tessellator()
        tessellator.rule = rule
        tessellator.hasEdgeFlags = flags
        tessellator.normal = [0, 0, 1]
        var places: [[Double]] = contours.flatMap { $0 }.map { (point: (Double, Double)) -> [Double] in [point.0, point.1, 0] }
        let before = places.count
        var next = 0
        let input = contours.map { $0.map { point in defer { next += 1 }; return Tessellator.Vertex([point.0, point.1, 0], data: next) } }
        let out = try tessellator.tessellate(input) { place, _ in places.append(place); return places.count - 1 }
        var corners: [Int] = [], mode = Primitive.Mode.points, triangles: [[Int]] = []
        for step in out {
            switch step {
            case .begin(let its): (mode, corners) = (its, [])
            case .vertex(let data): corners.append(data)
            case .edgeFlag: break
            case .end:
                if mode == .triangleFan { triangles += (1..<corners.count - 1).map { [corners[0], corners[$0], corners[$0 + 1]] } }
                if mode == .triangles { triangles += stride(from: 0, to: corners.count, by: 3).map { Array(corners[$0..<$0 + 3]) } }
            }
        }
        let areas = triangles.map { (t: [Int]) -> Double in
            let a = places[t[0]], b = places[t[1]], c = places[t[2]]
            let one = (b[0] - a[0]) * (c[1] - a[1]), other = (b[1] - a[1]) * (c[0] - a[0])
            return (one - other) / 2
        }
        return (areas.reduce(0, +), areas.allSatisfy { $0 >= 0 }, triangles.count, places.count - before)
    }

    private let square = [(0.0, 0.0), (6, 0), (6, 6), (0, 6)]

    @Test func simple() throws {
        let one = try measure([square])
        #expect(one.area == 36 && one.triangles == 2)
        let concave = try measure([[(0, 0), (6, 0), (6, 6), (3, 1), (0, 6)]])
        #expect(concave.area == 21 && concave.isLeft && concave.combined == 0)
        let backward = try measure([square.reversed()])
        #expect(backward.area == 36 && backward.isLeft)
    }

    @Test func holes() throws {
        let hole = [(2.0, 2.0), (2, 4), (4, 4), (4, 2)]
        let one = try measure([square, hole])
        #expect(one.area == 32 && one.isLeft && one.triangles == 8 && one.combined == 0)
        let same = try measure([square, hole.reversed()], rule: .nonzero)
        #expect(same.area == 36)
        #expect(try measure([square, hole.reversed()], rule: .twoOrMore).area == 4)
        let small: [(Double, Double)] = [(1, 1), (1, 2), (2, 2), (2, 1)]
        let many = (0..<4).map { (index: Int) -> [(Double, Double)] in
            let right = Double(index % 2) * 3, up = Double(index / 2) * 3
            return small.map { ($0.0 + right, $0.1 + up) }
        }
        let four = try measure([square] + many, flags: true)
        #expect(four.area == 32 && four.isLeft)
    }

    @Test func crossings() throws {
        let star = [(0.0, 3.0), (-1.8, -2.4), (2.9, 0.9), (-2.9, 0.9), (1.8, -2.4)]
        let odd = try measure([star]), all = try measure([star], rule: .nonzero), middle = try measure([star], rule: .twoOrMore)
        #expect(odd.combined == 5 && odd.isLeft && all.isLeft)
        #expect(abs(odd.area + middle.area - all.area) < 1e-9)
        #expect(middle.area > 1)
        let bow = try measure([[(0, 0), (4, 4), (4, 0), (0, 4)]])
        #expect(bow.area == 8 && bow.combined == 1)
        #expect(try measure([[(0, 0), (4, 4), (4, 0), (0, 4)]], rule: .positive).area == 4)
    }

    @Test func sharedEdges() throws {
        let left: [(Double, Double)] = [(0, 0), (2, 0), (2, 2), (0, 2)], right = left.map { ($0.0 + 2, $0.1) }
        #expect(try measure([left, right]).area == 8)
        // One is half as high, so that a corner is on the other's edge.
        let half = try measure([left, [(2, 1), (3, 1), (3, 2), (2, 2)]])
        #expect(half.area == 5 && half.isLeft)
        #expect(try measure([left, left]).area == 0)
        #expect(try measure([left, left], rule: .nonzero).area == 4)
    }

    /// Squares over each other at random, whose area is known by counting.
    @Test(arguments: 1...12) func random(_ seed: Int) throws {
        var state = UInt64(seed) &* 0x9E3779B97F4A7C15
        func next(_ limit: Int) -> Int { state = state &* 6364136223846793005 &+ 1442695040888963407; return Int(state >> 33) % limit }
        let boxes = (0..<8).map { _ in (x: next(12), y: next(12), w: 1 + next(8), h: 1 + next(8)) }
        let contours = boxes.map { box in
            [(box.x, box.y), (box.x + box.w, box.y), (box.x + box.w, box.y + box.h), (box.x, box.y + box.h)].map { (Double($0.0), Double($0.1)) }
        }
        var odd = 0, any = 0
        for x in 0..<20 {
            for y in 0..<20 {
                let count = boxes.count { x >= $0.x && x < $0.x + $0.w && y >= $0.y && y < $0.y + $0.h }
                odd += count & 1
                any += count > 0 ? 1 : 0
            }
        }
        let first = try measure(contours), second = try measure(contours, rule: .nonzero)
        #expect(abs(first.area - Double(odd)) < 1e-9 && first.isLeft)
        #expect(abs(second.area - Double(any)) < 1e-9 && second.isLeft)
    }

    @Test func outlinesAndFlags() throws {
        var tessellator = Tessellator()
        let vertices = [(0.0, 0.0), (4, 0), (4, 4), (0, 4)].enumerated().map { Tessellator.Vertex([$1.0, $1.1, 0], data: $0) }
        #expect(try tessellator.tessellate([vertices], combine: nil) == [.begin(.triangleFan), .vertex(0), .vertex(1), .vertex(2), .vertex(3), .end])
        tessellator.isBoundaryOnly = true
        #expect(try tessellator.tessellate([vertices], combine: nil) == [.begin(.lineLoop), .vertex(0), .vertex(1), .vertex(2), .vertex(3), .end])
        tessellator.normal = [0, 0, -1]
        #expect(try tessellator.tessellate([vertices], combine: nil) == [.begin(.lineLoop), .vertex(0), .vertex(3), .vertex(2), .vertex(1), .end])
        tessellator = Tessellator()
        tessellator.hasEdgeFlags = true
        let flagged = try tessellator.tessellate([vertices], combine: nil)
        var flag: Bool?, inner = 0, outer = 0
        for step in flagged {
            if case .edgeFlag(let new) = step { flag = new }
            if case .vertex = step { if flag == true { outer += 1 } else { inner += 1 } }
        }
        #expect(outer == 4 && inner == 2)
    }

    @Test func otherPlanes() throws {
        let vertices = [[0.0, 0, 0], [0, 2, 0], [0, 2, 2], [0, 0, 2]].enumerated().map { Tessellator.Vertex($1, data: $0) }
        #expect(try Tessellator().tessellate([vertices], combine: nil).count == 6)
    }

    @Test func nothing() throws {
        #expect(try measure([]).triangles == 0)
        #expect(try measure([[(0, 0), (4, 0), (2, 0)]]).triangles == 0)
        #expect(try measure([[(0, 0), (4, 0)]]).triangles == 0)
        let bow = [(0.0, 0.0), (4, 4), (4, 0), (0, 4)].enumerated().map { Tessellator.Vertex([$1.0, $1.1, 0], data: $0) }
        #expect(throws: Tessellator.NeedsCombining.self) { try Tessellator().tessellate([bow], combine: nil) }
    }
}

@Suite struct SplineTests {
    @Test func knots() throws {
        #expect(throws: SplineError.order) { try Knots([], order: 60) }
        #expect(throws: SplineError.tooFewKnots) { try Knots([0, 0, 0], order: 3) }
        #expect(throws: SplineError.decreasingKnots) { try Knots([0, 1, 0, 1, 1, 1], order: 3) }
        #expect(throws: SplineError.emptyRange) { try Knots([1, 1, 1, 1], order: 2) }
        #expect(throws: SplineError.multiplicity) { try Knots([0, 0, 1, 1, 1, 2, 2], order: 2) }
        #expect(try Knots([0, 0, 0, 1, 2, 2, 2], order: 3).pieces == [0, 1, 2])
        #expect(SplineError.property.rawValue == 100276)
        #expect(SplineError.duplicatePoint.rawValue == 100287)
    }

    /// Places from macOS 27.0.
    @Test func curves() throws {
        let one = SplineCurve(knots: try Knots([0, 0, 0, 1, 1, 1], order: 3), points: [[0, 0, 0], [1, 2, 0], [2, 0, 0]])
        #expect(close(one.value(at: 0.2), [0.4, 0.64, 0]) && close(one.value(at: 1), [2, 0, 0]))
        let two = SplineCurve(knots: try Knots([0, 0, 0, 1, 2, 2, 2], order: 3), points: [[0, 0, 0], [1, 2, 0], [2, 0, 0], [3, 3, 0]])
        #expect(close(two.value(at: 0.2), [0.38, 0.68, 0]) && close(two.value(at: 1), [1.5, 1, 0]) && close(two.value(at: 1.8), [2.62, 1.96, 0]))
    }

    @Test func surfaces() throws {
        let knots = try Knots([0, 0, 1, 1], order: 2)
        let saddle = SplineSurface(u: knots, v: knots, points: [[[0, 0, 0], [0, 1, 0]], [[1, 0, 0], [1, 1, 1]]])
        #expect(close(saddle.value(at: (0.25, 0.5)).value, [0.25, 0.5, 0.125]))
        #expect(close(saddle.normal(at: (1, 1)), [-0.5773503, -0.5773503, 0.5773503]))
        #expect(close(saddle.normal(at: (0, 1)), [-0.7071068, 0, 0.7071068]))
        // A quarter of a circle, extruded.
        let half = 0.5.squareRoot()
        let arc = SplineSurface(u: try Knots([0, 0, 0, 1, 1, 1], order: 3), v: knots, points: [
            [[1, 0, 0, 1], [1, 0, 1, 1]], [[half, half, 0, half], [half, half, half, half]], [[0, 1, 0, 1], [0, 1, 1, 1]],
        ])
        #expect(close(arc.normal(at: (0.5, 0.5)), [half, half, 0]))
    }

    @Test func sampling() {
        var sampling = Sampling()
        sampling.method = .domainDistance
        #expect(sampling.count(length: 1, steps: 4, control: [], isCurve: true) == 5)
        #expect(sampling.count(length: 1, steps: 4, control: [], isCurve: false) == 4)
        sampling.method = .objectPathLength
        #expect(sampling.count(length: 1, steps: 4, control: [[0, 0, 0], [120, 0, 0]], isCurve: true) == 3)
        sampling.method = .objectParametricError
        #expect(sampling.count(length: 1, steps: 4, control: [[0, 0, 0], [120, 0, 0]], isCurve: true) == 1)
    }

    @Test func patches() {
        let patch = Patch(u: Patch.places(from: 0, to: 1, count: 4), v: Patch.places(from: 0, to: 1, count: 2))
        #expect(patch.primitives(.fill).count == 4)
        #expect(patch.primitives(.fill)[1].places[1] == (0.5, 0))
        #expect(patch.primitives(.outlinePolygon).count == 8)
        #expect(patch.primitives(.outlinePatch)[0].places.count == 12)
        let inside = patch.primitives(.fill, inside: [[(0.25, 0.25), (0.75, 0.25), (0.75, 0.75)], [(0.25, 0.25), (0.75, 0.75), (0.25, 0.75)]])
        let area = inside.reduce(0.0) { sum, shape in
            let p = shape.places
            return sum + (1..<p.count - 1).reduce(0) { $0 + ((p[$1].u - p[0].u) * (p[$1 + 1].v - p[0].v) - (p[$1].v - p[0].v) * (p[$1 + 1].u - p[0].u)) / 2 }
        }
        #expect(abs(area - 0.25) < 1e-12)
    }

    private func close(_ a: [Double], _ b: [Double]) -> Bool { a.count == b.count && zip(a, b).allSatisfy { abs($0 - $1) < 1e-6 } }
}

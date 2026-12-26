/// An error of the NURBS functions, by the numbers of GLU.
public enum SplineError: Int32, Error, Sendable {
    case order = 100251, tooFewKnots, emptyRange, decreasingKnots, multiplicity, curveNotEnded, curveNotBegun, noSurface
    case noCurve, noDomain, extraDomain, trimNotEnded, surfaceNotBegun, trimType, trimOutsideSurface, trimNotFinished, trimNotBegun
    case noTrim, pointsOutsideTrim, repeatedPoints, mixedPoints, misusedTrim, repeatedCurve, mixedCurve, repeatedSurface
    case property, surfaceNotEnded, misorientedTrim, crossingTrim, unused, openTrim, knots, negativeCount, negativeStride
    case type, noControlPoints, duplicatePoint
}

/// The knots of a curve, or of one direction of a surface.
public struct Knots: Equatable, Sendable {
    /// The highest order there is.
    public static let highestOrder = 24

    public let values: [Double], order: Int

    public init(_ values: [Double], order: Int) throws(SplineError) {
        guard order >= 1, order <= Self.highestOrder else { throw .order }
        guard values.count >= 2 * order else { throw .tooFewKnots }
        guard zip(values, values.dropFirst()).allSatisfy({ $0 <= $1 }) else { throw .decreasingKnots }
        guard values[order - 1] < values[values.count - order] else { throw .emptyRange }
        var run = 1
        for (a, b) in zip(values, values.dropFirst()) {
            run = a == b ? run + 1 : 1
            guard run <= order else { throw .multiplicity }
        }
        (self.values, self.order) = (values, order)
    }

    /// How many control points go with them.
    public var pointCount: Int { values.count - order }

    /// Where the pieces of the curve begin and end.
    public var pieces: [Double] {
        values[(order - 1)...(values.count - order)].reduce(into: []) { if $0.last != $1 { $0.append($1) } }
    }

    /// The knot before a place, whose piece it is in. The end is in the last piece.
    private func span(_ place: Double) -> Int {
        var span = order - 1
        while span + 1 < pointCount, values[span + 1] <= place { span += 1 }
        while values[span] == values[span + 1] { span -= 1 }
        return span
    }

    /// The control points that a place depends on, from `first`, with how much, and how that changes.
    func weights(at place: Double) -> (first: Int, weights: [Double], slopes: [Double]) {
        let span = span(place)
        // The functions of each degree are made of those of the one below.
        func higher(_ low: [Double], _ degree: Int) -> [Double] {
            (0...degree).map { index in
                let knot = span - degree + index
                var sum = 0.0
                if index > 0 { sum += (place - values[knot]) / (values[knot + degree] - values[knot]) * low[index - 1] }
                if index < degree { sum += (values[knot + degree + 1] - place) / (values[knot + degree + 1] - values[knot + 1]) * low[index] }
                return sum
            }
        }
        var weights = [1.0], before = [0.0]
        for degree in 1..<max(order, 2) where degree < order {
            before = weights
            weights = higher(weights, degree)
        }
        let degree = order - 1
        if degree == 0 { return (span, weights, [0]) }
        let slopes = (0...degree).map { (index: Int) -> Double in
            let knot = span - degree + index
            var sum = 0.0
            if index > 0 { sum += Double(degree) / (values[knot + degree] - values[knot]) * before[index - 1] }
            if index < degree { sum -= Double(degree) / (values[knot + degree + 1] - values[knot + 1]) * before[index] }
            return sum
        }
        return (span - degree, weights, slopes)
    }
}

/// What the control points of a map stand for, by the numbers of `glMap1f`.
@frozen public enum MapKind: Int32, Sendable {
    case color = 0x0D90, index, normal, texture1, texture2, texture3, texture4, vertex3, vertex4

    /// Of a curve, or of a surface, whose numbers are 0x20 higher.
    public init?(type: UInt32, isSurface: Bool) {
        self.init(rawValue: Int32(truncatingIfNeeded: type) - (isSurface ? 0x20 : 0))
    }

    /// How many numbers a control point has.
    public var count: Int {
        switch self {
        case .index, .texture1: 1
        case .texture2: 2
        case .normal, .texture3, .vertex3: 3
        case .color, .texture4, .vertex4: 4
        }
    }
}

public struct SplineCurve: Equatable, Sendable {
    public let knots: Knots, points: [[Double]]

    public init(knots: Knots, points: [[Double]]) { (self.knots, self.points) = (knots, points) }

    public func value(at place: Double) -> [Double] {
        let (first, weights, _) = knots.weights(at: place)
        return combined(weights) { points[first + $0] }
    }
}

public struct SplineSurface: Equatable, Sendable {
    public let u: Knots, v: Knots
    /// In rows along v, one for each control point along u.
    public let points: [[[Double]]]

    public init(u: Knots, v: Knots, points: [[[Double]]]) { (self.u, self.v, self.points) = (u, v, points) }

    /// The value, and how it changes along u and v.
    public func value(at place: (u: Double, v: Double)) -> (value: [Double], alongU: [Double], alongV: [Double]) {
        let across = u.weights(at: place.u), down = v.weights(at: place.v)
        func sum(_ a: [Double], _ b: [Double]) -> [Double] {
            combined(a) { row in combined(b) { points[across.first + row][down.first + $0] } }
        }
        return (sum(across.weights, down.weights), sum(across.slopes, down.weights), sum(across.weights, down.slopes))
    }

    /// The normal of a surface of vertices: of the directions of u and v, in that order.
    public func normal(at place: (u: Double, v: Double)) -> [Double] {
        var (value, alongU, alongV) = value(at: place)
        if value.count == 4 {
            // Of what is divided by the last number.
            func divided(_ slope: [Double]) -> [Double] { (0..<3).map { (slope[$0] * value[3] - value[$0] * slope[3]) / (value[3] * value[3]) } }
            (alongU, alongV) = (divided(alongU), divided(alongV))
        }
        return unit(cross(alongU, alongV))
    }
}

private func combined(_ weights: [Double], _ point: (Int) -> [Double]) -> [Double] {
    var out = point(0).map { $0 * weights[0] }
    for index in weights.indices.dropFirst() { for (part, number) in point(index).enumerated() { out[part] += number * weights[index] } }
    return out
}

/// How finely curves and surfaces are drawn (`GLU_SAMPLING_METHOD` and its companions).
public struct Sampling: Sendable {
    public enum Method: Int32, Sendable { case pathLength = 100215, parametricError, domainDistance, objectParametricError = 100208, objectPathLength }

    public var method = Method.pathLength
    /// The longest a line may be, in pixels.
    public var tolerance = 50.0
    /// The most that a line may be off, in pixels.
    public var parametricTolerance = 0.5
    /// How many lines there are for a length of 1 of the parameters.
    public var stepsU = 100.0, stepsV = 100.0
    /// From vertices to pixels. Nil where lengths are the scene's.
    public var projection: Projection?

    public init() {}

    private func place(_ point: [Double]) -> [Double] {
        let scene = point.count == 4 && point[3] != 0 ? point.prefix(3).map { $0 / point[3] } : Array(point.prefix(3))
        guard method == .pathLength || method == .parametricError else { return scene }
        return projection?.window(scene).map { [$0[0], $0[1], 0] } ?? scene
    }

    /// How many lines a piece of a curve gets, whose control points these are.
    ///
    /// QUIRK: a curve by steps has one more than its steps, and a surface hasn't. Observed on macOS 27.0; pinned by TestNurbs in
    /// Tests/main.m.
    public func count(length: Double, steps: Double, control: [[Double]], isCurve: Bool) -> Int {
        let wanted: Double
        switch method {
        case .domainDistance: wanted = isCurve ? (steps * length).rounded(.down) + 1 : (steps * length).rounded(.up)
        case .pathLength, .objectPathLength:
            let places = control.map(place)
            let path = zip(places, places.dropFirst()).reduce(0) { $0 + distance($1.0, $1.1) }
            wanted = (path / max(tolerance, 1e-6)).rounded(.up)
        case .parametricError, .objectParametricError:
            // A line is off by no more than an eighth of the second difference, which goes with the square of the count.
            let places = control.map(place), degree = Double(control.count - 1)
            var bend = 0.0
            for index in places.indices.dropFirst(2) {
                bend = max(bend, distance(zip(places[index], places[index - 2]).map { ($0 + $1) / 2 }, places[index - 1]) * 2)
            }
            wanted = (degree * (degree - 1) * bend / 8 / max(parametricTolerance, 1e-6)).squareRoot().rounded(.up)
        }
        return Int(min(max(wanted, 1), 1000))
    }

    private func distance(_ a: [Double], _ b: [Double]) -> Double { zip(a, b).reduce(0) { $0 + ($1.0 - $1.1) * ($1.0 - $1.1) }.squareRoot() }
}

/// Where a surface is evaluated for one patch.
public struct Patch: Sendable {
    public enum Display: Int32, Sendable { case fill = 100012, outlinePolygon = 100240, outlinePatch }
    public typealias Place = (u: Double, v: Double)

    /// The places along both directions, with both ends.
    public let u: [Double], v: [Double]

    public init(u: [Double], v: [Double]) { (self.u, self.v) = (u, v) }

    /// From one end to another in equal parts.
    public static func places(from: Double, to: Double, count: Int) -> [Double] {
        (0...count).map { $0 == count ? to : from + (to - from) * Double($0) / Double(count) }
    }

    /// Strips or lines over the whole patch.
    public func primitives(_ display: Display) -> [(mode: Primitive.Mode, places: [Place])] {
        switch display {
        case .fill: zip(u, u.dropFirst()).map { a, b in (.quadStrip, v.flatMap { [(a, $0), (b, $0)] }) }
        case .outlinePolygon: zip(u, u.dropFirst()).flatMap { a, b in zip(v, v.dropFirst()).map { c, d in (.lineLoop, [(a, c), (b, c), (b, d), (a, d)]) } }
        case .outlinePatch:
            [(.lineLoop, u.map { ($0, v[0]) } + v.dropFirst().map { (u.last!, $0) } + u.dropLast().reversed().map { ($0, v.last!) }
                + v.dropFirst().dropLast().reversed().map { (u[0], $0) })]
        }
    }

    /// Strips or lines over what is inside of the trimming curves, given as triangles.
    public func primitives(_ display: Display, inside triangles: [[Place]]) -> [(mode: Primitive.Mode, places: [Place])] {
        var out: [(mode: Primitive.Mode, places: [Place])] = []
        for triangle in triangles {
            for (a, b) in zip(u, u.dropFirst()) {
                let column = Self.clipped(Self.clipped(triangle) { $0.u - a }) { b - $0.u }
                if column.isEmpty { continue }
                for (c, d) in zip(v, v.dropFirst()) {
                    let cell = Self.clipped(Self.clipped(column) { $0.v - c }) { d - $0.v }
                    if cell.count > 2 { out.append((display == .fill ? .triangleFan : .lineLoop, cell)) }
                }
            }
        }
        return out
    }

    /// The part of a convex shape where a linear function isn't less than 0.
    private static func clipped(_ shape: [Place], _ side: (Place) -> Double) -> [Place] {
        var out: [Place] = []
        for (index, here) in shape.enumerated() {
            let next = shape[(index + 1) % shape.count], a = side(here), b = side(next)
            if a >= 0 { out.append(here) }
            if a > 0 && b < 0 || a < 0 && b > 0 {
                let part = a / (a - b)
                out.append((here.u + (next.u - here.u) * part, here.v + (next.v - here.v) * part))
            }
        }
        return out.count > 2 ? out : []
    }
}

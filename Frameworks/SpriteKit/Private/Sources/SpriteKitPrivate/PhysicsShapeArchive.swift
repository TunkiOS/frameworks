import SpriteCore
import SpritePhysics

/// A physics body's shape as SpriteKit's keyed archives lay it out, and the shape read back from one.
///
/// QUIRK: SpriteKit archives a body as a `PKPhysicsBody` with a `_shapeType` code and keys for that shape:
/// a circle's `_radius` and centre (`_p0`), a rectangle's `_size` and centre, an edge's ends (`_p0`, `_p1`),
/// and a polygon's, edge chain's or edge loop's `_path`, a list of steps that each move (0) or draw a line
/// (1) to one point. A polygon's path ends back at its first point. A body made of several keeps their
/// count (`_compoundBodyCount`) and a list under the keys `$0`, `$1`… of each part's kind (`circle`,
/// `polygon`, `edge` or `chain`) and what it needs: a circle's radius as the x of a point, then its
/// centre; a polygon's path in meters without a closing point, which is also how a rectangle part is
/// written; an edge's ends; and nothing for an edge chain or loop. `_edgeRadius` is 0.001 for a
/// rectangle and 0.009 for any other shape. Observed on macOS 27.0.1 by archiving a body from each factory
/// with `NSKeyedArchiver` and reading the property list; pinned by `physicsShapesArchiveAsSpriteKitWritesThem`.
public enum PhysicsShapeArchive {
    /// The kind of shape, as `_shapeType` numbers it.
    public enum Kind: Int, Sendable {
        case circle = 1
        case rectangle = 2
        case polygon = 3
        case edge = 4
        case edgeChain = 5
        case edgeLoop = 6
        case compound = 7
    }

    /// One step of an archived path.
    public struct PathStep: Equatable, Sendable {
        /// 0 to move to the point, 1 to draw a line to it.
        public var type: Int
        /// Where the step ends.
        public var point: Vector2

        /// A step of `type` to `point`.
        public init(type: Int, point: Vector2) {
            self.type = type
            self.point = point
        }
    }

    /// One value in the list that describes the parts of a body made of several.
    public enum Part: Equatable, Sendable {
        /// The kind of the part that follows.
        case name(String)
        /// A point: a radius as its x, a centre or an end.
        case point(Vector2)
        /// A polygon's corners, in meters.
        case path([PathStep])
    }

    /// The archived description of one shape.
    public struct Record: Equatable, Sendable {
        /// What the shape is.
        public var kind: Kind
        /// A circle's or rectangle's centre, or an edge's start.
        public var start: Vector2 = .zero
        /// An edge's end.
        public var end: Vector2 = .zero
        /// A circle's radius.
        public var radius: Float = 0
        /// A rectangle's size.
        public var size: Vector2 = .zero
        /// A polygon's, chain's or loop's path.
        public var path: [PathStep] = []
        /// The parts of a body made of several.
        public var parts: [Part] = []
        /// How many shapes a body made of several has.
        public var partCount: Int = 0

        /// A record of `kind` with nothing else set.
        public init(kind: Kind) {
            self.kind = kind
        }

        /// The `_edgeRadius` written beside the shape.
        public var edgeRadius: Float { kind == .rectangle ? 0.001 : 0.009 }
    }

    // MARK: Writing

    /// The record SpriteKit writes for a shape. Nested bodies of several shapes are written as one.
    public static func record(for shape: PhysicsShape) -> Record {
        switch shape {
        case let .circle(radius, center):
            var record = Record(kind: .circle)
            record.radius = radius
            record.start = center
            return record
        case let .rectangle(size, center):
            var record = Record(kind: .rectangle)
            record.size = size
            record.start = center
            return record
        case let .polygon(points):
            var record = Record(kind: .polygon)
            record.path = steps(points, closed: true)
            return record
        case let .edge(from, to):
            var record = Record(kind: .edge)
            record.start = from
            record.end = to
            return record
        case let .edgeChain(points):
            var record = Record(kind: .edgeChain)
            record.path = steps(points, closed: false)
            return record
        case let .edgeLoop(points):
            var record = Record(kind: .edgeLoop)
            record.path = steps(points, closed: true)
            return record
        case .compound:
            let shapes = flattened(shape)
            if shapes.count == 1 { return record(for: shapes[0]) }
            var record = Record(kind: .compound)
            record.partCount = shapes.count
            record.parts = shapes.flatMap(parts(for:))
            return record
        }
    }

    /// A path through `points`, back to the first when `closed`.
    static func steps(_ points: [Vector2], closed: Bool) -> [PathStep] {
        var steps = points.enumerated().map { PathStep(type: $0.offset == 0 ? 0 : 1, point: $0.element) }
        if closed, let first = points.first, points.count > 1 { steps.append(PathStep(type: 1, point: first)) }
        return steps
    }

    /// The shapes of a body of several, with any nested ones opened up.
    static func flattened(_ shape: PhysicsShape) -> [PhysicsShape] {
        if case let .compound(shapes) = shape { return shapes.flatMap(flattened) }
        return [shape]
    }

    /// The list values for one part of a body of several.
    static func parts(for shape: PhysicsShape) -> [Part] {
        let meter = PhysicsUnits.pointsPerMeter
        switch shape {
        case let .circle(radius, center):
            return [.name("circle"), .point(Vector2(radius, 0)), .point(center)]
        case let .rectangle(size, center):
            let half = size / 2
            let corners = [Vector2(-half.x, -half.y), Vector2(half.x, -half.y), Vector2(half.x, half.y), Vector2(-half.x, half.y)]
            return [.name("polygon"), .path(steps(corners.map { ($0 + center) / meter }, closed: false))]
        case let .polygon(points):
            return [.name("polygon"), .path(steps(points.map { $0 / meter }, closed: false))]
        case let .edge(from, to):
            return [.name("edge"), .point(from), .point(to)]
        case .edgeChain, .edgeLoop:
            return [.name("chain")]
        case .compound:
            return flattened(shape).flatMap(parts(for:))
        }
    }

    // MARK: Reading

    /// The shape a record describes, or nil when it describes none.
    public static func shape(for record: Record) -> PhysicsShape? {
        switch record.kind {
        case .circle: return .circle(radius: record.radius, center: record.start)
        case .rectangle: return .rectangle(size: record.size, center: record.start)
        case .polygon: return .polygon(unclosed(record.path.map(\.point)))
        case .edge: return .edge(from: record.start, to: record.end)
        case .edgeChain: return .edgeChain(record.path.map(\.point))
        case .edgeLoop: return .edgeLoop(unclosed(record.path.map(\.point)))
        case .compound: return .compound(shapes(from: record.parts, count: record.partCount))
        }
    }

    /// The points without the copies of the first one that close them.
    static func unclosed(_ points: [Vector2]) -> [Vector2] {
        var points = points
        while points.count > 1, points.last == points.first { points.removeLast() }
        return points
    }

    /// The shapes in a body-of-several list, up to `count` of them. A part that was written without its
    /// points (an edge chain or loop) is left out, and reading stops at a kind it does not know.
    static func shapes(from parts: [Part], count: Int) -> [PhysicsShape] {
        var shapes: [PhysicsShape] = []
        var index = 0
        func next() -> Part? {
            defer { index += 1 }
            return index < parts.count ? parts[index] : nil
        }
        func point() -> Vector2 {
            if case let .point(value) = next() { return value }
            return .zero
        }
        for _ in 0 ..< max(count, 0) {
            guard case let .name(name) = next() else { break }
            switch name {
            case "circle":
                let radius = point().x
                shapes.append(.circle(radius: radius, center: point()))
            case "polygon":
                guard case let .path(steps) = next() else { return shapes }
                shapes.append(.polygon(steps.map { $0.point * PhysicsUnits.pointsPerMeter }))
            case "edge":
                let from = point()
                shapes.append(.edge(from: from, to: point()))
            case "chain":
                continue
            default:
                return shapes
            }
        }
        return shapes
    }
}

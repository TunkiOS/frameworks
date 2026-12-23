import SpriteCore
import SpritePhysics

/// A region as SpriteKit's archives keep it: a shape, which may be turned inside out, and at most one more
/// joined to it.
///
/// QUIRK: SpriteKit keeps two shapes, with one flag that turns the first inside out, and measures them in units
/// of 150 points. It writes the union with an inverted region, and the inverse of a combined one, as a different
/// region from the one asked for (observed on macOS 27.0 by archiving combined regions and asking them for
/// points before and after). Here such a region is written as an equal one that two shapes can say, where there
/// is one. A region of more shapes keeps its first and last, as SpriteKit's does. Pinned by `RegionArchiveTests`.
public struct RegionArchive: Equatable, Sendable {
    /// Points to a unit of an archived length.
    public static let pointsPerUnit: Float = 150

    public enum Shape: Equatable, Sendable {
        case infinite
        case circle(radius: Float)
        case rectangle(size: Vector2)
        case path(Path)

        /// The name an archive gives the shape's kind.
        public var typeName: String {
            switch self {
            case .infinite: "infinite"
            case .circle: "ellipsoidal"
            case .rectangle: "box"
            case .path: "cgpath"
            }
        }

        /// Half the shape's size on each axis, in an archive's units; zero for a shape without a size.
        public var halves: (x: Float, y: Float, z: Float) {
            switch self {
            case .infinite, .path: (0, 0, 0)
            case let .circle(radius): (radius / pointsPerUnit, radius / pointsPerUnit, radius / pointsPerUnit)
            case let .rectangle(size): (size.x / 2 / pointsPerUnit, size.y / 2 / pointsPerUnit, 0)
            }
        }

        /// The shape of a kind; nil for the name of no shape. The path is in points.
        public init?(typeName: String, halves: (x: Float, y: Float), path: Path) {
            switch typeName {
            case "infinite": self = .infinite
            case "ellipsoidal": self = .circle(radius: halves.x * pointsPerUnit)
            case "box": self = .rectangle(size: Vector2(halves.x * 2 * pointsPerUnit, halves.y * 2 * pointsPerUnit))
            case "cgpath": self = .path(path)
            default: return nil
            }
        }

        var region: PhysicsFieldRegion {
            switch self {
            case .infinite: .infinite
            case let .circle(radius): .circle(radius: radius)
            case let .rectangle(size): .rectangle(size: size)
            case let .path(path): .path(path)
            }
        }
    }

    /// How the second shape is joined to the first, by the name an archive gives it.
    public enum Operation: String, Sendable {
        case none = "no-op"
        case union
        case intersection
        case difference
    }

    public var first: Shape
    public var isInverted: Bool
    public var operation: Operation
    public var second: Shape?

    public init(first: Shape, isInverted: Bool = false, operation: Operation = .none, second: Shape? = nil) {
        self.first = first
        self.isInverted = isInverted
        self.operation = operation
        self.second = second
    }

    /// The archive of a region.
    public init(_ region: PhysicsFieldRegion) {
        switch region {
        case .infinite: self.init(first: .infinite)
        case let .circle(radius): self.init(first: .circle(radius: radius))
        case let .rectangle(size): self.init(first: .rectangle(size: size))
        case let .path(path): self.init(first: .path(path))
        case let .inverse(inner):
            // The inverse of a combination is one of its parts' inverses.
            switch inner {
            case let .inverse(region): self.init(region)
            case let .union(a, b): self.init(.difference(.inverse(a), b))
            case let .difference(a, b): self.init(.union(.inverse(a), b))
            case let .intersection(a, b): self.init(.union(.inverse(a), .inverse(b)))
            default:
                self.init(inner)
                isInverted = true
            }
        case let .union(a, b):
            let a = RegionArchive(a), b = RegionArchive(b)
            // Only the first shape can be inverted.
            if b.isInverted, !a.isInverted {
                self.init(first: b.first, isInverted: true, operation: .union, second: a.first)
            } else {
                self.init(first: a.first, isInverted: a.isInverted, operation: .union, second: b.first)
            }
        case let .intersection(a, b):
            let a = RegionArchive(a), b = RegionArchive(b)
            self.init(first: a.first, isInverted: a.isInverted, operation: b.isInverted ? .difference : .intersection, second: b.first)
        case let .difference(a, b):
            let a = RegionArchive(a), b = RegionArchive(b)
            self.init(first: a.first, isInverted: a.isInverted, operation: b.isInverted ? .intersection : .difference, second: b.first)
        }
    }

    /// The region of the archive.
    public var region: PhysicsFieldRegion {
        let base = isInverted ? .inverse(first.region) : first.region
        guard let second = second?.region else { return base }
        return switch operation {
        case .none: base
        case .union: .union(base, second)
        case .intersection: .intersection(base, second)
        case .difference: .difference(base, second)
        }
    }
}

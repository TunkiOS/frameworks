/// An area of the plane built from circles and rectangles centered on the
/// origin, combined by union, intersection, difference and inversion, as a
/// field behavior's region is.
public indirect enum RegionShape: Equatable, Sendable {
    /// Every point.
    case infinite
    /// No point.
    case empty
    /// The points no farther from the origin than a radius.
    case circle(radius: Double)
    /// The points strictly inside a rectangle of a size centered on the
    /// origin.
    case rectangle(width: Double, height: Double)
    /// The points not in a shape.
    case inverse(RegionShape)
    /// The points in either shape.
    case union(RegionShape, RegionShape)
    /// The points in both shapes.
    case intersection(RegionShape, RegionShape)
    /// The points in the first shape and not in the second.
    case difference(RegionShape, RegionShape)

    /// A circle; a radius of zero or less covers everything.
    /// QUIRK: a region made with a radius of 0 or less contains every point;
    /// observed through -[UIRegion containsPoint:] on Mac Catalyst 27.0,
    /// pinned by regionsOfNoRadiusCoverEverything.
    public static func circle(_ radius: Double) -> RegionShape {
        radius > 0 ? .circle(radius: radius) : .infinite
    }

    /// A rectangle; one with no area covers nothing.
    public static func rectangle(_ width: Double, _ height: Double) -> RegionShape {
        width > 0 && height > 0 ? .rectangle(width: width, height: height) : .empty
    }

    /// The shape's inverse, folding the plain cases.
    public var inverted: RegionShape {
        switch self {
        case .infinite: return .empty
        case .empty: return .infinite
        case .inverse(let shape): return shape
        default: return .inverse(self)
        }
    }

    /// Whether the shape holds a point.
    public func contains(x: Double, y: Double) -> Bool {
        switch self {
        case .infinite: return true
        case .empty: return false
        case .circle(let radius): return x * x + y * y <= radius * radius
        case .rectangle(let width, let height): return abs(x) < width / 2 && abs(y) < height / 2
        case .inverse(let shape): return !shape.contains(x: x, y: y)
        case .union(let a, let b): return a.contains(x: x, y: y) || b.contains(x: x, y: y)
        case .intersection(let a, let b): return a.contains(x: x, y: y) && b.contains(x: x, y: y)
        case .difference(let a, let b): return a.contains(x: x, y: y) && !b.contains(x: x, y: y)
        }
    }

    /// The shape written as a list of numbers, a tag followed by its values
    /// or its parts, for keeping in an archive.
    public var encoded: [Double] {
        switch self {
        case .infinite: return [0]
        case .empty: return [1]
        case .circle(let radius): return [2, radius]
        case .rectangle(let width, let height): return [3, width, height]
        case .inverse(let shape): return [4] + shape.encoded
        case .union(let a, let b): return [5] + a.encoded + b.encoded
        case .intersection(let a, let b): return [6] + a.encoded + b.encoded
        case .difference(let a, let b): return [7] + a.encoded + b.encoded
        }
    }

    /// Reads a shape back from `encoded`; nil if the list is not one.
    public init?(encoded: [Double]) {
        var index = 0
        guard let shape = RegionShape.read(encoded, &index), index == encoded.count else { return nil }
        self = shape
    }

    private static func read(_ list: [Double], _ index: inout Int) -> RegionShape? {
        guard index < list.count else { return nil }
        let tag = list[index]
        index += 1
        func value() -> Double? {
            guard index < list.count else { return nil }
            index += 1
            return list[index - 1]
        }
        switch tag {
        case 0: return .infinite
        case 1: return .empty
        case 2: return value().map { .circle(radius: $0) }
        case 3:
            guard let width = value(), let height = value() else { return nil }
            return .rectangle(width: width, height: height)
        case 4: return read(list, &index).map { .inverse($0) }
        case 5, 6, 7:
            guard let a = read(list, &index), let b = read(list, &index) else { return nil }
            return tag == 5 ? .union(a, b) : tag == 6 ? .intersection(a, b) : .difference(a, b)
        default: return nil
        }
    }
}

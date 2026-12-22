#if canImport(Darwin)
import Darwin
#else
import Glibc
#endif

/// A place, in degrees.
public struct Coordinate: Equatable, Sendable {
    public var latitude: Double, longitude: Double
    public init(_ latitude: Double, _ longitude: Double) { (self.latitude, self.longitude) = (latitude, longitude) }

    /// Whether it is on the map.
    public var isValid: Bool { abs(latitude) <= 90 && abs(longitude) <= 180 }
}

/// A place on the flat map, whose zero is in the north west.
public struct MapPoint: Equatable, Sendable {
    public var x: Double, y: Double
    public init(_ x: Double, _ y: Double) { (self.x, self.y) = (x, y) }

    /// How many points wide and high the world is.
    public static let world = 268_435_456.0
    /// The map ends at this latitude.
    public static let greatestLatitude = 85.0

    /// The point for a coordinate, in the Mercator projection of a sphere. One that isn't on the map has -1 for both.
    public init(_ coordinate: Coordinate) {
        guard coordinate.isValid else { self.init(-1, -1); return }
        let latitude = min(max(coordinate.latitude, -Self.greatestLatitude), Self.greatestLatitude) * .pi / 180
        self.init((coordinate.longitude + 180) / 360 * Self.world, (0.5 - asinh(tan(latitude)) / (2 * .pi)) * Self.world)
    }

    /// The coordinate, whose longitude goes around the world.
    public var coordinate: Coordinate {
        var longitude = x / Self.world * 360 - 180
        if longitude < -180 || longitude > 180 { longitude -= ((longitude + 180) / 360).rounded(.down) * 360 }
        return Coordinate(atan(sinh(.pi * (1 - 2 * y / Self.world))) * 180 / .pi, longitude)
    }
}

/// A center and a size in degrees.
public struct Region: Equatable, Sendable {
    public var center: Coordinate, latitudeDelta: Double, longitudeDelta: Double
    public init(center: Coordinate, latitudeDelta: Double, longitudeDelta: Double) {
        (self.center, self.latitudeDelta, self.longitudeDelta) = (center, latitudeDelta, longitudeDelta)
    }

    /// Whether a map can show it.
    public var isValid: Bool { center.isValid && (0...180).contains(latitudeDelta) && (0...360).contains(longitudeDelta) }

    /// The region that a rectangle covers, around the coordinate in its middle.
    public init(_ rect: MapRect) {
        let top = MapPoint(rect.x, rect.y).coordinate, bottom = MapPoint(rect.x, rect.maxY).coordinate
        self.init(center: rect.isNull ? Coordinate(-180, -180) : rect.middle.coordinate, latitudeDelta: rect.isNull ? 0 : top.latitude - bottom.latitude, longitudeDelta: rect.width / MapPoint.world * 360)
    }
}

/// A rectangle of the flat map. One that crosses the 180th meridian ends to the east of the world.
public struct MapRect: Equatable, Sendable {
    public var x: Double, y: Double, width: Double, height: Double
    public init(_ x: Double, _ y: Double, _ width: Double, _ height: Double) { (self.x, self.y, self.width, self.height) = (x, y, width, height) }

    public static let world = MapRect(0, 0, MapPoint.world, MapPoint.world)
    /// The rectangle that has no place, unlike an empty one.
    public static let null = MapRect(.infinity, .infinity, 0, 0)
    public var isNull: Bool { x.isInfinite || y.isInfinite }
    public var isEmpty: Bool { isNull || width == 0 || height == 0 }
    public var maxX: Double { x + width }
    public var maxY: Double { y + height }
    public var middle: MapPoint { MapPoint(x + width / 2, y + height / 2) }

    /// The rectangle around a region's center that is as high and as wide as the region.
    public init(_ region: Region) {
        let center = MapPoint(region.center), latitude = min(abs(region.center.latitude), MapPoint.greatestLatitude) * .pi / 180
        // Half the height, as an angle of the projection: the latitudes at that distance from the center are a delta apart.
        let half = region.latitudeDelta >= 180 ? .pi : min(asinh(tan(region.latitudeDelta * .pi / 360) / cos(latitude)), .pi)
        let width = region.longitudeDelta / 360 * MapPoint.world, height = half / .pi * MapPoint.world
        self.init(center.x - width / 2, center.y - height / 2, width, height)
    }

    /// The smallest rectangle around points.
    public init(around points: [MapPoint]) {
        guard let first = points.first else { self = .null; return }
        var (left, top, right, bottom) = (first.x, first.y, first.x, first.y)
        for point in points { (left, top, right, bottom) = (min(left, point.x), min(top, point.y), max(right, point.x), max(bottom, point.y)) }
        self.init(left, top, right - left, bottom - top)
    }

    public func union(_ other: MapRect) -> MapRect {
        if isNull { return other }
        if other.isNull { return self }
        let left = min(x, other.x), top = min(y, other.y)
        return MapRect(left, top, max(maxX, other.maxX) - left, max(maxY, other.maxY) - top)
    }

    /// What both cover. Rectangles that only touch have an empty one.
    public func intersection(_ other: MapRect) -> MapRect {
        let left = max(x, other.x), top = max(y, other.y), right = min(maxX, other.maxX), bottom = min(maxY, other.maxY)
        guard !isNull, !other.isNull, right >= left, bottom >= top else { return .null }
        return MapRect(left, top, right - left, bottom - top)
    }
    public func intersects(_ other: MapRect) -> Bool { !intersection(other).isEmpty }

    public func inset(_ dx: Double, _ dy: Double) -> MapRect { isNull ? self : MapRect(x + dx, y + dy, width - 2 * dx, height - 2 * dy) }
    public func offset(_ dx: Double, _ dy: Double) -> MapRect { MapRect(x + dx, y + dy, width, height) }

    /// The edges are inside.
    public func contains(_ point: MapPoint) -> Bool { point.x >= x && point.x <= maxX && point.y >= y && point.y <= maxY }
    /// The null rectangle is in every other one.
    public func contains(_ other: MapRect) -> Bool {
        if other.isNull { return true }
        return !isNull && other.x >= x && other.maxX <= maxX && other.y >= y && other.maxY <= maxY
    }

    public enum Edge: Int, Sendable { case minX, minY, maxX, maxY }
    /// Cuts a slice from an edge, which is no larger than the rectangle.
    public func divided(_ amount: Double, from edge: Edge) -> (slice: MapRect, remainder: MapRect) {
        let isHorizontal = edge == .minX || edge == .maxX
        let amount = min(max(amount, 0), isHorizontal ? width : height)
        let first = isHorizontal ? MapRect(x, y, edge == .minX ? amount : width - amount, height) : MapRect(x, y, width, edge == .minY ? amount : height - amount)
        let second = isHorizontal ? MapRect(first.maxX, y, width - first.width, height) : MapRect(x, first.maxY, width, height - first.height)
        return edge == .minX || edge == .minY ? (first, second) : (second, first)
    }

    /// Whether it is on both sides of an end of the world.
    public var spans180thMeridian: Bool { !isNull && ((x < 0 && maxX > 0) || (x < MapPoint.world && maxX > MapPoint.world)) }

    /// The part beyond the end of the world, moved to where it is on the map.
    public var remainder: MapRect {
        if isNull { return .null }
        if x < 0 { return MapRect(x + MapPoint.world, y, min(width, -x), height) }
        // QUIRK: a rectangle that is wholly to the east of the world begins at 0, not where it begins beyond the end. Observed on macOS
        // 27.0; pinned by the private tests ("remainders").
        return maxX > MapPoint.world ? MapRect(0, y, maxX - MapPoint.world, height) : .null
    }
}

/// How wide roads are.
public enum Roads {
    /// Points on the screen for each level of zoom, from the whole world.
    // QUIRK: these widths are documented nowhere. Observed on macOS 27.0 for each power of two, and pinned by the private tests ("roads").
    private static let widths: [Double] = [2, 2, 2, 2, 2, 2, 2, 3, 3, 3, 4, 4, 6, 6, 7, 9, 11, 12, 15, 16, 21]

    /// The width in the points of the map, at a number of screen points for each of them.
    public static func width(zoomScale: Double) -> Double {
        guard zoomScale > 0, zoomScale.isFinite else { return 0 }
        let level = Int(min(max(20 + log2(zoomScale), 0), 20).rounded(.down))
        return widths[level] / zoomScale
    }
}

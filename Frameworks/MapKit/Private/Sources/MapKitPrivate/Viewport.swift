#if canImport(Darwin)
import Darwin
#else
import Glibc
#endif

/// Space to leave at the edges of a view.
public struct Padding: Equatable, Sendable {
    public var top, left, bottom, right: Double
    public init(top: Double = 0, left: Double = 0, bottom: Double = 0, right: Double = 0) { (self.top, self.left, self.bottom, self.right) = (top, left, bottom, right) }
}

/// The part of the map that a view shows, with north at the top.
public struct Viewport: Equatable, Sendable {
    /// The size of the view in its points.
    public private(set) var width = 0.0, height = 0.0
    /// What is in the middle of the view.
    public private(set) var center: MapPoint
    /// Points of the map for each of the view's.
    public private(set) var scale: Double
    /// What to show once the view has a size.
    private var waiting: MapRect?

    /// The distances that the camera stays between, and the rectangle that the center stays in.
    public var distances: ClosedRange<Double>? { didSet { settle() } }
    public var boundary: MapRect? { didSet { settle() } }

    /// Where a new map is: North America.
    public static let start = Region(center: Coordinate(34.597234, -100.562017), latitudeDelta: 50, longitudeDelta: 50)
    /// The field of view of the camera from the top to the bottom, in radians.
    private static let field = Double.pi / 6

    public init(width: Double, height: Double) {
        waiting = MapRect(Self.start)
        center = waiting!.middle
        scale = 1
        resize(width, height)
    }

    private var hasSize: Bool { width >= 1 && height >= 1 }

    /// Changes the size of the view, which keeps its center and its scale.
    public mutating func resize(_ width: Double, _ height: Double) {
        (self.width, self.height) = (width, height)
        guard hasSize else { return }
        if let waiting { show(waiting) } else { settle() }
    }

    public var visibleRect: MapRect { waiting ?? MapRect(center.x - width * scale / 2, center.y - height * scale / 2, width * scale, height * scale) }
    public var region: Region { waiting.map { Region($0) } ?? Region(visibleRect) }

    /// The smallest rectangle of the view's shape that shows another one, inside the padding.
    public func fitting(_ rect: MapRect, padding: Padding = Padding()) -> MapRect {
        let innerWidth = width - padding.left - padding.right, innerHeight = height - padding.top - padding.bottom
        guard hasSize, innerWidth >= 1, innerHeight >= 1, !rect.isNull else { return rect }
        let scale = min(max(rect.width / innerWidth, rect.height / innerHeight, Self.scales(for: width).lowerBound), Self.scales(for: width).upperBound)
        let middle = rect.middle
        return MapRect(middle.x - (padding.left + innerWidth / 2) * scale, middle.y - (padding.top + innerHeight / 2) * scale, width * scale, height * scale)
    }

    public mutating func show(_ rect: MapRect, padding: Padding = Padding()) {
        guard hasSize else { waiting = rect; return }
        waiting = nil
        let rect = fitting(rect, padding: padding)
        (center, scale) = (rect.middle, rect.width / width)
        settle()
    }
    public mutating func show(_ region: Region) { show(MapRect(region)) }

    /// Moves the center, and keeps the camera as far away.
    public mutating func move(to coordinate: Coordinate) {
        let point = MapPoint(coordinate)
        if let rect = waiting { waiting = rect.offset(point.x - rect.middle.x, point.y - rect.middle.y) }
        let distance = cameraDistance
        center = point
        if hasSize, waiting == nil { scale *= distance / cameraDistance }
        settle()
    }

    /// Two screen points to a point of the map at the nearest. At the farthest, the world is 1024 points wide, and no more than half of
    /// it is in the view.
    // QUIRK: observed on macOS 27.0 with regions of no size and of the whole world; pinned by the private tests ("limits").
    static func scales(for width: Double) -> ClosedRange<Double> { 0.5...max(min(MapPoint.world / 1024, MapPoint.world / 2 / max(width, 1)), 0.5) }

    private mutating func settle() {
        guard hasSize, waiting == nil else { return }
        if let distances {
            let distance = cameraDistance
            if distance < distances.lowerBound { scale *= distances.lowerBound / distance }
            if distance > distances.upperBound { scale *= distances.upperBound / distance }
        }
        scale = min(max(scale, Self.scales(for: width).lowerBound), Self.scales(for: width).upperBound)
        if let boundary, !boundary.isNull {
            center.x = min(max(center.x, boundary.x), boundary.maxX)
            center.y = min(max(center.y, boundary.y), boundary.maxY)
        }
        // Nothing is shown beyond the ends in the north and the south, and the other way the world goes around.
        let end = MapPoint(Coordinate(MapPoint.greatestLatitude, 0)).y, half = height * scale / 2
        center.y = end + half > MapPoint.world / 2 ? MapPoint.world / 2 : min(max(center.y, end + half), MapPoint.world - end - half)
        center.x -= (center.x / MapPoint.world).rounded(.down) * MapPoint.world
    }

    /// How far the camera is from the ground, in meters.
    public var cameraDistance: Double {
        let rect = visibleRect
        return rect.height * Geodesy.metersPerMapPoint(at: rect.middle.coordinate.latitude) / (2 * tan(Self.field / 2))
    }
    /// Shows what a camera above a place sees.
    public mutating func look(at coordinate: Coordinate, distance: Double) {
        let high = distance * 2 * tan(Self.field / 2) / Geodesy.metersPerMapPoint(at: coordinate.latitude), middle = MapPoint(coordinate)
        let wide = hasSize ? high * width / height : high
        show(MapRect(middle.x - wide / 2, middle.y - high / 2, wide, high))
    }

    /// Where a point of the map is in the view, whose zero is in its top left. The nearest one is taken where the world repeats.
    public func position(of point: MapPoint) -> (x: Double, y: Double) {
        let rect = visibleRect
        guard hasSize, waiting == nil else { return (0, 0) }
        let x = point.x + ((rect.middle.x - point.x) / MapPoint.world).rounded() * MapPoint.world
        return ((x - rect.x) / scale, (point.y - rect.y) / scale)
    }
    public func point(at x: Double, _ y: Double) -> MapPoint {
        let rect = visibleRect
        return hasSize ? MapPoint(rect.x + x * scale, rect.y + y * scale) : rect.middle
    }

    /// Moves the map so that what was at one place in the view is at another, and makes it larger by a factor.
    public mutating func drag(fromX: Double, _ fromY: Double, toX: Double, _ toY: Double, zoom: Double = 1) {
        guard hasSize, waiting == nil, zoom > 0 else { return }
        let held = point(at: fromX, fromY)
        scale = min(max(scale / zoom, Self.scales(for: width).lowerBound), Self.scales(for: width).upperBound)
        center = MapPoint(held.x + (width / 2 - toX) * scale, held.y + (height / 2 - toY) * scale)
        settle()
    }

    /// The part of the map to show for some places, with room around them.
    public static func rect(showing coordinates: [Coordinate]) -> MapRect {
        let rect = PointList(coordinates: coordinates.filter(\.isValid)).bounds
        guard !rect.isNull else { return rect }
        let least = 300 / Geodesy.metersPerMapPoint(at: rect.middle.coordinate.latitude)
        return rect.inset(-max(rect.width * 0.1, (least - rect.width) / 2, 0), -max(rect.height * 0.1, (least - rect.height) / 2, 0))
    }
}

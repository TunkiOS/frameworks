/// The points of a line or an outline.
public struct PointList: Equatable, Sendable {
    public var points: [MapPoint]
    public init(points: [MapPoint]) { self.points = points }

    /// The points for coordinates. Each one is on the side of the world that is nearer to the one before it, so that lines cross the
    /// 180th meridian.
    public init(coordinates: [Coordinate]) {
        points = []
        for coordinate in coordinates {
            var point = MapPoint(coordinate)
            if let last = points.last, coordinate.isValid { point.x += ((last.x - point.x) / MapPoint.world).rounded() * MapPoint.world }
            points.append(point)
        }
    }

    public var bounds: MapRect { MapRect(around: points) }

    /// How far along the line each point is, from 0 to 1. A line without a length has none.
    public var locations: [Double] {
        var lengths: [Double] = [], total = 0.0
        for (index, point) in points.enumerated() {
            if index > 0 { total += ((point.x - points[index - 1].x) * (point.x - points[index - 1].x) + (point.y - points[index - 1].y) * (point.y - points[index - 1].y)).squareRoot() }
            lengths.append(total)
        }
        return lengths.map { $0 / total }
    }
}

/// The circle around a place.
public enum Circles {
    /// The square around a circle.
    public static func bounds(center: Coordinate, radius: Double) -> MapRect {
        let points = radius / Geodesy.metersPerMapPoint(at: center.latitude), middle = MapPoint(center)
        return MapRect(middle.x - points, middle.y - points, 2 * points, 2 * points)
    }
    /// The radius of the circle that touches the farther edges of a rectangle.
    public static func radius(in rect: MapRect) -> Double { max(rect.width, rect.height) / 2 * Geodesy.metersPerMapPoint(at: rect.middle.coordinate.latitude) }
}

/// Which of a set of options a filter lets through.
public struct OptionFilter: Equatable, Sendable {
    public var inclusions: UInt, exclusions: UInt
    public init(inclusions: UInt, exclusions: UInt) { (self.inclusions, self.exclusions) = (inclusions, exclusions) }
    public static func including(_ options: UInt) -> OptionFilter { options == 0 ? OptionFilter(inclusions: 0, exclusions: .max) : OptionFilter(inclusions: options, exclusions: 0) }
    public static func excluding(_ options: UInt) -> OptionFilter { OptionFilter(inclusions: 0, exclusions: options) }

    /// Whether all the options get through. With exclusions, one that isn't excluded is enough.
    // QUIRK: observed on macOS 27.0 with some excluded and some other options asked for together; pinned by the private tests ("options").
    public func includes(_ options: UInt) -> Bool { inclusions != 0 ? inclusions & options == options : options != 0 && exclusions & options != options }
}

/// Where a device was, how it moved and how far to trust each value.
public struct Position: Equatable, Sendable {
    public var coordinate: Coordinate
    /// Meters above sea level.
    public var altitude = 0.0
    /// Meters above the WGS 84 ellipsoid.
    public var ellipsoidalAltitude = 0.0
    /// The radius of uncertainty in meters; negative when the coordinate is not valid.
    public var horizontalAccuracy = 0.0
    /// Meters; negative when the altitude is not valid.
    public var verticalAccuracy = -1.0
    /// Degrees clockwise from north; negative when not known.
    public var course = -1.0
    public var courseAccuracy = -1.0
    /// Meters per second; negative when not known.
    public var speed = -1.0
    public var speedAccuracy = -1.0
    /// The floor of the building, from 0 at the ground; nil when not known.
    public var floor: Int?
    public var isSimulated = false
    public var isFromAccessory = false

    public init(coordinate: Coordinate) { self.coordinate = coordinate }

    /// The coordinate, accuracy, speed and course as text, with a time written by the caller.
    public func description(time: String) -> String {
        func signed(_ degrees: Double) -> String { (degrees < 0 ? "" : "+") + fixed(degrees, places: 8) }
        return "<\(signed(coordinate.latitude)),\(signed(coordinate.longitude))> +/- "
            + "\(fixed(horizontalAccuracy, places: 2))m (speed \(fixed(speed, places: 2)) mps / "
            + "course \(fixed(course, places: 2))) @ \(time)"
    }
}

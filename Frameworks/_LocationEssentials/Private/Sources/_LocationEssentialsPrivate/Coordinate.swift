/// A place on the Earth's surface, in degrees.
public struct Coordinate: Equatable, Sendable {
    /// Degrees north of the equator.
    public var latitude: Double
    /// Degrees east of the prime meridian.
    public var longitude: Double

    public init(latitude: Double, longitude: Double) {
        self.latitude = latitude
        self.longitude = longitude
    }

    /// Whether the latitude is from -90 to 90 degrees and the longitude from -180 to 180.
    public var isValid: Bool { abs(latitude) <= 90 && abs(longitude) <= 180 }
}

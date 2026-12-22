import _LocationEssentialsPrivate

extension Coordinate {
    init(_ coordinate: CLLocationCoordinate2D) { self.init(latitude: coordinate.latitude, longitude: coordinate.longitude) }
}

@c @implementation
public func CLLocationCoordinate2DIsValid(_ coord: CLLocationCoordinate2D) -> Bool { Coordinate(coord).isValid }

@c @implementation
public func CLLocationCoordinate2DMake(_ latitude: CLLocationDegrees, _ longitude: CLLocationDegrees) -> CLLocationCoordinate2D {
    CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
}

import _LocationEssentialsPrivate
import Foundation

/// Holds a location's values: a class laid out for its interface can't hold another module's.
final class LocationContents {
    let position: Position
    let timestamp: Date

    init(_ position: Position, timestamp: Date) {
        self.position = position
        self.timestamp = timestamp
    }
}

@objc @implementation
extension CLLocation {
    @nonobjc private final var contents: LocationContents

    /// The place at 0, 0 now.
    public override init() {
        contents = LocationContents(Position(coordinate: Coordinate(latitude: 0, longitude: 0)), timestamp: Date())
        super.init()
    }

    @objc(initWithLatitude:longitude:)
    public convenience init(latitude: CLLocationDegrees, longitude: CLLocationDegrees) {
        self.init()
        contents = LocationContents(Position(coordinate: Coordinate(latitude: latitude, longitude: longitude)), timestamp: Date())
    }

    @objc(initWithCoordinate:altitude:horizontalAccuracy:verticalAccuracy:timestamp:)
    public convenience init(coordinate: CLLocationCoordinate2D, altitude: CLLocationDistance, horizontalAccuracy hAccuracy: CLLocationAccuracy,
                            verticalAccuracy vAccuracy: CLLocationAccuracy, timestamp: Date) {
        self.init(coordinate: coordinate, altitude: altitude, horizontalAccuracy: hAccuracy, verticalAccuracy: vAccuracy,
                  course: -1, speed: -1, timestamp: timestamp)
    }

    @objc(initWithCoordinate:altitude:horizontalAccuracy:verticalAccuracy:course:speed:timestamp:)
    public convenience init(coordinate: CLLocationCoordinate2D, altitude: CLLocationDistance, horizontalAccuracy hAccuracy: CLLocationAccuracy,
                            verticalAccuracy vAccuracy: CLLocationAccuracy, course: CLLocationDirection, speed: CLLocationSpeed, timestamp: Date) {
        self.init(coordinate: coordinate, altitude: altitude, horizontalAccuracy: hAccuracy, verticalAccuracy: vAccuracy,
                  course: course, courseAccuracy: -1, speed: speed, speedAccuracy: -1, timestamp: timestamp)
    }

    @objc(initWithCoordinate:altitude:horizontalAccuracy:verticalAccuracy:course:courseAccuracy:speed:speedAccuracy:timestamp:)
    public convenience init(coordinate: CLLocationCoordinate2D, altitude: CLLocationDistance, horizontalAccuracy hAccuracy: CLLocationAccuracy,
                            verticalAccuracy vAccuracy: CLLocationAccuracy, course: CLLocationDirection, courseAccuracy: CLLocationDirectionAccuracy,
                            speed: CLLocationSpeed, speedAccuracy: CLLocationSpeedAccuracy, timestamp: Date) {
        self.init(coordinate: coordinate, altitude: altitude, horizontalAccuracy: hAccuracy, verticalAccuracy: vAccuracy,
                  course: course, courseAccuracy: courseAccuracy, speed: speed, speedAccuracy: speedAccuracy, timestamp: timestamp,
                  sourceInfo: CLLocationSourceInformation())
    }

    @objc(initWithCoordinate:altitude:horizontalAccuracy:verticalAccuracy:course:courseAccuracy:speed:speedAccuracy:timestamp:sourceInfo:)
    public convenience init(coordinate: CLLocationCoordinate2D, altitude: CLLocationDistance, horizontalAccuracy hAccuracy: CLLocationAccuracy,
                            verticalAccuracy vAccuracy: CLLocationAccuracy, course: CLLocationDirection, courseAccuracy: CLLocationDirectionAccuracy,
                            speed: CLLocationSpeed, speedAccuracy: CLLocationSpeedAccuracy, timestamp: Date, sourceInfo: CLLocationSourceInformation) {
        var position = Position(coordinate: Coordinate(coordinate))
        position.altitude = altitude
        (position.horizontalAccuracy, position.verticalAccuracy) = (hAccuracy, vAccuracy)
        (position.course, position.courseAccuracy) = (course, courseAccuracy)
        (position.speed, position.speedAccuracy) = (speed, speedAccuracy)
        (position.isSimulated, position.isFromAccessory) = (sourceInfo.isSimulatedBySoftware, sourceInfo.isProducedByAccessory)
        self.init()
        contents = LocationContents(position, timestamp: timestamp)
    }

    var coordinate: CLLocationCoordinate2D {
        let coordinate = contents.position.coordinate
        return CLLocationCoordinate2D(latitude: coordinate.latitude, longitude: coordinate.longitude)
    }

    var altitude: CLLocationDistance { contents.position.altitude }
    var ellipsoidalAltitude: CLLocationDistance { contents.position.ellipsoidalAltitude }
    var horizontalAccuracy: CLLocationAccuracy { contents.position.horizontalAccuracy }
    var verticalAccuracy: CLLocationAccuracy { contents.position.verticalAccuracy }
    var course: CLLocationDirection { contents.position.course }
    var courseAccuracy: CLLocationDirectionAccuracy { contents.position.courseAccuracy }
    var speed: CLLocationSpeed { contents.position.speed }
    var speedAccuracy: CLLocationSpeedAccuracy { contents.position.speedAccuracy }
    var timestamp: Date { contents.timestamp }
    var floor: CLFloor? { contents.position.floor.map { CLFloor.numbered($0) } }

    /// Where the location came from; one that says neither when nothing was given.
    var sourceInformation: CLLocationSourceInformation? {
        CLLocationSourceInformation(softwareSimulationState: contents.position.isSimulated,
                                    andExternalAccessoryState: contents.position.isFromAccessory)
    }

    @objc(distanceFromLocation:) func distance(from location: CLLocation) -> CLLocationDistance {
        contents.position.coordinate.distance(to: location.contents.position.coordinate)
    }

    // MARK: Copies and archives

    @objc(copyWithZone:) public func copy(with zone: NSZone? = nil) -> Any {
        let copy = CLLocation()
        copy.contents = contents
        return copy
    }

    public class var supportsSecureCoding: Bool { true }

    @objc(encodeWithCoder:) public func encode(with coder: NSCoder) {
        let position = contents.position
        coder.encode(position.coordinate.latitude, forKey: Key.latitude)
        coder.encode(position.coordinate.longitude, forKey: Key.longitude)
        coder.encode(position.altitude, forKey: Key.altitude)
        coder.encode(position.ellipsoidalAltitude, forKey: Key.ellipsoidalAltitude)
        coder.encode(position.horizontalAccuracy, forKey: Key.horizontalAccuracy)
        coder.encode(position.verticalAccuracy, forKey: Key.verticalAccuracy)
        coder.encode(position.course, forKey: Key.course)
        coder.encode(position.courseAccuracy, forKey: Key.courseAccuracy)
        coder.encode(position.speed, forKey: Key.speed)
        coder.encode(position.speedAccuracy, forKey: Key.speedAccuracy)
        coder.encode(contents.timestamp.timeIntervalSinceReferenceDate, forKey: Key.timestamp)
        coder.encode(position.floor ?? Key.noFloor, forKey: Key.floor)
        coder.encode(sourceInformation, forKey: Key.source)
    }

    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        var position = Position(coordinate: Coordinate(latitude: coder.decodeDouble(forKey: Key.latitude),
                                                       longitude: coder.decodeDouble(forKey: Key.longitude)))
        position.altitude = coder.decodeDouble(forKey: Key.altitude)
        position.ellipsoidalAltitude = coder.decodeDouble(forKey: Key.ellipsoidalAltitude)
        position.horizontalAccuracy = coder.decodeDouble(forKey: Key.horizontalAccuracy)
        position.verticalAccuracy = coder.decodeDouble(forKey: Key.verticalAccuracy)
        position.course = coder.decodeDouble(forKey: Key.course)
        position.courseAccuracy = coder.decodeDouble(forKey: Key.courseAccuracy)
        position.speed = coder.decodeDouble(forKey: Key.speed)
        position.speedAccuracy = coder.decodeDouble(forKey: Key.speedAccuracy)
        if coder.containsValue(forKey: Key.floor) {
            let floor = coder.decodeInteger(forKey: Key.floor)
            position.floor = floor == Key.noFloor ? nil : floor
        }
        if let source = coder.decodeObject(of: CLLocationSourceInformation.self, forKey: Key.source) {
            (position.isSimulated, position.isFromAccessory) = (source.isSimulatedBySoftware, source.isProducedByAccessory)
        }
        contents = LocationContents(position, timestamp: Date(timeIntervalSinceReferenceDate: coder.decodeDouble(forKey: Key.timestamp)))
        super.init()
    }

    public override var description: String {
        contents.position.description(time: DateFormatter.localizedString(from: contents.timestamp, dateStyle: .short, timeStyle: .full))
    }
}

/// The names a location's values have in an archive, as the system's library writes them.
private enum Key {
    static let latitude = "kCLLocationCodingKeyCoordinateLatitude"
    static let longitude = "kCLLocationCodingKeyCoordinateLongitude"
    static let altitude = "kCLLocationCodingKeyAltitude"
    static let ellipsoidalAltitude = "kCLLocationCodingKeyEllipsoidalAltitude"
    static let horizontalAccuracy = "kCLLocationCodingKeyHorizontalAccuracy"
    static let verticalAccuracy = "kCLLocationCodingKeyVerticalAccuracy"
    static let course = "kCLLocationCodingKeyCourse"
    static let courseAccuracy = "kCLLocationCodingKeyCourseAccuracy"
    static let speed = "kCLLocationCodingKeySpeed"
    static let speedAccuracy = "kCLLocationCodingKeySpeedAccuracy"
    static let timestamp = "kCLLocationCodingKeyTimestamp"
    static let floor = "kCLLocationCodingKeyFloor"
    static let source = "kCLLocationCodingKeySimulationParams"
    /// The floor of a location that has none.
    static let noFloor = Int(Int32.max)
}

import CoreLocationPrivate
import Foundation

/// What a region is: its name, and a circle or a beacon.
final class RegionDetails {
    var identifier = ""
    var center = CLLocationCoordinate2D(latitude: 0, longitude: 0)
    var radius = 0.0
    var beacon: BeaconIdentity?
    var notifyOnEntry = true
    var notifyOnExit = true
    var notifyEntryStateOnDisplay = false

    init() {}

    init(_ other: RegionDetails) {
        (identifier, center, radius, beacon) = (other.identifier, other.center, other.radius, other.beacon)
        (notifyOnEntry, notifyOnExit, notifyEntryStateOnDisplay) = (other.notifyOnEntry, other.notifyOnExit, other.notifyEntryStateOnDisplay)
    }

    func contains(_ coordinate: CLLocationCoordinate2D) -> Bool {
        beacon == nil && Shared.distance(center, coordinate) <= radius
    }

    var place: MonitoredPlace { beacon == nil ? .circle(latitude: center.latitude, longitude: center.longitude, radius: radius) : .beacon }

    func encode(with coder: NSCoder) {
        coder.encode(identifier as NSString, forKey: Key.identifier)
        coder.encode(notifyOnEntry, forKey: Key.notifyOnEntry)
        coder.encode(notifyOnExit, forKey: Key.notifyOnExit)
        if let beacon {
            coder.encode(NSUUID(uuidString: beacon.uuid), forKey: Key.uuid)
            coder.encode(beacon.major.map { NSNumber(value: $0) }, forKey: Key.major)
            coder.encode(beacon.minor.map { NSNumber(value: $0) }, forKey: Key.minor)
            coder.encode(notifyEntryStateOnDisplay, forKey: Key.notifyEntryStateOnDisplay)
        } else {
            coder.encode(1, forKey: Key.type)
            coder.encode(center.latitude, forKey: Key.latitude)
            coder.encode(center.longitude, forKey: Key.longitude)
            coder.encode(radius, forKey: Key.radius)
        }
    }

    init(coder: NSCoder) {
        identifier = coder.decodeObject(of: NSString.self, forKey: Key.identifier) as String? ?? ""
        notifyOnEntry = coder.decodeBool(forKey: Key.notifyOnEntry)
        notifyOnExit = coder.decodeBool(forKey: Key.notifyOnExit)
        if let uuid = coder.decodeObject(of: NSUUID.self, forKey: Key.uuid) {
            beacon = BeaconIdentity(uuid: uuid.uuidString, major: coder.decodeObject(of: NSNumber.self, forKey: Key.major)?.uint16Value,
                                    minor: coder.decodeObject(of: NSNumber.self, forKey: Key.minor)?.uint16Value)
            notifyEntryStateOnDisplay = coder.decodeBool(forKey: Key.notifyEntryStateOnDisplay)
        }
        center = CLLocationCoordinate2D(latitude: coder.decodeDouble(forKey: Key.latitude), longitude: coder.decodeDouble(forKey: Key.longitude))
        radius = coder.decodeDouble(forKey: Key.radius)
    }

    /// The names a region's values have in an archive, as the system's library writes them.
    private enum Key {
        static let type = "kCLRegionCodingKeyRegionType"
        static let identifier = "kCLRegionCodingKeyIdentifier"
        static let notifyOnEntry = "kCLRegionCodingKeyNotifyOnEntry"
        static let notifyOnExit = "kCLRegionCodingKeyNotifyOnExit"
        static let latitude = "kCLCircularRegionCodingKeyCenterLatitude"
        static let longitude = "kCLCircularRegionCodingKeyCenterLongitude"
        static let radius = "kCLCircularRegionCodingKeyRadius"
        static let uuid = "kCLBeaconRegionCodingKeyProximityUUID"
        static let major = "kCLBeaconRegionCodingKeyMajor"
        static let minor = "kCLBeaconRegionCodingKeyMinor"
        static let notifyEntryStateOnDisplay = "kCLBeaconRegionNotifyEntryStateOnDisplay"
    }
}

@objc @implementation
extension CLRegion {
    @nonobjc final var details: RegionDetails

    public override init() {
        details = RegionDetails()
        super.init()
    }

    var identifier: String { details.identifier }

    var notifyOnEntry: Bool {
        get { details.notifyOnEntry }
        set { details.notifyOnEntry = newValue }
    }

    var notifyOnExit: Bool {
        get { details.notifyOnExit }
        set { details.notifyOnExit = newValue }
    }

    @objc(copyWithZone:) public func copy(with zone: NSZone? = nil) -> Any {
        let copy = make(type(of: self))
        copy.details = RegionDetails(details)
        return copy
    }

    open class var supportsSecureCoding: Bool { true }

    @objc(encodeWithCoder:) public func encode(with coder: NSCoder) { details.encode(with: coder) }

    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        details = RegionDetails(coder: coder)
        super.init()
    }

    /// Regions are equal when their identifiers are, whatever they contain.
    public override func isEqual(_ object: Any?) -> Bool { (object as? CLRegion)?.details.identifier == details.identifier }
    public override var hash: Int { (details.identifier as NSString).hash }

    public override var description: String {
        if let beacon = details.beacon { return "CLBeaconRegion (identifier:'\(identifier)', \(beacon.description))" }
        let center = details.center
        return String(format: "CLCircularRegion (identifier:'%@', center:<%+.8f,%+.8f>, radius:%.2fm)", identifier, center.latitude,
                      center.longitude, details.radius)
    }
}

@objc @implementation
extension CLCircularRegion {
    public override init() { super.init() }

    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }

    @objc(initWithCenter:radius:identifier:)
    public convenience init(center: CLLocationCoordinate2D, radius: CLLocationDistance, identifier: String) {
        self.init()
        (details.center, details.radius, details.identifier) = (center, radius, identifier)
    }

    open override class var supportsSecureCoding: Bool { true }
}

// What CLRegionCircles.m reads: the circle's members have names that Swift can't see on every platform.

@_cdecl("CLRegionDetailsCenter")
func center(of region: CLRegion) -> CLLocationCoordinate2D { region.details.center }

@_cdecl("CLRegionDetailsRadius")
func radius(of region: CLRegion) -> Double { region.details.radius }

@_cdecl("CLRegionDetailsContain")
func region(_ region: CLRegion, contains coordinate: CLLocationCoordinate2D) -> Bool { region.details.contains(coordinate) }

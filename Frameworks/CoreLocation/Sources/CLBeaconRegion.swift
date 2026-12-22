import CoreLocationPrivate
import Foundation

@objc @implementation
extension CLBeaconRegion {
    public override init() { super.init() }

    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }

    @nonobjc private convenience init(_ beacon: BeaconIdentity, _ identifier: String) {
        self.init()
        (details.beacon, details.identifier) = (beacon, identifier)
    }

    @objc(initWithUUID:identifier:)
    public convenience init(uuid: UUID, identifier: String) { self.init(BeaconIdentity(uuid: uuid.uuidString), identifier) }

    @objc(initWithUUID:major:identifier:)
    public convenience init(uuid: UUID, major: CLBeaconMajorValue, identifier: String) {
        self.init(BeaconIdentity(uuid: uuid.uuidString, major: major), identifier)
    }

    @objc(initWithUUID:major:minor:identifier:)
    public convenience init(uuid: UUID, major: CLBeaconMajorValue, minor: CLBeaconMinorValue, identifier: String) {
        self.init(BeaconIdentity(uuid: uuid.uuidString, major: major, minor: minor), identifier)
    }

    @objc(initWithProximityUUID:identifier:)
    public convenience init(proximityUUID: UUID, identifier: String) { self.init(uuid: proximityUUID, identifier: identifier) }

    @objc(initWithProximityUUID:major:identifier:)
    public convenience init(proximityUUID: UUID, major: CLBeaconMajorValue, identifier: String) {
        self.init(uuid: proximityUUID, major: major, identifier: identifier)
    }

    @objc(initWithProximityUUID:major:minor:identifier:)
    public convenience init(proximityUUID: UUID, major: CLBeaconMajorValue, minor: CLBeaconMinorValue, identifier: String) {
        self.init(uuid: proximityUUID, major: major, minor: minor, identifier: identifier)
    }

    @objc(initWithBeaconIdentityConstraint:identifier:)
    public convenience init(beaconIdentityConstraint: CLBeaconIdentityConstraint, identifier: String) {
        self.init(beaconIdentityConstraint.identity, identifier)
    }

    @nonobjc private final var beacon: BeaconIdentity { details.beacon ?? BeaconIdentity(uuid: UUID().uuidString) }

    var beaconIdentityConstraint: CLBeaconIdentityConstraint { CLBeaconIdentityConstraint(beacon) }

    @objc(UUID) var uuid: UUID { UUID(uuidString: beacon.uuid) ?? UUID() }
    var proximityUUID: UUID! { uuid }
    var major: NSNumber? { beacon.major.map { NSNumber(value: $0) } }
    var minor: NSNumber? { beacon.minor.map { NSNumber(value: $0) } }

    var notifyEntryStateOnDisplay: Bool {
        get { details.notifyEntryStateOnDisplay }
        set { details.notifyEntryStateOnDisplay = newValue }
    }

    open override class var supportsSecureCoding: Bool { true }
}

/// A beacon that was found. No platform finds any yet, so these come from archives only.
@objc @implementation
extension CLBeacon {
    @nonobjc private final var identity = BeaconContents()
    @nonobjc private final var time = 0.0
    @nonobjc private final var signal = 0
    @nonobjc private final var distance = -1.0
    @nonobjc private final var nearness = 0

    public override init() { super.init() }

    var timestamp: Date { Date(timeIntervalSinceReferenceDate: time) }
    @objc(UUID) var uuid: UUID { UUID(uuidString: identity.identity.uuid) ?? UUID() }
    var proximityUUID: UUID! { uuid }
    var major: NSNumber { NSNumber(value: identity.identity.major ?? 0) }
    var minor: NSNumber { NSNumber(value: identity.identity.minor ?? 0) }
    var proximity: CLProximity { CLProximity(rawValue: nearness) ?? .unknown }
    var accuracy: CLLocationAccuracy { distance }
    var rssi: Int { signal }

    /// A beacon doesn't change, so it is its own copy.
    @objc(copyWithZone:) public func copy(with zone: NSZone? = nil) -> Any { self }

    public class var supportsSecureCoding: Bool { true }

    @objc(encodeWithCoder:) public func encode(with coder: NSCoder) {
        identity.encode(with: coder)
        coder.encode(time, forKey: "timestamp")
        coder.encode(signal, forKey: "rssi")
        coder.encode(distance, forKey: "accuracy")
        coder.encode(nearness, forKey: "proximity")
    }

    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        identity = BeaconContents(coder: coder)
        time = coder.decodeDouble(forKey: "timestamp")
        signal = coder.decodeInteger(forKey: "rssi")
        distance = coder.decodeDouble(forKey: "accuracy")
        nearness = coder.decodeInteger(forKey: "proximity")
    }
}

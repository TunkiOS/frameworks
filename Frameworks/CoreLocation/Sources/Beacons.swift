import CoreLocationPrivate
import Foundation

/// Holds a beacon's identity: a class laid out for its interface can't hold another module's value.
final class BeaconContents {
    let identity: BeaconIdentity

    init(_ identity: BeaconIdentity = BeaconIdentity(uuid: "")) { self.identity = identity }

    init(coder: NSCoder) {
        identity = BeaconIdentity(uuid: coder.decodeObject(of: NSUUID.self, forKey: Key.uuid)?.uuidString ?? "",
                                  major: coder.decodeObject(of: NSNumber.self, forKey: Key.major)?.uint16Value,
                                  minor: coder.decodeObject(of: NSNumber.self, forKey: Key.minor)?.uint16Value)
    }

    func encode(with coder: NSCoder) {
        coder.encode(NSUUID(uuidString: identity.uuid), forKey: Key.uuid)
        coder.encode(identity.major.map { NSNumber(value: $0) }, forKey: Key.major)
        coder.encode(identity.minor.map { NSNumber(value: $0) }, forKey: Key.minor)
    }

    /// As the system's library writes them.
    private enum Key {
        static let uuid = "kCLBeaconIdentityConstraintUUID"
        static let major = "kCLBeaconIdentityConstraintMajor"
        static let minor = "kCLBeaconIdentityConstraintMinor"
    }
}

extension __CLCondition {
    /// What a monitor follows for the condition.
    var place: MonitoredPlace {
        guard let circle = self as? __CLCircularGeographicCondition else { return .beacon }
        return .circle(latitude: circle.center.latitude, longitude: circle.center.longitude, radius: circle.radius)
    }
}

extension CLBeaconIdentityConstraint {
    convenience init(_ identity: BeaconIdentity) {
        let uuid = UUID(uuidString: identity.uuid) ?? UUID()
        switch (identity.major, identity.minor) {
        case (let major?, let minor?): self.init(uuid: uuid, major: major, minor: minor)
        case (let major?, nil): self.init(uuid: uuid, major: major)
        default: self.init(uuid: uuid)
        }
    }

    var identity: BeaconIdentity { BeaconIdentity(uuid: uuid.uuidString, major: __major?.uint16Value, minor: __minor?.uint16Value) }
}

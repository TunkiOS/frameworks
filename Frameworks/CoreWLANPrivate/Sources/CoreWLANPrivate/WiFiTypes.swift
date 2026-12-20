#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif

/// How a request to the platform ended.
public enum WiFiStatus: Equatable, Sendable {
    /// The request succeeded.
    case success
    /// The request failed for a reason the platform does not give.
    case failure
    /// The platform cannot do this.
    case unsupported
    /// An argument was not valid.
    case invalid
    /// There was not enough memory.
    case noMemory
    /// What was asked for is not there, or not ready.
    case unavailable
}

/// The frequency band the platform reports for a network.
public enum WiFiBand: Int, Sendable {
    /// The band is not known.
    case unknown = 0
    /// 2.4 GHz.
    case band2GHz = 1
    /// 5 GHz.
    case band5GHz = 2
    /// 6 GHz.
    case band6GHz = 3

    /// The band a platform number names; unknown for any other.
    public init(platform number: Int) { self = WiFiBand(rawValue: number) ?? .unknown }
}

/// The security level the platform reports for a network.
public enum WiFiSecurityLevel: Int, Sendable {
    /// An open network.
    case open = 0
    /// WEP.
    case wep = 1
    /// WPA with a shared passphrase.
    case wpaPersonal = 2
    /// WPA2 with a shared passphrase.
    case wpa2Personal = 3
    /// WPA3 with a shared passphrase.
    case wpa3Personal = 4
    /// 802.1X.
    case enterprise = 5
    /// A level this module does not know.
    case unknown = -1

    /// The level a platform number names; unknown for any other.
    public init(platform number: Int) { self = WiFiSecurityLevel(rawValue: number) ?? .unknown }

    /// Whether joining needs a passphrase.
    public var needsPassphrase: Bool { self != .open }
}

/// What the platform reported about one network.
public struct ScanRecord: Equatable, Sendable {
    /// The network's name; empty for a hidden network.
    public var ssid: String
    /// The access point's address, as colon-separated hex.
    public var bssid: String
    /// The signal strength in dBm.
    public var rssi: Int
    /// The channel number; 0 when not known.
    public var channel: Int
    /// The band.
    public var band: WiFiBand
    /// The security level.
    public var security: WiFiSecurityLevel

    /// Makes a record.
    public init(ssid: String, bssid: String, rssi: Int, channel: Int, band: WiFiBand, security: WiFiSecurityLevel) {
        self.ssid = ssid; self.bssid = bssid; self.rssi = rssi; self.channel = channel; self.band = band; self.security = security
    }

    /// A record with nothing in it.
    public static let empty = ScanRecord(ssid: "", bssid: "", rssi: 0, channel: 0, band: .unknown, security: .open)
}

/// A copy of what an interface shows, taken to find out which part of it changed.
public struct LinkSnapshot: Equatable, Sendable {
    /// Whether the interface is powered.
    public var power = false
    /// The network name, when joined.
    public var ssid: String?
    /// The access point address, when joined.
    public var bssid: String?
    /// The signal strength.
    public var rssi = 0

    /// Makes a snapshot of an interface that is off and joined to nothing.
    public init() {}

    /// Makes a snapshot.
    public init(power: Bool, ssid: String?, bssid: String?, rssi: Int) {
        self.power = power; self.ssid = ssid; self.bssid = bssid; self.rssi = rssi
    }
}

/// Something that happened to an interface, worked out by comparing snapshots.
public enum LinkEvent: Equatable, Sendable {
    /// The power changed.
    case power
    /// The network name changed.
    case ssid
    /// The access point changed.
    case bssid
    /// The link came up, went down or moved.
    case link
    /// The signal strength changed, to this.
    case linkQuality(rssi: Int)
    /// A scan finished and the cache has new results.
    case scanCache

    /// The events that took one snapshot to the next.
    public static func events(from before: LinkSnapshot, to now: LinkSnapshot) -> [LinkEvent] {
        var events: [LinkEvent] = []
        if now.power != before.power { events.append(.power) }
        if now.ssid != before.ssid { events.append(.ssid) }
        if now.bssid != before.bssid { events.append(.bssid) }
        if (now.ssid == nil) != (before.ssid == nil) || now.bssid != before.bssid { events.append(.link) }
        if now.ssid != nil && now.rssi != before.rssi { events.append(.linkQuality(rssi: now.rssi)) }
        return events
    }
}

/// What hears about interface events. Called on the service's queue.
public protocol LinkObserver: AnyObject {
    /// An interface produced events.
    func interface(_ name: String, produced events: [LinkEvent])
}

/// A reference that does not keep its target alive.
final class WeakBox<T: AnyObject> {
    weak var value: T?
    init(_ value: T) { self.value = value }
}

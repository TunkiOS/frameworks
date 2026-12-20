/// The security a network asks for. The raw values are those of `CWSecurity`.
public enum NetworkSecurity: Int, Sendable {
    /// An open network.
    case none = 0
    /// WEP.
    case wep = 1
    /// WPA with a shared passphrase.
    case wpaPersonal = 2
    /// WPA and WPA2 with a shared passphrase.
    case wpaPersonalMixed = 3
    /// WPA2 with a shared passphrase.
    case wpa2Personal = 4
    /// A personal network of a kind not otherwise named.
    case personal = 5
    /// WEP with 802.1X keys.
    case dynamicWEP = 6
    /// WPA with 802.1X.
    case wpaEnterprise = 7
    /// WPA and WPA2 with 802.1X.
    case wpaEnterpriseMixed = 8
    /// WPA2 with 802.1X.
    case wpa2Enterprise = 9
    /// An enterprise network of a kind not otherwise named.
    case enterprise = 10
    /// WPA3 with a shared passphrase.
    case wpa3Personal = 11
    /// WPA3 with 802.1X.
    case wpa3Enterprise = 12
    /// WPA3 and WPA2 personal together.
    case wpa3Transition = 13
    /// Opportunistic wireless encryption.
    case owe = 14
    /// OWE alongside an open network.
    case oweTransition = 15
    /// The security could not be determined.
    case unknown = 0x7fff_ffff_ffff_ffff

    /// The security a platform level maps to.
    public init(level: WiFiSecurityLevel) {
        switch level {
        case .open: self = .none
        case .wep: self = .wep
        case .wpaPersonal: self = .wpaPersonal
        case .wpa2Personal: self = .wpa2Personal
        case .wpa3Personal: self = .wpa3Personal
        case .enterprise: self = .enterprise
        case .unknown: self = .unknown
        }
    }

    /// The number the first generation's `kCWSecurityMode` constants give this security.
    public var legacyMode: Int {
        switch self {
        case .none: return 0
        case .wep: return 1
        case .dynamicWEP: return 4
        case .wpaPersonal, .wpaPersonalMixed: return 2
        case .wpaEnterprise, .wpaEnterpriseMixed: return 5
        case .wpa2Enterprise, .enterprise, .wpa3Enterprise: return 6
        default: return 3
        }
    }

    /// Whether a network of this security answers to a question about `other`: the same, or a general name for it.
    public func supports(_ other: NetworkSecurity) -> Bool {
        if self == other { return true }
        switch (self, other) {
        case (.wpa2Personal, .personal), (.wpaPersonal, .personal), (.wpa3Personal, .personal),
             (.enterprise, .wpa2Enterprise): return true
        default: return false
        }
    }
}

/// The physical layer standard of a link or network. The raw values are those of `CWPHYMode`.
public enum PHYMode: Int, Sendable {
    /// None is in use.
    case none = 0
    /// 802.11a.
    case mode11a = 1
    /// 802.11b.
    case mode11b = 2
    /// 802.11g.
    case mode11g = 3
    /// 802.11n.
    case mode11n = 4
    /// 802.11ac.
    case mode11ac = 5
    /// 802.11ax.
    case mode11ax = 6
    /// 802.11be.
    case mode11be = 7

    /// The mode a link on a band is taken to use: the platform reports only the band.
    public init(band: WiFiBand) {
        switch band {
        case .band2GHz: self = .mode11g
        case .band5GHz: self = .mode11a
        case .band6GHz: self = .mode11ax
        case .unknown: self = .mode11n
        }
    }

    /// Whether a network on a band can use this mode.
    public func isPossible(on band: WiFiBand) -> Bool {
        switch band {
        case .band2GHz: return [.mode11b, .mode11g, .mode11n, .mode11ax].contains(self)
        case .band5GHz: return [.mode11a, .mode11n, .mode11ac, .mode11ax].contains(self)
        case .band6GHz: return [.mode11ax, .mode11be].contains(self)
        case .unknown: return false
        }
    }

    /// The number the first generation's `kCWPHYMode` constants give the mode of a link on a band: 0 for a, 1 for b, 2 for g, 3 for n.
    public static func legacyNumber(band: WiFiBand) -> Int {
        switch band {
        case .band2GHz: return 2
        case .band5GHz: return 0
        default: return 3
        }
    }
}

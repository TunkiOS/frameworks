import Foundation
import CTKP

// Channels and the networks a scan finds. A network is an immutable value
// made from what the platform reported.

@objc @implementation
extension CWChannel {
    public override init() { super.init() }

    fileprivate var number = 0
    fileprivate var widthValue = 0
    fileprivate var bandValue = 0

    var channelNumber: Int { number }
    var channelWidth: CWChannelWidth { CWChannelWidth(rawValue: widthValue) ?? .widthUnknown }
    var channelBand: CWChannelBand { CWChannelBand(rawValue: bandValue) ?? .bandUnknown }

    @objc(isEqualToChannel:)
    func isEqual(to channel: CWChannel) -> Bool {
        number == channel.number && widthValue == channel.widthValue && bandValue == channel.bandValue
    }

    public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? CWChannel else { return false }
        return isEqual(to: other)
    }

    public override var hash: Int { number &* 31 &+ widthValue &* 7 &+ bandValue }

    @objc(copyWithZone:)
    func copy(with zone: NSZone?) -> Any { self }

    class var supportsSecureCoding: Bool { true }

    @objc(encodeWithCoder:)
    func encode(with coder: NSCoder) {
        coder.encode(number, forKey: "channelNumber")
        coder.encode(widthValue, forKey: "channelWidth")
        coder.encode(bandValue, forKey: "channelBand")
    }

    @objc(initWithCoder:)
    required public init?(coder: NSCoder) {
        super.init()
        number = coder.decodeInteger(forKey: "channelNumber")
        widthValue = coder.decodeInteger(forKey: "channelWidth")
        bandValue = coder.decodeInteger(forKey: "channelBand")
    }
}

extension CWChannel {
    /// Makes a channel from its number, width and band.
    @nonobjc convenience init(number: Int, width: CWChannelWidth, band: CWChannelBand) {
        self.init()
        self.number = number
        widthValue = width.rawValue
        bandValue = band.rawValue
    }

    /// The channel a platform network is on.
    @nonobjc static func from(_ record: ScanRecord) -> CWChannel? {
        guard record.channel > 0 else { return nil }
        let band: CWChannelBand
        switch bandNumber(record.band) {
        case 1: band = .band2GHz
        case 2: band = .band5GHz
        case 3: band = .band6GHz
        default: band = .bandUnknown
        }
        return CWChannel(number: record.channel, width: .widthUnknown, band: band)
    }
}

@objc @implementation
extension CWNetwork {
    public override init() { super.init() }

    @nonobjc fileprivate var record = ScanRecord(ssid: "", bssid: "", rssi: 0, channel: 0, band: TKPWiFiBand(rawValue: 0)!, security: TKPWiFiSecurity(rawValue: 0)!)

    var ssid: String? { record.ssid.isEmpty ? nil : record.ssid }
    var ssidData: Data? { record.ssid.isEmpty ? nil : Data(record.ssid.utf8) }
    var bssid: String? { record.bssid.isEmpty ? nil : record.bssid }
    var wlanChannel: CWChannel? { CWChannel.from(record) }
    var rssiValue: Int { record.rssi }
    var noiseMeasurement: Int { 0 }
    var informationElementData: Data? { nil }
    var countryCode: String? { nil }
    var beaconInterval: Int { 0 }
    var ibss: Bool { false }

    @objc(isEqualToNetwork:)
    func isEqual(to network: CWNetwork) -> Bool {
        record.ssid == network.record.ssid && record.bssid == network.record.bssid && record.security == network.record.security
    }

    func supportsSecurity(_ security: CWSecurity) -> Bool {
        let own = securityLevel(of: record.security)
        if own == security { return true }
        switch (own, security) {
        case (.wpa2Personal, .personal), (.wpaPersonal, .personal),
             (.wpa3Personal, .personal), (.enterprise, .wpa2Enterprise): return true
        default: return false
        }
    }

    /// The platform reports only a network's band, so the modes named are those that band can carry.
    func supportsPHYMode(_ phyMode: CWPHYMode) -> Bool {
        switch bandNumber(record.band) {
        case 1: return [.mode11b, .mode11g, .mode11n, .mode11ax].contains(phyMode)
        case 2: return [.mode11a, .mode11n, .mode11ac, .mode11ax].contains(phyMode)
        case 3: return [.mode11ax, .mode11be].contains(phyMode)
        default: return false
        }
    }

    public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? CWNetwork else { return false }
        return isEqual(to: other)
    }

    public override var hash: Int { record.ssid.hashValue ^ record.bssid.hashValue }

    // First generation.
    var bssidData: Data? {
        guard let bytes = addressBytes(record.bssid) else { return nil }
        return Data(bytes)
    }
    var channel: NSNumber? { record.channel > 0 ? NSNumber(value: record.channel) : nil }
    var rssi: NSNumber? { NSNumber(value: record.rssi) }
    var noise: NSNumber? { NSNumber(value: 0) }
    var securityMode: NSNumber? { NSNumber(value: legacySecurityMode(securityLevel(of: record.security))) }
    var phyMode: NSNumber? {
        switch bandNumber(record.band) {
        case 1: return NSNumber(value: kCWPHYMode11G)
        case 2: return NSNumber(value: kCWPHYMode11A)
        default: return NSNumber(value: kCWPHYMode11N)
        }
    }
    var ieData: Data? { nil }
    var isIBSS: Bool { false }
    var wirelessProfile: CWWirelessProfile? {
        let profile = CWWirelessProfile.profile()
        profile.ssid = record.ssid
        profile.securityMode = NSNumber(value: legacySecurityMode(securityLevel(of: record.security)))
        return profile
    }

    @objc(copyWithZone:)
    func copy(with zone: NSZone?) -> Any { self }

    class var supportsSecureCoding: Bool { true }

    @objc(encodeWithCoder:)
    func encode(with coder: NSCoder) {
        coder.encode(record.ssid, forKey: "ssid")
        coder.encode(record.bssid, forKey: "bssid")
        coder.encode(record.rssi, forKey: "rssi")
        coder.encode(record.channel, forKey: "channel")
        coder.encode(Int(record.band.rawValue), forKey: "band")
        coder.encode(Int(record.security.rawValue), forKey: "security")
    }

    @objc(initWithCoder:)
    required public init?(coder: NSCoder) {
        super.init()
        record = ScanRecord(ssid: coder.decodeObject(of: NSString.self, forKey: "ssid") as String? ?? "",
                            bssid: coder.decodeObject(of: NSString.self, forKey: "bssid") as String? ?? "",
                            rssi: coder.decodeInteger(forKey: "rssi"), channel: coder.decodeInteger(forKey: "channel"),
                            band: TKPWiFiBand(rawValue: Int32(coder.decodeInteger(forKey: "band"))) ?? TKPWiFiBand(rawValue: 0)!,
                            security: TKPWiFiSecurity(rawValue: Int32(coder.decodeInteger(forKey: "security"))) ?? TKPWiFiSecurity(rawValue: 0)!)
    }
}

extension CWNetwork {
    /// Makes a network from what the platform reported.
    @nonobjc convenience init(record: ScanRecord) {
        self.init()
        self.record = record
    }

    /// The platform's description of the network.
    @nonobjc var platformRecord: ScanRecord { record }
}

/// Folds results that name the same network (the same SSID and security) into one, keeping the strongest access point of each.
func mergedNetworks(_ networks: Set<CWNetwork>) -> Set<CWNetwork> {
    var best: [String: CWNetwork] = [:]
    var order: [String] = []
    for network in networks {
        let record = network.platformRecord
        let key = "\(record.ssid)|\(record.security.rawValue)"
        if let held = best[key] {
            if record.rssi > held.platformRecord.rssi { best[key] = network }
        } else {
            best[key] = network
            order.append(key)
        }
    }
    return Set(order.compactMap { best[$0] })
}

@c(CWMergeNetworks)
public func exportedMergeNetworks(_ networks: UnsafeRawPointer) -> UnsafeRawPointer {
    let input = Unmanaged<NSSet>.fromOpaque(networks).takeUnretainedValue()
    let set = Set(input.compactMap { $0 as? CWNetwork })
    let result = mergedNetworks(set) as NSSet
    return UnsafeRawPointer(Unmanaged.passRetained(result).autorelease().toOpaque())
}

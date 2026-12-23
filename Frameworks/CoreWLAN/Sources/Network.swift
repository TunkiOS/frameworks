import Foundation
import CoreWLANPrivate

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
        switch record.band {
        case .band2GHz: band = .band2GHz
        case .band5GHz: band = .band5GHz
        case .band6GHz: band = .band6GHz
        case .unknown: band = .bandUnknown
        }
        return CWChannel(number: record.channel, width: .widthUnknown, band: band)
    }
}

/// Holds a network's record in an object, as an `@implementation` class keeps its stored values in objects or in types of fixed size.
final class RecordBox {
    var record = ScanRecord.empty
}

@objc @implementation
extension CWNetwork {
    public override init() { super.init() }

    @nonobjc fileprivate let box = RecordBox()
    @nonobjc final fileprivate var record: ScanRecord {
        get { box.record }
        set { box.record = newValue }
    }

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
        guard let wanted = NetworkSecurity(rawValue: security.rawValue) else { return false }
        return NetworkSecurity(level: record.security).supports(wanted)
    }

    /// The platform reports only a network's band, so the modes named are those that band can carry.
    func supportsPHYMode(_ phyMode: CWPHYMode) -> Bool {
        PHYMode(rawValue: phyMode.rawValue)?.isPossible(on: record.band) ?? false
    }

    public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? CWNetwork else { return false }
        return isEqual(to: other)
    }

    public override var hash: Int { record.ssid.hashValue ^ record.bssid.hashValue }

    // First generation.
    var bssidData: Data? {
        guard let bytes = AddressFormat.bytes(of: record.bssid) else { return nil }
        return Data(bytes)
    }
    var channel: NSNumber? { record.channel > 0 ? NSNumber(value: record.channel) : nil }
    var rssi: NSNumber? { NSNumber(value: record.rssi) }
    var noise: NSNumber? { NSNumber(value: 0) }
    var securityMode: NSNumber? { NSNumber(value: legacySecurityMode(securityLevel(of: record.security))) }
    var phyMode: NSNumber? { NSNumber(value: PHYMode.legacyNumber(band: record.band)) }
    var ieData: Data? { nil }
    var isIBSS: Bool { false }
    var wirelessProfile: CWWirelessProfile? {
        let profile = CWWirelessProfile.profile()
        profile.ssid = record.ssid
        profile.securityMode = NSNumber(value: legacySecurityMode(securityLevel(of: record.security)))
        return profile
    }

    // QUIRK: no header declares this, and a network that no scan found has none. Observed on macOS 27.0; the public test
    // pins it. The keys are those that programs are known to read.
    /// What the scan found, as the older wireless clients read it.
    @objc(scanRecord)
    private func scanRecord() -> NSDictionary? {
        guard !record.bssid.isEmpty || !record.ssid.isEmpty else { return nil }
        return ["SSID": Data(record.ssid.utf8), "SSID_STR": record.ssid, "BSSID": record.bssid, "CHANNEL": record.channel,
                "RSSI": record.rssi, "NOISE": 0]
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
        coder.encode(record.band.rawValue, forKey: "band")
        coder.encode(record.security.rawValue, forKey: "security")
    }

    @objc(initWithCoder:)
    required public init?(coder: NSCoder) {
        super.init()
        record = ScanRecord(ssid: coder.decodeObject(of: NSString.self, forKey: "ssid") as String? ?? "",
                            bssid: coder.decodeObject(of: NSString.self, forKey: "bssid") as String? ?? "",
                            rssi: coder.decodeInteger(forKey: "rssi"), channel: coder.decodeInteger(forKey: "channel"),
                            band: WiFiBand(platform: coder.decodeInteger(forKey: "band")),
                            security: WiFiSecurityLevel(platform: coder.decodeInteger(forKey: "security")))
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

/// Folds results that name the same network into one, keeping the strongest access point of each.
func mergedNetworks(_ networks: Set<CWNetwork>) -> Set<CWNetwork> {
    Set(ScanResults.merged(Array(networks)) { $0.platformRecord })
}

@c(CWMergeNetworks)
public func exportedMergeNetworks(_ networks: UnsafeRawPointer) -> UnsafeRawPointer {
    let input = Unmanaged<NSSet>.fromOpaque(networks).takeUnretainedValue()
    let set = Set(input.compactMap { $0 as? CWNetwork })
    let result = mergedNetworks(set) as NSSet
    return UnsafeRawPointer(Unmanaged.passRetained(result).autorelease().toOpaque())
}

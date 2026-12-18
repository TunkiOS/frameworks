import Foundation
import CTKP

// CWInterface: a handle on one Wi-Fi adapter. It keeps only the adapter's
// name; every question goes to the platform, and the scan results are
// shared through it so that all handles on an adapter see the same cache.

@objc @implementation
extension CWInterface {
    public override init() { super.init() }

    fileprivate var requestedName: NSString? = nil

    /// The adapter this handle is on: the name it was made with, or the first adapter the platform lists.
    fileprivate var resolved: String? {
        if let requestedName { return requestedName as String }
        return WLPlatform.shared.interfaceNames().first
    }

    var interfaceName: String? { resolved }

    func powerOn() -> Bool {
        guard let name = resolved else { return false }
        return WLPlatform.shared.power(name)
    }

    func supportedWLANChannels() -> Set<CWChannel>? { nil }

    func wlanChannel() -> CWChannel? { current.flatMap { CWChannel.from($0) } }

    func activePHYMode() -> CWPHYMode {
        guard let record = current else { return .modeNone }
        switch bandNumber(record.band) {
        case 1: return .mode11g
        case 2: return .mode11a
        case 3: return .mode11ax
        default: return .mode11n
        }
    }

    func ssid() -> String? { current.flatMap { $0.ssid.isEmpty ? nil : $0.ssid } }
    func ssidData() -> Data? { ssid().map { Data($0.utf8) } }
    func bssid() -> String? { current.flatMap { $0.bssid.isEmpty ? nil : $0.bssid } }
    func rssiValue() -> Int { current?.rssi ?? 0 }
    func noiseMeasurement() -> Int { 0 }
    func security() -> CWSecurity { current.map { securityLevel(of: $0.security) } ?? .none }
    func transmitRate() -> Double { 0 }
    func countryCode() -> String? { nil }
    func interfaceMode() -> CWInterfaceMode { current == nil ? .none : .station }
    func transmitPower() -> Int { 0 }

    func hardwareAddress() -> String? {
        guard let name = resolved else { return nil }
        return WLPlatform.shared.hardwareAddress(name)
    }

    func serviceActive() -> Bool { powerOn() }

    func cachedScanResults() -> Set<CWNetwork>? {
        guard let name = resolved else { return nil }
        let records = WLPlatform.shared.cachedScan(name)
        return records.isEmpty ? nil : Set(records.map { CWNetwork(record: $0) })
    }

    func configuration() -> CWConfiguration? { CWConfiguration() }

    // MARK: Creating handles

    class func interfaceNames() -> Set<String>? { Set(WLPlatform.shared.interfaceNames()) }

    class func interface() -> CWInterface { CWInterface(interfaceName: nil) }

    class func interface(withName name: String?) -> CWInterface { CWInterface(interfaceName: name) }

    @objc(initWithInterfaceName:)
    init(interfaceName name: String?) {
        super.init()
        requestedName = name as NSString?
        WLPostman.shared.start()
    }

    // MARK: Operations

    func setPower(_ power: Bool) throws {
        guard let name = resolved else { throw makeError(WLCode.notBound) }
        let status = WLPlatform.shared.setPower(name, on: power)
        if status != .success { throw makeError(status) }
    }

    func setWLANChannel(_ channel: CWChannel) throws { throw makeError(WLCode.notSupported) }

    func setPairwiseMasterKey(_ key: Data?) throws { throw makeError(WLCode.notSupported) }

    func setWEPKey(_ key: Data?, flags: CWCipherKeyFlags, index: Int) throws { throw makeError(WLCode.notSupported) }

    @objc(scanForNetworksWithSSID:error:)
    func scanForNetworks(withSSID ssid: Data?) throws -> Set<CWNetwork> {
        try scanForNetworks(withSSID: ssid, includeHidden: false)
    }

    @objc(scanForNetworksWithSSID:includeHidden:error:)
    func scanForNetworks(withSSID ssid: Data?, includeHidden: Bool) throws -> Set<CWNetwork> {
        try scanForNetworks(withName: ssid.flatMap { String(data: $0, encoding: .utf8) }, includeHidden: includeHidden)
    }

    @objc(scanForNetworksWithName:error:)
    func scanForNetworks(withName networkName: String?) throws -> Set<CWNetwork> {
        try scanForNetworks(withName: networkName, includeHidden: false)
    }

    /// The platform cannot probe for a hidden network by name, so `includeHidden` changes nothing: hidden networks the scan hears are returned either way, with a nil name.
    @objc(scanForNetworksWithName:includeHidden:error:)
    func scanForNetworks(withName networkName: String?, includeHidden: Bool) throws -> Set<CWNetwork> {
        let records = try performScan()
        let wanted = networkName.map { name in records.filter { $0.ssid == name } } ?? records
        return Set(wanted.map { CWNetwork(record: $0) })
    }

    @objc(associateToNetwork:password:error:)
    func associate(to network: CWNetwork, password: String?) throws {
        guard let name = resolved else { throw makeError(WLCode.notBound) }
        let record = network.platformRecord
        guard !record.ssid.isEmpty else { throw makeError(WLCode.invalidParameter) }
        if record.security.rawValue != 0 && (password ?? "").isEmpty { throw makeError(WLCode.invalidParameter) }
        let (status, timedOut) = WLPlatform.shared.join(name, ssid: record.ssid, passphrase: record.security.rawValue == 0 ? nil : password)
        if timedOut { throw makeError(WLCode.timeout) }
        if status != .success { throw makeError(status, failure: WLCode.associationDenied) }
    }

    func disassociate() {
        guard let name = resolved else { return }
        WLPlatform.shared.leave(name)
    }

    @objc(associateToEnterpriseNetwork:identity:username:password:error:)
    func associate(toEnterpriseNetwork network: CWNetwork, identity: SecIdentity?, username: String?, password: String?) throws {
        throw makeError(WLCode.notSupported)
    }

    @objc(startIBSSModeWithSSID:security:channel:password:error:)
    func startIBSSMode(withSSID ssidData: Data, security: CWIBSSModeSecurity, channel: UInt, password: String?) throws {
        throw makeError(WLCode.notSupported)
    }

    @objc(commitConfiguration:authorization:error:)
    func commitConfiguration(_ configuration: CWConfiguration, authorization: Any?) throws {
        throw makeError(WLCode.notSupported)
    }

    // MARK: First generation

    class func supportedInterfaces() -> [String] { WLPlatform.shared.interfaceNames() }

    @objc(isEqualToInterface:)
    func isEqual(to interface: CWInterface) -> Bool { resolved == interface.resolved }

    public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? CWInterface else { return false }
        return isEqual(to: other)
    }

    public override var hash: Int { (resolved ?? "").hashValue }

    var name: String? { resolved }
    var power: Bool { powerOn() }
    var powerSave: Bool { false }
    var deviceAttached: Bool { resolved != nil }
    @nonobjc fileprivate var heldAuthorization: Any?
    var authorization: Any? {
        get { heldAuthorization }
        set { heldAuthorization = newValue }
    }
    var channel: NSNumber? { current.flatMap { $0.channel > 0 ? NSNumber(value: $0.channel) : nil } }
    var txPower: NSNumber? { NSNumber(value: 0) }
    var rssi: NSNumber? { current.map { NSNumber(value: $0.rssi) } }
    var noise: NSNumber? { current == nil ? nil : NSNumber(value: 0) }
    var txRate: NSNumber? { current == nil ? nil : NSNumber(value: 0) }
    var phyMode: NSNumber? {
        guard current != nil else { return nil }
        switch activePHYMode() {
        case .mode11g: return NSNumber(value: kCWPHYMode11G)
        case .mode11a: return NSNumber(value: kCWPHYMode11A)
        default: return NSNumber(value: kCWPHYMode11N)
        }
    }
    var securityMode: NSNumber? { current == nil ? nil : NSNumber(value: legacySecurityMode(security())) }
    var interfaceState: NSNumber? {
        NSNumber(value: current == nil ? kCWInterfaceStateInactive : kCWInterfaceStateRunning)
    }
    var opMode: NSNumber? { NSNumber(value: kCWOpModeStation) }
    var bssidData: Data? { bssid().flatMap { addressBytes($0) }.map { Data($0) } }
    var supportedChannels: [NSNumber]? { nil }
    var supportedPHYModes: [NSNumber]? { nil }
    var supportsWoW: Bool { false }
    var supportsWEP: Bool { false }
    var supportsAES_CCM: Bool { false }
    var supportsIBSS: Bool { false }
    var supportsTKIP: Bool { false }
    var supportsPMGT: Bool { false }
    var supportsHostAP: Bool { false }
    var supportsMonitorMode: Bool { false }
    var supportsWPA: Bool { false }
    var supportsWPA2: Bool { false }
    var supportsWME: Bool { false }
    var supportsShortGI40MHz: Bool { false }
    var supportsShortGI20MHz: Bool { false }
    var supportsTSN: Bool { false }

    @objc(scanForNetworksWithParameters:error:)
    func scanForNetworks(withParameters parameters: [String: Any]?) throws -> [CWNetwork] {
        var records = try performScan()
        if let wanted = parameters?[kCWScanKeySSID] as? String { records = records.filter { $0.ssid == wanted } }
        if let wanted = parameters?[kCWScanKeyBSSID] as? String { records = records.filter { $0.bssid.lowercased() == wanted.lowercased() } }
        var networks = records.sorted { $0.rssi > $1.rssi }.map { CWNetwork(record: $0) }
        if (parameters?[kCWScanKeyMerge] as? NSNumber)?.boolValue == true { networks = Array(mergedNetworks(Set(networks))) }
        return networks
    }

    @objc(associateToNetwork:parameters:error:)
    func associate(to network: CWNetwork, parameters: [String: Any]?) throws {
        if parameters?[kCWAssocKey8021XProfile] != nil { throw makeError(WLCode.notSupported) }
        try associate(to: network, password: parameters?[kCWAssocKeyPassphrase] as? String)
    }

    @objc(enableIBSSWithParameters:error:)
    func enableIBSS(withParameters parameters: [String: Any]?) throws { throw makeError(WLCode.notSupported) }

    @objc(setChannel:error:)
    func setChannel(_ channel: UInt) throws { throw makeError(WLCode.notSupported) }

    @objc(commitConfiguration:error:)
    func commitConfiguration(_ configuration: CWConfiguration) throws { throw makeError(WLCode.notSupported) }
}

extension CWInterface {
    /// The network the adapter is on now.
    @nonobjc fileprivate var current: ScanRecord? {
        guard let name = interfaceName else { return nil }
        return WLPlatform.shared.currentNetwork(name)
    }

    /// Runs a scan, throwing the error the platform's answer maps to.
    @nonobjc fileprivate func performScan() throws -> [ScanRecord] {
        guard let name = interfaceName else { throw makeError(WLCode.notBound) }
        let (status, records, timedOut) = WLPlatform.shared.scan(name)
        if timedOut { throw makeError(WLCode.timeout) }
        if status == .success { return records }
        throw makeError(status)
    }
}

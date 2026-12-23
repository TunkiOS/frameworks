import Foundation
import CoreWLAN

// Tests for the framework, run against a mock platform library (see
// MockPlatform.c). Usage: tests <path to the mock platform library> [nowifi]

setvbuf(stdout, nil, _IOLBF, 0)
guard CommandLine.arguments.count > 1 else { print("usage: tests <mock platform library> [nowifi]"); exit(2) }
let mockPath = CommandLine.arguments[1]
let noWiFi = CommandLine.arguments.count > 2
setenv("TKP_PLATFORM_LIBRARY", mockPath, 1)
guard let mock = dlopen(mockPath, RTLD_NOW | RTLD_LOCAL) else { print("cannot open \(mockPath)"); exit(2) }

func hook<T>(_ name: String, as type: T.Type) -> T {
    guard let symbol = dlsym(mock, name) else { fatalError("no hook \(name)") }
    return unsafeBitCast(symbol, to: type)
}
let mockReset = hook("MockReset", as: (@convention(c) () -> Void).self)
let mockSetScanStatus = hook("MockSetScanStatus", as: (@convention(c) (Int32) -> Void).self)
let mockSetJoinStatus = hook("MockSetJoinStatus", as: (@convention(c) (Int32) -> Void).self)
let mockScanCount = hook("MockScanCount", as: (@convention(c) () -> Int32).self)
let mockJoinCount = hook("MockJoinCount", as: (@convention(c) () -> Int32).self)
let mockLeaveCount = hook("MockLeaveCount", as: (@convention(c) () -> Int32).self)
let mockLastJoinSsid = hook("MockLastJoinSsid", as: (@convention(c) () -> UnsafePointer<CChar>).self)
let mockLastJoinPassphrase = hook("MockLastJoinPassphrase", as: (@convention(c) () -> UnsafePointer<CChar>).self)
let mockLastJoinHadPassphrase = hook("MockLastJoinHadPassphrase", as: (@convention(c) () -> Int32).self)
let mockExternalJoin = hook("MockExternalJoin", as: (@convention(c) (Int32) -> Void).self)
let mockExternalLeave = hook("MockExternalLeave", as: (@convention(c) () -> Void).self)

var failures = 0
var checks = 0
func check(_ condition: @autoclosure () -> Bool, _ name: String, line: Int = #line) {
    checks += 1
    if !condition() { failures += 1; print("FAIL line \(line): \(name)") }
}

/// Runs the main run loop until `condition` holds or `seconds` pass.
@discardableResult
func wait(_ seconds: Double = 3, _ condition: () -> Bool) -> Bool {
    let end = Date().addingTimeInterval(seconds)
    while !condition() && Date() < end { RunLoop.main.run(until: Date().addingTimeInterval(0.01)) }
    return condition()
}

func errorCode(_ body: () throws -> Void) -> Int? {
    do { try body() } catch { return (error as NSError).code }
    return nil
}

let notSupported = Int(CWErr.cwNotSupportedErr.rawValue)
let invalidParameter = Int(CWErr.cwInvalidParameterErr.rawValue)
let notBound = Int(CWErr.cwReferenceNotBoundErr.rawValue)

// MARK: Without a Wi-Fi extension

if noWiFi {
    let client = CWWiFiClient.shared()
    check(client.interfaceNames() == [], "no interface names")
    check(client.interface() == nil, "no default interface")
    check(client.interfaces() == [], "no interfaces")
    check(client.interface(withName: "wlan0") == nil, "unknown interface name")
    check(CWInterface.interfaceNames() == [], "legacy names empty")
    let orphan = CWInterface()
    check(orphan.interfaceName == nil, "orphan has no name")
    check(!orphan.powerOn(), "orphan power off")
    check(orphan.ssid() == nil, "orphan ssid nil")
    check(errorCode { _ = try orphan.scanForNetworks(withName: nil) } == notBound, "scan without interface")
    check(errorCode { try orphan.setPower(true) } == notBound, "power without interface")
    check(errorCode { try client.startMonitoringEvent(with: .powerDidChange) } == notSupported, "monitoring without Wi-Fi")
    print(failures == 0 ? "\(checks)/\(checks) checks passed (no Wi-Fi)" : "\(failures) of \(checks) checks failed")
    exit(failures == 0 ? 0 : 1)
}

// MARK: The interface and the client

mockReset()
let client = CWWiFiClient.shared()
check(client.interfaceNames() == ["wlan0"], "interface names")
check(CWWiFiClient.interfaceNames() == ["wlan0"], "class interface names")
check(client.interfaces()?.count == 1, "one interface")
check(client.interface(withName: "nope") == nil, "unknown name")
let wifi = client.interface()!
check(wifi.interfaceName == "wlan0", "interface name")
check(client.interface(withName: "wlan0")?.interfaceName == "wlan0", "interface by name")
check(wifi.hardwareAddress() == "00:11:22:33:44:55", "hardware address")
check(wifi.powerOn(), "powered on")
check(wifi.serviceActive(), "service active")
check(wifi.ssid() == nil && wifi.bssid() == nil, "not joined")
check(wifi.interfaceMode() == .none, "mode none when idle")
check(wifi.wlanChannel() == nil, "no channel when idle")
check(wifi.cachedScanResults() == nil, "no cached results before a scan")
check(wifi.supportedWLANChannels() == nil, "channels unknown")
check(wifi == client.interface()!, "interfaces on the same adapter are equal")

// MARK: Scanning

let everything = try! wifi.scanForNetworks(withName: nil)
check(everything.count == 4, "scan finds every network")
check(mockScanCount() == 1, "one platform scan")
let home = try! wifi.scanForNetworks(withName: "HomeNet")
do {
    // No header declares it.
    let scanRecord = NSSelectorFromString("scanRecord")
    let record = home.first?.perform(scanRecord)?.takeUnretainedValue() as? NSDictionary
    check(record?["SSID_STR"] as? String == "HomeNet" && record?["SSID"] as? Data == Data("HomeNet".utf8), "the record's name")
    check(record?["CHANNEL"] as? Int == home.first?.wlanChannel?.channelNumber && record?["RSSI"] as? Int == home.first?.rssiValue, "the record's numbers")
    check(CWNetwork().perform(scanRecord) == nil, "a network that no scan found has no record")
}
check(home.count == 2 && home.allSatisfy { $0.ssid == "HomeNet" }, "scan filters by name")
let bySSID = try! wifi.scanForNetworks(withSSID: Data("CafeOpen".utf8))
check(bySSID.count == 1, "scan by SSID bytes")
check(try! wifi.scanForNetworks(withName: "Nothing").isEmpty, "unknown name finds nothing")
check(try! wifi.scanForNetworks(withName: nil, includeHidden: true).count == 4, "hidden included")
check(wifi.cachedScanResults()?.count == 4, "scan cache filled")

let strongHome = home.max { $0.rssiValue < $1.rssiValue }!
check(strongHome.rssiValue == -50, "rssi")
check(strongHome.bssid == "02:00:00:00:00:01", "bssid")
check(strongHome.ssidData == Data("HomeNet".utf8), "ssid data")
check(strongHome.wlanChannel?.channelNumber == 6, "channel number")
check(strongHome.wlanChannel?.channelBand == .band2GHz, "channel band")
check(strongHome.wlanChannel?.channelWidth == .widthUnknown, "channel width unknown")
check(strongHome.supportsSecurity(.wpa2Personal), "supports its security")
check(strongHome.supportsSecurity(.personal), "supports generic personal")
check(!strongHome.supportsSecurity(.none), "does not support open")
check(strongHome.supportsPHYMode(.mode11n) && !strongHome.supportsPHYMode(.mode11a), "phy modes follow the band")
check(strongHome.noiseMeasurement == 0 && strongHome.countryCode == nil && !strongHome.ibss, "unknown properties are neutral")
let cafe = bySSID.first!
check(cafe.supportsSecurity(.none), "open network")
check(cafe.wlanChannel?.channelBand == .band5GHz, "5 GHz band")
let hidden = everything.first { $0.ssid == nil }!
check(hidden.ssidData == nil && hidden.bssid == "02:00:00:00:00:04", "hidden network has no name")
check(strongHome.isEqual(to: strongHome.copy() as! CWNetwork), "copy equals")
check(!strongHome.isEqual(to: cafe), "different networks differ")
check(strongHome.isEqual(strongHome.copy()), "isEqual")
check(strongHome.hash == (strongHome.copy() as! CWNetwork).hash, "hash")

let merged = CWMergeNetworks(everything)
check(merged.count == 3, "merge folds a network seen twice")
check(merged.first { $0.ssid == "HomeNet" }?.rssiValue == -50, "merge keeps the strongest")

// Secure coding round trip.
let archive = try! NSKeyedArchiver.archivedData(withRootObject: strongHome, requiringSecureCoding: true)
let decoded = try! NSKeyedUnarchiver.unarchivedObject(ofClass: CWNetwork.self, from: archive)!
check(decoded.ssid == "HomeNet" && decoded.rssiValue == -50 && decoded.wlanChannel?.channelNumber == 6, "network survives coding")
let channelArchive = try! NSKeyedArchiver.archivedData(withRootObject: strongHome.wlanChannel!, requiringSecureCoding: true)
let channel = try! NSKeyedUnarchiver.unarchivedObject(ofClass: CWChannel.self, from: channelArchive)!
check(channel.isEqual(to: strongHome.wlanChannel!), "channel survives coding")

// Scan errors.
mockSetScanStatus(2)
check(errorCode { _ = try wifi.scanForNetworks(withName: nil) } == invalidParameter, "scan failure maps")
mockSetScanStatus(1)
check(errorCode { _ = try wifi.scanForNetworks(withName: nil) } == notSupported, "unsupported scan")
mockSetScanStatus(0)

// MARK: Joining

check(errorCode { try wifi.associate(to: strongHome, password: nil) } == invalidParameter, "personal network needs a password")
check(errorCode { try wifi.associate(to: hidden, password: "x") } == invalidParameter, "hidden network cannot be joined by record")
check(mockJoinCount() == 0, "nothing sent for invalid joins")
try! wifi.associate(to: strongHome, password: "secret-pass")
check(String(cString: mockLastJoinSsid()) == "HomeNet", "join names the network")
check(String(cString: mockLastJoinPassphrase()) == "secret-pass", "join passes the passphrase")
check(wifi.ssid() == "HomeNet" && wifi.bssid() == "02:00:00:00:00:01", "joined network is current")
check(wifi.rssiValue() == -50 && wifi.wlanChannel()?.channelNumber == 6, "current link")
check(wifi.security() == .wpa2Personal, "current security")
check(wifi.interfaceMode() == .station, "station mode")
check(wifi.activePHYMode() == .mode11g, "phy mode from band")
check(wifi.ssidData() == Data("HomeNet".utf8), "current ssid data")
wifi.disassociate()
check(wifi.ssid() == nil && mockLeaveCount() == 1, "disassociate leaves")
try! wifi.associate(to: cafe, password: "ignored")
check(mockLastJoinHadPassphrase() == 0, "open network sent without a passphrase")
mockSetJoinStatus(2)
check(errorCode { try wifi.associate(to: strongHome, password: "x") } == invalidParameter, "join failure maps")
mockSetJoinStatus(4)
check(errorCode { try wifi.associate(to: strongHome, password: "x") } == notBound, "unavailable join")
mockSetJoinStatus(0)
check(errorCode { try wifi.associate(toEnterpriseNetwork: strongHome, identity: nil, username: "u", password: "p") } == notSupported, "enterprise join unsupported")

// MARK: Power

try! wifi.setPower(false)
check(!wifi.powerOn() && wifi.ssid() == nil, "power off")
check(errorCode { _ = try wifi.scanForNetworks(withName: nil) } != nil, "scan while off fails")
try! wifi.setPower(true)
check(wifi.powerOn(), "power on")

// MARK: Unsupported operations

check(errorCode { try wifi.setWLANChannel(strongHome.wlanChannel!) } == notSupported, "set channel")
check(errorCode { try wifi.setPairwiseMasterKey(nil) } == notSupported, "set PMK")
check(errorCode { try wifi.setWEPKey(nil, flags: [], index: 0) } == notSupported, "set WEP key")
check(errorCode { try wifi.startIBSSMode(withSSID: Data("x".utf8), security: .none, channel: 1, password: nil) } == notSupported, "IBSS")
check(errorCode { try wifi.commitConfiguration(CWConfiguration(), authorization: nil) } == notSupported, "commit configuration")
let errorDomain = (try? wifi.setWLANChannel(strongHome.wlanChannel!)) == nil
check(errorDomain, "errors throw")
do { try wifi.setPairwiseMasterKey(nil) } catch { check((error as NSError).domain == CWErrorDomain, "error domain") }

// MARK: Monitoring

final class Recorder: NSObject, CWEventDelegate {
    var events: [String] = []
    func powerStateDidChangeForWiFiInterface(withName interfaceName: String) { events.append("power:\(interfaceName)") }
    func ssidDidChangeForWiFiInterface(withName interfaceName: String) { events.append("ssid:\(interfaceName)") }
    func bssidDidChangeForWiFiInterface(withName interfaceName: String) { events.append("bssid:\(interfaceName)") }
    func linkDidChangeForWiFiInterface(withName interfaceName: String) { events.append("link:\(interfaceName)") }
    func linkQualityDidChangeForWiFiInterface(withName interfaceName: String, rssi: Int, transmitRate: Double) { events.append("quality:\(rssi)") }
    func scanCacheUpdatedForWiFiInterface(withName interfaceName: String) { events.append("scan:\(interfaceName)") }
}

let ownClient = CWWiFiClient()
let recorder = Recorder()
ownClient.delegate = recorder
check(errorCode { try ownClient.startMonitoringEvent(with: .none) } == invalidParameter, "monitoring none")
check(errorCode { try ownClient.startMonitoringEvent(with: .btCoexStats) } == notSupported, "monitoring Bluetooth coexistence")
try! ownClient.startMonitoringEvent(with: .ssidDidChange)
try! ownClient.startMonitoringEvent(with: .linkDidChange)
try! ownClient.startMonitoringEvent(with: .powerDidChange)
try! ownClient.startMonitoringEvent(with: .bssidDidChange)
wifi.disassociate()
wait(0.3) { false }
recorder.events.removeAll()
mockExternalJoin(0)
check(wait { recorder.events.contains("ssid:wlan0") && recorder.events.contains("link:wlan0") && recorder.events.contains("bssid:wlan0") }, "join events")
recorder.events.removeAll()
mockExternalJoin(1)
check(wait { recorder.events.contains("bssid:wlan0") }, "roaming changes the BSSID")
check(!recorder.events.contains("ssid:wlan0"), "roaming within a network keeps the SSID")
recorder.events.removeAll()
try! wifi.setPower(false)
check(wait { recorder.events.contains("power:wlan0") }, "power event")
try! wifi.setPower(true)
wait(0.3) { false }
recorder.events.removeAll()
try! ownClient.stopMonitoringEvent(with: .ssidDidChange)
mockExternalJoin(2)
wait(0.5) { false }
check(!recorder.events.contains("ssid:wlan0") && recorder.events.contains("link:wlan0") || recorder.events.contains("bssid:wlan0"), "stopped event kinds are not delivered")
check(!recorder.events.contains("ssid:wlan0"), "no SSID event after stopping it")
try! ownClient.stopMonitoringAllEvents()
recorder.events.removeAll()
mockExternalLeave()
wait(0.5) { false }
check(recorder.events.isEmpty, "nothing after stopping everything")

// The first generation's notifications.
var posted: [String] = []
let observer = NotificationCenter.default.addObserver(forName: nil, object: nil, queue: nil) { note in
    if note.name.rawValue.hasPrefix("CW") || note.name.rawValue.hasPrefix("kCW") { posted.append(note.name.rawValue) }
}
mockExternalJoin(0)
check(wait { posted.contains("CWSSIDDidChangeNotification") && posted.contains("kCWSSIDDidChangeNotification") }, "SSID notifications in both spellings")
check(posted.contains("CWLinkDidChangeNotification"), "link notification")
NotificationCenter.default.removeObserver(observer)

// MARK: Profiles and configuration

let profile = CWMutableNetworkProfile()
check(profile.ssid == nil && profile.ssidData == nil && profile.security == .none, "empty profile")
profile.ssidData = Data("HomeNet".utf8)
profile.security = .wpa2Personal
check(profile.ssid == "HomeNet" && profile.security == .wpa2Personal, "profile setters")
let frozen = profile.copy() as! CWNetworkProfile
check(frozen.isEqual(to: profile) && !(frozen is CWMutableNetworkProfile), "copy is immutable")
let thawed = frozen.mutableCopy() as! CWMutableNetworkProfile
thawed.security = .none
check(!thawed.isEqual(to: frozen), "mutable copy diverges")
check(CWNetworkProfile.networkProfile().ssid == nil, "factory profile")
check(CWNetworkProfile(networkProfile: profile).isEqual(to: profile), "init from profile")
let profileData = try! NSKeyedArchiver.archivedData(withRootObject: frozen, requiringSecureCoding: true)
check((try! NSKeyedUnarchiver.unarchivedObject(ofClass: CWNetworkProfile.self, from: profileData))!.isEqual(to: frozen), "profile coding")

let configuration = wifi.configuration()!
check(configuration.networkProfiles.count == 0 && configuration.rememberJoinedNetworks, "empty configuration")
let mutable = configuration.mutableCopy() as! CWMutableConfiguration
mutable.networkProfiles = NSOrderedSet(object: frozen)
mutable.requireAdministratorForPower = true
mutable.requireAdministratorForAssociation = true
mutable.rememberJoinedNetworks = false
check(mutable.networkProfiles.count == 1 && mutable.requireAdministratorForPower && !mutable.rememberJoinedNetworks, "configuration setters")
check(!mutable.isEqual(to: configuration), "configuration differs")
let snapshot = mutable.copy() as! CWConfiguration
check(snapshot.isEqual(to: mutable) && !(snapshot is CWMutableConfiguration), "configuration copy")
check(CWConfiguration(configuration: mutable).isEqual(to: mutable), "configuration init")
check(CWConfiguration.configuration(with: mutable).isEqual(to: mutable), "configuration factory")
let configurationData = try! NSKeyedArchiver.archivedData(withRootObject: snapshot, requiringSecureCoding: true)
let restored = try! NSKeyedUnarchiver.unarchivedObject(ofClasses: [CWConfiguration.self, CWNetworkProfile.self, NSOrderedSet.self], from: configurationData) as! CWConfiguration
check(restored.networkProfiles.count == 1 && restored.requireAdministratorForPower && !restored.rememberJoinedNetworks, "configuration coding")

// MARK: The first generation

check(CWInterface.supportedInterfaces() == ["wlan0"], "supported interfaces")
wifi.disassociate()
let old = CWInterface.interface()
check(old.name == "wlan0" && old.interfaceName == "wlan0", "first generation name")
check(CWInterface(interfaceName: "wlan0").isEqual(to: old), "interfaces compare")
check(old.power && !old.powerSave, "power")
check(old.interfaceState?.intValue == Int(kCWInterfaceStateInactive), "inactive when idle")
check(old.opMode?.intValue == Int(kCWOpModeStation), "station")
check(old.deviceAttached && old.authorization == nil, "device attached, no authorization")
old.authorization = "token"
check(old.authorization as? String == "token", "authorization is kept")
check(old.channel == nil && old.phyMode == nil && old.securityMode == nil, "idle link values are nil")

let oldScan = try! old.scanForNetworks(withParameters: nil)
check(oldScan.count == 4 && oldScan.first?.rssiValue == -50, "scan sorted by signal")
let oldNamed = try! old.scanForNetworks(withParameters: [kCWScanKeySSID: "CafeOpen"])
check(oldNamed.count == 1, "scan by SSID key")
let oldBSSID = try! old.scanForNetworks(withParameters: [kCWScanKeyBSSID: "02:00:00:00:00:02"])
check(oldBSSID.count == 1 && oldBSSID[0].channel?.intValue == 11, "scan by BSSID key")
check(try! old.scanForNetworks(withParameters: [kCWScanKeyMerge: NSNumber(value: true)]).count == 3, "scan merged")

let oldHome = oldScan.first { $0.ssid == "HomeNet" }!
check(oldHome.rssi?.intValue == -50 && oldHome.noise?.intValue == 0 && oldHome.channel?.intValue == 6, "network numbers")
check(oldHome.securityMode?.intValue == Int(kCWSecurityModeWPA2_PSK), "security mode")
check(oldHome.phyMode?.intValue == Int(kCWPHYMode11G), "phy mode")
check(oldHome.bssidData == Data([2, 0, 0, 0, 0, 1]), "bssid bytes")
check(oldHome.ieData == nil && !oldHome.isIBSS, "first generation extras")
let advice = oldHome.wirelessProfile!
check(advice.ssid == "HomeNet" && advice.securityMode?.intValue == Int(kCWSecurityModeWPA2_PSK), "profile from network")

try! old.associate(to: oldHome, parameters: [kCWAssocKeyPassphrase: "old-pass"])
check(String(cString: mockLastJoinPassphrase()) == "old-pass", "join with parameters")
check(old.interfaceState?.intValue == Int(kCWInterfaceStateRunning), "running when joined")
check(old.rssi?.intValue == -50 && old.channel?.intValue == 6 && old.bssidData == Data([2, 0, 0, 0, 0, 1]), "first generation link values")
check(old.securityMode?.intValue == Int(kCWSecurityModeWPA2_PSK) && old.phyMode?.intValue == Int(kCWPHYMode11G), "first generation modes")
check(errorCode { try old.associate(to: oldHome, parameters: [kCWAssocKey8021XProfile: CW8021XProfile.profile()]) } == notSupported, "802.1X profile unsupported")
check(errorCode { try old.enableIBSS(withParameters: [kCWIBSSKeySSID: "x"]) } == notSupported, "enable IBSS")
check(errorCode { try old.setChannel(6) } == notSupported, "set channel number")
check(errorCode { try old.commitConfiguration(CWConfiguration()) } == notSupported, "commit without authorization")
check(old.supportedChannels == nil && old.supportedPHYModes == nil && !old.supportsWoW && !old.supportsIBSS && !old.supportsWPA2 && !old.supportsMonitorMode, "capabilities unknown")

let wireless = CWWirelessProfile.profile()
wireless.ssid = "HomeNet"
wireless.securityMode = NSNumber(value: kCWSecurityModeWPA2_PSK)
wireless.passphrase = "pw"
let enterprise = CW8021XProfile.profile()
enterprise.ssid = "Corp"
enterprise.username = "me"
enterprise.password = "pw"
enterprise.userDefinedName = "Work"
enterprise.alwaysPromptForPassword = true
wireless.user8021XProfile = enterprise
let wirelessCopy = wireless.copy() as! CWWirelessProfile
check(wirelessCopy.isEqual(to: wireless) && wirelessCopy.user8021XProfile?.isEqual(to: enterprise) == true, "wireless profile copy")
wirelessCopy.passphrase = "other"
check(!wirelessCopy.isEqual(to: wireless), "wireless profile differs")
check(CW8021XProfile.allUser8021XProfiles().isEmpty, "no saved 802.1X profiles")
let wirelessData = try! NSKeyedArchiver.archivedData(withRootObject: wireless, requiringSecureCoding: true)
let wirelessBack = try! NSKeyedUnarchiver.unarchivedObject(ofClasses: [CWWirelessProfile.self, CW8021XProfile.self], from: wirelessData) as! CWWirelessProfile
check(wirelessBack.isEqual(to: wireless) && wirelessBack.user8021XProfile?.alwaysPromptForPassword == true, "wireless profile coding")

let legacyConfiguration = CWMutableConfiguration()
legacyConfiguration.rememberedNetworks = [wireless]
legacyConfiguration.preferredNetworks = [wireless]
legacyConfiguration.alwaysRememberNetworks = false
legacyConfiguration.disconnectOnLogout = true
legacyConfiguration.requireAdminForNetworkChange = true
legacyConfiguration.requireAdminForPowerChange = true
legacyConfiguration.requireAdminForIBSSCreation = true
check(legacyConfiguration.rememberedNetworks.count == 1 && legacyConfiguration.preferredNetworks.count == 1, "first generation lists")
check(!legacyConfiguration.alwaysRememberNetworks && !legacyConfiguration.rememberJoinedNetworks, "remember maps to the current property")
check(legacyConfiguration.disconnectOnLogout && legacyConfiguration.requireAdminForNetworkChange && legacyConfiguration.requireAdministratorForAssociation, "admin flags map")
check(legacyConfiguration.requireAdminForPowerChange && legacyConfiguration.requireAdministratorForPower && legacyConfiguration.requireAdminForIBSSCreation, "more admin flags")

// Constant values the first generation fixed.
check(kCWSecurityModeOpen == 0 && kCWSecurityModeDynamicWEP == 4 && kCWSecurityModeWPA2_Enterprise == 6 && kCWSecurityModeWPS == 7, "security mode values")
check(kCWPHYMode11A == 0 && kCWPHYMode11N == 3 && kCWScanTypeActive == 0 && kCWScanTypeFast == 2, "phy and scan type values")
check(kCWOpModeStation == 0 && kCWOpModeHostAP == 2 && kCWOpModeMonitorMode == 3 && kCWInterfaceStateRunning == 4, "mode and state values")
check(kCWParamErr == -3900 && kCWRefNotBoundErr == -3928 && kCWError == -3931, "first generation error names")
check(CWErr.cwNoErr.rawValue == 0 && CWErr.cwNotSupportedErr.rawValue == -3903 && CWErr.cwErr.rawValue == -3931, "error values")
check(CWSecurity.unknown.rawValue == Int.max && CWEventType.unknown.rawValue == Int.max, "open ends")

// MARK: Keychain

let ssid = Data("HomeNet".utf8)
var found: NSString?
check(CWKeychainFindWiFiPassword(.user, ssid, &found) == errSecItemNotFound, "missing password")
check(CWKeychainSetWiFiPassword(.user, ssid, "hunter2") == errSecSuccess, "store password")
check(CWKeychainFindWiFiPassword(.user, ssid, &found) == errSecSuccess && found as String? == "hunter2", "find password")
var otherDomain: NSString?
check(CWKeychainFindWiFiPassword(.system, ssid, &otherDomain) == errSecItemNotFound, "domains are separate")
check(CWKeychainSetWiFiPassword(.user, ssid, "changed") == errSecSuccess, "replace password")
check(CWKeychainFindWiFiPassword(.user, ssid, &found) == errSecSuccess && found as String? == "changed", "find replaced password")
check(CWKeychainDeleteWiFiPassword(.user, ssid) == errSecSuccess, "delete password")
check(CWKeychainFindWiFiPassword(.user, ssid, &found) == errSecItemNotFound, "password gone")

var user: NSString?, pass: NSString?
check(CWKeychainFindWiFiEAPUsernameAndPassword(.system, ssid, &user, &pass) == errSecItemNotFound, "missing credentials")
check(CWKeychainSetWiFiEAPUsernameAndPassword(.system, ssid, "me", "pw") == errSecSuccess, "store credentials")
check(CWKeychainFindWiFiEAPUsernameAndPassword(.system, ssid, &user, &pass) == errSecSuccess && user as String? == "me" && pass as String? == "pw", "find credentials")
check(CWKeychainDeleteWiFiEAPUsernameAndPassword(.system, ssid) == errSecSuccess, "delete credentials")
check(CWKeychainFindWiFiEAPUsernameAndPassword(.system, ssid, &user, &pass) == errSecItemNotFound, "credentials gone")
check(CWKeychainCopyEAPIdentityList(nil) == errSecUnimplemented, "no identity list")

// The older entry points work on the user domain. Swift cannot call them
// (they are unavailable there, as in the SDK), so they are looked up by name.
func symbol<T>(_ name: String, as type: T.Type) -> T {
    guard let address = dlsym(UnsafeMutableRawPointer(bitPattern: -2), name) else { fatalError("no symbol \(name)") }
    return unsafeBitCast(address, to: type)
}
typealias Setter = @convention(c) (CFData, CFString) -> Int32
typealias Remover = @convention(c) (CFData) -> Int32
typealias Copier = @convention(c) (CFData, UnsafeMutablePointer<Unmanaged<CFString>?>?) -> Int32
typealias CredentialSetter = @convention(c) (CFData, CFString?, CFString?) -> Int32
typealias CredentialCopier = @convention(c) (CFData, UnsafeMutablePointer<Unmanaged<CFString>?>?, UnsafeMutablePointer<Unmanaged<CFString>?>?) -> Int32
let ssidData = ssid as CFData
check(symbol("CWKeychainSetPassword", as: Setter.self)(ssidData, "legacy" as CFString) == errSecSuccess, "legacy store")
check(CWKeychainFindWiFiPassword(.user, ssid, &found) == errSecSuccess && found as String? == "legacy", "legacy store is visible")
var legacyText: Unmanaged<CFString>?
check(symbol("CWKeychainCopyPassword", as: Copier.self)(ssidData, &legacyText) == errSecSuccess && (legacyText?.takeRetainedValue() as String?) == "legacy", "legacy copy")
check(symbol("CWKeychainDeletePassword", as: Remover.self)(ssidData) == errSecSuccess, "legacy delete")
check(symbol("CWKeychainSetEAPUsernameAndPassword", as: CredentialSetter.self)(ssidData, "a" as CFString, "b" as CFString) == errSecSuccess, "legacy credentials store")
var legacyUser: Unmanaged<CFString>?, legacyPass: Unmanaged<CFString>?
check(symbol("CWKeychainCopyEAPUsernameAndPassword", as: CredentialCopier.self)(ssidData, &legacyUser, &legacyPass) == errSecSuccess
      && (legacyUser?.takeRetainedValue() as String?) == "a" && (legacyPass?.takeRetainedValue() as String?) == "b", "legacy credentials copy")
check(symbol("CWKeychainDeleteEAPUsernameAndPassword", as: Remover.self)(ssidData) == errSecSuccess, "legacy credentials delete")

print(failures == 0 ? "\(checks)/\(checks) checks passed" : "\(failures) of \(checks) checks failed")
exit(failures == 0 ? 0 : 1)

import Foundation
import CTKP

// Wi-Fi credentials, kept in the platform's secret store. A password is
// stored under a service of this framework's own and an account made from
// the keychain domain and the network's name; an enterprise user name and
// password are stored together, separated by a NUL byte.
//
// The functions take Foundation and Core Foundation objects, which Swift
// cannot declare in an `@implementation` function, so each is exported by
// name from a function that takes the objects as raw pointers. The header
// declares them. Objects handed back are autoreleased.

private let service = "org.tunki.CoreWLAN.credentials"
private let success = OSStatus(errSecSuccess)
private let unimplemented = OSStatus(errSecUnimplemented)

private func name(_ pointer: UnsafeRawPointer) -> Data {
    Unmanaged<NSData>.fromOpaque(pointer).takeUnretainedValue() as Data
}

private func text(_ pointer: UnsafeRawPointer) -> String {
    Unmanaged<NSString>.fromOpaque(pointer).takeUnretainedValue() as String
}

private func give(_ value: String, _ out: UnsafeMutablePointer<UnsafeRawPointer?>?) {
    guard let out else { return }
    out.pointee = UnsafeRawPointer(Unmanaged.passRetained(value as NSString).autorelease().toOpaque())
}

private func account(_ domain: Int, _ ssid: Data, enterprise: Bool) -> String {
    "\(domain)/\(hexText(Array(ssid)))\(enterprise ? "/eap" : "")"
}

private func save(_ domain: Int, _ ssid: Data, enterprise: Bool, _ value: [UInt8]?) -> OSStatus {
    guard let secrets = WLPlatform.shared.secretStore else { return unimplemented }
    let key = account(domain, ssid, enterprise: enterprise)
    return WLPlatform.shared.onQueue { () -> OSStatus in
        let status: TKPStatus
        if let value {
            status = value.withUnsafeBytes { secrets.pointee.set(service, key, $0.baseAddress, $0.count) }
        } else {
            status = secrets.pointee.remove(service, key)
        }
        return status == .success ? success : OSStatus(errSecIO)
    }
}

private func load(_ domain: Int, _ ssid: Data, enterprise: Bool, into result: inout [UInt8]) -> OSStatus {
    guard let secrets = WLPlatform.shared.secretStore, let core = WLPlatform.shared.core else { return unimplemented }
    let key = account(domain, ssid, enterprise: enterprise)
    var found: [UInt8]?
    let outcome = WLPlatform.shared.onQueue { () -> OSStatus in
        var bytes: UnsafeMutableRawPointer?
        var length = 0
        var present = false
        guard secrets.pointee.copy(service, key, &bytes, &length, &present) == .success else { return OSStatus(errSecIO) }
        guard present, let bytes else { return OSStatus(errSecItemNotFound) }
        found = Array(UnsafeRawBufferPointer(start: bytes, count: length))
        core.pointee.free(bytes)
        return success
    }
    if let found { result = found }
    return outcome
}

private func join(_ username: String?, _ password: String?) -> [UInt8] {
    Array((username ?? "").utf8) + [0] + Array((password ?? "").utf8)
}

private func split(_ bytes: [UInt8]) -> (String, String) {
    let at = bytes.firstIndex(of: 0) ?? bytes.count
    return (String(decoding: bytes[..<at], as: UTF8.self), at < bytes.count ? String(decoding: bytes[(at + 1)...], as: UTF8.self) : "")
}

private func findPassword(_ domain: Int, _ ssid: Data, _ password: UnsafeMutablePointer<UnsafeRawPointer?>?) -> OSStatus {
    var bytes: [UInt8] = []
    let status = load(domain, ssid, enterprise: false, into: &bytes)
    if status == success { give(String(decoding: bytes, as: UTF8.self), password) }
    return status
}

private func findCredentials(_ domain: Int, _ ssid: Data, _ username: UnsafeMutablePointer<UnsafeRawPointer?>?, _ password: UnsafeMutablePointer<UnsafeRawPointer?>?) -> OSStatus {
    var bytes: [UInt8] = []
    let status = load(domain, ssid, enterprise: true, into: &bytes)
    if status == success {
        let (user, pass) = split(bytes)
        give(user, username)
        give(pass, password)
    }
    return status
}

@c(CWKeychainFindWiFiPassword)
public func exportedFindWiFiPassword(_ domain: Int, _ ssid: UnsafeRawPointer, _ password: UnsafeMutablePointer<UnsafeRawPointer?>?) -> OSStatus {
    findPassword(domain, name(ssid), password)
}

@c(CWKeychainSetWiFiPassword)
public func exportedSetWiFiPassword(_ domain: Int, _ ssid: UnsafeRawPointer, _ password: UnsafeRawPointer) -> OSStatus {
    save(domain, name(ssid), enterprise: false, Array(text(password).utf8))
}

@c(CWKeychainDeleteWiFiPassword)
public func exportedDeleteWiFiPassword(_ domain: Int, _ ssid: UnsafeRawPointer) -> OSStatus {
    save(domain, name(ssid), enterprise: false, nil)
}

@c(CWKeychainFindWiFiEAPUsernameAndPassword)
public func exportedFindEAP(_ domain: Int, _ ssid: UnsafeRawPointer, _ username: UnsafeMutablePointer<UnsafeRawPointer?>?, _ password: UnsafeMutablePointer<UnsafeRawPointer?>?) -> OSStatus {
    findCredentials(domain, name(ssid), username, password)
}

@c(CWKeychainSetWiFiEAPUsernameAndPassword)
public func exportedSetEAP(_ domain: Int, _ ssid: UnsafeRawPointer, _ username: UnsafeRawPointer?, _ password: UnsafeRawPointer?) -> OSStatus {
    save(domain, name(ssid), enterprise: true, join(username.map(text), password.map(text)))
}

@c(CWKeychainDeleteWiFiEAPUsernameAndPassword)
public func exportedDeleteEAP(_ domain: Int, _ ssid: UnsafeRawPointer) -> OSStatus {
    save(domain, name(ssid), enterprise: true, nil)
}

@c(CWKeychainCopyWiFiEAPIdentity)
public func exportedCopyWiFiEAPIdentity(_ domain: Int, _ ssid: UnsafeRawPointer, _ identity: UnsafeMutablePointer<UnsafeRawPointer?>?) -> OSStatus { unimplemented }

@c(CWKeychainSetWiFiEAPIdentity)
public func exportedSetWiFiEAPIdentity(_ domain: Int, _ ssid: UnsafeRawPointer, _ identity: UnsafeRawPointer?) -> OSStatus { unimplemented }

@c(CWKeychainCopyEAPIdentityList)
public func exportedCopyEAPIdentityList(_ list: UnsafeMutablePointer<UnsafeRawPointer?>?) -> OSStatus { unimplemented }

// The older entry points use the user keychain domain.

@c(CWKeychainCopyEAPUsernameAndPassword)
public func exportedLegacyCopyEAP(_ ssid: UnsafeRawPointer, _ username: UnsafeMutablePointer<UnsafeRawPointer?>?, _ password: UnsafeMutablePointer<UnsafeRawPointer?>?) -> OSStatus {
    findCredentials(1, name(ssid), username, password)
}

@c(CWKeychainSetEAPUsernameAndPassword)
public func exportedLegacySetEAP(_ ssid: UnsafeRawPointer, _ username: UnsafeRawPointer?, _ password: UnsafeRawPointer?) -> OSStatus {
    save(1, name(ssid), enterprise: true, join(username.map(text), password.map(text)))
}

@c(CWKeychainDeleteEAPUsernameAndPassword)
public func exportedLegacyDeleteEAP(_ ssid: UnsafeRawPointer) -> OSStatus {
    save(1, name(ssid), enterprise: true, nil)
}

@c(CWKeychainCopyEAPIdentity)
public func exportedLegacyCopyIdentity(_ ssid: UnsafeRawPointer, _ identity: UnsafeMutablePointer<UnsafeRawPointer?>?) -> OSStatus { unimplemented }

@c(CWKeychainSetEAPIdentity)
public func exportedLegacySetIdentity(_ ssid: UnsafeRawPointer, _ identity: UnsafeRawPointer?) -> OSStatus { unimplemented }

@c(CWKeychainSetPassword)
public func exportedLegacySetPassword(_ ssid: UnsafeRawPointer, _ password: UnsafeRawPointer) -> OSStatus {
    save(1, name(ssid), enterprise: false, Array(text(password).utf8))
}

@c(CWKeychainCopyPassword)
public func exportedLegacyCopyPassword(_ ssid: UnsafeRawPointer, _ password: UnsafeMutablePointer<UnsafeRawPointer?>?) -> OSStatus {
    findPassword(1, name(ssid), password)
}

@c(CWKeychainDeletePassword)
public func exportedLegacyDeletePassword(_ ssid: UnsafeRawPointer) -> OSStatus {
    save(1, name(ssid), enterprise: false, nil)
}

import CoreWLANPrivate
import Foundation

// Wi-Fi credentials. What is kept, and under which names, is the private
// module's `CredentialStore`, over the platform's secret store.
//
// The functions take Foundation and Core Foundation objects, which Swift
// cannot declare in an `@implementation` function, so each is exported by
// name from a function that takes the objects as raw pointers. The header
// declares them. Objects handed back are autoreleased.

private let success = OSStatus(errSecSuccess)
private let unimplemented = OSStatus(errSecUnimplemented)

private func name(_ pointer: UnsafeRawPointer) -> [UInt8] {
    Array(Unmanaged<NSData>.fromOpaque(pointer).takeUnretainedValue() as Data)
}

private func text(_ pointer: UnsafeRawPointer) -> String {
    Unmanaged<NSString>.fromOpaque(pointer).takeUnretainedValue() as String
}

private func give(_ value: String, _ out: UnsafeMutablePointer<UnsafeRawPointer?>?) {
    guard let out else { return }
    out.pointee = UnsafeRawPointer(Unmanaged.passRetained(value as NSString).autorelease().toOpaque())
}

/// The status a credential request ends with.
private func osStatus(_ status: CredentialStatus) -> OSStatus {
    switch status {
    case .success: return success
    case .unimplemented: return unimplemented
    case .io: return OSStatus(errSecIO)
    case .notFound: return OSStatus(errSecItemNotFound)
    }
}

private func save(_ domain: Int, _ ssid: [UInt8], enterprise: Bool, _ value: [UInt8]?) -> OSStatus {
    osStatus(WL.credentials.save(domain: domain, ssid: ssid, enterprise: enterprise, value))
}

private func findPassword(_ domain: Int, _ ssid: [UInt8], _ password: UnsafeMutablePointer<UnsafeRawPointer?>?) -> OSStatus {
    var bytes: [UInt8] = []
    let status = WL.credentials.load(domain: domain, ssid: ssid, enterprise: false, into: &bytes)
    if status == .success { give(String(decoding: bytes, as: UTF8.self), password) }
    return osStatus(status)
}

private func findCredentials(_ domain: Int, _ ssid: [UInt8], _ username: UnsafeMutablePointer<UnsafeRawPointer?>?, _ password: UnsafeMutablePointer<UnsafeRawPointer?>?) -> OSStatus {
    var bytes: [UInt8] = []
    let status = WL.credentials.load(domain: domain, ssid: ssid, enterprise: true, into: &bytes)
    if status == .success {
        let (user, pass) = CredentialStore.split(bytes)
        give(user, username)
        give(pass, password)
    }
    return osStatus(status)
}

private func join(_ username: String?, _ password: String?) -> [UInt8] { CredentialStore.joined(username: username, password: password) }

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

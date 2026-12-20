import Foundation
import CTKP

/// Hands out an object as a counted reference the caller releases with `CFRelease`.
func retainedReference(_ object: AnyObject) -> UnsafeRawPointer {
    UnsafeRawPointer(Unmanaged.passRetained(object).toOpaque())
}

/// The object a reference names, without taking a count.
func object<T: AnyObject>(_ reference: UnsafeRawPointer, as type: T.Type) -> T {
    Unmanaged<T>.fromOpaque(reference).takeUnretainedValue()
}

/// The behavior behind a network reference: a record, a password kept only in memory, and dates.
final class WiFiNetworkObject: NSObject, @unchecked Sendable {
    private let lock = NSLock()
    private var record: [String: Any]
    private var storedPassword: String?
    private var dates: [Int: NSDate] = [:]
    /// The name as a string the object owns, so that a getter can return it unretained.
    let name: NSString?

    init(record: [String: Any]) {
        self.record = record
        if let text = record["SSID_STR"] as? String {
            name = text as NSString
        } else if let data = record["SSID"] as? Data {
            name = String(data: data, encoding: .utf8).map { $0 as NSString }
        } else {
            name = nil
        }
        super.init()
    }

    /// A network made from what the platform reported.
    convenience init(_ found: PlatformNetwork) {
        var record: [String: Any] = [
            "SSID_STR": found.ssid,
            "SSID": Data(found.ssid.utf8),
            "BSSID": found.bssid,
            "CHANNEL": found.channel,
            "RSSI": found.rssi,
            "AP_MODE": 2,
        ]
        record["CAPABILITIES"] = 0x01 | (found.security == .open ? 0 : 0x10)
        func suites(group: Int, unicast: Int, auth: Int, prefix: String) -> [String: Any] {
            ["IE_KEY_\(prefix)_MCIPHER": group, "IE_KEY_\(prefix)_UCIPHERS": [unicast], "IE_KEY_\(prefix)_AUTHSELS": [auth]]
        }
        switch found.security {
        case .wpaPersonal: record["WPA_IE"] = suites(group: 2, unicast: 2, auth: 2, prefix: "WPA")
        case .wpa2Personal: record["RSN_IE"] = suites(group: 4, unicast: 4, auth: 2, prefix: "RSN")
        case .wpa3Personal: record["RSN_IE"] = suites(group: 4, unicast: 4, auth: 8, prefix: "RSN")
        case .enterprise: record["RSN_IE"] = suites(group: 4, unicast: 4, auth: 1, prefix: "RSN")
        default: break
        }
        self.init(record: record)
    }

    var recordCopy: [String: Any] {
        lock.lock()
        defer { lock.unlock() }
        return record
    }

    var requiresPassword: Bool {
        lock.lock()
        defer { lock.unlock() }
        if let flags = (record["CAPABILITIES"] as? NSNumber)?.intValue, flags & 0x10 != 0 { return true }
        return record["RSN_IE"] != nil || record["WPA_IE"] != nil
    }

    var password: String? {
        get { lock.lock(); defer { lock.unlock() }; return storedPassword }
        set { lock.lock(); storedPassword = newValue; lock.unlock() }
    }

    func date(kind: Int) -> NSDate? {
        lock.lock()
        defer { lock.unlock() }
        return dates[kind]
    }

    func setDate(_ date: NSDate?, kind: Int) {
        lock.lock()
        dates[kind] = date
        lock.unlock()
    }
}

/// Makes a network from a record dictionary.
@c(WiFiNetworkCreate)
public func createNetwork(_ allocator: UnsafeRawPointer?, _ record: UnsafeRawPointer) -> UnsafeRawPointer? {
    guard let dictionary = Unmanaged<NSDictionary>.fromOpaque(record).takeUnretainedValue() as? [String: Any] else { return nil }
    return retainedReference(WiFiNetworkObject(record: dictionary))
}

/// Returns a copy of the network's record.
@c(WiFiNetworkCopyRecord)
public func copyNetworkRecord(_ network: UnsafeRawPointer) -> UnsafeRawPointer? {
    retainedReference(object(network, as: WiFiNetworkObject.self).recordCopy as NSDictionary)
}

/// Returns the network's name, owned by the network.
@c(WiFiNetworkGetSSID)
public func networkSSID(_ network: UnsafeRawPointer) -> UnsafeRawPointer? {
    object(network, as: WiFiNetworkObject.self).name.map { UnsafeRawPointer(Unmanaged.passUnretained($0).toOpaque()) }
}

/// Tells whether joining the network takes a password.
@c(WiFiNetworkRequiresPassword)
public func networkRequiresPassword(_ network: UnsafeRawPointer) -> UInt8 {
    object(network, as: WiFiNetworkObject.self).requiresPassword ? 1 : 0
}

/// Returns the password set on the network, or null.
@c(WiFiNetworkCopyPassword)
public func copyNetworkPassword(_ network: UnsafeRawPointer) -> UnsafeRawPointer? {
    object(network, as: WiFiNetworkObject.self).password.map { retainedReference($0 as NSString) }
}

/// Sets the network's password in memory.
@c(WiFiNetworkSetPassword)
public func setNetworkPassword(_ network: UnsafeRawPointer, _ password: UnsafeRawPointer) -> UInt8 {
    object(network, as: WiFiNetworkObject.self).password = Unmanaged<NSString>.fromOpaque(password).takeUnretainedValue() as String
    return 1
}

/// Forgets the network's password.
@c(WiFiNetworkRemovePassword)
public func removeNetworkPassword(_ network: UnsafeRawPointer) {
    object(network, as: WiFiNetworkObject.self).password = nil
}

/// Returns one of the network's dates, or null.
@c(WiFiNetworkGetAssociationDate)
public func networkAssociationDate(_ network: UnsafeRawPointer, _ kind: Int32) -> UnsafeRawPointer? {
    object(network, as: WiFiNetworkObject.self).date(kind: Int(kind)).map { UnsafeRawPointer(Unmanaged.passUnretained($0).toOpaque()) }
}

/// Sets or clears one of the network's dates.
@c(WiFiNetworkSetAssociationDate)
public func setNetworkAssociationDate(_ network: UnsafeRawPointer, _ kind: Int32, _ date: UnsafeRawPointer?) {
    let value = date.map { Unmanaged<NSDate>.fromOpaque($0).takeUnretainedValue().copy() as! NSDate }
    object(network, as: WiFiNetworkObject.self).setDate(value, kind: Int(kind))
}

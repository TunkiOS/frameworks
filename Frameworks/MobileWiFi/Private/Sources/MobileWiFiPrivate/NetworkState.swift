#if canImport(FoundationEssentials)
import FoundationEssentials
import class Foundation.NSDate
import class Foundation.NSNumber
import class Foundation.NSString
import class Foundation.NSLock
#else
import Foundation
#endif

/// The behavior behind a network reference: a record, a password kept only in memory, and dates.
public final class WiFiNetworkState: @unchecked Sendable {
    private let lock = NSLock()
    private var record: [String: Any]
    private var storedPassword: String?
    private var dates: [Int: NSDate] = [:]
    /// The name as a string the object owns, so that a getter can return it unretained.
    public let name: NSString?

    /// Creates state from a network record.
    public init(record: [String: Any]) {
        self.record = record
        if let text = record["SSID_STR"] as? String {
            name = text as NSString
        } else if let data = record["SSID"] as? Data {
            name = String(data: data, encoding: .utf8).map { $0 as NSString }
        } else {
            name = nil
        }
    }

    /// Copies the network record.
    public var recordCopy: [String: Any] {
        lock.lock()
        defer { lock.unlock() }
        return record
    }

    /// Reports whether the record requires a password.
    public var requiresPassword: Bool {
        lock.lock()
        defer { lock.unlock() }
        if let flags = (record["CAPABILITIES"] as? NSNumber)?.intValue, flags & 0x10 != 0 { return true }
        return record["RSN_IE"] != nil || record["WPA_IE"] != nil
    }

    /// Password kept in memory.
    public var password: String? {
        get { lock.lock(); defer { lock.unlock() }; return storedPassword }
        set { lock.lock(); storedPassword = newValue; lock.unlock() }
    }

    /// Finds an association date by kind.
    public func date(kind: Int) -> NSDate? {
        lock.lock()
        defer { lock.unlock() }
        return dates[kind]
    }

    /// Sets or clears an association date by kind.
    public func setDate(_ date: NSDate?, kind: Int) {
        lock.lock()
        dates[kind] = date
        lock.unlock()
    }
}

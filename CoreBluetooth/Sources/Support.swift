import Foundation
import CTKP

// Helpers shared by the framework's classes: errors, identifiers and
// Bluetooth UUID text.

/// Builds an error in the framework's own domain.
func makeError(_ code: CBError.Code, _ message: String? = nil) -> NSError {
    var info: [String: Any] = [:]
    if let message { info[NSLocalizedDescriptionKey] = message }
    return NSError(domain: CBErrorDomain, code: code.rawValue, userInfo: info)
}

/// Turns a platform status into the framework error that best describes it.
func makeError(_ status: TKPStatus, failure: CBError.Code = .unknown) -> NSError {
    switch status {
    case .unsupported: return makeError(.operationNotSupported)
    case .invalid: return makeError(.invalidParameters)
    case .noMemory: return makeError(.outOfSpace)
    default: return makeError(failure)
    }
}

/// Hex digits of a byte string, upper case.
func hexText(_ bytes: [UInt8]) -> String {
    let digits = Array("0123456789ABCDEF")
    var text = ""
    text.reserveCapacity(bytes.count * 2)
    for byte in bytes {
        text.append(digits[Int(byte >> 4)])
        text.append(digits[Int(byte & 15)])
    }
    return text
}

/// The bytes a run of hex digits names, or nil if a character is not a hex digit or the count is odd.
func hexBytes(_ text: String) -> [UInt8]? {
    let digits = Array(text.utf8)
    guard digits.count % 2 == 0 else { return nil }
    func value(_ c: UInt8) -> UInt8? {
        switch c {
        case 0x30...0x39: return c - 0x30
        case 0x41...0x46: return c - 0x41 + 10
        case 0x61...0x66: return c - 0x61 + 10
        default: return nil
        }
    }
    var bytes: [UInt8] = []
    bytes.reserveCapacity(digits.count / 2)
    var index = 0
    while index < digits.count {
        guard let high = value(digits[index]), let low = value(digits[index + 1]) else { return nil }
        bytes.append(high << 4 | low)
        index += 2
    }
    return bytes
}

/// A reference that does not keep its target alive.
final class WeakBox<T: AnyObject> {
    weak var value: T?
    init(_ value: T) { self.value = value }
}

/// Maps the platform's device names (an address or a platform identifier) to the stable UUIDs the framework shows, and back.
enum DeviceIdentity {
    private static let lock = NSLock()
    private nonisolated(unsafe) static var names: [UUID: String] = [:]

    /// The UUID for a device name: the name itself when it is UUID text, otherwise 128 bits derived from the name, the same every time.
    static func uuid(for name: String) -> UUID {
        let result: UUID
        if let parsed = UUID(uuidString: name) {
            result = parsed
        } else {
            var high: UInt64 = 0xcbf2_9ce4_8422_2325
            var low: UInt64 = 0x84222325_cbf29ce4
            for byte in name.utf8 {
                high = (high ^ UInt64(byte)) &* 0x0000_0100_0000_01b3
                low = (low &+ UInt64(byte)) &* 0x9e37_79b9_7f4a_7c15
                low ^= low >> 29
            }
            var bytes = [UInt8](repeating: 0, count: 16)
            for index in 0..<8 {
                bytes[index] = UInt8(truncatingIfNeeded: high >> UInt64(56 - index * 8))
                bytes[8 + index] = UInt8(truncatingIfNeeded: low >> UInt64(56 - index * 8))
            }
            bytes[6] = bytes[6] & 0x0F | 0x50
            bytes[8] = bytes[8] & 0x3F | 0x80
            result = UUID(uuid: (bytes[0], bytes[1], bytes[2], bytes[3], bytes[4], bytes[5], bytes[6], bytes[7],
                                 bytes[8], bytes[9], bytes[10], bytes[11], bytes[12], bytes[13], bytes[14], bytes[15]))
        }
        lock.lock()
        names[result] = name
        lock.unlock()
        return result
    }

    /// The device name a UUID was made from, if this process has seen it.
    static func name(for uuid: UUID) -> String? {
        lock.lock()
        defer { lock.unlock() }
        return names[uuid]
    }
}

/// Runs `body` with C strings for each string, which stay valid for the call.
func withCStrings<R>(_ strings: [String], _ body: (UnsafePointer<UnsafePointer<CChar>?>?, Int) -> R) -> R {
    var pointers: [UnsafePointer<CChar>?] = strings.map { UnsafePointer(strdup($0)) }
    defer { for pointer in pointers { free(UnsafeMutablePointer(mutating: pointer)) } }
    if pointers.isEmpty { return body(nil, 0) }
    return pointers.withUnsafeMutableBufferPointer { buffer in
        body(UnsafePointer(buffer.baseAddress), buffer.count)
    }
}

/// Copies bytes at a pointer into an array.
func bytesOf(_ pointer: UnsafePointer<UInt8>?, _ length: Int) -> [UInt8] {
    guard let pointer, length > 0 else { return [] }
    return Array(UnsafeBufferPointer(start: pointer, count: length))
}

import Foundation

private let baseSuffix: [UInt8] = [0x00, 0x00, 0x10, 0x00, 0x80, 0x00, 0x00, 0x80, 0x5F, 0x9B, 0x34, 0xFB]

/// Hex digits of a byte string, upper case.
public func hexText(_ bytes: [UInt8]) -> String {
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
public func hexBytes(_ text: String) -> [UInt8]? {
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

/// Shortens a 128-bit UUID built on the Bluetooth base UUID to its 16-bit or 32-bit form.
public func shortenedBluetoothUUID(_ bytes: [UInt8]) -> [UInt8] {
    guard bytes.count == 16, Array(bytes[4...]) == baseSuffix else { return bytes }
    if bytes[0] == 0 && bytes[1] == 0 { return Array(bytes[2..<4]) }
    return Array(bytes[0..<4])
}


/// Formats a valid two-, four-, or sixteen-byte Bluetooth UUID.
public func bluetoothUUIDText(_ bytes: [UInt8]) -> String {
    switch bytes.count {
    case 2, 4: return hexText(bytes)
    default:
        let text = hexText(bytes)
        let chars = Array(text)
        func part(_ range: Range<Int>) -> String { String(chars[range]) }
        return [part(0..<8), part(8..<12), part(12..<16), part(16..<20), part(20..<32)].joined(separator: "-")
    }
}

/// Expands a valid short or full Bluetooth UUID into a Foundation UUID.
public func expandedBluetoothUUID(_ bytes: [UInt8]) -> UUID {
    var full: [UInt8]
    switch bytes.count {
    case 2: full = [0, 0] + bytes + baseSuffix
    case 4: full = bytes + baseSuffix
    default: full = bytes
    }
    return UUID(uuid: (full[0], full[1], full[2], full[3], full[4], full[5], full[6], full[7],
                       full[8], full[9], full[10], full[11], full[12], full[13], full[14], full[15]))
}

/// Maps the platform's device names (an address or a platform identifier) to the stable UUIDs the framework shows, and back.
public enum DeviceIdentity {
    private static let lock = NSLock()
    private nonisolated(unsafe) static var names: [UUID: String] = [:]

    /// The UUID for a device name: the name itself when it is UUID text, otherwise 128 bits derived from the name, the same every time.
    public static func uuid(for name: String) -> UUID {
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
    public static func name(for uuid: UUID) -> String? {
        lock.lock()
        defer { lock.unlock() }
        return names[uuid]
    }
}


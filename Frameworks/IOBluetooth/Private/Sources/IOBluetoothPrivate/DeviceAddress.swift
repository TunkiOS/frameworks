/// The six bytes that name a Bluetooth device.
public struct DeviceAddress: Hashable, Sendable {
    public let bytes: [UInt8]

    public init?(bytes: [UInt8]) {
        guard bytes.count == 6 else { return nil }
        self.bytes = bytes
    }

    /// Reads an address of two digits for each byte, with any one character between them, or none.
    ///
    /// QUIRK: what follows the sixth byte is not looked at, and a byte of one digit is not read, as on macOS 27.
    /// Pinned by `addresses`.
    public init?(_ text: String) {
        let characters = Array(text)
        var bytes: [UInt8] = [], next = 0
        while bytes.count < 6 {
            if next < characters.count, !bytes.isEmpty, !characters[next].isHexDigit { next += 1 }
            guard next + 1 < characters.count, let high = characters[next].hexDigitValue, let low = characters[next + 1].hexDigitValue
            else { return nil }
            bytes.append(UInt8(high << 4 | low))
            next += 2
        }
        self.bytes = bytes
    }

    public func text(separator: String = "-") -> String { bytes.map(hexadecimal).joined(separator: separator) }
}

/// A byte's two digits.
func hexadecimal(_ byte: UInt8) -> String { (byte < 16 ? "0" : "") + String(byte, radix: 16) }

/// The number that says what kind of device one is.
public struct ClassOfDevice: Equatable, Sendable {
    /// Finds any class: '****'.
    public static let any: UInt32 = 0x2A2A_2A2A

    public var rawValue: UInt32
    public init(rawValue: UInt32) { self.rawValue = rawValue }

    public var services: UInt32 { rawValue >> 13 & 0x7FF }
    public var major: UInt32 { rawValue >> 8 & 0x1F }
    public var minor: UInt32 { rawValue >> 2 & 0x3F }
}

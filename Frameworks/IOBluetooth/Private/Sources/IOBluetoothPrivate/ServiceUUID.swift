/// The identifier of a service or a protocol, of 2, 4 or 16 bytes.
public struct ServiceUUID: Sendable {
    /// What the short forms stand for: they are the first bytes of this one, by the Bluetooth specification.
    private static let base: [UInt8] = [0, 0, 0, 0, 0, 0, 0x10, 0, 0x80, 0, 0, 0x80, 0x5F, 0x9B, 0x34, 0xFB]

    public let bytes: [UInt8]

    public init?(bytes: [UInt8]) {
        guard [2, 4, 16].contains(bytes.count) else { return nil }
        self.bytes = bytes
    }

    public init(_ short: UInt16) { bytes = [UInt8(short >> 8), UInt8(truncatingIfNeeded: short)] }

    /// Reads an identifier of 4, 8 or 32 digits, the last with or without hyphens.
    public init?(text: String) {
        let digits = text.filter { $0 != "-" }.compactMap(\.hexDigitValue)
        guard digits.count == text.filter({ $0 != "-" }).count, digits.count % 2 == 0 else { return nil }
        self.init(bytes: stride(from: 0, to: digits.count, by: 2).map { UInt8(digits[$0] << 4 | digits[$0 + 1]) })
    }

    /// The digits of the form of 16 bytes, with hyphens.
    public var text: String {
        let digits = full.map(hexadecimal)
        return [0..<4, 4..<6, 6..<8, 8..<10, 10..<16].map { digits[$0].joined() }.joined(separator: "-")
    }

    /// The form of 16 bytes.
    public var full: [UInt8] {
        switch bytes.count {
        case 2: [0, 0] + bytes + ServiceUUID.base[4...]
        case 4: bytes + ServiceUUID.base[4...]
        default: bytes
        }
    }

    /// The same identifier in more bytes. There is none in fewer, even where the short form would do.
    public func widened(to length: Int) -> ServiceUUID? {
        guard length >= bytes.count else { return nil }
        return ServiceUUID(bytes: Array(full[(length == 2 ? 2 : 0)..<(length == 16 ? 16 : 4)])).flatMap { $0.bytes.count == length ? $0 : nil }
    }
}

extension ServiceUUID: Hashable {
    /// Two forms of one identifier are equal.
    public static func == (one: ServiceUUID, other: ServiceUUID) -> Bool { one.full == other.full }
    public func hash(into hasher: inout Hasher) { hasher.combine(full) }
}

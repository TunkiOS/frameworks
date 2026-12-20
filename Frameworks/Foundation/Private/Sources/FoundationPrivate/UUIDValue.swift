/// A UUID's immutable 16-byte value in network order.
public struct UUIDValue: Equatable, Hashable, Sendable {
    public let bytes: [UInt8]

    public init?(bytes: [UInt8]) {
        guard bytes.count == 16 else { return nil }
        self.bytes = bytes
    }

    public init() {
        var bytes = (0..<16).map { _ in UInt8.random(in: 0...255) }
        bytes[6] = (bytes[6] & 0x0F) | 0x40
        bytes[8] = (bytes[8] & 0x3F) | 0x80
        self.bytes = bytes
    }

    public init?(string: String) {
        let digits = Array(string.utf8)
        guard digits.count == 36, [8, 13, 18, 23].allSatisfy({ digits[$0] == 45 }) else { return nil }
        var bytes: [UInt8] = []
        var offset = 0
        func number(_ ascii: UInt8) -> UInt8? {
            switch ascii {
            case 48...57: return ascii - 48
            case 65...70: return ascii - 55
            case 97...102: return ascii - 87
            default: return nil
            }
        }
        while offset < digits.count {
            if offset == 8 || offset == 13 || offset == 18 || offset == 23 { offset += 1; continue }
            guard let high = number(digits[offset]), let low = number(digits[offset + 1]) else { return nil }
            bytes.append(high << 4 | low)
            offset += 2
        }
        self.bytes = bytes
    }

    public var string: String {
        let digits = Array("0123456789ABCDEF".utf8)
        var result: [UInt8] = []
        result.reserveCapacity(36)
        for (index, byte) in bytes.enumerated() {
            if index == 4 || index == 6 || index == 8 || index == 10 { result.append(45) }
            result.append(digits[Int(byte >> 4)])
            result.append(digits[Int(byte & 15)])
        }
        return String(decoding: result, as: UTF8.self)
    }

    public func compare(_ other: Self) -> Int {
        for (left, right) in zip(bytes, other.bytes) where left != right {
            return left < right ? -1 : 1
        }
        return 0
    }
}

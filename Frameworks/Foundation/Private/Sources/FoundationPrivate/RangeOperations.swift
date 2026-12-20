/// A range of unsigned indexes in the framework's public range ABI.
public struct RangeValue: Equatable, Sendable {
    /// The first index.
    public var location: UInt
    /// The number of indexes in the range.
    public var length: UInt

    /// Creates a range.
    public init(location: UInt, length: UInt) {
        self.location = location
        self.length = length
    }

    /// The index immediately after the range.
    public var end: UInt { location &+ length }

    /// The smallest range covering both arguments.
    public func union(_ other: RangeValue) -> RangeValue {
        let start = min(location, other.location)
        let finish = max(end, other.end)
        return RangeValue(location: start, length: finish &- start)
    }

    /// The indexes common to both ranges, or the empty zero range.
    public func intersection(_ other: RangeValue) -> RangeValue {
        let start = max(location, other.location)
        let finish = min(end, other.end)
        return finish > start ? RangeValue(location: start, length: finish - start)
            : RangeValue(location: 0, length: 0)
    }

    /// The range's standard brace-delimited representation.
    public var string: String { "{\(location), \(length)}" }

    /// Reads the first two unsigned integers in a string.
    public init(string: String) {
        let bytes = Array(string.utf8)
        var cursor = 0
        location = Self.readInteger(bytes, cursor: &cursor)
        length = Self.readInteger(bytes, cursor: &cursor)
    }

    // QUIRK: The SDK runtime recognizes octal and hexadecimal integer prefixes,
    // saturates overflow, and resumes scanning at the first unconsumed byte.
    // Observed with NSRangeFromString on macOS 27.0.1; RangeStringABI pins it.
    private static func readInteger(_ bytes: [UInt8], cursor: inout Int) -> UInt {
        while cursor < bytes.count && !(48...57).contains(bytes[cursor]) {
            cursor += 1
        }
        guard cursor < bytes.count else { return 0 }

        var radix: UInt = 10
        if bytes[cursor] == 48 {
            radix = 8
            if cursor + 2 < bytes.count,
               bytes[cursor + 1] == 120 || bytes[cursor + 1] == 88,
               let digit = digitValue(bytes[cursor + 2]), digit < 16 {
                radix = 16
                cursor += 2
            }
        }

        var result: UInt = 0
        while cursor < bytes.count, let digit = digitValue(bytes[cursor]), digit < radix {
            let (scaled, multiplyOverflow) = result.multipliedReportingOverflow(by: radix)
            let (next, addOverflow) = scaled.addingReportingOverflow(digit)
            result = multiplyOverflow || addOverflow ? .max : next
            cursor += 1
        }
        return result
    }

    private static func digitValue(_ byte: UInt8) -> UInt? {
        switch byte {
        case 48...57: return UInt(byte - 48)
        case 65...70: return UInt(byte - 65 + 10)
        case 97...102: return UInt(byte - 97 + 10)
        default: return nil
        }
    }
}

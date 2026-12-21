#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif

// A reader for the binary property list format ("bplist00"): a header, the
// objects, a table of their offsets, and a 32-byte trailer that says where
// the table is and how wide its entries and object references are. Compiled
// models are keyed archives stored in this format.

/// A value read from a binary property list.
public indirect enum PropertyListValue: Hashable, Sendable {
    /// The null marker.
    case null
    /// A boolean.
    case bool(Bool)
    /// An integer of up to 64 bits.
    case integer(Int64)
    /// A floating-point number.
    case real(Double)
    /// A date, as seconds since 1 January 2001 UTC.
    case date(Double)
    /// Raw bytes.
    case data([UInt8])
    /// Text.
    case string(String)
    /// A reference to another object of a keyed archive, by index.
    case uid(UInt64)
    /// An ordered list.
    case array([PropertyListValue])
    /// An unordered collection, kept in the order it was written.
    case set([PropertyListValue])
    /// Key-value pairs, kept in the order they were written.
    case dictionary([(key: PropertyListValue, value: PropertyListValue)])

    /// The text of a string value.
    public var stringValue: String? {
        if case .string(let text) = self { return text }
        return nil
    }

    /// An integer, boolean or whole real value as an integer.
    public var integerValue: Int64? {
        switch self {
        case .integer(let value): return value
        case .bool(let flag): return flag ? 1 : 0
        case .real(let value) where value.rounded() == value && abs(value) < 9.2e18: return Int64(value)
        default: return nil
        }
    }

    /// A number or boolean as a boolean.
    public var boolValue: Bool? {
        switch self {
        case .bool(let flag): return flag
        case .integer(let value): return value != 0
        case .real(let value): return value != 0
        default: return nil
        }
    }

    /// The value stored under a string key of a dictionary.
    public subscript(key: String) -> PropertyListValue? {
        guard case .dictionary(let entries) = self else { return nil }
        return entries.first { $0.key == .string(key) }?.value
    }

    /// Whether two values are the same, dictionaries entry by entry in order.
    public static func == (lhs: PropertyListValue, rhs: PropertyListValue) -> Bool {
        switch (lhs, rhs) {
        case (.null, .null): return true
        case (.bool(let a), .bool(let b)): return a == b
        case (.integer(let a), .integer(let b)): return a == b
        case (.real(let a), .real(let b)): return a == b
        case (.date(let a), .date(let b)): return a == b
        case (.data(let a), .data(let b)): return a == b
        case (.string(let a), .string(let b)): return a == b
        case (.uid(let a), .uid(let b)): return a == b
        case (.array(let a), .array(let b)): return a == b
        case (.set(let a), .set(let b)): return a == b
        case (.dictionary(let a), .dictionary(let b)):
            return a.count == b.count && zip(a, b).allSatisfy { $0.key == $1.key && $0.value == $1.value }
        default: return false
        }
    }

    /// Hashes the value; a dictionary by its keys.
    public func hash(into hasher: inout Hasher) {
        switch self {
        case .null: hasher.combine(0)
        case .bool(let flag): hasher.combine(flag)
        case .integer(let value): hasher.combine(value)
        case .real(let value): hasher.combine(value)
        case .date(let value): hasher.combine(value)
        case .data(let bytes): hasher.combine(bytes)
        case .string(let text): hasher.combine(text)
        case .uid(let index): hasher.combine(index)
        case .array(let items), .set(let items): hasher.combine(items)
        case .dictionary(let entries):
            hasher.combine(entries.count)
            for entry in entries { hasher.combine(entry.key) }
        }
    }
}

/// Why a binary property list could not be read.
public enum PropertyListError: Error, Equatable, Sendable {
    /// The bytes do not start with the binary property list header.
    case notBinaryPropertyList
    /// The trailer, offset table or an object runs outside the bytes.
    case truncated
    /// An object marker this reader does not know.
    case unknownMarker(UInt8)
    /// A container refers back to itself.
    case cyclicReference
}

/// Parses binary property lists.
public struct BinaryPropertyListReader {
    private let bytes: [UInt8]
    private var offsets: [Int] = []
    private var referenceSize = 0
    private var topObject = 0

    /// Prepares to read the given bytes, checking the header and trailer.
    public init(bytes: [UInt8]) throws(PropertyListError) {
        self.bytes = bytes
        let header: [UInt8] = Array("bplist0".utf8)
        guard bytes.count >= 40, Array(bytes[0..<7]) == header else { throw .notBinaryPropertyList }
        let trailer = bytes.count - 32
        let offsetSize = Int(bytes[trailer + 6])
        referenceSize = Int(bytes[trailer + 7])
        let count = try integer(at: trailer + 8, width: 8)
        topObject = try integer(at: trailer + 16, width: 8)
        let tableStart = try integer(at: trailer + 24, width: 8)
        guard offsetSize > 0, referenceSize > 0, count >= 0, count < bytes.count,
              tableStart + count * offsetSize <= trailer else { throw .truncated }
        offsets.reserveCapacity(count)
        for index in 0..<count {
            offsets.append(try integer(at: tableStart + index * offsetSize, width: offsetSize))
        }
        guard topObject < count else { throw .truncated }
    }

    /// Prepares to read the given data.
    public init(data: Data) throws(PropertyListError) {
        try self.init(bytes: [UInt8](data))
    }

    /// The top object, with every reference resolved.
    public func read() throws(PropertyListError) -> PropertyListValue {
        var visiting = Set<Int>()
        return try object(topObject, visiting: &visiting)
    }

    private func integer(at position: Int, width: Int) throws(PropertyListError) -> Int {
        guard position >= 0, width <= 8, position + width <= bytes.count else { throw .truncated }
        var value: UInt64 = 0
        for byte in bytes[position..<(position + width)] { value = value << 8 | UInt64(byte) }
        guard value <= UInt64(Int.max) else { throw .truncated }
        return Int(value)
    }

    /// The length in an object's low nibble, or in the integer that follows
    /// it when the nibble is 0xF. Returns the length and where the payload starts.
    private func length(_ marker: UInt8, at position: Int) throws(PropertyListError) -> (Int, Int) {
        let nibble = Int(marker & 0x0F)
        guard nibble == 0x0F else { return (nibble, position + 1) }
        guard position + 1 < bytes.count else { throw .truncated }
        let sizeMarker = bytes[position + 1]
        guard sizeMarker & 0xF0 == 0x10 else { throw .unknownMarker(sizeMarker) }
        let width = 1 << Int(sizeMarker & 0x0F)
        return (try integer(at: position + 2, width: width), position + 2 + width)
    }

    private func object(_ index: Int, visiting: inout Set<Int>) throws(PropertyListError) -> PropertyListValue {
        guard index >= 0, index < offsets.count else { throw .truncated }
        let position = offsets[index]
        guard position < bytes.count else { throw .truncated }
        let marker = bytes[position]
        switch marker >> 4 {
        case 0x0:
            switch marker {
            case 0x00: return .null
            case 0x08: return .bool(false)
            case 0x09: return .bool(true)
            default: throw .unknownMarker(marker)
            }
        case 0x1:
            let width = 1 << Int(marker & 0x0F)
            guard position + 1 + width <= bytes.count else { throw .truncated }
            // Eight-byte integers are signed; sixteen-byte ones keep their low half.
            let start = width > 8 ? position + 1 + width - 8 : position + 1
            var value: UInt64 = 0
            for byte in bytes[start..<(position + 1 + width)] { value = value << 8 | UInt64(byte) }
            return .integer(Int64(bitPattern: value))
        case 0x2:
            let width = 1 << Int(marker & 0x0F)
            return .real(try real(at: position + 1, width: width))
        case 0x3:
            guard marker == 0x33 else { throw .unknownMarker(marker) }
            return .date(try real(at: position + 1, width: 8))
        case 0x4:
            let (count, start) = try length(marker, at: position)
            guard start + count <= bytes.count else { throw .truncated }
            return .data(Array(bytes[start..<(start + count)]))
        case 0x5:
            let (count, start) = try length(marker, at: position)
            guard start + count <= bytes.count else { throw .truncated }
            return .string(String(decoding: bytes[start..<(start + count)], as: UTF8.self))
        case 0x6:
            let (count, start) = try length(marker, at: position)
            guard start + count * 2 <= bytes.count else { throw .truncated }
            var units: [UInt16] = []
            units.reserveCapacity(count)
            for unit in 0..<count {
                units.append(UInt16(bytes[start + unit * 2]) << 8 | UInt16(bytes[start + unit * 2 + 1]))
            }
            return .string(String(decoding: units, as: UTF16.self))
        case 0x8:
            let width = Int(marker & 0x0F) + 1
            return .uid(UInt64(try integer(at: position + 1, width: width)))
        case 0xA, 0xC:
            let (count, start) = try length(marker, at: position)
            let items = try references(count, at: start, visiting: &visiting, owner: index)
            return marker >> 4 == 0xA ? .array(items) : .set(items)
        case 0xD:
            let (count, start) = try length(marker, at: position)
            let keys = try references(count, at: start, visiting: &visiting, owner: index)
            let values = try references(count, at: start + count * referenceSize, visiting: &visiting, owner: index)
            return .dictionary(zip(keys, values).map { (key: $0, value: $1) })
        default:
            throw .unknownMarker(marker)
        }
    }

    private func references(_ count: Int, at start: Int, visiting: inout Set<Int>,
                            owner: Int) throws(PropertyListError) -> [PropertyListValue] {
        guard visiting.insert(owner).inserted else { throw .cyclicReference }
        defer { visiting.remove(owner) }
        var items: [PropertyListValue] = []
        items.reserveCapacity(count)
        for item in 0..<count {
            let reference = try integer(at: start + item * referenceSize, width: referenceSize)
            items.append(try object(reference, visiting: &visiting))
        }
        return items
    }

    private func real(at position: Int, width: Int) throws(PropertyListError) -> Double {
        guard position + width <= bytes.count else { throw .truncated }
        var bits: UInt64 = 0
        for byte in bytes[position..<(position + width)] { bits = bits << 8 | UInt64(byte) }
        switch width {
        case 4: return Double(Float(bitPattern: UInt32(truncatingIfNeeded: bits)))
        case 8: return Double(bitPattern: bits)
        default: throw .unknownMarker(UInt8(0x20 | width.trailingZeroBitCount))
        }
    }
}

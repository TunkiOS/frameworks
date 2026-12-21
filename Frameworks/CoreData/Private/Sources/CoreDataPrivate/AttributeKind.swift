#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif
import CoreModel

/// The kind of value an attribute holds; the raw values are those of `NSAttributeType`.
public enum AttributeKind: UInt, Sendable, CaseIterable {
    /// No fixed kind: the value is kept in memory and never stored.
    case undefined = 0
    /// A 16-bit integer.
    case integer16 = 100
    /// A 32-bit integer.
    case integer32 = 200
    /// A 64-bit integer.
    case integer64 = 300
    /// A decimal number.
    case decimal = 400
    /// A double-precision floating-point number.
    case double = 500
    /// A single-precision floating-point number.
    case float = 600
    /// Text.
    case string = 700
    /// A boolean.
    case boolean = 800
    /// A point in time.
    case date = 900
    /// Raw bytes.
    case binaryData = 1000
    /// A UUID.
    case uuid = 1100
    /// A URL.
    case uri = 1200
    /// Any object, stored as the bytes a transformer turns it into.
    case transformable = 1800
    /// A managed object ID.
    case objectID = 2000
    /// A group of named attributes.
    case composite = 2100

    /// The kind for a raw value, treating unknown values as undefined.
    public init(code: UInt) {
        self = AttributeKind(rawValue: code) ?? .undefined
    }

    /// Whether values of this kind are written to a store.
    public var isStored: Bool {
        self != .undefined && self != .objectID
    }

    /// The CoreModel type a store keeps this kind as.
    public var storedType: AttributeType {
        switch self {
        case .integer16: return .int16
        case .integer32: return .int32
        case .integer64: return .int64
        case .decimal: return .decimal
        case .double: return .double
        case .float: return .float
        case .boolean: return .bool
        case .date: return .date
        case .binaryData, .transformable: return .data
        case .uuid: return .uuid
        case .uri: return .url
        case .string, .undefined, .objectID, .composite: return .string
        }
    }

    /// The Foundation class name a program sees for values of this kind, where there is one.
    public var valueClassName: String? {
        switch self {
        case .integer16, .integer32, .integer64, .double, .float, .boolean: return "NSNumber"
        case .decimal: return "NSDecimalNumber"
        case .string: return "NSString"
        case .date: return "NSDate"
        case .binaryData: return "NSData"
        case .uuid: return "NSUUID"
        case .uri: return "NSURL"
        default: return nil
        }
    }

    /// A value converted to this kind where the conversion keeps its meaning;
    /// null when it does not.
    public func coerce(_ value: AttributeValue) -> AttributeValue {
        switch (self, value) {
        case (_, .null): return .null
        case (.integer16, _): return value.integerValue.map { .int16(Int16(truncatingIfNeeded: $0)) } ?? .null
        case (.integer32, _): return value.integerValue.map { .int32(Int32(truncatingIfNeeded: $0)) } ?? .null
        case (.integer64, _): return value.integerValue.map { .int64($0) } ?? .null
        case (.double, _): return value.doubleValue.map { .double($0) } ?? .null
        case (.float, _): return value.doubleValue.map { .float(Float($0)) } ?? .null
        case (.boolean, _): return value.integerValue.map { .bool($0 != 0) } ?? .null
        case (.decimal, .decimal): return value
        case (.decimal, _): return value.doubleValue.map { .decimal(Decimal($0)) } ?? .null
        case (.string, .string), (.date, .date), (.binaryData, .data), (.transformable, .data),
             (.uuid, .uuid), (.uri, .url), (.composite, .composite):
            return value
        case (.date, .double(let seconds)): return .date(Date(timeIntervalSinceReferenceDate: seconds))
        case (.uuid, .string(let text)): return UUID(uuidString: text).map(AttributeValue.uuid) ?? .null
        case (.uri, .string(let text)): return URL(string: text).map(AttributeValue.url) ?? .null
        case (.string, _), (.undefined, _), (.objectID, _): return value
        default: return .null
        }
    }
}

/// What deleting an object does to the objects a relationship connects it
/// to; the raw values are those of `NSDeleteRule`.
public enum DeleteRule: UInt, Sendable, CaseIterable {
    /// Nothing: the related objects keep pointing at the deleted one.
    case noAction = 0
    /// The deleted object is removed from the related objects' inverse.
    case nullify = 1
    /// The related objects are deleted too.
    case cascade = 2
    /// The save fails while any related object remains.
    case deny = 3
}

extension AttributeValue {
    /// The value as a whole number, for integer and boolean values and whole floating-point ones.
    var integerValue: Int64? {
        switch self {
        case .int16(let value): return Int64(value)
        case .int32(let value): return Int64(value)
        case .int64(let value): return value
        case .bool(let flag): return flag ? 1 : 0
        case .double(let value): return value.isFinite ? Int64(exactly: value.rounded(.towardZero)) : nil
        case .float(let value): return value.isFinite ? Int64(exactly: Double(value).rounded(.towardZero)) : nil
        case .decimal(let value): return Int64(exactly: doubleOfDecimal(value).rounded(.towardZero))
        default: return nil
        }
    }

    /// The value as a floating-point number, for numeric and boolean values.
    var doubleValue: Double? {
        switch self {
        case .int16(let value): return Double(value)
        case .int32(let value): return Double(value)
        case .int64(let value): return Double(value)
        case .bool(let flag): return flag ? 1 : 0
        case .double(let value): return value
        case .float(let value): return Double(value)
        case .decimal(let value): return doubleOfDecimal(value)
        default: return nil
        }
    }
}

/// A decimal's value as a double, read back from its text, which every Foundation can write.
func doubleOfDecimal(_ value: Decimal) -> Double {
    Double("\(value)") ?? 0
}

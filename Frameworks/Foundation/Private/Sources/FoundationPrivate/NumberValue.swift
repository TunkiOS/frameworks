/// The numeric value and the Objective-C encoding chosen for its storage.
public struct NumberValue: Sendable {
    /// Numeric representations used independently of the object runtime.
    public enum Value: Sendable {
        /// A signed integer.
        case signed(Int64)
        /// An unsigned integer.
        case unsigned(UInt64)
        /// A floating-point value, including promoted single-precision values.
        case double(Double)
        /// A Boolean value.
        case bool(Bool)
    }

    /// The stored numeric representation.
    public let value: Value
    /// The Objective-C C type encoding.
    public let encoding: String

    /// Stores a number with its chosen C representation.
    public init(_ value: Value, encoding: String? = nil) {
        self.value = value
        switch value {
        case .signed: self.encoding = encoding ?? "q"
        case .unsigned(let number): self.encoding = encoding ?? (number <= UInt64(Int64.max) ? "q" : "Q")
        case .double: self.encoding = encoding ?? "d"
        case .bool: self.encoding = "c"
        }
    }

    /// Converts to a signed 64-bit integer.
    public var int64: Int64 {
        switch value {
        case .signed(let number): return number
        case .unsigned(let number): return Int64(bitPattern: number)
        case .double(let number):
            if number.isNaN { return 0 }
            if number >= Double(Int64.max) { return Int64.max }
            if number <= Double(Int64.min) { return Int64.min }
            return Int64(number)
        case .bool(let flag): return flag ? 1 : 0
        }
    }

    /// Converts to an unsigned 64-bit integer.
    public var uint64: UInt64 {
        switch value {
        case .unsigned(let number): return number
        case .double(let number):
            if number.isNaN || number == -.infinity { return 0 }
            if number >= Double(UInt64.max) { return UInt64.max }
            if number < 0 { return UInt64(bitPattern: int64) }
            return UInt64(number)
        case .signed, .bool: return UInt64(bitPattern: int64)
        }
    }

    /// Converts to double precision.
    public var double: Double {
        switch value {
        case .signed(let number): return Double(number)
        case .unsigned(let number): return Double(number)
        case .double(let number): return number
        case .bool(let flag): return flag ? 1 : 0
        }
    }

    /// Tests whether the number is nonzero.
    public var bool: Bool { double != 0 }

    /// Indicates whether the original representation was floating-point.
    public var isFloatingPoint: Bool {
        if case .double = value { return true }
        return false
    }

    /// Formats the number using its stored precision.
    public var description: String {
        switch value {
        case .signed(let number): return String(number)
        case .unsigned(let number): return String(number)
        case .bool(let flag): return flag ? "1" : "0"
        case .double(let number):
            var text = encoding == "f" ? String(Float(number)) : String(number)
            if text.hasSuffix(".0") { text.removeLast(2) }
            return text
        }
    }

    /// Compares signed and unsigned integers without losing their exact bits.
    /// A mixed integer and floating-point comparison uses floating-point operands.
    public func compare(_ other: NumberValue) -> Int {
        if isFloatingPoint || other.isFloatingPoint {
            let left = double, right = other.double
            // QUIRK: NSNumber orders NaN between negative and nonnegative
            // numbers, including between negative and positive zero. This was
            // observed using compare: on macOS 27.0.1.
            if left.isNaN { return right.isNaN ? 0 : right.sign == .minus ? 1 : -1 }
            if right.isNaN { return left.sign == .minus ? -1 : 1 }
            return left < right ? -1 : left > right ? 1 : 0
        }
        switch (value, other.value) {
        case (.unsigned(let left), .unsigned(let right)):
            return left < right ? -1 : left > right ? 1 : 0
        case (.unsigned(let left), _):
            if other.int64 < 0 { return 1 }
            return left < other.uint64 ? -1 : left > other.uint64 ? 1 : 0
        case (_, .unsigned(let right)):
            if int64 < 0 { return -1 }
            return uint64 < right ? -1 : uint64 > right ? 1 : 0
        default:
            return int64 < other.int64 ? -1 : int64 > other.int64 ? 1 : 0
        }
    }

    /// Provides matching hashes across equal integer and floating-point values.
    public var hashValue: Int {
        let number = double
        return number.isNaN ? 0 : number.hashValue
    }

    /// Returns the C representation described by the Objective-C type encoding.
    public var boxed: BoxedValue? {
        switch encoding {
        case "c": return BoxedValue(Int8(truncatingIfNeeded: int64), type: encoding)
        case "C": return BoxedValue(UInt8(truncatingIfNeeded: uint64), type: encoding)
        case "s": return BoxedValue(Int16(truncatingIfNeeded: int64), type: encoding)
        case "S": return BoxedValue(UInt16(truncatingIfNeeded: uint64), type: encoding)
        case "i": return BoxedValue(Int32(truncatingIfNeeded: int64), type: encoding)
        case "I": return BoxedValue(UInt32(truncatingIfNeeded: uint64), type: encoding)
        case "q": return BoxedValue(int64, type: encoding)
        case "Q": return BoxedValue(uint64, type: encoding)
        case "f": return BoxedValue(Float(double), type: encoding)
        case "d": return BoxedValue(double, type: encoding)
        default: return nil
        }
    }

    /// Recovers a number from the corresponding C representation.
    public init?(boxed: BoxedValue) {
        switch boxed.type {
        case "c":
            guard let n = boxed.value(as: Int8.self) else { return nil }
            self.init(.signed(Int64(n)), encoding: boxed.type)
        case "C":
            guard let n = boxed.value(as: UInt8.self) else { return nil }
            self.init(.unsigned(UInt64(n)), encoding: boxed.type)
        case "s":
            guard let n = boxed.value(as: Int16.self) else { return nil }
            self.init(.signed(Int64(n)), encoding: boxed.type)
        case "S":
            guard let n = boxed.value(as: UInt16.self) else { return nil }
            self.init(.unsigned(UInt64(n)), encoding: boxed.type)
        case "i":
            guard let n = boxed.value(as: Int32.self) else { return nil }
            self.init(.signed(Int64(n)), encoding: boxed.type)
        case "I":
            guard let n = boxed.value(as: UInt32.self) else { return nil }
            self.init(.unsigned(UInt64(n)), encoding: boxed.type)
        case "q":
            guard let n = boxed.value(as: Int64.self) else { return nil }
            self.init(.signed(n), encoding: boxed.type)
        case "Q":
            guard let n = boxed.value(as: UInt64.self) else { return nil }
            self.init(.unsigned(n), encoding: boxed.type)
        case "f":
            guard let n = boxed.value(as: Float.self) else { return nil }
            self.init(.double(Double(n)), encoding: boxed.type)
        case "d":
            guard let n = boxed.value(as: Double.self) else { return nil }
            self.init(.double(n), encoding: boxed.type)
        default: return nil
        }
    }
}

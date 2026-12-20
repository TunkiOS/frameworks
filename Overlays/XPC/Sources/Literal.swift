// XPCLiteralValue: a value of a dictionary literal, made into the XPC
// object it will be stored as.

/// A value of a dictionary literal, converted to an XPC object.
public struct XPCLiteralValue {
    /// The object.
    internal let object: xpc_object_t

    /// Wraps an existing XPC object.
    public init(_ object: xpc_object_t) {
        self.object = object
    }

    /// Makes a value from a string.
    public init(_ value: String) {
        object = xpc_string_create(value)
    }

    /// Makes a value from a number.
    public init<T: SignedInteger>(_ value: T) {
        object = xpc_int64_create(Int64(value))
    }

    /// Makes a value from a number.
    public init<T: UnsignedInteger>(_ value: T) {
        object = xpc_uint64_create(UInt64(value))
    }

    /// Makes a value from a number.
    public init<T: BinaryFloatingPoint>(_ value: T) {
        object = xpc_double_create(Double(value))
    }

    /// Makes a value from a Boolean.
    public init(_ value: Bool) {
        object = xpc_bool_create(value)
    }

    /// Makes a value from a dictionary.
    public init(_ value: XPCDictionary) {
        object = value.object
    }
}

extension XPCLiteralValue: ExpressibleByStringLiteral {
    /// Makes a value from a string literal.
    public init(stringLiteral value: String) {
        self.init(value)
    }
}

extension XPCLiteralValue: ExpressibleByIntegerLiteral {
    /// Makes a value from an integer literal.
    public init(integerLiteral value: Int) {
        self.init(value)
    }
}

extension XPCLiteralValue: ExpressibleByBooleanLiteral {
    /// Makes a value from a Boolean literal.
    public init(booleanLiteral value: Bool) {
        self.init(value)
    }
}

extension XPCLiteralValue: ExpressibleByFloatLiteral {
    /// Makes a value from a floating-point literal.
    public init(floatLiteral value: Double) {
        self.init(value)
    }
}

extension XPCDictionary: ExpressibleByDictionaryLiteral {
    /// The key type of a dictionary literal.
    public typealias Key = String
    /// The value type of a dictionary literal.
    public typealias Value = XPCLiteralValue

    /// Makes a dictionary from the literal's entries.
    public init(dictionaryLiteral elements: (String, XPCLiteralValue)...) {
        self.init()
        for (key, value) in elements {
            set(key, value.object)
        }
    }
}

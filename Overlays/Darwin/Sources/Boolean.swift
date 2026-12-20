// DarwinBoolean: MacTypes' Boolean, an unsigned char, as Swift sees it.

/// MacTypes' `Boolean`, an unsigned char that is false when zero.
@frozen public struct DarwinBoolean: ExpressibleByBooleanLiteral, Sendable {
    @usableFromInline
    internal var _value: UInt8

    /// Creates the value from a `Bool`.
    @_transparent
    public init(_ value: Bool) {
        _value = value ? 1 : 0
    }

    /// The value as a `Bool`; any nonzero byte is true.
    @_transparent
    public var boolValue: Bool {
        _value != 0
    }

    /// Creates the value from a Boolean literal.
    @_transparent
    public init(booleanLiteral value: Bool) {
        self.init(value)
    }
}

extension DarwinBoolean: CustomReflectable {
    /// A mirror that reflects the value as a `Bool`.
    public var customMirror: Mirror {
        Mirror(reflecting: boolValue)
    }
}

extension DarwinBoolean: CustomStringConvertible {
    /// `"true"` or `"false"`.
    public var description: String {
        boolValue ? "true" : "false"
    }
}

extension DarwinBoolean: Equatable {
    /// Whether both values hold the same words.
    @_transparent
    public static func == (lhs: DarwinBoolean, rhs: DarwinBoolean) -> Bool {
        lhs.boolValue == rhs.boolValue
    }
}

extension DarwinBoolean: BitwiseCopyable {}

// What the compiler calls to bridge Bool and Boolean across C calls.
/// Converts a `Bool` to a `DarwinBoolean` for C calls.
@_transparent
public func _convertBoolToDarwinBoolean(_ x: Bool) -> DarwinBoolean {
    DarwinBoolean(x)
}

/// Converts a `DarwinBoolean` to a `Bool` for C calls.
@_transparent
public func _convertDarwinBooleanToBool(_ x: DarwinBoolean) -> Bool {
    x.boolValue
}

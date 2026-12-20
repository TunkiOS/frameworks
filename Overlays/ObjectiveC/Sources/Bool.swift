// ObjCBool: Objective-C's BOOL as Swift sees it. It is a signed char on an
// Intel Mac (and Mac Catalyst there) and a C bool everywhere else, and
// the struct's single stored value is laid out the same way.

/// The Objective-C `BOOL` type, as a Swift value.
@frozen public struct ObjCBool: ExpressibleByBooleanLiteral, Sendable {
#if (os(macOS) || targetEnvironment(macCatalyst)) && (arch(x86_64) || arch(i386))
    @usableFromInline
    internal var _value: Int8

    /// Creates the value for a Swift `Bool`.
    @_transparent
    public init(_ value: Bool) {
        _value = value ? 1 : 0
    }

    /// The value as a Swift `Bool`.
    @_transparent
    public var boolValue: Bool {
        _value != 0
    }
#else
    @usableFromInline
    internal var _value: Bool

    /// Creates the value for a Swift `Bool`.
    @_transparent
    public init(_ value: Bool) {
        _value = value
    }

    /// The value as a Swift `Bool`.
    @_transparent
    public var boolValue: Bool {
        _value
    }
#endif

    /// Creates the value from `true` or `false` written in source.
    @_transparent
    public init(booleanLiteral value: Bool) {
        self.init(value)
    }
}

extension ObjCBool: CustomReflectable {
    /// A mirror that shows the value as a `Bool`.
    public var customMirror: Mirror {
        Mirror(reflecting: boolValue)
    }
}

extension ObjCBool: CustomStringConvertible {
    /// `"true"` or `"false"`.
    public var description: String {
        boolValue ? "true" : "false"
    }
}

extension ObjCBool: BitwiseCopyable {}

// What the compiler calls to bridge Bool and BOOL across C calls.
/// Bridges a `Bool` to `ObjCBool` for calls into C.
@_transparent
public func _convertBoolToObjCBool(_ x: Bool) -> ObjCBool {
    ObjCBool(x)
}

/// Bridges an `ObjCBool` back to `Bool`.
@_transparent
public func _convertObjCBoolToBool(_ x: ObjCBool) -> Bool {
    x.boolValue
}

/// Not available: write `true`.
@available(*, unavailable, message: "Use 'Bool' value 'true' instead")
public var YES: ObjCBool {
    ObjCBool(true)
}

/// Not available: write `false`.
@available(*, unavailable, message: "Use 'Bool' value 'false' instead")
public var NO: ObjCBool {
    ObjCBool(false)
}

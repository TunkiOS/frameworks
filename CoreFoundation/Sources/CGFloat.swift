// CGFloat: Core Graphics' floating-point type, a Double on 64-bit
// platforms. It began in the CoreGraphics overlay and moved here; its
// symbols keep CoreGraphics' names, so programs built against either find
// it. Each operation hands off to the native value.

@available(macOS 10.0, macCatalyst 13.0, iOS 2.0, watchOS 1.0, tvOS 9.0, *)
/// A floating-point number sized to the platform: a Double on 64-bit targets, a Float otherwise.
@_originallyDefinedIn(module: "CoreGraphics", macOS 10.0)
@_originallyDefinedIn(module: "CoreGraphics", macCatalyst 13.0)
@_originallyDefinedIn(module: "CoreGraphics", iOS 2.0)
@_originallyDefinedIn(module: "CoreGraphics", watchOS 1.0)
@_originallyDefinedIn(module: "CoreGraphics", tvOS 9.0)
@frozen public struct CGFloat: Sendable {
#if arch(x86_64) || arch(arm64) || arch(arm64_32) || arch(powerpc64) || arch(powerpc64le) || arch(s390x)
    /// The standard-library floating-point type that stores the value.
    public typealias NativeType = Double
#else
    /// The standard-library floating-point type that stores the value.
    public typealias NativeType = Float
#endif

    /// Creates a zero.
    @_transparent public init() {
        native = 0
    }

    /// Creates a value from a Float.
    @_transparent public init(_ value: Float) {
        native = NativeType(value)
    }

    /// Creates a value from a Double.
    @_transparent public init(_ value: Double) {
        native = NativeType(value)
    }

#if arch(i386) || arch(x86_64)
    /// Creates a value from an extended-precision Float80.
    @_transparent public init(_ value: Float80) {
        native = NativeType(value)
    }
#endif

    /// Creates a copy of another CGFloat.
    @_transparent public init(_ value: CGFloat) {
        native = value.native
    }

    /// The value, as the platform's own floating-point type.
    public var native: NativeType
}

@available(macOS 10.0, macCatalyst 13.0, iOS 2.0, watchOS 1.0, tvOS 9.0, *)
@_originallyDefinedIn(module: "CoreGraphics", macOS 10.0)
@_originallyDefinedIn(module: "CoreGraphics", macCatalyst 13.0)
@_originallyDefinedIn(module: "CoreGraphics", iOS 2.0)
@_originallyDefinedIn(module: "CoreGraphics", watchOS 1.0)
@_originallyDefinedIn(module: "CoreGraphics", tvOS 9.0)
extension CGFloat: SignedNumeric {
    /// Creates a value from any integer, rounding if it is not exactly representable.
    @_alwaysEmitIntoClient
    public init<T: BinaryInteger>(_ source: T) {
        native = NativeType(source)
    }

    /// Creates a value from an integer, or returns nil if it cannot be represented exactly.
    @_transparent public init?<T: BinaryInteger>(exactly source: T) {
        guard let value = NativeType(exactly: source) else { return nil }
        native = value
    }

    /// The absolute value.
    @_transparent public var magnitude: CGFloat {
        CGFloat(native.magnitude)
    }

    /// The type integer literals are read as.
    public typealias IntegerLiteralType = Int
    /// The type of the absolute value.
    public typealias Magnitude = CGFloat
}

@available(macOS 10.0, macCatalyst 13.0, iOS 2.0, watchOS 1.0, tvOS 9.0, *)
@_originallyDefinedIn(module: "CoreGraphics", macOS 10.0)
@_originallyDefinedIn(module: "CoreGraphics", macCatalyst 13.0)
@_originallyDefinedIn(module: "CoreGraphics", iOS 2.0)
@_originallyDefinedIn(module: "CoreGraphics", watchOS 1.0)
@_originallyDefinedIn(module: "CoreGraphics", tvOS 9.0)
extension CGFloat: BinaryFloatingPoint {
    /// The unsigned integer type holding the raw significand bits.
    public typealias RawSignificand = UInt
    /// The type of the unbiased exponent.
    public typealias Exponent = Int
    /// The unsigned integer type holding the raw exponent bits.
    public typealias RawExponent = UInt
    /// The type floating-point literals are read as.
    public typealias FloatLiteralType = NativeType

    /// The number of bits in the exponent field.
    @_transparent public static var exponentBitCount: Int { NativeType.exponentBitCount }
    /// The number of bits in the fraction field.
    @_transparent public static var significandBitCount: Int { NativeType.significandBitCount }

    /// The value's IEEE 754 bits, widened to UInt.
    @_transparent public var bitPattern: UInt { UInt(native.bitPattern) }

    /// Creates a value from its IEEE 754 bits.
    @_transparent public init(bitPattern: UInt) {
        native = NativeType(bitPattern: NativeType.RawSignificand(bitPattern))
    }

    /// Whether the value is negative or positive (including negative zero and NaN signs).
    @_transparent public var sign: FloatingPointSign { native.sign }
    /// The raw, biased exponent field.
    @_transparent public var exponentBitPattern: UInt { native.exponentBitPattern }
    /// The raw fraction field.
    @_transparent public var significandBitPattern: UInt { UInt(native.significandBitPattern) }

    /// Creates a value from its sign, raw exponent and raw fraction fields.
    @_transparent public init(sign: FloatingPointSign, exponentBitPattern: UInt, significandBitPattern: UInt) {
        native = NativeType(sign: sign, exponentBitPattern: exponentBitPattern,
                            significandBitPattern: NativeType.RawSignificand(significandBitPattern))
    }

    /// Creates a NaN carrying the given payload, quiet or signaling.
    @_transparent public init(nan payload: RawSignificand, signaling: Bool) {
        native = NativeType(nan: NativeType.RawSignificand(payload), signaling: signaling)
    }

    /// Positive infinity.
    @_transparent public static var infinity: CGFloat { CGFloat(NativeType.infinity) }
    /// A quiet NaN.
    @_transparent public static var nan: CGFloat { CGFloat(NativeType.nan) }
    /// A signaling NaN.
    @_transparent public static var signalingNaN: CGFloat { CGFloat(NativeType.signalingNaN) }

    /// Renamed to `nan`.
    @available(*, unavailable, renamed: "nan")
    public static var quietNaN: CGFloat { nan }

    /// The largest finite value.
    @_transparent public static var greatestFiniteMagnitude: CGFloat { CGFloat(NativeType.greatestFiniteMagnitude) }
    /// The constant pi, rounded to this type.
    @_transparent public static var pi: CGFloat { CGFloat(NativeType.pi) }
    /// The gap between this value and the next representable one.
    @_transparent public var ulp: CGFloat { CGFloat(native.ulp) }
    /// The smallest positive normal value.
    @_transparent public static var leastNormalMagnitude: CGFloat { CGFloat(NativeType.leastNormalMagnitude) }
    /// The smallest positive value, which is subnormal.
    @_transparent public static var leastNonzeroMagnitude: CGFloat { CGFloat(NativeType.leastNonzeroMagnitude) }
    /// The unbiased binary exponent.
    @_transparent public var exponent: Int { native.exponent }
    /// The significand, scaled into [1, 2) for finite non-zero values.
    @_transparent public var significand: CGFloat { CGFloat(native.significand) }

    /// Creates `significand` scaled by a power of two, with the given sign.
    @_transparent public init(sign: FloatingPointSign, exponent: Int, significand: CGFloat) {
        native = NativeType(sign: sign, exponent: exponent, significand: significand.native)
    }

    /// Rounds in place with the given rule.
    @_transparent public mutating func round(_ rule: FloatingPointRoundingRule) { native.round(rule) }
    /// The next representable value above this one.
    @_transparent public var nextUp: CGFloat { CGFloat(native.nextUp) }
    /// Flips the sign in place.
    @_transparent public mutating func negate() { native.negate() }

    /// Adds in place.
    @_transparent public static func += (lhs: inout CGFloat, rhs: CGFloat) { lhs.native += rhs.native }
    /// Subtracts in place.
    @_transparent public static func -= (lhs: inout CGFloat, rhs: CGFloat) { lhs.native -= rhs.native }
    /// Multiplies in place.
    @_transparent public static func *= (lhs: inout CGFloat, rhs: CGFloat) { lhs.native *= rhs.native }
    /// Divides in place.
    @_transparent public static func /= (lhs: inout CGFloat, rhs: CGFloat) { lhs.native /= rhs.native }

    /// Replaces the value with its remainder after truncating division.
    @_transparent public mutating func formTruncatingRemainder(dividingBy other: CGFloat) {
        native.formTruncatingRemainder(dividingBy: other.native)
    }

    /// Replaces the value with its IEEE remainder after rounding division to nearest.
    @_transparent public mutating func formRemainder(dividingBy other: CGFloat) {
        native.formRemainder(dividingBy: other.native)
    }

    /// Replaces the value with its square root.
    @_transparent public mutating func formSquareRoot() { native.formSquareRoot() }

    /// Adds the product of two values with a single rounding.
    @_transparent public mutating func addProduct(_ lhs: CGFloat, _ rhs: CGFloat) {
        native.addProduct(lhs.native, rhs.native)
    }

    /// Whether the two values compare equal.
    @_transparent public func isEqual(to other: CGFloat) -> Bool { native.isEqual(to: other.native) }
    /// Whether this value is strictly less than the other.
    @_transparent public func isLess(than other: CGFloat) -> Bool { native.isLess(than: other.native) }
    /// Whether this value is less than or equal to the other.
    @_transparent public func isLessThanOrEqualTo(_ other: CGFloat) -> Bool { native.isLessThanOrEqualTo(other.native) }

    /// Whether the value is finite, non-zero and not subnormal.
    @_transparent public var isNormal: Bool { native.isNormal }
    /// Whether the value is neither infinite nor NaN.
    @_transparent public var isFinite: Bool { native.isFinite }
    /// Whether the value is positive or negative zero.
    @_transparent public var isZero: Bool { native.isZero }
    /// Whether the value is non-zero but below the smallest normal magnitude.
    @_transparent public var isSubnormal: Bool { native.isSubnormal }
    /// Whether the value is positive or negative infinity.
    @_transparent public var isInfinite: Bool { native.isInfinite }
    /// Whether the value is not a number.
    @_transparent public var isNaN: Bool { native.isNaN }
    /// Whether the value is a signaling NaN.
    @_transparent public var isSignalingNaN: Bool { native.isSignalingNaN }

    /// Renamed to `isSignalingNaN`.
    @available(*, unavailable, renamed: "isSignalingNaN")
    public var isSignaling: Bool { isSignalingNaN }

    /// Always true: every encoding of this type is canonical.
    @_transparent public var isCanonical: Bool { true }
    /// The IEEE 754 class of the value.
    @_transparent public var floatingPointClass: FloatingPointClassification { native.floatingPointClass }
    /// The value with its significand replaced by 1, keeping sign and exponent.
    @_transparent public var binade: CGFloat { CGFloat(native.binade) }
    /// The significand, scaled into [1, 2) for finite non-zero values.
    @_transparent public var significandWidth: Int { native.significandWidth }

    /// Creates a value from a floating-point literal.
    @_transparent public init(floatLiteral value: NativeType) {
        native = value
    }

    /// Creates a value from an integer literal.
    @_transparent public init(integerLiteral value: Int) {
        native = NativeType(value)
    }
}

@available(macOS 10.0, macCatalyst 13.0, iOS 2.0, watchOS 1.0, tvOS 9.0, *)
@_originallyDefinedIn(module: "CoreGraphics", macOS 10.0)
@_originallyDefinedIn(module: "CoreGraphics", macCatalyst 13.0)
@_originallyDefinedIn(module: "CoreGraphics", iOS 2.0)
@_originallyDefinedIn(module: "CoreGraphics", watchOS 1.0)
@_originallyDefinedIn(module: "CoreGraphics", tvOS 9.0)
extension CGFloat: CustomReflectable {
    /// A mirror that shows the stored native value.
    public var customMirror: Mirror {
        Mirror(reflecting: native)
    }
}

@available(macOS 10.0, macCatalyst 13.0, iOS 2.0, watchOS 1.0, tvOS 9.0, *)
@_originallyDefinedIn(module: "CoreGraphics", macOS 10.0)
@_originallyDefinedIn(module: "CoreGraphics", macCatalyst 13.0)
@_originallyDefinedIn(module: "CoreGraphics", iOS 2.0)
@_originallyDefinedIn(module: "CoreGraphics", watchOS 1.0)
@_originallyDefinedIn(module: "CoreGraphics", tvOS 9.0)
extension CGFloat: CustomStringConvertible {
    /// A textual form, the same as the native value's.
    @_transparent public var description: String { native.description }
}

@available(macOS 10.0, macCatalyst 13.0, iOS 2.0, watchOS 1.0, tvOS 9.0, *)
@_originallyDefinedIn(module: "CoreGraphics", macOS 10.0)
@_originallyDefinedIn(module: "CoreGraphics", macCatalyst 13.0)
@_originallyDefinedIn(module: "CoreGraphics", iOS 2.0)
@_originallyDefinedIn(module: "CoreGraphics", watchOS 1.0)
@_originallyDefinedIn(module: "CoreGraphics", tvOS 9.0)
extension CGFloat: Hashable {
    /// The hash value, the same as the native value's.
    @_transparent public var hashValue: Int { native.hashValue }

    /// Feeds the native value into the hasher.
    @inlinable @_transparent
    public func hash(into hasher: inout Hasher) {
        hasher.combine(native)
    }

    /// The seeded hash, taken from the native value.
    @_alwaysEmitIntoClient @inlinable
    public func _rawHashValue(seed: Int) -> Int {
        native._rawHashValue(seed: seed)
    }
}

// Conversions of the standard library's numbers from CGFloat.

@available(macOS 10.0, macCatalyst 13.0, iOS 2.0, watchOS 1.0, tvOS 9.0, *)
@_originallyDefinedIn(module: "CoreGraphics", macOS 10.0)
@_originallyDefinedIn(module: "CoreGraphics", macCatalyst 13.0)
@_originallyDefinedIn(module: "CoreGraphics", iOS 2.0)
@_originallyDefinedIn(module: "CoreGraphics", watchOS 1.0)
@_originallyDefinedIn(module: "CoreGraphics", tvOS 9.0)
extension UInt8 {
    /// Creates a number by converting a CGFloat (integers truncate toward zero).
    @_transparent public init(_ value: CGFloat) { self = UInt8(value.native) }
}

@available(macOS 10.0, macCatalyst 13.0, iOS 2.0, watchOS 1.0, tvOS 9.0, *)
@_originallyDefinedIn(module: "CoreGraphics", macOS 10.0)
@_originallyDefinedIn(module: "CoreGraphics", macCatalyst 13.0)
@_originallyDefinedIn(module: "CoreGraphics", iOS 2.0)
@_originallyDefinedIn(module: "CoreGraphics", watchOS 1.0)
@_originallyDefinedIn(module: "CoreGraphics", tvOS 9.0)
extension Int8 {
    /// Creates a number by converting a CGFloat (integers truncate toward zero).
    @_transparent public init(_ value: CGFloat) { self = Int8(value.native) }
}

@available(macOS 10.0, macCatalyst 13.0, iOS 2.0, watchOS 1.0, tvOS 9.0, *)
@_originallyDefinedIn(module: "CoreGraphics", macOS 10.0)
@_originallyDefinedIn(module: "CoreGraphics", macCatalyst 13.0)
@_originallyDefinedIn(module: "CoreGraphics", iOS 2.0)
@_originallyDefinedIn(module: "CoreGraphics", watchOS 1.0)
@_originallyDefinedIn(module: "CoreGraphics", tvOS 9.0)
extension UInt16 {
    /// Creates a number by converting a CGFloat (integers truncate toward zero).
    @_transparent public init(_ value: CGFloat) { self = UInt16(value.native) }
}

@available(macOS 10.0, macCatalyst 13.0, iOS 2.0, watchOS 1.0, tvOS 9.0, *)
@_originallyDefinedIn(module: "CoreGraphics", macOS 10.0)
@_originallyDefinedIn(module: "CoreGraphics", macCatalyst 13.0)
@_originallyDefinedIn(module: "CoreGraphics", iOS 2.0)
@_originallyDefinedIn(module: "CoreGraphics", watchOS 1.0)
@_originallyDefinedIn(module: "CoreGraphics", tvOS 9.0)
extension Int16 {
    /// Creates a number by converting a CGFloat (integers truncate toward zero).
    @_transparent public init(_ value: CGFloat) { self = Int16(value.native) }
}

@available(macOS 10.0, macCatalyst 13.0, iOS 2.0, watchOS 1.0, tvOS 9.0, *)
@_originallyDefinedIn(module: "CoreGraphics", macOS 10.0)
@_originallyDefinedIn(module: "CoreGraphics", macCatalyst 13.0)
@_originallyDefinedIn(module: "CoreGraphics", iOS 2.0)
@_originallyDefinedIn(module: "CoreGraphics", watchOS 1.0)
@_originallyDefinedIn(module: "CoreGraphics", tvOS 9.0)
extension UInt32 {
    /// Creates a number by converting a CGFloat (integers truncate toward zero).
    @_transparent public init(_ value: CGFloat) { self = UInt32(value.native) }
}

@available(macOS 10.0, macCatalyst 13.0, iOS 2.0, watchOS 1.0, tvOS 9.0, *)
@_originallyDefinedIn(module: "CoreGraphics", macOS 10.0)
@_originallyDefinedIn(module: "CoreGraphics", macCatalyst 13.0)
@_originallyDefinedIn(module: "CoreGraphics", iOS 2.0)
@_originallyDefinedIn(module: "CoreGraphics", watchOS 1.0)
@_originallyDefinedIn(module: "CoreGraphics", tvOS 9.0)
extension Int32 {
    /// Creates a number by converting a CGFloat (integers truncate toward zero).
    @_transparent public init(_ value: CGFloat) { self = Int32(value.native) }
}

@available(macOS 10.0, macCatalyst 13.0, iOS 2.0, watchOS 1.0, tvOS 9.0, *)
@_originallyDefinedIn(module: "CoreGraphics", macOS 10.0)
@_originallyDefinedIn(module: "CoreGraphics", macCatalyst 13.0)
@_originallyDefinedIn(module: "CoreGraphics", iOS 2.0)
@_originallyDefinedIn(module: "CoreGraphics", watchOS 1.0)
@_originallyDefinedIn(module: "CoreGraphics", tvOS 9.0)
extension UInt64 {
    /// Creates a number by converting a CGFloat (integers truncate toward zero).
    @_transparent public init(_ value: CGFloat) { self = UInt64(value.native) }
}

@available(macOS 10.0, macCatalyst 13.0, iOS 2.0, watchOS 1.0, tvOS 9.0, *)
@_originallyDefinedIn(module: "CoreGraphics", macOS 10.0)
@_originallyDefinedIn(module: "CoreGraphics", macCatalyst 13.0)
@_originallyDefinedIn(module: "CoreGraphics", iOS 2.0)
@_originallyDefinedIn(module: "CoreGraphics", watchOS 1.0)
@_originallyDefinedIn(module: "CoreGraphics", tvOS 9.0)
extension Int64 {
    /// Creates a number by converting a CGFloat (integers truncate toward zero).
    @_transparent public init(_ value: CGFloat) { self = Int64(value.native) }
}

@available(macOS 10.0, macCatalyst 13.0, iOS 2.0, watchOS 1.0, tvOS 9.0, *)
@_originallyDefinedIn(module: "CoreGraphics", macOS 10.0)
@_originallyDefinedIn(module: "CoreGraphics", macCatalyst 13.0)
@_originallyDefinedIn(module: "CoreGraphics", iOS 2.0)
@_originallyDefinedIn(module: "CoreGraphics", watchOS 1.0)
@_originallyDefinedIn(module: "CoreGraphics", tvOS 9.0)
extension UInt {
    /// Creates a number by converting a CGFloat (integers truncate toward zero).
    @_transparent public init(_ value: CGFloat) { self = UInt(value.native) }
}

@available(macOS 10.0, macCatalyst 13.0, iOS 2.0, watchOS 1.0, tvOS 9.0, *)
@_originallyDefinedIn(module: "CoreGraphics", macOS 10.0)
@_originallyDefinedIn(module: "CoreGraphics", macCatalyst 13.0)
@_originallyDefinedIn(module: "CoreGraphics", iOS 2.0)
@_originallyDefinedIn(module: "CoreGraphics", watchOS 1.0)
@_originallyDefinedIn(module: "CoreGraphics", tvOS 9.0)
extension Int {
    /// Creates a number by converting a CGFloat (integers truncate toward zero).
    @_transparent public init(_ value: CGFloat) { self = Int(value.native) }
}

@available(macOS 10.0, macCatalyst 13.0, iOS 2.0, watchOS 1.0, tvOS 9.0, *)
@_originallyDefinedIn(module: "CoreGraphics", macOS 10.0)
@_originallyDefinedIn(module: "CoreGraphics", macCatalyst 13.0)
@_originallyDefinedIn(module: "CoreGraphics", iOS 2.0)
@_originallyDefinedIn(module: "CoreGraphics", watchOS 1.0)
@_originallyDefinedIn(module: "CoreGraphics", tvOS 9.0)
extension Double {
    /// Creates a number by converting a CGFloat (integers truncate toward zero).
    @_transparent public init(_ value: CGFloat) { self = Double(value.native) }
}

@available(macOS 10.0, macCatalyst 13.0, iOS 2.0, watchOS 1.0, tvOS 9.0, *)
@_originallyDefinedIn(module: "CoreGraphics", macOS 10.0)
@_originallyDefinedIn(module: "CoreGraphics", macCatalyst 13.0)
@_originallyDefinedIn(module: "CoreGraphics", iOS 2.0)
@_originallyDefinedIn(module: "CoreGraphics", watchOS 1.0)
@_originallyDefinedIn(module: "CoreGraphics", tvOS 9.0)
extension Float {
    /// Creates a number by converting a CGFloat (integers truncate toward zero).
    @_transparent public init(_ value: CGFloat) { self = Float(value.native) }
}

// Arithmetic, striding, C variadic arguments and coding.

@available(macOS 10.0, macCatalyst 13.0, iOS 2.0, watchOS 1.0, tvOS 9.0, *)
@_originallyDefinedIn(module: "CoreGraphics", macOS 10.0)
@_originallyDefinedIn(module: "CoreGraphics", macCatalyst 13.0)
@_originallyDefinedIn(module: "CoreGraphics", iOS 2.0)
@_originallyDefinedIn(module: "CoreGraphics", watchOS 1.0)
@_originallyDefinedIn(module: "CoreGraphics", tvOS 9.0)
extension CGFloat {
    /// Returns the sum.
    @_transparent public static func + (lhs: CGFloat, rhs: CGFloat) -> CGFloat { CGFloat(lhs.native + rhs.native) }
    /// Returns the difference.
    @_transparent public static func - (lhs: CGFloat, rhs: CGFloat) -> CGFloat { CGFloat(lhs.native - rhs.native) }
    /// Returns the product.
    @_transparent public static func * (lhs: CGFloat, rhs: CGFloat) -> CGFloat { CGFloat(lhs.native * rhs.native) }
    /// Returns the quotient.
    @_transparent public static func / (lhs: CGFloat, rhs: CGFloat) -> CGFloat { CGFloat(lhs.native / rhs.native) }
}

@available(macOS 10.0, macCatalyst 13.0, iOS 2.0, watchOS 1.0, tvOS 9.0, *)
@_originallyDefinedIn(module: "CoreGraphics", macOS 10.0)
@_originallyDefinedIn(module: "CoreGraphics", macCatalyst 13.0)
@_originallyDefinedIn(module: "CoreGraphics", iOS 2.0)
@_originallyDefinedIn(module: "CoreGraphics", watchOS 1.0)
@_originallyDefinedIn(module: "CoreGraphics", tvOS 9.0)
extension CGFloat: Strideable {
    /// The type of distances between values.
    public typealias Stride = CGFloat

    /// The signed distance to another value.
    @_transparent public func distance(to other: CGFloat) -> CGFloat { CGFloat(other.native - native) }
    /// The value moved by the given amount.
    @_transparent public func advanced(by amount: CGFloat) -> CGFloat { CGFloat(native + amount.native) }
}

@available(macOS 10.0, macCatalyst 13.0, iOS 2.0, watchOS 1.0, tvOS 9.0, *)
@_originallyDefinedIn(module: "CoreGraphics", macOS 10.0)
@_originallyDefinedIn(module: "CoreGraphics", macCatalyst 13.0)
@_originallyDefinedIn(module: "CoreGraphics", iOS 2.0)
@_originallyDefinedIn(module: "CoreGraphics", watchOS 1.0)
@_originallyDefinedIn(module: "CoreGraphics", tvOS 9.0)
extension CGFloat: _CVarArgPassedAsDouble, _CVarArgAligned {
    /// The words used to pass the value as a C variadic argument.
    @_transparent public var _cVarArgEncoding: [Int] { native._cVarArgEncoding }
    /// The alignment required when passing the value as a C variadic argument.
    @_transparent public var _cVarArgAlignment: Int { native._cVarArgAlignment }
}

@available(macOS 10.0, macCatalyst 13.0, iOS 2.0, watchOS 1.0, tvOS 9.0, *)
@_originallyDefinedIn(module: "CoreGraphics", macOS 10.0)
@_originallyDefinedIn(module: "CoreGraphics", macCatalyst 13.0)
@_originallyDefinedIn(module: "CoreGraphics", iOS 2.0)
@_originallyDefinedIn(module: "CoreGraphics", watchOS 1.0)
@_originallyDefinedIn(module: "CoreGraphics", tvOS 9.0)
extension CGFloat: Codable {
    /// Decodes the native type; a value written as the other width (a
    /// Float where Double is native, or the reverse) is taken too.
    @_transparent public init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let value = try? container.decode(NativeType.self) {
            native = value
        } else if NativeType.self == Double.self, let value = try? container.decode(Float.self) {
            native = NativeType(value)
        } else if NativeType.self == Float.self, let value = try? container.decode(Double.self) {
            native = NativeType(value)
        } else {
            native = try container.decode(NativeType.self)
        }
    }

    /// Encodes the native value.
    @_transparent public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(native)
    }
}

@available(macOS 10.0, macCatalyst 13.0, iOS 2.0, watchOS 1.0, tvOS 9.0, *)
@_originallyDefinedIn(module: "CoreGraphics", macOS 10.0)
@_originallyDefinedIn(module: "CoreGraphics", macCatalyst 13.0)
@_originallyDefinedIn(module: "CoreGraphics", iOS 2.0)
@_originallyDefinedIn(module: "CoreGraphics", watchOS 1.0)
@_originallyDefinedIn(module: "CoreGraphics", tvOS 9.0)
extension CGFloat: BitwiseCopyable {}

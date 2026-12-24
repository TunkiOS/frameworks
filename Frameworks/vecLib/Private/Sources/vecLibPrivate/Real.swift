#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

/// A floating-point type with the functions of the C math library, so that one body serves both precisions.
public protocol Real: BinaryFloatingPoint {
    static func sin(_ x: Self) -> Self
    static func cos(_ x: Self) -> Self
    static func tan(_ x: Self) -> Self
    static func asin(_ x: Self) -> Self
    static func acos(_ x: Self) -> Self
    static func atan(_ x: Self) -> Self
    static func sinh(_ x: Self) -> Self
    static func cosh(_ x: Self) -> Self
    static func tanh(_ x: Self) -> Self
    static func asinh(_ x: Self) -> Self
    static func acosh(_ x: Self) -> Self
    static func atanh(_ x: Self) -> Self
    static func exp(_ x: Self) -> Self
    static func exp2(_ x: Self) -> Self
    static func expm1(_ x: Self) -> Self
    static func log(_ x: Self) -> Self
    static func log2(_ x: Self) -> Self
    static func log10(_ x: Self) -> Self
    static func log1p(_ x: Self) -> Self
    static func logb(_ x: Self) -> Self
    static func cbrt(_ x: Self) -> Self
    static func pow(_ x: Self, _ y: Self) -> Self
    static func atan2(_ y: Self, _ x: Self) -> Self
    static func fmod(_ x: Self, _ y: Self) -> Self
    static func remainder(_ x: Self, _ y: Self) -> Self
    static func hypot(_ x: Self, _ y: Self) -> Self
    /// Whether this is the narrower of the two precisions.
    static var isSingle: Bool { get }
}

extension Float: Real {
    @inlinable public static func sin(_ x: Float) -> Float { sinf(x) }
    @inlinable public static func cos(_ x: Float) -> Float { cosf(x) }
    @inlinable public static func tan(_ x: Float) -> Float { tanf(x) }
    @inlinable public static func asin(_ x: Float) -> Float { asinf(x) }
    @inlinable public static func acos(_ x: Float) -> Float { acosf(x) }
    @inlinable public static func atan(_ x: Float) -> Float { atanf(x) }
    @inlinable public static func sinh(_ x: Float) -> Float { sinhf(x) }
    @inlinable public static func cosh(_ x: Float) -> Float { coshf(x) }
    @inlinable public static func tanh(_ x: Float) -> Float { tanhf(x) }
    @inlinable public static func asinh(_ x: Float) -> Float { asinhf(x) }
    @inlinable public static func acosh(_ x: Float) -> Float { acoshf(x) }
    @inlinable public static func atanh(_ x: Float) -> Float { atanhf(x) }
    @inlinable public static func exp(_ x: Float) -> Float { expf(x) }
    @inlinable public static func exp2(_ x: Float) -> Float { exp2f(x) }
    @inlinable public static func expm1(_ x: Float) -> Float { expm1f(x) }
    @inlinable public static func log(_ x: Float) -> Float { logf(x) }
    @inlinable public static func log2(_ x: Float) -> Float { log2f(x) }
    @inlinable public static func log10(_ x: Float) -> Float { log10f(x) }
    @inlinable public static func log1p(_ x: Float) -> Float { log1pf(x) }
    @inlinable public static func logb(_ x: Float) -> Float { logbf(x) }
    @inlinable public static func cbrt(_ x: Float) -> Float { cbrtf(x) }
    @inlinable public static func pow(_ x: Float, _ y: Float) -> Float { powf(x, y) }
    @inlinable public static func atan2(_ y: Float, _ x: Float) -> Float { atan2f(y, x) }
    @inlinable public static func fmod(_ x: Float, _ y: Float) -> Float { fmodf(x, y) }
    @inlinable public static func remainder(_ x: Float, _ y: Float) -> Float { remainderf(x, y) }
    @inlinable public static func hypot(_ x: Float, _ y: Float) -> Float { hypotf(x, y) }
    @inlinable public static var isSingle: Bool { true }
}

extension Double: Real {
    @inlinable public static func sin(_ x: Double) -> Double { _sin(x) }
    @inlinable public static func cos(_ x: Double) -> Double { _cos(x) }
    @inlinable public static func tan(_ x: Double) -> Double { _tan(x) }
    @inlinable public static func asin(_ x: Double) -> Double { _asin(x) }
    @inlinable public static func acos(_ x: Double) -> Double { _acos(x) }
    @inlinable public static func atan(_ x: Double) -> Double { _atan(x) }
    @inlinable public static func sinh(_ x: Double) -> Double { _sinh(x) }
    @inlinable public static func cosh(_ x: Double) -> Double { _cosh(x) }
    @inlinable public static func tanh(_ x: Double) -> Double { _tanh(x) }
    @inlinable public static func asinh(_ x: Double) -> Double { _asinh(x) }
    @inlinable public static func acosh(_ x: Double) -> Double { _acosh(x) }
    @inlinable public static func atanh(_ x: Double) -> Double { _atanh(x) }
    @inlinable public static func exp(_ x: Double) -> Double { _exp(x) }
    @inlinable public static func exp2(_ x: Double) -> Double { _exp2(x) }
    @inlinable public static func expm1(_ x: Double) -> Double { _expm1(x) }
    @inlinable public static func log(_ x: Double) -> Double { _log(x) }
    @inlinable public static func log2(_ x: Double) -> Double { _log2(x) }
    @inlinable public static func log10(_ x: Double) -> Double { _log10(x) }
    @inlinable public static func log1p(_ x: Double) -> Double { _log1p(x) }
    @inlinable public static func logb(_ x: Double) -> Double { _logb(x) }
    @inlinable public static func cbrt(_ x: Double) -> Double { _cbrt(x) }
    @inlinable public static func pow(_ x: Double, _ y: Double) -> Double { _pow(x, y) }
    @inlinable public static func atan2(_ y: Double, _ x: Double) -> Double { _atan2(y, x) }
    @inlinable public static func fmod(_ x: Double, _ y: Double) -> Double { _fmod(x, y) }
    @inlinable public static func remainder(_ x: Double, _ y: Double) -> Double { _remainder(x, y) }
    @inlinable public static func hypot(_ x: Double, _ y: Double) -> Double { _hypot(x, y) }
    @inlinable public static var isSingle: Bool { false }
}

// The C library's functions of doubles, under names the methods above don't hide.
@usableFromInline func _sin(_ x: Double) -> Double { sin(x) }
@usableFromInline func _cos(_ x: Double) -> Double { cos(x) }
@usableFromInline func _tan(_ x: Double) -> Double { tan(x) }
@usableFromInline func _asin(_ x: Double) -> Double { asin(x) }
@usableFromInline func _acos(_ x: Double) -> Double { acos(x) }
@usableFromInline func _atan(_ x: Double) -> Double { atan(x) }
@usableFromInline func _sinh(_ x: Double) -> Double { sinh(x) }
@usableFromInline func _cosh(_ x: Double) -> Double { cosh(x) }
@usableFromInline func _tanh(_ x: Double) -> Double { tanh(x) }
@usableFromInline func _asinh(_ x: Double) -> Double { asinh(x) }
@usableFromInline func _acosh(_ x: Double) -> Double { acosh(x) }
@usableFromInline func _atanh(_ x: Double) -> Double { atanh(x) }
@usableFromInline func _exp(_ x: Double) -> Double { exp(x) }
@usableFromInline func _exp2(_ x: Double) -> Double { exp2(x) }
@usableFromInline func _expm1(_ x: Double) -> Double { expm1(x) }
@usableFromInline func _log(_ x: Double) -> Double { log(x) }
@usableFromInline func _log2(_ x: Double) -> Double { log2(x) }
@usableFromInline func _log10(_ x: Double) -> Double { log10(x) }
@usableFromInline func _log1p(_ x: Double) -> Double { log1p(x) }
@usableFromInline func _logb(_ x: Double) -> Double { logb(x) }
@usableFromInline func _cbrt(_ x: Double) -> Double { cbrt(x) }
@usableFromInline func _pow(_ x: Double, _ y: Double) -> Double { pow(x, y) }
@usableFromInline func _atan2(_ y: Double, _ x: Double) -> Double { atan2(y, x) }
@usableFromInline func _fmod(_ x: Double, _ y: Double) -> Double { fmod(x, y) }
@usableFromInline func _remainder(_ x: Double, _ y: Double) -> Double { remainder(x, y) }
@usableFromInline func _hypot(_ x: Double, _ y: Double) -> Double { hypot(x, y) }

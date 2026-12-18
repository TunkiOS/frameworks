import _DarwinFoundation1._math

// The <math.h> overloads of the Swift overlay: each C function for Float
// and Float80 as well as Double, the generic ones written over the
// standard library's FloatingPoint, and the constants of <float.h> and
// <math.h>. The overloads call the C library's own f- and l-suffixed
// functions.

// MARK: One argument


/// The inverse cosine for a `Float`.
public func acos(_ x: Float) -> Float {
    acosf(x)
}

#if arch(x86_64) || arch(i386)
/// The inverse cosine for a `Float80`.
public func acos(_ x: Float80) -> Float80 {
    acosl(x)
}
#endif

/// The inverse sine for a `Float`.
public func asin(_ x: Float) -> Float {
    asinf(x)
}

#if arch(x86_64) || arch(i386)
/// The inverse sine for a `Float80`.
public func asin(_ x: Float80) -> Float80 {
    asinl(x)
}
#endif

/// The inverse tangent for a `Float`.
public func atan(_ x: Float) -> Float {
    atanf(x)
}

#if arch(x86_64) || arch(i386)
/// The inverse tangent for a `Float80`.
public func atan(_ x: Float80) -> Float80 {
    atanl(x)
}
#endif

/// The tangent for a `Float`.
public func tan(_ x: Float) -> Float {
    tanf(x)
}

#if arch(x86_64) || arch(i386)
/// The tangent for a `Float80`.
public func tan(_ x: Float80) -> Float80 {
    tanl(x)
}
#endif

/// The inverse hyperbolic cosine for a `Float`.
public func acosh(_ x: Float) -> Float {
    acoshf(x)
}

#if arch(x86_64) || arch(i386)
/// The inverse hyperbolic cosine for a `Float80`.
public func acosh(_ x: Float80) -> Float80 {
    acoshl(x)
}
#endif

/// The inverse hyperbolic sine for a `Float`.
public func asinh(_ x: Float) -> Float {
    asinhf(x)
}

#if arch(x86_64) || arch(i386)
/// The inverse hyperbolic sine for a `Float80`.
public func asinh(_ x: Float80) -> Float80 {
    asinhl(x)
}
#endif

/// The inverse hyperbolic tangent for a `Float`.
public func atanh(_ x: Float) -> Float {
    atanhf(x)
}

#if arch(x86_64) || arch(i386)
/// The inverse hyperbolic tangent for a `Float80`.
public func atanh(_ x: Float80) -> Float80 {
    atanhl(x)
}
#endif

/// The hyperbolic cosine for a `Float`.
public func cosh(_ x: Float) -> Float {
    coshf(x)
}

#if arch(x86_64) || arch(i386)
/// The hyperbolic cosine for a `Float80`.
public func cosh(_ x: Float80) -> Float80 {
    coshl(x)
}
#endif

/// The hyperbolic sine for a `Float`.
public func sinh(_ x: Float) -> Float {
    sinhf(x)
}

#if arch(x86_64) || arch(i386)
/// The hyperbolic sine for a `Float80`.
public func sinh(_ x: Float80) -> Float80 {
    sinhl(x)
}
#endif

/// The hyperbolic tangent for a `Float`.
public func tanh(_ x: Float) -> Float {
    tanhf(x)
}

#if arch(x86_64) || arch(i386)
/// The hyperbolic tangent for a `Float80`.
public func tanh(_ x: Float80) -> Float80 {
    tanhl(x)
}
#endif

/// E raised to x, minus one, accurate for small x (`Float` overload).
public func expm1(_ x: Float) -> Float {
    expm1f(x)
}

#if arch(x86_64) || arch(i386)
/// E raised to x, minus one, accurate for small x (`Float80` overload).
public func expm1(_ x: Float80) -> Float80 {
    expm1l(x)
}
#endif

/// Natural logarithm of one plus x, accurate for small x (`Float` overload).
public func log1p(_ x: Float) -> Float {
    log1pf(x)
}

#if arch(x86_64) || arch(i386)
/// Natural logarithm of one plus x, accurate for small x (`Float80` overload).
public func log1p(_ x: Float80) -> Float80 {
    log1pl(x)
}
#endif

/// Unbiased binary exponent of x, as a floating-point value (`Float` overload).
public func logb(_ x: Float) -> Float {
    logbf(x)
}

#if arch(x86_64) || arch(i386)
/// Unbiased binary exponent of x, as a floating-point value (`Float80` overload).
public func logb(_ x: Float80) -> Float80 {
    logbl(x)
}
#endif

/// The cube root for a `Float`.
public func cbrt(_ x: Float) -> Float {
    cbrtf(x)
}

#if arch(x86_64) || arch(i386)
/// The cube root for a `Float80`.
public func cbrt(_ x: Float80) -> Float80 {
    cbrtl(x)
}
#endif

/// The error function for a `Float`.
public func erf(_ x: Float) -> Float {
    erff(x)
}

#if arch(x86_64) || arch(i386)
/// The error function for a `Float80`.
public func erf(_ x: Float80) -> Float80 {
    erfl(x)
}
#endif

/// The complementary error function for a `Float`.
public func erfc(_ x: Float) -> Float {
    erfcf(x)
}

#if arch(x86_64) || arch(i386)
/// The complementary error function for a `Float80`.
public func erfc(_ x: Float80) -> Float80 {
    erfcl(x)
}
#endif

/// The gamma function for a `Float`.
public func tgamma(_ x: Float) -> Float {
    tgammaf(x)
}

#if arch(x86_64) || arch(i386)
/// The gamma function for a `Float80`.
public func tgamma(_ x: Float80) -> Float80 {
    tgammal(x)
}
#endif

/// The cosine for a `Float`.
public func cos(_ x: Float) -> Float {
    cosf(x)
}

#if arch(x86_64) || arch(i386)
/// The cosine for a `Float80`.
public func cos(_ x: Float80) -> Float80 {
    cosl(x)
}
#endif

/// The sine for a `Float`.
public func sin(_ x: Float) -> Float {
    sinf(x)
}

#if arch(x86_64) || arch(i386)
/// The sine for a `Float80`.
public func sin(_ x: Float80) -> Float80 {
    sinl(x)
}
#endif

/// E raised to x (`Float` overload).
public func exp(_ x: Float) -> Float {
    expf(x)
}

#if arch(x86_64) || arch(i386)
/// E raised to x (`Float80` overload).
public func exp(_ x: Float80) -> Float80 {
    expl(x)
}
#endif

/// Two raised to x (`Float` overload).
public func exp2(_ x: Float) -> Float {
    exp2f(x)
}

#if arch(x86_64) || arch(i386)
/// Two raised to x (`Float80` overload).
public func exp2(_ x: Float80) -> Float80 {
    exp2l(x)
}
#endif

/// Natural logarithm (`Float` overload).
public func log(_ x: Float) -> Float {
    logf(x)
}

#if arch(x86_64) || arch(i386)
/// Natural logarithm (`Float80` overload).
public func log(_ x: Float80) -> Float80 {
    logl(x)
}
#endif

/// The base-10 logarithm for a `Float`.
public func log10(_ x: Float) -> Float {
    log10f(x)
}

#if arch(x86_64) || arch(i386)
/// The base-10 logarithm for a `Float80`.
public func log10(_ x: Float80) -> Float80 {
    log10l(x)
}
#endif

/// The base-2 logarithm for a `Float`.
public func log2(_ x: Float) -> Float {
    log2f(x)
}

#if arch(x86_64) || arch(i386)
/// The base-2 logarithm for a `Float80`.
public func log2(_ x: Float80) -> Float80 {
    log2l(x)
}
#endif

/// X rounded to an integral value in the current rounding mode, without raising the inexact exception (`Float` overload).
public func nearbyint(_ x: Float) -> Float {
    nearbyintf(x)
}

#if arch(x86_64) || arch(i386)
/// X rounded to an integral value in the current rounding mode, without raising the inexact exception (`Float80` overload).
public func nearbyint(_ x: Float80) -> Float80 {
    nearbyintl(x)
}
#endif

/// X rounded to an integral value in the current rounding mode (`Float` overload).
public func rint(_ x: Float) -> Float {
    rintf(x)
}

#if arch(x86_64) || arch(i386)
/// X rounded to an integral value in the current rounding mode (`Float80` overload).
public func rint(_ x: Float80) -> Float80 {
    rintl(x)
}
#endif

// The Double overloads the overlay adds beside the C functions' own
// import, calling the C library's functions by name.

@_silgen_name("cos") private func c_cos(_ x: Double) -> Double

@_silgen_name("sin") private func c_sin(_ x: Double) -> Double

@_silgen_name("exp") private func c_exp(_ x: Double) -> Double

@_silgen_name("exp2") private func c_exp2(_ x: Double) -> Double

@_silgen_name("log") private func c_log(_ x: Double) -> Double

@_silgen_name("log10") private func c_log10(_ x: Double) -> Double

@_silgen_name("log2") private func c_log2(_ x: Double) -> Double

@_silgen_name("nearbyint") private func c_nearbyint(_ x: Double) -> Double

@_silgen_name("rint") private func c_rint(_ x: Double) -> Double


/// The cosine for a `Double`.
public func cos(_ x: Double) -> Double {
    c_cos(x)
}

/// The sine for a `Double`.
public func sin(_ x: Double) -> Double {
    c_sin(x)
}

/// E raised to x (`Double` overload).
public func exp(_ x: Double) -> Double {
    c_exp(x)
}

/// Two raised to x (`Double` overload).
public func exp2(_ x: Double) -> Double {
    c_exp2(x)
}

/// Natural logarithm (`Double` overload).
public func log(_ x: Double) -> Double {
    c_log(x)
}

/// The base-10 logarithm for a `Double`.
public func log10(_ x: Double) -> Double {
    c_log10(x)
}

/// The base-2 logarithm for a `Double`.
public func log2(_ x: Double) -> Double {
    c_log2(x)
}

/// X rounded to an integral value in the current rounding mode, without raising the inexact exception (`Double` overload).
public func nearbyint(_ x: Double) -> Double {
    c_nearbyint(x)
}

/// X rounded to an integral value in the current rounding mode (`Double` overload).
public func rint(_ x: Double) -> Double {
    c_rint(x)
}

// MARK: Two arguments

/// The angle of the point (rhs, lhs), in radians for a `Float`.
public func atan2(_ lhs: Float, _ rhs: Float) -> Float {
    atan2f(lhs, rhs)
}

#if arch(x86_64) || arch(i386)
/// The angle of the point (rhs, lhs), in radians for a `Float80`.
public func atan2(_ lhs: Float80, _ rhs: Float80) -> Float80 {
    atan2l(lhs, rhs)
}
#endif

/// Square root of lhs squared plus rhs squared, without undue overflow (`Float` overload).
public func hypot(_ lhs: Float, _ rhs: Float) -> Float {
    hypotf(lhs, rhs)
}

#if arch(x86_64) || arch(i386)
/// Square root of lhs squared plus rhs squared, without undue overflow (`Float80` overload).
public func hypot(_ lhs: Float80, _ rhs: Float80) -> Float80 {
    hypotl(lhs, rhs)
}
#endif

/// Lhs raised to the power rhs (`Float` overload).
public func pow(_ lhs: Float, _ rhs: Float) -> Float {
    powf(lhs, rhs)
}

#if arch(x86_64) || arch(i386)
/// Lhs raised to the power rhs (`Float80` overload).
public func pow(_ lhs: Float80, _ rhs: Float80) -> Float80 {
    powl(lhs, rhs)
}
#endif

/// Magnitude of lhs with the sign of rhs (`Float` overload).
public func copysign(_ lhs: Float, _ rhs: Float) -> Float {
    copysignf(lhs, rhs)
}

#if arch(x86_64) || arch(i386)
/// Magnitude of lhs with the sign of rhs (`Float80` overload).
public func copysign(_ lhs: Float80, _ rhs: Float80) -> Float80 {
    copysignl(lhs, rhs)
}
#endif

/// Next representable value after lhs in the direction of rhs (`Float` overload).
public func nextafter(_ lhs: Float, _ rhs: Float) -> Float {
    nextafterf(lhs, rhs)
}

#if arch(x86_64) || arch(i386)
/// Next representable value after lhs in the direction of rhs (`Float80` overload).
public func nextafter(_ lhs: Float80, _ rhs: Float80) -> Float80 {
    nextafterl(lhs, rhs)
}
#endif

/// Positive difference of lhs and rhs, or zero (`Float` overload).
public func fdim(_ lhs: Float, _ rhs: Float) -> Float {
    fdimf(lhs, rhs)
}

#if arch(x86_64) || arch(i386)
/// Positive difference of lhs and rhs, or zero (`Float80` overload).
public func fdim(_ lhs: Float80, _ rhs: Float80) -> Float80 {
    fdiml(lhs, rhs)
}
#endif

/// Larger of the two values, preferring a number over NaN (`Float` overload).
public func fmax(_ lhs: Float, _ rhs: Float) -> Float {
    fmaxf(lhs, rhs)
}

#if arch(x86_64) || arch(i386)
/// Larger of the two values, preferring a number over NaN (`Float80` overload).
public func fmax(_ lhs: Float80, _ rhs: Float80) -> Float80 {
    fmaxl(lhs, rhs)
}
#endif

/// Smaller of the two values, preferring a number over NaN (`Float` overload).
public func fmin(_ lhs: Float, _ rhs: Float) -> Float {
    fminf(lhs, rhs)
}

#if arch(x86_64) || arch(i386)
/// Smaller of the two values, preferring a number over NaN (`Float80` overload).
public func fmin(_ lhs: Float80, _ rhs: Float80) -> Float80 {
    fminl(lhs, rhs)
}
#endif

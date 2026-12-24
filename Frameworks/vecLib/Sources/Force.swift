import vecLibPrivate

// vForce: functions of the math library over whole arrays. Each takes the result first and the count through a
// pointer. Where there are two inputs the earlier one is the first argument of the function, except for vvpow,
// which raises the later one to the earlier.

/// The square root of each element.
@c
public func vvsqrt(_ p0: UnsafeMutablePointer<Double>, _ p1: UnsafePointer<Double>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { $0.squareRoot() }
}

/// The square root of each element.
@c
public func vvsqrtf(_ p0: UnsafeMutablePointer<Float>, _ p1: UnsafePointer<Float>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { $0.squareRoot() }
}

/// The cube root of each element.
@c
public func vvcbrt(_ p0: UnsafeMutablePointer<Double>, _ p1: UnsafePointer<Double>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Double.cbrt($0) }
}

/// The cube root of each element.
@c
public func vvcbrtf(_ p0: UnsafeMutablePointer<Float>, _ p1: UnsafePointer<Float>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Float.cbrt($0) }
}

/// One over the square root of each element.
@c
public func vvrsqrt(_ p0: UnsafeMutablePointer<Double>, _ p1: UnsafePointer<Double>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { 1 / $0.squareRoot() }
}

/// One over the square root of each element.
@c
public func vvrsqrtf(_ p0: UnsafeMutablePointer<Float>, _ p1: UnsafePointer<Float>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { 1 / $0.squareRoot() }
}

/// One over each element.
@c
public func vvrec(_ p0: UnsafeMutablePointer<Double>, _ p1: UnsafePointer<Double>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { 1 / $0 }
}

/// One over each element.
@c
public func vvrecf(_ p0: UnsafeMutablePointer<Float>, _ p1: UnsafePointer<Float>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { 1 / $0 }
}

/// e to each element.
@c
public func vvexp(_ p0: UnsafeMutablePointer<Double>, _ p1: UnsafePointer<Double>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Double.exp($0) }
}

/// e to each element.
@c
public func vvexpf(_ p0: UnsafeMutablePointer<Float>, _ p1: UnsafePointer<Float>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Float.exp($0) }
}

/// 2 to each element.
@c
public func vvexp2(_ p0: UnsafeMutablePointer<Double>, _ p1: UnsafePointer<Double>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Double.exp2($0) }
}

/// 2 to each element.
@c
public func vvexp2f(_ p0: UnsafeMutablePointer<Float>, _ p1: UnsafePointer<Float>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Float.exp2($0) }
}

/// e to each element, less one.
@c
public func vvexpm1(_ p0: UnsafeMutablePointer<Double>, _ p1: UnsafePointer<Double>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Double.expm1($0) }
}

/// e to each element, less one.
@c
public func vvexpm1f(_ p0: UnsafeMutablePointer<Float>, _ p1: UnsafePointer<Float>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Float.expm1($0) }
}

/// The natural logarithm of each element.
@c
public func vvlog(_ p0: UnsafeMutablePointer<Double>, _ p1: UnsafePointer<Double>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Double.log($0) }
}

/// The natural logarithm of each element.
@c
public func vvlogf(_ p0: UnsafeMutablePointer<Float>, _ p1: UnsafePointer<Float>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Float.log($0) }
}

/// The logarithm to base 2 of each element.
@c
public func vvlog2(_ p0: UnsafeMutablePointer<Double>, _ p1: UnsafePointer<Double>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Double.log2($0) }
}

/// The logarithm to base 2 of each element.
@c
public func vvlog2f(_ p0: UnsafeMutablePointer<Float>, _ p1: UnsafePointer<Float>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Float.log2($0) }
}

/// The logarithm to base 10 of each element.
@c
public func vvlog10(_ p0: UnsafeMutablePointer<Double>, _ p1: UnsafePointer<Double>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Double.log10($0) }
}

/// The logarithm to base 10 of each element.
@c
public func vvlog10f(_ p0: UnsafeMutablePointer<Float>, _ p1: UnsafePointer<Float>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Float.log10($0) }
}

/// The natural logarithm of one plus each element.
@c
public func vvlog1p(_ p0: UnsafeMutablePointer<Double>, _ p1: UnsafePointer<Double>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Double.log1p($0) }
}

/// The natural logarithm of one plus each element.
@c
public func vvlog1pf(_ p0: UnsafeMutablePointer<Float>, _ p1: UnsafePointer<Float>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Float.log1p($0) }
}

/// The exponent of each element.
@c
public func vvlogb(_ p0: UnsafeMutablePointer<Double>, _ p1: UnsafePointer<Double>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Double.logb($0) }
}

/// The exponent of each element.
@c
public func vvlogbf(_ p0: UnsafeMutablePointer<Float>, _ p1: UnsafePointer<Float>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Float.logb($0) }
}

/// The sine of each element.
@c
public func vvsin(_ p0: UnsafeMutablePointer<Double>, _ p1: UnsafePointer<Double>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Double.sin($0) }
}

/// The sine of each element.
@c
public func vvsinf(_ p0: UnsafeMutablePointer<Float>, _ p1: UnsafePointer<Float>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Float.sin($0) }
}

/// The cosine of each element.
@c
public func vvcos(_ p0: UnsafeMutablePointer<Double>, _ p1: UnsafePointer<Double>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Double.cos($0) }
}

/// The cosine of each element.
@c
public func vvcosf(_ p0: UnsafeMutablePointer<Float>, _ p1: UnsafePointer<Float>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Float.cos($0) }
}

/// The tangent of each element.
@c
public func vvtan(_ p0: UnsafeMutablePointer<Double>, _ p1: UnsafePointer<Double>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Double.tan($0) }
}

/// The tangent of each element.
@c
public func vvtanf(_ p0: UnsafeMutablePointer<Float>, _ p1: UnsafePointer<Float>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Float.tan($0) }
}

/// The angle whose sine is each element.
@c
public func vvasin(_ p0: UnsafeMutablePointer<Double>, _ p1: UnsafePointer<Double>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Double.asin($0) }
}

/// The angle whose sine is each element.
@c
public func vvasinf(_ p0: UnsafeMutablePointer<Float>, _ p1: UnsafePointer<Float>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Float.asin($0) }
}

/// The angle whose cosine is each element.
@c
public func vvacos(_ p0: UnsafeMutablePointer<Double>, _ p1: UnsafePointer<Double>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Double.acos($0) }
}

/// The angle whose cosine is each element.
@c
public func vvacosf(_ p0: UnsafeMutablePointer<Float>, _ p1: UnsafePointer<Float>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Float.acos($0) }
}

/// The angle whose tangent is each element.
@c
public func vvatan(_ p0: UnsafeMutablePointer<Double>, _ p1: UnsafePointer<Double>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Double.atan($0) }
}

/// The angle whose tangent is each element.
@c
public func vvatanf(_ p0: UnsafeMutablePointer<Float>, _ p1: UnsafePointer<Float>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Float.atan($0) }
}

/// The hyperbolic sine of each element.
@c
public func vvsinh(_ p0: UnsafeMutablePointer<Double>, _ p1: UnsafePointer<Double>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Double.sinh($0) }
}

/// The hyperbolic sine of each element.
@c
public func vvsinhf(_ p0: UnsafeMutablePointer<Float>, _ p1: UnsafePointer<Float>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Float.sinh($0) }
}

/// The hyperbolic cosine of each element.
@c
public func vvcosh(_ p0: UnsafeMutablePointer<Double>, _ p1: UnsafePointer<Double>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Double.cosh($0) }
}

/// The hyperbolic cosine of each element.
@c
public func vvcoshf(_ p0: UnsafeMutablePointer<Float>, _ p1: UnsafePointer<Float>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Float.cosh($0) }
}

/// The hyperbolic tangent of each element.
@c
public func vvtanh(_ p0: UnsafeMutablePointer<Double>, _ p1: UnsafePointer<Double>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Double.tanh($0) }
}

/// The hyperbolic tangent of each element.
@c
public func vvtanhf(_ p0: UnsafeMutablePointer<Float>, _ p1: UnsafePointer<Float>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Float.tanh($0) }
}

/// The inverse hyperbolic sine of each element.
@c
public func vvasinh(_ p0: UnsafeMutablePointer<Double>, _ p1: UnsafePointer<Double>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Double.asinh($0) }
}

/// The inverse hyperbolic sine of each element.
@c
public func vvasinhf(_ p0: UnsafeMutablePointer<Float>, _ p1: UnsafePointer<Float>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Float.asinh($0) }
}

/// The inverse hyperbolic cosine of each element.
@c
public func vvacosh(_ p0: UnsafeMutablePointer<Double>, _ p1: UnsafePointer<Double>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Double.acosh($0) }
}

/// The inverse hyperbolic cosine of each element.
@c
public func vvacoshf(_ p0: UnsafeMutablePointer<Float>, _ p1: UnsafePointer<Float>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Float.acosh($0) }
}

/// The inverse hyperbolic tangent of each element.
@c
public func vvatanh(_ p0: UnsafeMutablePointer<Double>, _ p1: UnsafePointer<Double>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Double.atanh($0) }
}

/// The inverse hyperbolic tangent of each element.
@c
public func vvatanhf(_ p0: UnsafeMutablePointer<Float>, _ p1: UnsafePointer<Float>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Float.atanh($0) }
}

/// The magnitude of each element.
@c
public func vvfabs(_ p0: UnsafeMutablePointer<Double>, _ p1: UnsafePointer<Double>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { abs($0) }
}

/// The magnitude of each element.
@c
public func vvfabsf(_ p0: UnsafeMutablePointer<Float>, _ p1: UnsafePointer<Float>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { abs($0) }
}

/// Each element rounded down.
@c
public func vvfloor(_ p0: UnsafeMutablePointer<Double>, _ p1: UnsafePointer<Double>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { $0.rounded(.down) }
}

/// Each element rounded down.
@c
public func vvfloorf(_ p0: UnsafeMutablePointer<Float>, _ p1: UnsafePointer<Float>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { $0.rounded(.down) }
}

/// Each element rounded up.
@c
public func vvceil(_ p0: UnsafeMutablePointer<Double>, _ p1: UnsafePointer<Double>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { $0.rounded(.up) }
}

/// Each element rounded up.
@c
public func vvceilf(_ p0: UnsafeMutablePointer<Float>, _ p1: UnsafePointer<Float>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { $0.rounded(.up) }
}

/// Each element rounded to the nearest whole number, halves to even.
@c
public func vvnint(_ p0: UnsafeMutablePointer<Double>, _ p1: UnsafePointer<Double>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { $0.rounded(.toNearestOrEven) }
}

/// Each element rounded to the nearest whole number, halves to even.
@c
public func vvnintf(_ p0: UnsafeMutablePointer<Float>, _ p1: UnsafePointer<Float>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { $0.rounded(.toNearestOrEven) }
}

/// Each element cut to a whole number.
@c
public func vvint(_ p0: UnsafeMutablePointer<Double>, _ p1: UnsafePointer<Double>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { $0.rounded(.towardZero) }
}

/// Each element cut to a whole number.
@c
public func vvintf(_ p0: UnsafeMutablePointer<Float>, _ p1: UnsafePointer<Float>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { $0.rounded(.towardZero) }
}

/// The sine of pi times each element.
@c
public func vvsinpi(_ p0: UnsafeMutablePointer<Double>, _ p1: UnsafePointer<Double>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Double(Element.sinPi(Double($0))) }
}

/// The sine of pi times each element.
@c
public func vvsinpif(_ p0: UnsafeMutablePointer<Float>, _ p1: UnsafePointer<Float>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Float(Element.sinPi(Double($0))) }
}

/// The cosine of pi times each element.
@c
public func vvcospi(_ p0: UnsafeMutablePointer<Double>, _ p1: UnsafePointer<Double>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Double(Element.cosPi(Double($0))) }
}

/// The cosine of pi times each element.
@c
public func vvcospif(_ p0: UnsafeMutablePointer<Float>, _ p1: UnsafePointer<Float>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Float(Element.cosPi(Double($0))) }
}

/// The tangent of pi times each element.
@c
public func vvtanpi(_ p0: UnsafeMutablePointer<Double>, _ p1: UnsafePointer<Double>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Double(Element.tanPi(Double($0))) }
}

/// The tangent of pi times each element.
@c
public func vvtanpif(_ p0: UnsafeMutablePointer<Float>, _ p1: UnsafePointer<Float>, _ p2: UnsafePointer<Int32>) {
    Strided.map(p1, 1, into: p0, 1, count: UInt(max(p2.pointee, 0))) { Float(Element.tanPi(Double($0))) }
}

/// The later array's elements to the powers in the earlier.
@c
public func vvpow(_ p0: UnsafeMutablePointer<Double>, _ p1: UnsafePointer<Double>, _ p2: UnsafePointer<Double>,
                  _ p3: UnsafePointer<Int32>) {
    Strided.map(p1, 1, p2, 1, into: p0, 1, count: UInt(max(p3.pointee, 0))) { Double.pow($1, $0) }
}

/// The later array's elements to the powers in the earlier.
@c
public func vvpowf(_ p0: UnsafeMutablePointer<Float>, _ p1: UnsafePointer<Float>, _ p2: UnsafePointer<Float>,
                   _ p3: UnsafePointer<Int32>) {
    Strided.map(p1, 1, p2, 1, into: p0, 1, count: UInt(max(p3.pointee, 0))) { Float.pow($1, $0) }
}

/// The angle of each point, y in the earlier array and x in the later.
@c
public func vvatan2(_ p0: UnsafeMutablePointer<Double>, _ p1: UnsafePointer<Double>, _ p2: UnsafePointer<Double>,
                    _ p3: UnsafePointer<Int32>) {
    Strided.map(p1, 1, p2, 1, into: p0, 1, count: UInt(max(p3.pointee, 0))) { Double.atan2($0, $1) }
}

/// The angle of each point, y in the earlier array and x in the later.
@c
public func vvatan2f(_ p0: UnsafeMutablePointer<Float>, _ p1: UnsafePointer<Float>, _ p2: UnsafePointer<Float>,
                     _ p3: UnsafePointer<Int32>) {
    Strided.map(p1, 1, p2, 1, into: p0, 1, count: UInt(max(p3.pointee, 0))) { Float.atan2($0, $1) }
}

/// The earlier array divided by the later.
@c
public func vvdiv(_ p0: UnsafeMutablePointer<Double>, _ p1: UnsafePointer<Double>, _ p2: UnsafePointer<Double>,
                  _ p3: UnsafePointer<Int32>) {
    Strided.map(p1, 1, p2, 1, into: p0, 1, count: UInt(max(p3.pointee, 0))) { $0 / $1 }
}

/// The earlier array divided by the later.
@c
public func vvdivf(_ p0: UnsafeMutablePointer<Float>, _ p1: UnsafePointer<Float>, _ p2: UnsafePointer<Float>,
                   _ p3: UnsafePointer<Int32>) {
    Strided.map(p1, 1, p2, 1, into: p0, 1, count: UInt(max(p3.pointee, 0))) { $0 / $1 }
}

/// What is left of the earlier array's elements divided by the later's, with the sign of the earlier.
@c
public func vvfmod(_ p0: UnsafeMutablePointer<Double>, _ p1: UnsafePointer<Double>, _ p2: UnsafePointer<Double>,
                   _ p3: UnsafePointer<Int32>) {
    Strided.map(p1, 1, p2, 1, into: p0, 1, count: UInt(max(p3.pointee, 0))) { Double.fmod($0, $1) }
}

/// What is left of the earlier array's elements divided by the later's, with the sign of the earlier.
@c
public func vvfmodf(_ p0: UnsafeMutablePointer<Float>, _ p1: UnsafePointer<Float>, _ p2: UnsafePointer<Float>,
                    _ p3: UnsafePointer<Int32>) {
    Strided.map(p1, 1, p2, 1, into: p0, 1, count: UInt(max(p3.pointee, 0))) { Float.fmod($0, $1) }
}

/// What is left of the earlier array's elements divided by the later's, from the nearest quotient.
@c
public func vvremainder(_ p0: UnsafeMutablePointer<Double>, _ p1: UnsafePointer<Double>, _ p2: UnsafePointer<Double>,
                        _ p3: UnsafePointer<Int32>) {
    Strided.map(p1, 1, p2, 1, into: p0, 1, count: UInt(max(p3.pointee, 0))) { Double.remainder($0, $1) }
}

/// What is left of the earlier array's elements divided by the later's, from the nearest quotient.
@c
public func vvremainderf(_ p0: UnsafeMutablePointer<Float>, _ p1: UnsafePointer<Float>, _ p2: UnsafePointer<Float>,
                         _ p3: UnsafePointer<Int32>) {
    Strided.map(p1, 1, p2, 1, into: p0, 1, count: UInt(max(p3.pointee, 0))) { Float.remainder($0, $1) }
}

/// The earlier array's magnitudes with the later's signs.
@c
public func vvcopysign(_ p0: UnsafeMutablePointer<Double>, _ p1: UnsafePointer<Double>, _ p2: UnsafePointer<Double>,
                       _ p3: UnsafePointer<Int32>) {
    Strided.map(p1, 1, p2, 1, into: p0, 1, count: UInt(max(p3.pointee, 0))) { Double(signOf: $1, magnitudeOf: $0) }
}

/// The earlier array's magnitudes with the later's signs.
@c
public func vvcopysignf(_ p0: UnsafeMutablePointer<Float>, _ p1: UnsafePointer<Float>, _ p2: UnsafePointer<Float>,
                        _ p3: UnsafePointer<Int32>) {
    Strided.map(p1, 1, p2, 1, into: p0, 1, count: UInt(max(p3.pointee, 0))) { Float(signOf: $1, magnitudeOf: $0) }
}

/// The value next to each of the earlier array's elements, toward the later's.
@c
public func vvnextafter(_ p0: UnsafeMutablePointer<Double>, _ p1: UnsafePointer<Double>, _ p2: UnsafePointer<Double>,
                        _ p3: UnsafePointer<Int32>) {
    Strided.map(p1, 1, p2, 1, into: p0, 1, count: UInt(max(p3.pointee, 0))) { Element.next($0, toward: $1) }
}

/// The value next to each of the earlier array's elements, toward the later's.
@c
public func vvnextafterf(_ p0: UnsafeMutablePointer<Float>, _ p1: UnsafePointer<Float>, _ p2: UnsafePointer<Float>,
                         _ p3: UnsafePointer<Int32>) {
    Strided.map(p1, 1, p2, 1, into: p0, 1, count: UInt(max(p3.pointee, 0))) { Element.next($0, toward: $1) }
}

/// The sine and the cosine of each element.
@c
public func vvsincos(_ p0: UnsafeMutablePointer<Double>, _ p1: UnsafeMutablePointer<Double>, _ p2: UnsafePointer<Double>,
                     _ p3: UnsafePointer<Int32>) {
    Vector.sineCosine(p2, sine: p0, cosine: p1, count: Int(p3.pointee))
}

/// The sine and the cosine of each element.
@c
public func vvsincosf(_ p0: UnsafeMutablePointer<Float>, _ p1: UnsafeMutablePointer<Float>, _ p2: UnsafePointer<Float>,
                      _ p3: UnsafePointer<Int32>) {
    Vector.sineCosine(p2, sine: p0, cosine: p1, count: Int(p3.pointee))
}

// One exponent for every element.
/// Each element to one power.
@c
public func vvpows(_ p0: UnsafeMutablePointer<Double>, _ p1: UnsafePointer<Double>, _ p2: UnsafePointer<Double>,
                   _ p3: UnsafePointer<Int32>) {
    let exponent = p1.pointee
    Strided.map(p2, 1, into: p0, 1, count: UInt(max(p3.pointee, 0))) { Double.pow($0, exponent) }
}

/// Each element to one power.
@c
public func vvpowsf(_ p0: UnsafeMutablePointer<Float>, _ p1: UnsafePointer<Float>, _ p2: UnsafePointer<Float>,
                    _ p3: UnsafePointer<Int32>) {
    let exponent = p1.pointee
    Strided.map(p2, 1, into: p0, 1, count: UInt(max(p3.pointee, 0))) { Float.pow($0, exponent) }
}

/// The point on the unit circle at each angle.
@c
public func vvcosisin(_ p0: OpaquePointer, _ p1: UnsafePointer<Double>, _ p2: UnsafePointer<Int32>) {
    Vector.unitCircle(p1, into: UnsafeMutableRawPointer(p0).assumingMemoryBound(to: Double.self), count: Int(p2.pointee))
}

/// The point on the unit circle at each angle.
@c
public func vvcosisinf(_ p0: OpaquePointer, _ p1: UnsafePointer<Float>, _ p2: UnsafePointer<Int32>) {
    Vector.unitCircle(p1, into: UnsafeMutableRawPointer(p0).assumingMemoryBound(to: Float.self), count: Int(p2.pointee))
}

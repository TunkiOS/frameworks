import CarbonCorePrivate

// FixMath.h: arithmetic on Fixed, Fract and wide numbers.

/// The quotient of two integers as a Fixed.
@_cdecl("FixRatio")
public func fixRatio(_ numerator: Int16, _ denominator: Int16) -> Int32 { FixedMath.divide(Int32(numerator), Int32(denominator), bits: FixedMath.fixedBits) }

/// The product of a Fixed and another number, which has the other number's form.
@_cdecl("FixMul")
public func fixMul(_ a: Int32, _ b: Int32) -> Int32 { FixedMath.multiply(a, b, bits: FixedMath.fixedBits) }

/// A Fixed rounded to an integer.
@_cdecl("FixRound")
public func fixRound(_ value: Int32) -> Int16 { FixedMath.round(value) }

/// A Fixed as a Fract.
@_cdecl("Fix2Frac")
public func fix2Frac(_ value: Int32) -> Int32 { FixedMath.fract(fixed: value) }

/// A Fixed rounded to a 32-bit integer.
@_cdecl("Fix2Long")
public func fix2Long(_ value: Int32) -> Int32 { FixedMath.integer(value) }

/// An integer as a Fixed.
@_cdecl("Long2Fix")
public func long2Fix(_ value: Int32) -> Int32 { FixedMath.fixed(value) }

/// A Fract as a Fixed.
@_cdecl("Frac2Fix")
public func frac2Fix(_ value: Int32) -> Int32 { FixedMath.fixed(fract: value) }

/// The product of a Fract and another number, which has the other number's form.
@_cdecl("FracMul")
public func fracMul(_ x: Int32, _ y: Int32) -> Int32 { FixedMath.multiply(x, y, bits: FixedMath.fractBits) }

/// The quotient of two numbers of one form as a Fixed.
@_cdecl("FixDiv")
public func fixDiv(_ x: Int32, _ y: Int32) -> Int32 { FixedMath.divide(x, y, bits: FixedMath.fixedBits) }

/// The quotient of two numbers of one form as a Fract.
@_cdecl("FracDiv")
public func fracDiv(_ x: Int32, _ y: Int32) -> Int32 { FixedMath.divide(x, y, bits: FixedMath.fractBits) }

/// The square root of a Fract taken as unsigned.
@_cdecl("FracSqrt")
public func fracSqrt(_ value: Int32) -> Int32 { FixedMath.squareRoot(value) }

/// The sine of an angle in radians, a Fixed, as a Fract.
@_cdecl("FracSin")
public func fracSin(_ angle: Int32) -> Int32 { FixedMath.sine(angle) }

/// The cosine of an angle in radians, a Fixed, as a Fract.
@_cdecl("FracCos")
public func fracCos(_ angle: Int32) -> Int32 { FixedMath.cosine(angle) }

/// The angle of a point in radians, as a Fixed.
@_cdecl("FixATan2")
public func fixATan2(_ x: Int32, _ y: Int32) -> Int32 { FixedMath.angle(x: x, y: y) }

/// A Fract as a double.
@_cdecl("Frac2X")
public func frac2X(_ value: Int32) -> Double { FixedMath.double(value, bits: FixedMath.fractBits) }

/// A Fixed as a double.
@_cdecl("Fix2X")
public func fix2X(_ value: Int32) -> Double { FixedMath.double(value, bits: FixedMath.fixedBits) }

/// A double as the nearest Fixed.
@_cdecl("X2Fix")
public func x2Fix(_ value: Double) -> Int32 { FixedMath.number(value, bits: FixedMath.fixedBits) }

/// A double as the nearest Fract.
@_cdecl("X2Frac")
public func x2Frac(_ value: Double) -> Int32 { FixedMath.number(value, bits: FixedMath.fractBits) }

/// The product of two unsigned Fixed numbers divided by a third, with nothing lost in between.
@_cdecl("UnsignedFixedMulDiv")
public func unsignedFixedMulDiv(_ value: UInt32, _ multiplier: UInt32, _ divisor: UInt32) -> UInt32 {
    FixedMath.multiplyDivide(value, multiplier, divisor)
}

// MARK: wide

/// Orders two wide numbers: -1, 0 or 1.
@_cdecl("WideCompare")
public func wideCompare(_ target: UnsafePointer<Int64>, _ source: UnsafePointer<Int64>) -> Int16 {
    target.pointee < source.pointee ? -1 : target.pointee > source.pointee ? 1 : 0
}

/// Adds a wide number to another in place.
@_cdecl("WideAdd")
public func wideAdd(_ target: UnsafeMutablePointer<Int64>, _ source: UnsafePointer<Int64>) -> UnsafeMutablePointer<Int64> {
    target.pointee &+= source.pointee
    return target
}

/// Subtracts a wide number from another in place.
@_cdecl("WideSubtract")
public func wideSubtract(_ target: UnsafeMutablePointer<Int64>, _ source: UnsafePointer<Int64>) -> UnsafeMutablePointer<Int64> {
    target.pointee &-= source.pointee
    return target
}

/// Changes the sign of a wide number in place.
@_cdecl("WideNegate")
public func wideNegate(_ target: UnsafeMutablePointer<Int64>) -> UnsafeMutablePointer<Int64> {
    target.pointee = 0 &- target.pointee
    return target
}

/// Shifts a wide number right, rounding, or left by a negative count.
@_cdecl("WideShift")
public func wideShift(_ target: UnsafeMutablePointer<Int64>, _ count: Int32) -> UnsafeMutablePointer<Int64> {
    target.pointee = WideMath.roundedShift(target.pointee, count)
    return target
}

/// Shifts a wide number right, dropping bits, or left by a negative count.
@_cdecl("WideBitShift")
public func wideBitShift(_ target: UnsafeMutablePointer<Int64>, _ count: Int32) -> UnsafeMutablePointer<Int64> {
    target.pointee = WideMath.shift(target.pointee, count)
    return target
}

/// The square root of a wide number taken as unsigned, rounded.
@_cdecl("WideSquareRoot")
public func wideSquareRoot(_ source: UnsafePointer<UInt64>) -> UInt32 { WideMath.squareRoot(source.pointee) }

/// The whole product of two integers.
@_cdecl("WideMultiply")
public func wideMultiply(_ multiplicand: Int32, _ multiplier: Int32, _ target: UnsafeMutablePointer<Int64>) -> UnsafeMutablePointer<Int64> {
    target.pointee = Int64(multiplicand) * Int64(multiplier)
    return target
}

/// Whether there is somewhere to store a remainder: no pointer has every bit set.
private func isWanted(_ remainder: UnsafeMutablePointer<Int32>?) -> Bool {
    remainder != nil && Int(bitPattern: remainder) != -1
}

/// Divides a wide number, giving a 32-bit quotient and the remainder. Without a pointer for the remainder the quotient
/// is rounded.
// QUIRK: a quotient that doesn't fit is the closest integer that does, with 0x80000000 for its remainder; where the
// remainder's pointer is -1 the quotient is 0x80000000 whatever its sign. A division by zero gives 0, and a quotient
// just between two integers is rounded toward zero. Observed on macOS 27.0 with 1369 pairs of numbers, pinned by
// TestWide in Tests/main.m.
@_cdecl("WideDivide")
public func wideDivide(_ dividend: UnsafePointer<Int64>, _ divisor: Int32, _ remainder: UnsafeMutablePointer<Int32>?) -> Int32 {
    if isWanted(remainder) {
        let result = WideMath.divide32(dividend.pointee, divisor)
        remainder?.pointee = result.remainder
        return result.quotient
    }
    let quotient = WideMath.roundedDivide(dividend.pointee, divisor)
    return Int32(exactly: quotient) ?? (remainder == nil ? Int32(clamping: quotient) : .min)
}

/// Divides a wide number in place, giving the remainder too. Without a pointer for the remainder the quotient is
/// rounded.
@_cdecl("WideWideDivide")
public func wideWideDivide(_ dividend: UnsafeMutablePointer<Int64>, _ divisor: Int32, _ remainder: UnsafeMutablePointer<Int32>?) -> UnsafeMutablePointer<Int64> {
    if isWanted(remainder) {
        let result = WideMath.divide(dividend.pointee, divisor)
        remainder?.pointee = result.remainder
        dividend.pointee = result.quotient
    } else {
        dividend.pointee = WideMath.roundedDivide(dividend.pointee, divisor)
    }
    return dividend
}

// Fixed-point arithmetic: Fixed has 16 bits after the point and Fract 30, both in a signed 32-bit integer. A result
// that doesn't fit becomes the largest or the smallest number.

#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

public enum FixedMath {

    /// How many bits come after the point.
    public static let fixedBits: Int64 = 16
    public static let fractBits: Int64 = 30

    static func saturate(_ value: Int64) -> Int32 { Int32(clamping: value) }

    /// A product of two numbers of which one has `bits` after the point, rounded.
    // QUIRK: the product is rounded twice, to halves and then to a whole, halves up both times, so that a quarter
    // already rounds up. Observed on macOS 27.0 for FixMul and FracMul, pinned by products in FixedMathTests.
    public static func multiply(_ a: Int32, _ b: Int32, bits: Int64) -> Int32 {
        saturate((Int64(a) * Int64(b) + (3 << (bits - 2))) >> bits)
    }

    /// The quotient with `bits` after the point, rounded, halves up. A division by zero gives the extreme of the
    /// dividend's sign.
    public static func divide(_ dividend: Int32, _ divisor: Int32, bits: Int64) -> Int32 {
        guard divisor != 0 else { return dividend < 0 ? .min : .max }
        let numerator = (Int64(dividend) << (bits + 1)) * Int64(divisor.signum()), denominator = Int64(divisor.magnitude)
        let halves = numerator + denominator
        let quotient = halves / (2 * denominator)
        return saturate(halves < 0 && halves % (2 * denominator) != 0 ? quotient - 1 : quotient)
    }

    /// A Fixed as the nearest integer, halves up, no larger than a short holds.
    public static func round(_ value: Int32) -> Int16 { Int16(clamping: (Int64(value) + 0x8000) >> 16) }

    /// A Fixed as the nearest integer, halves up.
    public static func integer(_ value: Int32) -> Int32 { Int32((Int64(value) + 0x8000) >> 16) }

    /// An integer as a Fixed.
    public static func fixed(_ value: Int32) -> Int32 { saturate(Int64(value) << 16) }

    public static func fract(fixed value: Int32) -> Int32 { saturate(Int64(value) << 14) }
    public static func fixed(fract value: Int32) -> Int32 { saturate((Int64(value) + 0x2000) >> 14) }

    public static func double(_ value: Int32, bits: Int64) -> Double { Double(value) / Double(Int64(1) << bits) }

    /// A number with `bits` after the point, rounded, halves up. NaN is the smallest number.
    public static func number(_ value: Double, bits: Int64) -> Int32 {
        guard !value.isNaN else { return .min }
        let scaled = (value * Double(Int64(1) << bits) + 0.5).rounded(.down)
        return scaled >= 2_147_483_647 ? .max : scaled <= -2_147_483_648 ? .min : Int32(scaled)
    }

    /// The square root of a Fract, whose sign bit counts as a bit of the number, in the operand and the result.
    public static func squareRoot(_ value: Int32) -> Int32 {
        Int32(bitPattern: UInt32((Double(UInt32(bitPattern: value)) * 1_073_741_824).squareRoot().rounded()))
    }

    /// The sine of an angle in radians: a Fixed in, a Fract out.
    // QUIRK: a quarter of a turn is 102944 / 65536 exactly here, so the sine of twice that is 0. Observed on macOS 27.0,
    // pinned by turns in FixedMathTests.
    public static func sine(_ angle: Int32) -> Int32 {
        let (quarters, rest) = turn(angle)
        let value = double(rest, bits: fixedBits)
        switch quarters {
        case 0: return number(sin(value), bits: fractBits)
        case 1: return number(cos(value), bits: fractBits)
        case 2: return number(-sin(value), bits: fractBits)
        default: return number(-cos(value), bits: fractBits)
        }
    }

    public static func cosine(_ angle: Int32) -> Int32 {
        let (quarters, rest) = turn(angle)
        let value = double(rest, bits: fixedBits)
        switch quarters {
        case 0: return number(cos(value), bits: fractBits)
        case 1: return number(-sin(value), bits: fractBits)
        case 2: return number(-cos(value), bits: fractBits)
        default: return number(sin(value), bits: fractBits)
        }
    }

    /// An angle as whole quarters of a turn, 0 to 3, and what is left, at most half a quarter either way.
    private static func turn(_ angle: Int32) -> (quarters: Int32, rest: Int32) {
        var quarters = angle / quarter, rest = angle % quarter
        if rest > quarter / 2 { quarters += 1; rest -= quarter }
        if rest < -quarter / 2 { quarters -= 1; rest += quarter }
        return (quarters & 3, rest)
    }

    private static let quarter: Int32 = 102_944

    /// The angle of a point, in radians as a Fixed.
    // QUIRK: the angle is worked out from the closer axis and added to that axis' own, already rounded, so it can be one
    // off the nearest Fixed. Observed on macOS 27.0, pinned by angles in FixedMathTests.
    public static func angle(x: Int32, y: Int32) -> Int32 {
        guard x != 0 || y != 0 else { return 0 }
        let width = Double(x.magnitude), height = Double(y.magnitude)
        var angle = height <= width ? number(atan(height / width), bits: fixedBits) : quarter - number(atan(width / height), bits: fixedBits)
        if x < 0 { angle = 2 * quarter - angle }
        return y < 0 ? -angle : angle
    }

    /// value × multiplier ÷ divisor on unsigned Fixed numbers, rounded down. A division by zero gives the largest Fixed.
    public static func multiplyDivide(_ value: UInt32, _ multiplier: UInt32, _ divisor: UInt32) -> UInt32 {
        guard divisor != 0 else { return 0x7FFF_FFFF }
        return UInt32(clamping: UInt64(value) * UInt64(multiplier) / UInt64(divisor))
    }
}

/// Arithmetic on a signed 64-bit `wide`.
public enum WideMath {

    /// Shifts right by a count, or left by a negative one. Only the count's last six bits matter.
    public static func shift(_ value: Int64, _ count: Int32) -> Int64 {
        count >= 0 ? value >> Int64(count & 63) : value << Int64((0 &- count) & 63)
    }

    /// The same, a shift to the right rounded to the nearest, halves up.
    public static func roundedShift(_ value: Int64, _ count: Int32) -> Int64 {
        guard count > 0, count & 63 != 0 else { return shift(value, count) }
        let half = (value >> Int64((count & 63) - 1)) & 1
        return shift(value, count) + half
    }

    /// The square root of the number as an unsigned one, rounded to the nearest, which is no larger than 32 bits hold.
    public static func squareRoot(_ value: UInt64) -> UInt32 {
        var root: UInt64 = 0
        var bit: UInt64 = 1 << 31
        while bit != 0 {
            let candidate = root | bit
            if candidate * candidate <= value { root = candidate }
            bit >>= 1
        }
        return UInt32(clamping: value - root * root > root ? root + 1 : root)
    }

    /// The quotient and the remainder. A division by zero gives 0 for both.
    public static func divide(_ dividend: Int64, _ divisor: Int32) -> (quotient: Int64, remainder: Int32) {
        guard divisor != 0 else { return (0, 0) }
        guard divisor != -1 else { return (0 &- dividend, 0) }
        return (dividend / Int64(divisor), Int32(dividend % Int64(divisor)))
    }

    /// The quotient rounded to the nearest, halves toward zero.
    public static func roundedDivide(_ dividend: Int64, _ divisor: Int32) -> Int64 {
        let result = divide(dividend, divisor)
        guard result.remainder.magnitude > divisor.magnitude / 2 else { return result.quotient }
        return (dividend < 0) == (divisor < 0) ? result.quotient + 1 : result.quotient - 1
    }

    /// The quotient as a 32-bit integer. One that doesn't fit is the closest that does, with the smallest integer
    /// for its remainder.
    public static func divide32(_ dividend: Int64, _ divisor: Int32) -> (quotient: Int32, remainder: Int32, fits: Bool) {
        let whole = divide(dividend, divisor)
        guard let quotient = Int32(exactly: whole.quotient) else { return (Int32(clamping: whole.quotient), .min, false) }
        return (quotient, whole.remainder, true)
    }
}

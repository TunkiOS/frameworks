/// What is done to one element, where it takes more than an operator.
public enum Element {
    // QUIRK: the greater and the lesser of two values differ by precision when one is not a number: in single
    // precision the result is not a number when either value is; in double precision it is whatever the
    // comparison leaves, the second value. Observed on macOS 27.0 by calling vDSP_vmax and vDSP_vmaxD over 1 to 17
    // elements with NaN in either place: vDSP_vmax gives NaN each time, vDSP_vmaxD only when the second value is.
    // Pinned by the "not a number" checks in Tests/main.m.

    /// The greater of two values.
    @inlinable public static func greater<T: Real>(_ a: T, _ b: T) -> T {
        if T.isSingle && (a.isNaN || b.isNaN) { return .nan }
        return a > b ? a : b
    }

    /// The lesser of two values.
    @inlinable public static func lesser<T: Real>(_ a: T, _ b: T) -> T {
        if T.isSingle && (a.isNaN || b.isNaN) { return .nan }
        return a < b ? a : b
    }

    /// A value kept between two bounds.
    // QUIRK: bounds in the wrong order give the high bound everywhere, but in double precision with both strides 1
    // they give the low bound. Observed on macOS 27.0 by calling vDSP_vclip and vDSP_vclipD with the low bound
    // above the high one, over strides 1 and 2. Pinned by the "crossed bounds" checks in Tests/main.m.
    @inlinable public static func clip<T: Real>(_ a: T, low: T, high: T, unitStrides: Bool) -> T {
        T.isSingle || !unitStrides ? lesser(greater(a, low), high) : greater(lesser(a, high), low)
    }

    /// A value times its own magnitude.
    @inlinable public static func signedSquare<T: Real>(_ a: T) -> T { a < 0 ? -a * a : a * a }

    /// A value left alone outside two bounds, and moved to the nearer one inside them: below zero to the low bound.
    @inlinable public static func invertedClip<T: Real>(_ a: T, low: T, high: T) -> T {
        a <= low || a >= high ? a : a < 0 ? low : high
    }

    /// The whole number a value is cut or rounded to, as an integer of some width. A value that isn't a number is 0;
    /// one too large for the type keeps its low bits.
    @inlinable public static func integer<T: Real, I: FixedWidthInteger>(_ a: T, rounded: Bool, as type: I.Type) -> I {
        let whole = rounded ? a.rounded(.toNearestOrEven) : a.rounded(.towardZero)
        if whole.isNaN { return 0 }
        if whole >= 9.2e18 { return I(truncatingIfNeeded: Int64.max) }
        if whole <= -9.2e18 { return I(truncatingIfNeeded: Int64.min) }
        return I(truncatingIfNeeded: Int64(whole))
    }

    /// The sine of pi times a value, exact at the whole numbers.
    @inlinable public static func sinPi(_ x: Double) -> Double {
        let r = Double.fmod(x, 2)
        if r == 0 || r == 1 || r == -1 { return Double(sign: x.sign, exponent: 0, significand: 0) * (r == 0 ? 1 : -1) }
        return Double.sin(.pi * r)
    }

    /// The cosine of pi times a value, exact at the halves.
    @inlinable public static func cosPi(_ x: Double) -> Double {
        let r = Double.fmod(abs(x), 2)
        if r == 0.5 || r == 1.5 { return 0 }
        return Double.cos(.pi * r)
    }

    /// The tangent of pi times a value.
    @inlinable public static func tanPi(_ x: Double) -> Double { sinPi(x) / cosPi(x) }

    /// The value next to `a` on the way to `b`, or `b` when they are equal.
    @inlinable public static func next<T: Real>(_ a: T, toward b: T) -> T {
        if a.isNaN || b.isNaN { return .nan }
        return a < b ? a.nextUp : a > b ? a.nextDown : b
    }
}

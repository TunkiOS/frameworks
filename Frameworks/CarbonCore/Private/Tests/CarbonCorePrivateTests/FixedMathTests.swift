import Testing
@testable import CarbonCorePrivate

// Fixed, Fract and wide numbers. The results of `products`, `turns` and `angles` were recorded from FixMul, FracSin and FixATan2 on macOS 27.0.

@Suite struct FixedMathTests {

    private let one: Int32 = 0x10000

    @Test func products() {
        #expect(FixedMath.multiply(0x18000, 0x20000, bits: FixedMath.fixedBits) == 0x30000)
        // A quarter rounds up, for it is a half first.
        #expect(FixedMath.multiply(1, 0x4000, bits: FixedMath.fixedBits) == 1)
        #expect(FixedMath.multiply(1, 0x3FFF, bits: FixedMath.fixedBits) == 0)
        #expect(FixedMath.multiply(.max, .max, bits: FixedMath.fixedBits) == .max)
        #expect(FixedMath.multiply(.min, .max, bits: FixedMath.fixedBits) == .min)
    }

    @Test func quotients() {
        #expect(FixedMath.divide(one, 4 * one, bits: FixedMath.fixedBits) == 0x4000)
        #expect(FixedMath.divide(one, 0, bits: FixedMath.fixedBits) == .max)
        #expect(FixedMath.divide(-one, 0, bits: FixedMath.fixedBits) == .min)
        #expect(FixedMath.multiplyDivide(6, 7, 3) == 14)
        #expect(FixedMath.multiplyDivide(6, 7, 0) == 0x7FFF_FFFF)
    }

    @Test func conversions() {
        #expect(FixedMath.round(0x18000) == 2 && FixedMath.integer(-0x18000) == -1)
        #expect(FixedMath.fixed(40_000) == .max && FixedMath.fract(fixed: one) == 1 << 30 && FixedMath.fixed(fract: 1 << 30) == one)
        #expect(FixedMath.double(0x18000, bits: FixedMath.fixedBits) == 1.5)
        #expect(FixedMath.number(.nan, bits: FixedMath.fixedBits) == .min && FixedMath.number(1e20, bits: FixedMath.fixedBits) == .max)
        #expect(FixedMath.squareRoot(1 << 28) == 1 << 29)
    }

    @Test func turns() {
        #expect(FixedMath.sine(0) == 0 && FixedMath.cosine(0) == 1 << 30)
        #expect(FixedMath.sine(102_944) == 1 << 30 && FixedMath.sine(2 * 102_944) == 0)
        #expect(FixedMath.cosine(2 * 102_944) == -(1 << 30))
        #expect(FixedMath.sine(-one) == -FixedMath.sine(one))
    }

    @Test func angles() {
        #expect(FixedMath.angle(x: 0, y: 0) == 0)
        #expect(FixedMath.angle(x: one, y: one) == 51472)
        #expect(FixedMath.angle(x: 0, y: one) == 102_944 && FixedMath.angle(x: 0, y: -one) == -102_944)
        #expect(FixedMath.angle(x: -one, y: 0) == 205_888)
    }

    @Test func wides() {
        #expect(WideMath.shift(16, 2) == 4 && WideMath.shift(16, -2) == 64)
        #expect(WideMath.roundedShift(3, 1) == 2 && WideMath.roundedShift(5, 2) == 1)
        #expect(WideMath.squareRoot(1_000_000) == 1000 && WideMath.squareRoot(.max) == .max)
        #expect(WideMath.divide(-7, 2) == (-3, -1) && WideMath.divide(7, 0) == (0, 0))
        #expect(WideMath.roundedDivide(5, 2) == 2 && WideMath.roundedDivide(8, 3) == 3)
        #expect(WideMath.divide32(100, 7) == (14, 2, true))
        #expect(!WideMath.divide32(1 << 40, 1).fits)
    }
}

import Testing
import vecLibPrivate

@Suite struct ElementsTests {
    @Test func greaterAndLesserOfNumbers() {
        #expect(Element.greater(2.0, 3.0) == 3)
        #expect(Element.lesser(2.0, 3.0) == 2)
        #expect(Element.greater(Float(-1), -2) == -1)
        #expect(Element.lesser(Float(-1), -2) == -2)
    }

    @Test func notANumberSpreadsInSinglePrecisionOnly() {
        #expect(Element.greater(Float.nan, 1).isNaN)
        #expect(Element.greater(Float(1), .nan).isNaN)
        #expect(Element.lesser(Float.nan, 1).isNaN)
        #expect(Element.greater(Double.nan, 1) == 1)
        #expect(Element.greater(1, Double.nan).isNaN)
        #expect(Element.lesser(Double.nan, 1) == 1)
    }

    @Test func clipKeepsWithinBounds() {
        for unit in [true, false] {
            #expect(Element.clip(5.0, low: 0, high: 3, unitStrides: unit) == 3)
            #expect(Element.clip(-5.0, low: 0, high: 3, unitStrides: unit) == 0)
            #expect(Element.clip(2.0, low: 0, high: 3, unitStrides: unit) == 2)
            #expect(Element.clip(Float(7), low: 0, high: 3, unitStrides: unit) == 3)
        }
    }

    @Test func crossedBoundsGiveOneBound() {
        #expect(Element.clip(Float(2), low: 3, high: 1, unitStrides: true) == 1)
        #expect(Element.clip(Float(2), low: 3, high: 1, unitStrides: false) == 1)
        #expect(Element.clip(2.0, low: 3, high: 1, unitStrides: false) == 1)
        #expect(Element.clip(2.0, low: 3, high: 1, unitStrides: true) == 3)
    }

    @Test func signedSquareKeepsTheSign() {
        #expect(Element.signedSquare(3.0) == 9)
        #expect(Element.signedSquare(-3.0) == -9)
        #expect(Element.signedSquare(Float(0)) == 0)
    }

    @Test func invertedClipPushesOutOfTheGap() {
        #expect(Element.invertedClip(0.5, low: -1, high: 1) == 1)
        #expect(Element.invertedClip(-0.5, low: -1, high: 1) == -1)
        #expect(Element.invertedClip(4.0, low: -1, high: 1) == 4)
        #expect(Element.invertedClip(-4.0, low: -1, high: 1) == -4)
    }

    @Test func integersAreCutOrRounded() {
        #expect(Element.integer(2.7, rounded: false, as: Int32.self) == 2)
        #expect(Element.integer(-2.7, rounded: false, as: Int32.self) == -2)
        #expect(Element.integer(2.5, rounded: true, as: Int32.self) == 2)
        #expect(Element.integer(3.5, rounded: true, as: Int32.self) == 4)
        #expect(Element.integer(-2.5, rounded: true, as: Int16.self) == -2)
        #expect(Element.integer(Float(200.4), rounded: true, as: UInt8.self) == 200)
    }

    @Test func integersOutOfRangeNeverTrap() {
        #expect(Element.integer(Double.nan, rounded: false, as: Int32.self) == 0)
        #expect(Element.integer(300.0, rounded: false, as: UInt8.self) == 44)
        #expect(Element.integer(-1.0, rounded: false, as: UInt8.self) == 255)
        _ = Element.integer(Double.infinity, rounded: true, as: Int8.self)
        _ = Element.integer(-Double.infinity, rounded: false, as: UInt32.self)
        _ = Element.integer(1e300, rounded: true, as: Int16.self)
    }

    @Test func halfTurnsAreExact() {
        #expect(Element.sinPi(1) == 0)
        #expect(Element.sinPi(2) == 0)
        #expect(Element.sinPi(0.5) == 1)
        #expect(Element.cosPi(0.5) == 0)
        #expect(Element.cosPi(1.5) == 0)
        #expect(Element.cosPi(1) == -1)
        #expect(Element.cosPi(-2) == 1)
        #expect(abs(Element.sinPi(0.25) - 0.5.squareRoot()) < 1e-15)
        #expect(abs(Element.tanPi(0.25) - 1) < 1e-15)
        #expect(Element.sinPi(-2).sign == .minus)
    }

    @Test func nextValueTowardAnother() {
        #expect(Element.next(1.0, toward: 2) == 1.0.nextUp)
        #expect(Element.next(1.0, toward: 0) == 1.0.nextDown)
        #expect(Element.next(Float(1), toward: 1) == 1)
        #expect(Element.next(Double.nan, toward: 1).isNaN)
        #expect(Element.next(1, toward: Double.nan).isNaN)
    }

    @Test func mathFunctionsServeBothPrecisions() {
        #expect(abs(Float.sin(0.5) - 0.47942554) < 1e-6)
        #expect(abs(Double.sin(0.5) - 0.479425538604203) < 1e-15)
        #expect(Double.pow(2, 10) == 1024)
        #expect(Float.hypot(3, 4) == 5)
        #expect(Double.atan2(1, 1) == Double.pi / 4)
        #expect(Double.fmod(7, 3) == 1)
        #expect(Double.remainder(7, 4) == -1)
        #expect(Float.cbrt(27) == 3)
        #expect(Double.logb(8) == 3)
        #expect(Float.isSingle && !Double.isSingle)
    }
}

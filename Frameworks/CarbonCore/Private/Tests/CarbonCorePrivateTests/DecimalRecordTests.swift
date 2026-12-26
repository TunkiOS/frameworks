import Testing
@testable import CarbonCorePrivate

// The decimal records of fp.h, and 80-bit numbers. What was observed is of num2dec, str2dec and dtox80 on macOS 27.0.

@Suite struct DecimalRecordTests {

    private func digits(_ value: Double, _ style: DecimalStyle) -> String {
        let record = DecimalRecord(value, style: style)
        return String(decoding: record.digits, as: UTF8.self) + "e\(record.exponent)"
    }

    @Test func rounding() {
        #expect(digits(3.14159, .fixed(digits: 2)) == "314e-2")
        #expect(digits(9.99, .fixed(digits: 1)) == "100e-1")
        #expect(digits(1234.5, .floating(digits: 2)) == "12e2")
        #expect(DecimalRecord(-2, style: .floating(digits: 1)).isNegative)
        #expect(DecimalRecord(12.5, style: .floating(digits: 3)).value == 12.5)
        #expect(!DecimalRecord(.infinity, style: .fixed(digits: 2)).isFinite)
    }

    @Test func ties() {
        #expect(digits(2.25, .fixed(digits: 1)) == "23e-1" && digits(0.125, .fixed(digits: 2)) == "13e-2")
        #expect(digits(1.625, .floating(digits: 3)) == "163e-2")
        #expect(digits(2.75, .fixed(digits: 1)) == "28e-1")
        // Integers go to the even one.
        #expect(digits(2.5, .fixed(digits: 0)) == "2e0" && digits(3.5, .fixed(digits: 0)) == "4e0")
    }

    @Test func reading() {
        let scan = DecimalRecord.scan(Array("-12.5e3x".utf8))
        #expect(scan.number.value == -12500 && scan.end == 7 && !scan.isPrefix)
        #expect(DecimalRecord.scan(Array("12e".utf8)).isPrefix)
        // With no number there is a NaN with a code of its own.
        let none = DecimalRecord.scan(Array("abc".utf8))
        #expect(none.end == 0 && none.number.value.isNaN && none.number.digits == Array("N0011".utf8))
    }

    @Test func writing() {
        #expect(DecimalRecord(3.14159, style: .fixed(digits: 2)).text(style: .fixed(digits: 2)) == Array("3.14".utf8))
        #expect(DecimalRecord(-0.5, style: .fixed(digits: 1)).text(style: .fixed(digits: 1)) == Array("-0.5".utf8))
        #expect(DecimalRecord(12.5, style: .fixed(digits: 1)).integer(in: -100...100) == 12)
        #expect(DecimalRecord(500, style: .fixed(digits: 0)).integer(in: -100...100) == nil)
    }

    @Test func extended() {
        #expect(ExtendedNumber(1) == ExtendedNumber(signAndExponent: 0x3FFF, significand: 1 << 63))
        #expect(ExtendedNumber(-2.5).value == -2.5)
        for value in [0, 1e300, 5e-324, -0.1] { #expect(ExtendedNumber(bytes: ExtendedNumber(value).bytes).value == value) }
        // Neither has the integer's bit.
        #expect(ExtendedNumber(.infinity).significand == 0 && ExtendedNumber(.infinity).value == .infinity)
        #expect(ExtendedNumber(.nan).significand >> 63 == 0 && ExtendedNumber(.nan).value.isNaN)
    }

    @Test func finance() {
        #expect(abs(Finance.compound(rate: 0.5, periods: 2) - 2.25) < 1e-14)
        #expect(abs(Finance.annuity(rate: 0.5, periods: 2) - 10.0 / 9) < 1e-14)
        #expect(Finance.annuity(rate: 0, periods: 5) == 5)
        #expect(Finance.random(after: 1) == 16807)
    }
}

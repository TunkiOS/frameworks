import Testing
@testable import FoundationPrivate

@Test func decimalParsingAndStorage() {
    let number = DecimalValue(string: "-123.456")
    #expect(number.string() == "-123.456")
    #expect(number.exponent == -3)
    #expect(number.coefficient == 123456)
    #expect(DecimalValue(string: "  12,50", separator: ",").string() == "12.5")
    #expect(DecimalValue(string: "5junk").string() == "5")
    #expect(DecimalValue(string: "NaN").isNaN)
    #expect(DecimalValue(mantissa: 0, exponent: 5, isNegative: true).isNaN)
    #expect(DecimalValue(binaryDouble: 0.1).string() == "0.1")
    #expect(DecimalValue(binaryDouble: 13291.571428571429).string() == "13291.571428571430912")
    #expect(DecimalValue(string: "1E129").isNaN)
    #expect(DecimalValue(string: "340282366920938463463374607431768211456").string() == "340282366920938463463374607431768211450")
    var bytes = [UInt8](repeating: 0, count: 20)
    bytes.withUnsafeMutableBytes { number.store(to: $0.baseAddress!) }
    #expect(bytes.withUnsafeBytes { DecimalValue(bytes: $0.baseAddress!) } == number)
}

@Test func decimalCalculations() {
    let a = DecimalValue(string: "1.2"), b = DecimalValue(string: "5.43")
    #expect(a.adding(b).value.string() == "6.63")
    #expect(a.subtracting(b).value.string() == "-4.23")
    #expect(a.multiplying(b).value.string() == "6.516")
    #expect(DecimalValue.one.dividing(.zero).error == .divideByZero)
    #expect(DecimalValue.one.dividing(DecimalValue(string: "3")).value.string() == "0.33333333333333333333333333333333333333")
    #expect(DecimalValue(string: "2").raised(to: 10).value.string() == "1024")
    #expect(DecimalValue.zero.raised(to: 0).value == .one)
    #expect(DecimalValue(string: "1E127").scaled(by: 1).error == .overflow)
    #expect(DecimalValue(string: "1E-128").scaled(by: -1).error == .underflow)
    #expect(DecimalValue.notANumber.compare(.one) == -1)
}

@Test func decimalRoundingAndNormalization() {
    let number = DecimalValue(string: "-1.25")
    #expect(number.rounded(scale: 1, mode: .plain).string() == "-1.3")
    #expect(number.rounded(scale: 1, mode: .down).string() == "-1.3")
    #expect(number.rounded(scale: 1, mode: .up).string() == "-1.2")
    #expect(number.rounded(scale: 1, mode: .bankers).string() == "-1.2")
    let aligned = DecimalValue(string: "1.2").normalized(with: DecimalValue(string: "5.43"), mode: .plain)
    #expect(aligned.left.string() == "1.20")
    #expect(aligned.left.exponent == aligned.right.exponent)
    #expect(aligned.error == .success)
    let far = DecimalValue(string: "1E100").normalized(with: DecimalValue(string: "1E-100"), mode: .plain)
    #expect(far.right.isZero)
    #expect(far.error == .lossOfPrecision)
}

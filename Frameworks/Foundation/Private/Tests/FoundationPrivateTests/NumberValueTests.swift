import FoundationPrivate
import Testing

@Test func integerRepresentations() throws {
    let negative = NumberValue(.signed(-7), encoding: "c")
    let large = NumberValue(.unsigned(UInt64.max))
    #expect(negative.int64 == -7)
    #expect(negative.uint64 == UInt64(bitPattern: -7))
    #expect(negative.encoding == "c")
    #expect(large.encoding == "Q")
    #expect(large.int64 == -1)
    #expect(large.uint64 == UInt64.max)
    #expect(large.double > Double(Int64.max))
    #expect(large.compare(negative) == 1)
    #expect(negative.compare(large) == -1)
    let boxed = try #require(large.boxed)
    #expect(boxed.type == "Q")
    #expect(NumberValue(boxed: boxed)?.uint64 == UInt64.max)
}

@Test func floatingNumberRepresentation() throws {
    let single = NumberValue(.double(Double(Float(0.1))), encoding: "f")
    #expect(single.description == "0.1")
    let boxed = try #require(single.boxed)
    #expect(boxed.bytes.count == 4)
    #expect(NumberValue(boxed: boxed)?.double == single.double)
    let negative = NumberValue(.double(-1.5))
    #expect(negative.int64 == -1)
    #expect(negative.uint64 == UInt64.max)
    let nan = NumberValue(.double(.nan))
    #expect(nan.compare(negative) == 1)
    #expect(nan.compare(NumberValue(.double(-0.0))) == 1)
    #expect(nan.compare(NumberValue(.double(0.0))) == -1)
    #expect(nan.compare(nan) == 0)
    #expect(nan.int64 == 0)
    #expect(NumberValue(.double(.infinity)).int64 == Int64.max)
    let integer = NumberValue(.signed(1))
    let double = NumberValue(.double(1))
    #expect(integer.compare(double) == 0)
    #expect(integer.hashValue == double.hashValue)
}

@Test func decimalRepresentation() {
    let integer = DecimalRepresentation(NumberValue(.signed(-1000)))
    #expect(integer.exponent == 3)
    #expect(integer.mantissa == [1])
    #expect(integer.isNegative)
    let large = DecimalRepresentation(NumberValue(.unsigned(UInt64.max)))
    #expect(large.mantissa == [65535, 65535, 65535, 65535])
    let fraction = DecimalRepresentation(NumberValue(.double(1.25)))
    #expect(fraction.exponent == -2 && fraction.mantissa == [125])
    #expect(DecimalRepresentation(NumberValue(.double(.nan))) == .notANumber)
    #expect(DecimalRepresentation(NumberValue(.double(1e-200))) == .notANumber)
}

import Testing
@testable import FoundationPrivate

@Test func rangeText() {
    #expect(RangeValue(string: "{3, 5}") == RangeValue(location: 3, length: 5))
    #expect(RangeValue(string: "foo 7 bar 9") == RangeValue(location: 7, length: 9))
    #expect(RangeValue(string: "-12, -3") == RangeValue(location: 12, length: 3))
    #expect(RangeValue(string: "123").string == "{123, 0}")
    #expect(RangeValue(string: "no range").string == "{0, 0}")
    #expect(RangeValue(string: "010, 0x10") == RangeValue(location: 8, length: 16))
    #expect(RangeValue(string: "09, 010") == RangeValue(location: 0, length: 9))
    #expect(RangeValue(string: "x1٢3, 4") == RangeValue(location: 1, length: 3))
    #expect(RangeValue(string: "\(UInt.max)0, 2") == RangeValue(location: .max, length: 2))
}

@Test func rangeArithmetic() {
    let range = RangeValue(location: 2, length: 5)
    #expect(range.union(RangeValue(location: 4, length: 5)) == RangeValue(location: 2, length: 7))
    #expect(range.intersection(RangeValue(location: 4, length: 5)) == RangeValue(location: 4, length: 3))
    #expect(range.intersection(RangeValue(location: 7, length: 1)) == RangeValue(location: 0, length: 0))
    #expect(RangeValue(location: 8, length: 0).union(RangeValue(location: 1, length: 1))
        == RangeValue(location: 1, length: 7))
}

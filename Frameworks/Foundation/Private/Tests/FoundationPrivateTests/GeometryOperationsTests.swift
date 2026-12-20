import FoundationPrivate
import Testing

@Test func testSignedDivision() {
    let result = GeometryRect(x: 10.0, y: 20, width: 4, height: 5).divided(amount: -2, edge: 0)
    #expect(result.slice == GeometryRect(x: 10, y: 20, width: -2, height: 5))
    #expect(result.remainder == GeometryRect(x: 8, y: 20, width: 6, height: 5))
    let negative = GeometryRect(x: 10.0, y: 20, width: -4, height: -6).divided(amount: 2, edge: 0)
    #expect(negative.slice.width == -4)
    #expect(negative.remainder.width == 0)
}

@Test func testIntegralAlignment() {
    let rect = GeometryRect(x: 1.2, y: -2.3, width: 3.4, height: 4.5)
    #expect(rect.integral(options: 0x0f) == GeometryRect(x: 2, y: -2, width: 2, height: 4))
    #expect(rect.integral(options: 0x0f00) == GeometryRect(x: 1, y: -3, width: 4, height: 6))
    #expect(rect.integral(options: 0x0f0000) == GeometryRect(x: 1, y: -2, width: 4, height: 4))
    #expect(rect.integral(options: 0x3300) == GeometryRect(x: 1, y: -3, width: 4, height: 5))
    let half = GeometryRect(x: -0.5, y: -0.5, width: 3.0, height: 3.0)
    #expect(half.integral(options: 0x0f0000) == GeometryRect(x: 0, y: 0, width: 3, height: 3))
    #expect(half.integral(options: 0x80000000000f0000) == GeometryRect(x: 0, y: -1, width: 3, height: 3))
}

@Test func testGeometryText() {
    #expect(GeometryText.number(0.2) == "0.20000000000000001")
    #expect(GeometryText.number(-0.0) == "-0")
    #expect(GeometryText.numbers("before 1.2.3, 4", count: 3) == [1.2, 0.3, 4])
    #expect(GeometryText.numbers("0x10, 2", count: 2) == [16, 2])
    #expect(GeometryText.numbers("foo 7 bar 9", count: 4) == [7, 9, 0, 0])
}

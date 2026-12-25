import Testing
@testable import UIKitPrivate

// What the system's UIBezierPath prints for itself on Mac Catalyst 27.0, recorded from `description`
// for paths built through the public API, with the address replaced.

private func move(_ x: Double, _ y: Double) -> PathArchive.Element { .init(kind: 0, points: [.init(x: x, y: y)]) }
private func line(_ x: Double, _ y: Double) -> PathArchive.Element { .init(kind: 1, points: [.init(x: x, y: y)]) }
private let close = PathArchive.Element(kind: 4, points: [])

@Test func anEmptyPathClosesItsBracketAfterTheSemicolon() {
    #expect(PathDescription.text(name: "UIBezierPath", address: 0x6000_00c0_a000, elements: []) == "<UIBezierPath: 0x600000c0a000;>")
}

@Test func aPathWithElementsEndsWithItsLastElement() {
    #expect(PathDescription.text(name: "UIBezierPath", address: 0x10, elements: [move(1, 2)]) == "<UIBezierPath: 0x10; <MoveTo {1, 2}>")
    #expect(PathDescription.text(name: "UIBezierPath", address: 0x10, elements: [move(0, 0), line(3, 0), line(3, 4), line(0, 4), close])
            == "<UIBezierPath: 0x10; <MoveTo {0, 0}>,\n <LineTo {3, 0}>,\n <LineTo {3, 4}>,\n <LineTo {0, 4}>,\n <Close>")
}

@Test func curvesNameTheirEndPointFirst() {
    // A quadratic curve to (10, 0) through (5, 5.5); a cubic to (10, 0) through (2, 5.5) and (8, -5.125).
    let quadratic = PathArchive.Element(kind: 2, points: [.init(x: 5, y: 5.5), .init(x: 10, y: 0)])
    let cubic = PathArchive.Element(kind: 3, points: [.init(x: 2, y: 5.5), .init(x: 8, y: -5.125), .init(x: 10, y: 0)])
    #expect(PathDescription.element(quadratic) == "<QuadCurveTo {10, 0} - {5, 5.5}>")
    #expect(PathDescription.element(cubic) == "<CurveTo {10, 0} {2, 5.5} {8, -5.125}>")
}

@Test func severalSubpathsAreOneList() {
    let elements = [move(0, 0), line(1, 1), close, move(5, 5), line(6, 6), move(7, 7), close]
    #expect(PathDescription.text(name: "UIBezierPath", address: 1, elements: elements)
            == "<UIBezierPath: 0x1; <MoveTo {0, 0}>,\n <LineTo {1, 1}>,\n <Close>,\n <MoveTo {5, 5}>,\n <LineTo {6, 6}>,\n <MoveTo {7, 7}>,\n <Close>")
}

@Test func numbersHaveSeventeenSignificantDigits() {
    #expect(PathDescription.element(move(0.1, 0.123456789)) == "<MoveTo {0.10000000000000001, 0.123456789}>")
    #expect(PathDescription.element(line(123456.789, 1e-5)) == "<LineTo {123456.789, 1.0000000000000001e-05}>")
    #expect(PathDescription.element(line(1e20, -0.0)) == "<LineTo {1e+20, -0}>")
    #expect(PathDescription.element(line(1e7, 1.0 / 3)) == "<LineTo {10000000, 0.33333333333333331}>")
    #expect(PathDescription.element(line(0.1 + 0.2, 2.0 / 3)) == "<LineTo {0.30000000000000004, 0.66666666666666663}>")
    #expect(PathDescription.element(line(12345678.9, 0.99999999)) == "<LineTo {12345678.9, 0.99999998999999995}>")
}

@Test func theNameIsTheOneGiven() {
    #expect(PathDescription.text(name: "App.Outline", address: 0xab, elements: [move(0, 0)]) == "<App.Outline: 0xab; <MoveTo {0, 0}>")
}

@Test func anElementWithoutItsPointsIsLeftOut() {
    #expect(PathDescription.element(.init(kind: 3, points: [.init(x: 1, y: 2)])) == nil)
    #expect(PathDescription.element(.init(kind: 9, points: [])) == nil)
    #expect(PathDescription.text(name: "UIBezierPath", address: 2, elements: [.init(kind: 9, points: []), move(1, 1)]) == "<UIBezierPath: 0x2; <MoveTo {1, 1}>")
}

import Testing
@testable import UIKitPrivate

// The constants are those of constraints the system made, on Mac Catalyst 27.0 (two pixels to a point).

private let helvetica20 = BaselineSpacing.Font(lineHeight: 20, leading: 0, descent: 4.599609375, capHeight: 14.345703125)
private let helvetica400 = BaselineSpacing.Font(lineHeight: 400, leading: 0, descent: 91.9921875, capHeight: 286.9140625)
private let didot400 = BaselineSpacing.Font(lineHeight: 496, leading: 9.600830078125, descent: 119.598388671875, capHeight: 288.4)
private let zapfino400 = BaselineSpacing.Font(lineHeight: 1351, leading: 0, descent: 601.0009765625, capHeight: 444)
private let body = BaselineSpacing.Font(lineHeight: 20.021484375, leading: 1.978515625, descent: 3.5859375, capHeight: 11.97802734375)

private func constant(_ above: BaselineSpacing.Font?, _ below: BaselineSpacing.Font?, _ multiplier: Double = 1, scale: Double = 2) -> Double {
    BaselineSpacing.constant(BaselineSpacing.distance(above: above, below: below), multiplier: multiplier, scale: scale)
}

@Test func linesOfOneFontAreALineAndItsLeadingApart() {
    #expect(constant(helvetica20, helvetica20) == 20)
    #expect(constant(didot400, didot400) == 506)
    #expect(constant(body, body) == 22)
}

@Test func linesOfTwoFontsKeepTheRoomBetweenTheirDescents() {
    #expect(constant(helvetica400, didot400) == 468.5)
    #expect(constant(didot400, helvetica400) == 428)
    #expect(constant(zapfino400, helvetica400) == 909.5)
    #expect(constant(helvetica400, zapfino400) == 842)
    #expect(constant(body, helvetica400) == 312)
    #expect(constant(helvetica400, body) == 108.5)
}

@Test func aLineNextToAnEdgeHasATenthMore() {
    #expect(constant(nil, helvetica20) == 22)
    #expect(constant(nil, helvetica400) == 440)
    #expect(constant(nil, didot400) == 546)
    #expect(constant(helvetica20, nil) == 8)
    #expect(constant(helvetica400, nil) == 153.5)
    #expect(constant(didot400, nil) == 257.5)
    #expect(constant(nil, nil) == 8)
}

@Test func aMultipleOfTheSpaceIsTakenUpToAPixel() {
    #expect(constant(nil, nil, 0.3) == 2.5)
    #expect(constant(nil, nil, -1) == 0)
    #expect(constant(helvetica20, nil, 0.3) == 2.5)
    #expect(constant(helvetica20, nil, 2) == 15.5)
    #expect(constant(helvetica20, helvetica20, 3) == 60)
    #expect(constant(nil, nil, 0.3, scale: 1) == 3)
}

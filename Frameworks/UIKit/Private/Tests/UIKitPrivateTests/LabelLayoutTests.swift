import Testing
@testable import UIKitPrivate

// Where a label's text starts, read from labels drawn with the system's UILabel on Mac Catalyst 27.0 at scale 2.

private func isNear(_ place: Double, _ wanted: Double) -> Bool { abs(place - wanted) < 0.0001 }

@Test func lastBaselineIsOnAPixel() {
    // One line of 17.6 points with its baseline at 14.6, and two of them, in labels of whole heights.
    #expect(isNear(LabelLayout.top(of: 17.6, lastBaseline: 14.6, from: 0, in: 18, scale: 2), -0.1))
    #expect(isNear(LabelLayout.top(of: 35.2, lastBaseline: 32.2, from: 0, in: 36, scale: 2), 0.3))
    // The pixel is one of the screen's, not of the label's.
    #expect(isNear(LabelLayout.top(of: 14, lastBaseline: 11, from: 0.25, in: 14, scale: 2), 0.5))
}

@Test func topWithoutABaselineIsOnAPixel() {
    #expect(LabelLayout.top(of: 20, lastBaseline: nil, from: 0, in: 190.5, scale: 2) == 85.5)
    #expect(LabelLayout.top(of: 20, lastBaseline: nil, from: 10, in: 40, scale: 2) == 20)
    #expect(LabelLayout.top(of: 15, lastBaseline: 11.2, from: 0, in: 40, scale: 0) == 12.5)
}

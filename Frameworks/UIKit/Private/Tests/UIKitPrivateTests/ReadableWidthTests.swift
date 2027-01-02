import Testing
@testable import UIKitPrivate

/// The readable part of views, as observed on Mac Catalyst 27.0.
@Suite struct ReadableWidthTests {
    func sides(_ width: Double, _ left: Double, _ right: Double, body: Double = 17) -> [Double] {
        let insets = ReadableWidth(bodySize: body).insets(margins: LayoutInsets(top: 1, left: left, bottom: 2, right: right), width: width)
        #expect(insets.top == 1 && insets.bottom == 2)
        return [insets.left, insets.right]
    }

    @Test func narrowViewsKeepTheirMargins() {
        #expect(sides(600, 8, 8) == [8, 8])
        #expect(sides(1008, 8, 30) == [8, 30])
    }

    @Test func wideViewsAreNarrowed() {
        #expect(sides(1100, 8, 8) == [90, 90])
        #expect(sides(2000, 100, 100) == [540, 540])
        #expect(sides(1100, 200, 200) == [200, 200])
    }

    @Test func marginsOfTwoSizes() {
        // In common are 200 to 1010: 810 points, in the middle of what the margins leave.
        #expect(sides(1100, 200, 8) == [241, 49])
    }

    @Test func theWidthGoesWithTheText() {
        #expect(sides(1500, 0, 0, body: 34) == [0, 0])
        #expect(ReadableWidth().sideMargin(width: 1008) == nil)
        #expect(ReadableWidth().sideMargin(width: 1100) == 90)
    }
}

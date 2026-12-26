import Testing
@testable import UIKitPrivate

@Suite struct SectionCornersTests {
    @Test func theEndsOfASectionAreRound() {
        let rows = (0..<3).map { SectionCorners(row: $0, rows: 3) }
        #expect(rows.map(\.top) == [true, false, false])
        #expect(rows.map(\.bottom) == [false, false, true])
        let only = SectionCorners(row: 0, rows: 1)
        #expect(only.top && only.bottom)
    }

    @Test func theRadiusIsAtMostHalfTheRow() {
        #expect(SectionCorners.radius(width: 304, height: 44) == 22)
        #expect(SectionCorners.radius(width: 288, height: 40) == 20)
        #expect(SectionCorners.radius(width: 304, height: 100) == 26)
        #expect(SectionCorners.radius(width: 0, height: -4) == 0)
    }
}

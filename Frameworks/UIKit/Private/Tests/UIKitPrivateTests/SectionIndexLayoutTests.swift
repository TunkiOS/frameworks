import Testing
#if canImport(CoreGraphics)
import CoreGraphics
#else
import Foundation
#endif
@testable import UIKitPrivate

@Suite struct SectionIndexLayoutTests {
    @Test func titlesAreCentred() {
        let layout = SectionIndexLayout(titles: 3, height: 100, lineHeight: 10)
        #expect(layout.lines.map(\.title) == [0, 1, 2])
        #expect(layout.lines.map(\.y) == [35, 45, 55])
        #expect(layout.title(at: 36) == 0 && layout.title(at: 50) == 1 && layout.title(at: 64) == 2)
        #expect(layout.title(at: 0) == 0 && layout.title(at: 99) == 2)
    }

    @Test func dotsStandForTitlesThatDoNotFit() {
        let layout = SectionIndexLayout(titles: 26, height: 95, lineHeight: 10)
        #expect(layout.lines.map(\.title) == [0, nil, 6, nil, 13, nil, 19, nil, 25])
        // Titles left out can still be reached.
        #expect(Set((0...95).compactMap { layout.title(at: CGFloat($0)) }).count == 26)
        #expect(layout.title(at: 0) == 0 && layout.title(at: 95) == 25)
    }

    @Test func nothingToShow() {
        #expect(SectionIndexLayout(titles: 0, height: 100, lineHeight: 10).lines.isEmpty)
        #expect(SectionIndexLayout(titles: 0, height: 100, lineHeight: 10).title(at: 5) == nil)
        #expect(SectionIndexLayout(titles: 4, height: 10, lineHeight: 10).lines.map(\.title) == [0])
    }
}

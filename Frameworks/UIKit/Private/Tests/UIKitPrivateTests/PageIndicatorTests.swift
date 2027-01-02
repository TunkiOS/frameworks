import Foundation
import Testing
@testable import UIKitPrivate

// Sizes and clamping observed on the system's page control on Mac Catalyst 27.0.
@Suite struct PageIndicatorTests {
    @Test func sizes() {
        #expect(PageIndicators.size(forPages: 1) == CGSize(width: 38, height: 26))
        #expect(PageIndicators.size(forPages: 3) == CGSize(width: 74, height: 26))
        #expect(PageIndicators.size(forPages: 50) == CGSize(width: 920, height: 26))
        #expect(PageIndicators.size(forPages: 4, direction: .topToBottom) == CGSize(width: 26, height: 92))
        #expect(PageIndicators.size(forPages: 0) == .zero && PageIndicators.size(forPages: -2) == .zero)
    }

    @Test func clamping() {
        var row = PageIndicators(pages: 5, current: 10)
        #expect(row.current == 4)
        row.current = row.clamped(-2)
        #expect(row.current == 0)
        row.current = 4
        row.setPages(2)
        #expect(row.current == 1)
        row.setPages(-3)
        #expect(row.pages == 0 && row.current == 0)
        #expect(!row.contains(page: 0))
    }

    @Test func dots() {
        let bounds = CGRect(x: 0, y: 0, width: 200, height: 40)
        let row = PageIndicators(pages: 3, current: 1)
        #expect(row.center(ofPage: 0, in: bounds) == CGPoint(x: 82, y: 20))
        #expect(row.center(ofPage: 2, in: bounds) == CGPoint(x: 118, y: 20))
        let reversed = PageIndicators(pages: 3, current: 1, direction: .rightToLeft)
        #expect(reversed.center(ofPage: 0, in: bounds) == CGPoint(x: 118, y: 20))
        let vertical = PageIndicators(pages: 2, direction: .bottomToTop)
        #expect(vertical.center(ofPage: 0, in: CGRect(x: 0, y: 0, width: 26, height: 56)) == CGPoint(x: 13, y: 37))
    }

    @Test func taps() {
        let bounds = CGRect(x: 0, y: 0, width: 200, height: 40)
        var row = PageIndicators(pages: 3, current: 1)
        #expect(row.page(afterTapAt: CGPoint(x: 150, y: 20), in: bounds) == 2)
        #expect(row.page(afterTapAt: CGPoint(x: 10, y: 20), in: bounds) == 0)
        row.current = 2
        #expect(row.page(afterTapAt: CGPoint(x: 190, y: 20), in: bounds) == 2)
        let reversed = PageIndicators(pages: 3, current: 1, direction: .rightToLeft)
        #expect(reversed.page(afterTapAt: CGPoint(x: 150, y: 20), in: bounds) == 0)
        #expect(PageIndicators().page(afterTapAt: .zero, in: bounds) == 0)
    }

    @Test func theNearestDot() {
        let bounds = CGRect(x: 0, y: 0, width: 200, height: 40), row = PageIndicators(pages: 3)
        #expect([0, 82, 90, 92, 110, 300].map { row.page(nearest: CGPoint(x: $0, y: 5), in: bounds) } == [0, 0, 0, 1, 2, 2])
        #expect(PageIndicators(pages: 3, direction: .rightToLeft).page(nearest: .zero, in: bounds) == 2)
        #expect(PageIndicators(pages: 2, direction: .topToBottom).page(nearest: CGPoint(x: 0, y: 50), in: CGRect(x: 0, y: 0, width: 26, height: 56)) == 1)
        #expect(PageIndicators().page(nearest: .zero, in: bounds) == 0)
    }
}

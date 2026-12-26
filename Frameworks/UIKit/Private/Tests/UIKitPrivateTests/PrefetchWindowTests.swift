import Testing
@testable import UIKitPrivate
import Foundation

/// Items of 100 points, three in a line, in a view 440 points long.
private struct Grid {
    var window = PrefetchWindow()
    let count = 60

    mutating func scroll(to offset: CGFloat) -> (cancelled: [Int], fetched: [Int]) {
        func items(_ span: ClosedRange<CGFloat>) -> [PrefetchWindow.Item] {
            (0..<count).map { PrefetchWindow.Item(path: RowPath(section: 0, row: $0), low: CGFloat($0 / 3) * 100, high: CGFloat($0 / 3) * 100 + 100) }
                .filter { $0.low < span.upperBound && $0.high > span.lowerBound }
        }
        let visible = Set(items(offset...(offset + 440)).map(\.path))
        let ahead = window.span(offset: offset, length: 440).map(items) ?? []
        let (cancelled, fetched) = window.move(to: offset, length: 440, visible: visible, ahead: ahead)
        return (cancelled.map(\.row), fetched.map(\.row))
    }
}

@Suite struct PrefetchWindowTests {
    @Test func scrollingForward() {
        var grid = Grid()
        #expect(grid.scroll(to: 0).fetched.isEmpty)
        #expect(grid.scroll(to: 40).fetched == Array(15...23))
        #expect(grid.scroll(to: 40).fetched.isEmpty)
        let next = grid.scroll(to: 240)
        #expect(next.fetched == Array(24...29) && next.cancelled.isEmpty)
        #expect(grid.scroll(to: 380).fetched == [30, 31, 32])
        #expect(grid.scroll(to: 460).fetched == [33, 34, 35])
    }

    @Test func turningBack() {
        var grid = Grid()
        _ = grid.scroll(to: 460)
        _ = grid.scroll(to: 840)
        let back = grid.scroll(to: 800)
        #expect(back.cancelled == Array(39...47))
        #expect(back.fetched == [21, 22, 23, 18, 19, 20, 15, 16, 17])
    }

    @Test func aJumpDropsWhatWasPassed() {
        var grid = Grid()
        _ = grid.scroll(to: 0)
        _ = grid.scroll(to: 40)
        let jump = grid.scroll(to: 1400)
        #expect(jump.cancelled == Array(15...23))
        grid.window.reset()
        #expect(grid.window.asked.isEmpty && grid.window.span(offset: 5, length: 10) == nil)
    }
}

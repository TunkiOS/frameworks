import Testing
@testable import UIKitPrivate
import Foundation

@Suite struct SwipeActionsLayoutTests {
    private let trailing = SwipeActionsLayout(edge: .trailing, contentWidths: [100, 20], rowWidth: 320, allowsFullSwipe: true)

    @Test func buttonsStartAtTheEdge() {
        #expect(trailing.widths == [130, 74] && trailing.openWidth == 204)
        #expect(trailing.buttonFrames(uncovered: 204, height: 44)
            == [CGRect(x: 74, y: 0, width: 130, height: 44), CGRect(x: 0, y: 0, width: 74, height: 44)])
        // Half open, both are half as wide.
        #expect(trailing.buttonFrames(uncovered: 102, height: 44).map(\.width) == [65, 37])
        // In a full swipe the first takes the room.
        #expect(trailing.buttonFrames(uncovered: 300, height: 44).map(\.width) == [300, 0])
        var leading = trailing
        leading.edge = .leading
        #expect(leading.buttonFrames(uncovered: 204, height: 44).map(\.minX) == [0, 130])
    }

    @Test func followingTheFinger() {
        #expect(trailing.uncovered(from: 0, translation: -50) == 50 && trailing.uncovered(from: 0, translation: 50) == 0)
        #expect(trailing.uncovered(from: 204, translation: 100) == 104)
        #expect(trailing.uncovered(from: 0, translation: -400) == 320)
        var held = trailing
        held.allowsFullSwipe = false
        let stretched = held.uncovered(from: 0, translation: -304)
        #expect(stretched > 204 && stretched < 304)
        held.edge = .leading
        #expect(held.uncovered(from: 0, translation: 50) == 50)
    }

    @Test func lettingGo() {
        #expect(trailing.outcome(uncovered: 60, velocity: 0) == .close)
        #expect(trailing.outcome(uncovered: 150, velocity: 0) == .open)
        #expect(trailing.outcome(uncovered: 60, velocity: -500) == .open)
        #expect(trailing.outcome(uncovered: 150, velocity: 500) == .close)
        #expect(trailing.outcome(uncovered: 290, velocity: 0) == .performFirst)
        var held = trailing
        held.allowsFullSwipe = false
        #expect(held.outcome(uncovered: 290, velocity: 0) == .open)
    }
}

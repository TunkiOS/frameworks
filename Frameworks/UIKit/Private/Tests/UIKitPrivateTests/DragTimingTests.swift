import Foundation
import Testing
@testable import UIKitPrivate

struct DragTimingTests {
    @Test func aHeldTouchLiftsAndThenDrags() {
        var lift = DragLift(at: .zero, time: 10)
        #expect(lift.advance(to: 10.4) == .waiting)
        #expect(lift.move(to: CGPoint(x: 5, y: 0), time: 10.45) == .waiting)
        #expect(lift.advance(to: 10.5) == .lift && lift.isLifted)
        #expect(lift.advance(to: 11) == .none)
        #expect(lift.move(to: CGPoint(x: 3, y: 0), time: 11) == .none)
        #expect(lift.move(to: CGPoint(x: 9, y: 0), time: 11) == .drag && lift.isDragging)
        #expect(lift.move(to: CGPoint(x: 90, y: 0), time: 11) == .none)
    }

    @Test func anEarlyMoveIsNoLift() {
        var lift = DragLift(at: .zero, time: 0)
        #expect(lift.move(to: CGPoint(x: 11, y: 0), time: 0.1) == .fail)
        #expect(lift.advance(to: 1) == .none)
    }

    @Test func anExtendedLiftTakesLonger() {
        var lift = DragLift(at: .zero, time: 0, extended: true)
        #expect(lift.advance(to: 0.6) == .waiting)
        #expect(lift.advance(to: 1) == .lift)
    }

    @Test func aPointerMayDragAtOnce() {
        var lift = DragLift(at: .zero, time: 0, dragsAtOnce: true)
        #expect(lift.move(to: CGPoint(x: 2, y: 0), time: 0.01) == .waiting)
        #expect(lift.move(to: CGPoint(x: 6, y: 0), time: 0.02) == .liftAndDrag && lift.isDragging)
    }

    @Test func theEdgesScroll() {
        #expect(EdgeScroll.speed(at: 200, from: 0, to: 400) == 0)
        #expect(EdgeScroll.speed(at: 30, from: 0, to: 400) == -400)
        #expect(EdgeScroll.speed(at: 400, from: 0, to: 400) == 800)
        #expect(EdgeScroll.speed(at: 900, from: 0, to: 400) == 800)
        #expect(EdgeScroll.speed(at: 50, from: 0, to: 100) == 0)
        #expect(EdgeScroll.speed(at: 5, from: 0, to: 0) == 0)
    }

    @Test func scrollingStaysInTheContent() {
        #expect(EdgeScroll.offset(100, speed: 800, for: 0.05, from: 0, to: 1000) == 140)
        #expect(EdgeScroll.offset(100, speed: 800, for: 60, from: 0, to: 1000) == 180)
        #expect(EdgeScroll.offset(990, speed: 800, for: 0.1, from: 0, to: 1000) == 1000)
        #expect(EdgeScroll.offset(10, speed: -800, for: 0.1, from: 0, to: 1000) == 0)
        #expect(EdgeScroll.offset(-20, speed: -800, for: 0.1, from: 0, to: 1000) == -20)
        #expect(EdgeScroll.offset(100, speed: 800, for: -1, from: 0, to: 1000) == 100)
    }

    @Test func largePreviewsShrink() {
        #expect(DragPreviewScale.scale(for: CGSize(width: 480, height: 100), fullSize: false) == 0.5)
        #expect(DragPreviewScale.scale(for: CGSize(width: 480, height: 100), fullSize: true) == 1)
        #expect(DragPreviewScale.scale(for: CGSize(width: 100, height: 100), fullSize: false) == 1)
    }
}

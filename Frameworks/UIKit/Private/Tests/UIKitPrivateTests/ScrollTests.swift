import Foundation
import Testing
@testable import UIKitPrivate

@Suite struct ScrollGeometryTests {
    let geometry = ScrollGeometry(contentSize: CGSize(width: 100, height: 1000), viewSize: CGSize(width: 100, height: 200),
                                  inset: ContentInsets(top: 20, left: 0, bottom: 10, right: 0))

    @Test func range() {
        #expect(geometry.minimumOffset == CGPoint(x: 0, y: -20))
        #expect(geometry.maximumOffset == CGPoint(x: 0, y: 810))
        #expect(!geometry.overflowsHorizontally)
        #expect(geometry.overflowsVertically)
    }

    @Test func smallContentRestsAtTheMinimum() {
        let small = ScrollGeometry(contentSize: CGSize(width: 10, height: 10), viewSize: CGSize(width: 100, height: 100))
        #expect(small.maximumOffset == .zero)
        #expect(small.clamp(CGPoint(x: 50, y: -50)) == .zero)
    }

    @Test func clampingRemovesNegativeZero() {
        let point = geometry.clamp(CGPoint(x: -0.0, y: 5))
        #expect(point.x.sign == .plus)
    }

    @Test func showingARect() {
        // Already visible: nothing moves.
        #expect(geometry.offset(showing: CGRect(x: 0, y: 50, width: 10, height: 10), from: .zero) == .zero)
        // Below: its bottom edge comes up to the bottom inset.
        #expect(geometry.offset(showing: CGRect(x: 0, y: 400, width: 10, height: 50), from: .zero) == CGPoint(x: 0, y: 260))
        // Above: its top edge goes down to the top inset.
        #expect(geometry.offset(showing: CGRect(x: 0, y: 100, width: 10, height: 50), from: CGPoint(x: 0, y: 300))
                == CGPoint(x: 0, y: 80))
        // Taller than the view: its top shows.
        #expect(geometry.offset(showing: CGRect(x: 0, y: 500, width: 10, height: 400), from: .zero) == CGPoint(x: 0, y: 480))
        // Past the content: held at the end.
        #expect(geometry.offset(showing: CGRect(x: 0, y: 2000, width: 10, height: 10), from: .zero) == CGPoint(x: 0, y: 810))
    }

    @Test func adjustment() {
        let safe = ContentInsets(top: 44, left: 10, bottom: 34, right: 10)
        #expect(ContentInsetAdjustment.never.adjustment(safeArea: safe, scrollsHorizontally: true, scrollsVertically: true) == .zero)
        #expect(ContentInsetAdjustment.always.adjustment(safeArea: safe, scrollsHorizontally: false, scrollsVertically: false) == safe)
        #expect(ContentInsetAdjustment.automatic.adjustment(safeArea: safe, scrollsHorizontally: false, scrollsVertically: false, isMainContent: true)
                == ContentInsets(top: 44, bottom: 34))
        #expect(ContentInsetAdjustment.automatic.adjustment(safeArea: safe, scrollsHorizontally: true, scrollsVertically: false)
                == ContentInsets(left: 10, right: 10))
        #expect(ContentInsetAdjustment.automatic.adjustment(safeArea: safe, scrollsHorizontally: false, scrollsVertically: true)
                == ContentInsets(top: 44, bottom: 34))
        #expect(ContentInsetAdjustment.scrollableAxes.adjustment(safeArea: safe, scrollsHorizontally: false, scrollsVertically: false, isMainContent: true)
                == .zero)
        #expect(ContentInsetAdjustment.scrollableAxes.adjustment(safeArea: safe, scrollsHorizontally: false, scrollsVertically: false)
                == .zero)
        #expect(ContentInsetAdjustment.scrollableAxes.adjustment(safeArea: safe, scrollsHorizontally: true, scrollsVertically: false)
                == ContentInsets(left: 10, right: 10))
    }

    @Test func paging() {
        let pages = ScrollGeometry(contentSize: CGSize(width: 500, height: 100), viewSize: CGSize(width: 100, height: 100))
        // Slow: the nearest page.
        #expect(pages.pageOffset(for: CGPoint(x: 160, y: 0), velocity: .zero, from: CGPoint(x: 100, y: 0)) == CGPoint(x: 200, y: 0))
        #expect(pages.pageOffset(for: CGPoint(x: 140, y: 0), velocity: .zero, from: CGPoint(x: 100, y: 0)) == CGPoint(x: 100, y: 0))
        // A flick turns one page, whichever way, and no more.
        #expect(pages.pageOffset(for: CGPoint(x: 120, y: 0), velocity: CGPoint(x: 900, y: 0), from: CGPoint(x: 100, y: 0))
                == CGPoint(x: 200, y: 0))
        #expect(pages.pageOffset(for: CGPoint(x: 390, y: 0), velocity: CGPoint(x: 900, y: 0), from: CGPoint(x: 100, y: 0))
                == CGPoint(x: 200, y: 0))
        #expect(pages.pageOffset(for: CGPoint(x: 90, y: 0), velocity: CGPoint(x: -900, y: 0), from: CGPoint(x: 100, y: 0))
                == CGPoint(x: 0, y: 0))
        // Never past the last page.
        #expect(pages.pageOffset(for: CGPoint(x: 420, y: 0), velocity: CGPoint(x: 900, y: 0), from: CGPoint(x: 400, y: 0))
                == CGPoint(x: 400, y: 0))
    }

    @Test func indicator() {
        // Half the content shows: the bar is half the track, at the start.
        let start = ScrollIndicatorGeometry.bar(offset: 0, minimum: 0, maximum: 100, visible: 100, total: 200, low: 0, high: 100)
        #expect(start.start == 0)
        #expect(start.length == 50)
        let end = ScrollIndicatorGeometry.bar(offset: 100, minimum: 0, maximum: 100, visible: 100, total: 200, low: 0, high: 100)
        #expect(end.start == 50)
        // Pulled past the end, it shrinks.
        let over = ScrollIndicatorGeometry.bar(offset: 120, minimum: 0, maximum: 100, visible: 100, total: 200, low: 0, high: 100)
        #expect(over.length == 30)
        // Long content never makes it shorter than the minimum.
        let long = ScrollIndicatorGeometry.bar(offset: 0, minimum: 0, maximum: 1, visible: 1, total: 100_000, low: 0, high: 100)
        #expect(long.length == ScrollIndicatorGeometry.minimumLength)
    }

    @Test func zoom() {
        #expect(ZoomGeometry.clamp(5, minimum: 1, maximum: 3) == 3)
        #expect(ZoomGeometry.clamp(0.5, minimum: 1, maximum: 3) == 1)
        #expect(ZoomGeometry.banded(4, minimum: 1, maximum: 3, bounces: true) > 3)
        #expect(ZoomGeometry.banded(4, minimum: 1, maximum: 3, bounces: true) < 4)
        #expect(ZoomGeometry.banded(4, minimum: 1, maximum: 3, bounces: false) == 3)
        // The content point under the anchor stays there.
        let offset = ZoomGeometry.offset(CGPoint(x: 0, y: 0), keeping: CGPoint(x: 50, y: 50), from: 1, to: 2)
        #expect(offset == CGPoint(x: 50, y: 50))
        let fit = ZoomGeometry.zoom(to: CGRect(x: 0, y: 0, width: 50, height: 50), viewSize: CGSize(width: 100, height: 100),
                                    minimum: 1, maximum: 4)
        #expect(fit?.scale == 2)
        #expect(fit?.offset == .zero)
        #expect(ZoomGeometry.zoom(to: .zero, viewSize: CGSize(width: 1, height: 1), minimum: 1, maximum: 2) == nil)
    }
}

@Suite struct ScrollMotionTests {
    let geometry = ScrollGeometry(contentSize: CGSize(width: 100, height: 1000), viewSize: CGSize(width: 100, height: 200))
    let vertical = DragOptions(scrollsHorizontally: false, scrollsVertically: true)

    @Test func dragFollowsTheFinger() {
        var motion = ScrollMotion()
        motion.beginDrag(at: CGPoint(x: 0, y: 100), time: 0)
        #expect(motion.isDragging)
        let offset = motion.dragOffset(translation: CGPoint(x: 30, y: -40), time: 0.05, geometry: geometry, options: vertical)
        #expect(offset == CGPoint(x: 0, y: 140))
    }

    @Test func dragPastTheEdgeRubberBands() {
        var motion = ScrollMotion()
        motion.beginDrag(at: .zero, time: 0)
        let offset = motion.dragOffset(translation: CGPoint(x: 0, y: 100), time: 0.1, geometry: geometry, options: vertical)
        #expect(offset.y < 0)
        #expect(offset.y > -100)
        var stiff = ScrollMotion()
        stiff.beginDrag(at: .zero, time: 0)
        let held = stiff.dragOffset(translation: CGPoint(x: 0, y: 100), time: 0.1, geometry: geometry,
                                    options: DragOptions(scrollsHorizontally: false, bouncesVertically: false))
        #expect(held.y == 0)
    }

    @Test func directionalLock() {
        var motion = ScrollMotion()
        let both = ScrollGeometry(contentSize: CGSize(width: 1000, height: 1000), viewSize: CGSize(width: 100, height: 100))
        motion.beginDrag(at: CGPoint(x: 100, y: 100), time: 0)
        let options = DragOptions(directionalLock: true)
        let offset = motion.dragOffset(translation: CGPoint(x: 3, y: -30), time: 0.05, geometry: both, options: options)
        #expect(offset == CGPoint(x: 100, y: 130))
        let later = motion.dragOffset(translation: CGPoint(x: -40, y: -50), time: 0.1, geometry: both, options: options)
        #expect(later.x == 100)
    }

    @Test func flickCoastsAndComesToRest() {
        var motion = ScrollMotion()
        motion.beginDrag(at: CGPoint(x: 0, y: 100), time: 0)
        var offset = CGPoint.zero
        for step in 1...5 {
            let time = Double(step) * 0.016
            offset = motion.dragOffset(translation: CGPoint(x: 0, y: -CGFloat(step) * 16), time: time, geometry: geometry, options: vertical)
        }
        let end = motion.endDrag(at: offset, geometry: geometry, options: vertical,
                                 decelerationRate: ScrollMotion.normalDecelerationRate, paging: false)
        #expect(end.velocity.y > 900)
        #expect(end.target.y > offset.y)
        #expect(end.target.y <= geometry.maximumOffset.y)
        let moves = motion.settle(from: offset, to: end.target, velocity: end.velocity, time: 0.08,
                                  decelerationRate: ScrollMotion.normalDecelerationRate, paging: false, geometry: geometry)
        #expect(moves)
        var last = offset.y
        var time = 0.08
        var finished = false
        while !finished, time < 10 {
            time += 0.016
            let step = motion.step(at: time)!
            #expect(step.offset.y >= last)
            last = step.offset.y
            finished = step.finished
        }
        #expect(finished)
        #expect(last == end.target.y)
        #expect(motion.animation == nil)
        let after = motion.step(at: time + 1)
        #expect(after == nil)
    }

    @Test func slowReleaseDoesNotCoast() {
        var motion = ScrollMotion()
        motion.beginDrag(at: CGPoint(x: 0, y: 100), time: 0)
        let offset = motion.dragOffset(translation: CGPoint(x: 0, y: -1), time: 1, geometry: geometry, options: vertical)
        let end = motion.endDrag(at: offset, geometry: geometry, options: vertical, decelerationRate: 0.998, paging: false)
        #expect(end.target == offset)
        let moves = motion.settle(from: offset, to: end.target, velocity: end.velocity, time: 1, decelerationRate: 0.998,
                                  paging: false, geometry: geometry)
        #expect(!moves)
    }

    @Test func releasePastTheEdgeSpringsBack() {
        var motion = ScrollMotion()
        motion.beginDrag(at: .zero, time: 0)
        let offset = motion.dragOffset(translation: CGPoint(x: 0, y: 80), time: 0.5, geometry: geometry, options: vertical)
        let end = motion.endDrag(at: offset, geometry: geometry, options: vertical, decelerationRate: 0.998, paging: false)
        #expect(end.target == .zero)
        let moves = motion.settle(from: offset, to: end.target, velocity: end.velocity, time: 0.5, decelerationRate: 0.998,
                                  paging: false, geometry: geometry)
        #expect(moves)
        guard case .spring = motion.animation else {
            Issue.record("expected a spring")
            return
        }
        let middle = motion.step(at: 0.55)!
        #expect(middle.offset.y < 0 && middle.offset.y > offset.y)
        let done = motion.step(at: 2)!
        #expect(done.finished)
        #expect(done.offset == .zero)
    }

    @Test func motionMovesWithTheContent() {
        var motion = ScrollMotion()
        motion.animate(from: .zero, to: CGPoint(x: 0, y: 100), time: 0)
        motion.shift(by: CGPoint(x: 0, y: 30))
        #expect(motion.step(at: 100)?.offset == CGPoint(x: 0, y: 130))
        let geometry = ScrollGeometry(contentSize: CGSize(width: 100, height: 1000), viewSize: CGSize(width: 100, height: 100))
        motion.beginDrag(at: CGPoint(x: 0, y: 200), time: 200)
        motion.shift(by: CGPoint(x: 0, y: -50))
        #expect(motion.dragOffset(translation: CGPoint(x: 0, y: -10), time: 200.1, geometry: geometry, options: DragOptions()).y == 160)
    }

    @Test func easedAnimation() {
        var motion = ScrollMotion()
        motion.animate(from: .zero, to: CGPoint(x: 0, y: 300), time: 10)
        let half = motion.step(at: 10.15)!
        #expect(half.offset.y > 150)
        #expect(!half.finished)
        let end = motion.step(at: 10.3)!
        #expect(end.finished)
        #expect(end.offset.y == 300)
        motion.animate(from: .zero, to: .zero, time: 0)
        #expect(motion.animation == nil)
    }
}

@Suite struct ScrollObservedTests {
    @Test func decelerationRateSnaps() {
        for rate: CGFloat in [0, 0.9, 0.98, 0.99, 0.991] {
            #expect(ScrollMotion.decelerationRate(nearest: rate) == ScrollMotion.fastDecelerationRate)
        }
        for rate: CGFloat in [0.994, 0.995, 0.997, 0.998, 0.999, 1, 1.5] {
            #expect(ScrollMotion.decelerationRate(nearest: rate) == ScrollMotion.normalDecelerationRate)
        }
    }

    @Test func insetChangeKeepsContentAtTheEdge() {
        let old = ContentInsets(top: 60), new = ContentInsets(top: 10)
        #expect(ScrollGeometry.offset(CGPoint(x: 0, y: -60), afterInsetChangeFrom: old, to: new) == CGPoint(x: 0, y: -10))
        #expect(ScrollGeometry.offset(CGPoint(x: 0, y: 50), afterInsetChangeFrom: old, to: new) == CGPoint(x: 0, y: 50))
        #expect(ScrollGeometry.offset(.zero, afterInsetChangeFrom: ContentInsets(top: 30), to: old) == .zero)
    }

    /// Content of 2000 points in a view of 300, scrolled to an offset, as the safe area at the top and bottom goes from one to another.
    @Test func safeAreaMovesTheContent() {
        for (offset, old, new, moved) in [(0.0, (0.0, 0.0), (10.0, 0.0), -10.0), (-10, (10, 0), (40, 0), -40), (-10, (40, 0), (0, 0), 30), (1700, (0, 0), (0, 30), 1700),
                                          (1730, (0, 30), (0, 0), 1700), (5, (0, 0), (10, 0), -5), (5, (10, 0), (0, 0), 15)] {
            let geometry = ScrollGeometry(contentSize: CGSize(width: 400, height: 2000), viewSize: CGSize(width: 400, height: 300),
                                          inset: ContentInsets(top: new.0, bottom: new.1))
            #expect(geometry.offset(CGPoint(x: 0, y: offset), afterSafeAreaChangeFrom: ContentInsets(top: old.0, bottom: old.1)) == CGPoint(x: 0, y: moved))
        }
    }
}

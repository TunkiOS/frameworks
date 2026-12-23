import Foundation
import Testing
@testable import UIKitPrivate

// A page control's progress, from the documentation of UIPageControlProgress and
// UIPageControlTimerProgress; the clamping was observed on Mac Catalyst 27.0.
@Suite struct PageProgressTests {
    @Test func clamping() {
        #expect(PageProgressClock.clamped(2.5) == 1 && PageProgressClock.clamped(-1) == 0)
        #expect(PageProgressClock.clamped(0.4) == 0.4 && PageProgressClock.clamped(.nan) == 0)
    }

    @Test func durations() {
        var clock = PageProgressClock(preferredDuration: 3)
        #expect(clock.duration(forPage: 0) == 3 && clock.duration(forPage: -1) == 3)
        clock.setDuration(5, forPage: 2)
        #expect(clock.duration(forPage: 2) == 5 && clock.duration(forPage: 1) == 3)
        clock.setDuration(-1, forPage: 2)
        #expect(clock.duration(forPage: 2) == 3)
        #expect(!PageProgressClock.isValidDuration(0) && !PageProgressClock.isValidDuration(.infinity) && PageProgressClock.isValidDuration(0.1))
    }

    @Test func advancing() {
        let clock = PageProgressClock(preferredDuration: 2)
        #expect(clock.advanced(0, by: 1, onPage: 0) == 0.5)
        #expect(clock.advanced(0.75, by: 1, onPage: 0) == 1)
    }

    @Test func nextPage() {
        #expect(PageProgressClock.page(after: 0, of: 3, wraps: false) == 1)
        #expect(PageProgressClock.page(after: 2, of: 3, wraps: false) == nil)
        #expect(PageProgressClock.page(after: 2, of: 3, wraps: true) == 0)
        #expect(PageProgressClock.page(after: 0, of: 0, wraps: true) == nil)
    }

    @Test func capsules() {
        let bounds = CGRect(x: 0, y: 0, width: 200, height: 40)
        let row = PageIndicators(pages: 3, current: 1)
        let capsule = row.progressIndicatorRect(ofPage: 1, in: bounds)
        #expect(capsule == CGRect(x: 90, y: 16.5, width: 20, height: 7))
        #expect(row.filledPart(of: capsule, progress: 0.5) == CGRect(x: 90, y: 16.5, width: 10, height: 7))
        let reversed = PageIndicators(pages: 3, current: 1, direction: .rightToLeft)
        #expect(reversed.filledPart(of: capsule, progress: 0.25) == CGRect(x: 105, y: 16.5, width: 5, height: 7))
        let vertical = PageIndicators(pages: 3, current: 1, direction: .topToBottom)
        #expect(vertical.progressIndicatorRect(ofPage: 1, in: bounds) == CGRect(x: 96.5, y: 10, width: 7, height: 20))
        #expect(row.backgroundRect(in: bounds) == CGRect(x: 63, y: 7, width: 74, height: 26))
    }

    @Test func backgrounds() {
        #expect(PageIndicators.showsBackground(style: 1, interacting: false))
        #expect(!PageIndicators.showsBackground(style: 0, interacting: false) && PageIndicators.showsBackground(style: 0, interacting: true))
        #expect(!PageIndicators.showsBackground(style: 2, interacting: true))
    }
}

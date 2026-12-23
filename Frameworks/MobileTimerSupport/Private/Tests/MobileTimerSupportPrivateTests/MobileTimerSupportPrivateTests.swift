import Foundation
import Testing
@testable import MobileTimerSupportPrivate

private let zero = Date(timeIntervalSinceReferenceDate: 800_000_000)

/// The values are those of Apple's MTStopwatchViewModel on macOS 27.0, with the same calls at the same times.
@Suite struct LapTimers {
    @Test func countsLaps() {
        var timer = LapTimer()
        let didBegin = timer.begin(now: zero)
        #expect(didBegin && timer.phase == .running && timer.start == zero && timer.total(at: zero + 1) == 1)
        let didLap = timer.nextLap(now: zero + 2)
        #expect(didLap && timer.laps == [2] && timer.start == zero + 2 && timer.lap(at: zero + 3) == 1 && timer.total(at: zero + 3) == 3)
        _ = timer.nextLap(now: zero + 5)
        let didPause = timer.pause(now: zero + 6)
        #expect(didPause && timer.phase == .paused && timer.start == nil && timer.offset == 1 && timer.previous == 5 && timer.total(at: zero + 8) == 6)
        let didResume = timer.resume(now: zero + 9)
        #expect(didResume && timer.offset == 1 && timer.total(at: zero + 10) == 7)
        _ = timer.nextLap(now: zero + 11)
        #expect(timer.laps == [2, 3, 3] && timer.offset == 0 && timer.previous == 8)
        #expect((-1...4).map(timer.total(before:)) == [0, 0, 2, 5, 8, 8])
    }
    @Test func doesNothingInTheWrongState() {
        var timer = LapTimer()
        let whenStopped = [timer.pause(now: zero), timer.resume(now: zero), timer.nextLap(now: zero), timer.reset()]
        #expect(whenStopped == [false, false, false, false] && timer == LapTimer())
        _ = timer.begin(now: zero)
        let running = timer, whenRunning = [timer.begin(now: zero + 1), timer.resume(now: zero + 1)]
        #expect(whenRunning == [false, false] && timer == running)
        _ = timer.pause(now: zero + 1)
        let paused = timer, whenPaused = [timer.begin(now: zero + 2), timer.pause(now: zero + 2), timer.nextLap(now: zero + 2)]
        #expect(whenPaused == [false, false, false] && timer == paused)
    }
    @Test func startsAgain() {
        var timer = LapTimer()
        _ = timer.begin(now: zero)
        _ = timer.nextLap(now: zero + 2)
        _ = timer.pause(now: zero + 3)
        timer.show(now: zero + 3)
        timer.clearLaps()
        #expect(timer.laps == [] && timer.previous == 0 && timer.offset == 1 && timer.shown == 1 && timer.phase == .paused)
        let didReset = timer.reset()
        #expect(didReset && timer == LapTimer())
        _ = timer.begin(now: zero)
        timer.add(4)
        #expect(timer.laps == [4] && timer.previous == 4 && timer.start == zero && timer.phase == .running)
    }
}

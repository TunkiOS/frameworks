import Testing
import GraphiteEvents
@testable import HIToolboxPrivate

// An idle timer fires after its delay with no user input, then at its
// interval; input ends the idle period and the delay starts again. Its
// procedure is told the period started, continues, or stopped.
@Suite struct IdleTimerRunTests {

    @Test func anIdlePeriodStartsContinuesAndStops() {
        let run = IdleTimerRun(now: 0, delay: 2, interval: 1)
        // Fired early: nothing to tell, and the rest of the delay to wait.
        var fired = run.fire(at: 1)
        #expect(fired.message == nil && fired.next == 1)
        fired = run.fire(at: 2)
        #expect(fired.message == .started && fired.next == 1)
        fired = run.fire(at: 3)
        #expect(fired.message == .idling && fired.next == 1)
        // Input while idle: fire at once, to tell it stopped; then the delay again.
        #expect(run.noteInput(at: 3.5))
        fired = run.fire(at: 3.5)
        #expect(fired.message == .stopped && fired.next == 2)
        fired = run.fire(at: 5.5)
        #expect(fired.message == .started)
    }

    @Test func inputBeforeTheDelayStartsItAgain() {
        let run = IdleTimerRun(now: 0, delay: 2, interval: 1)
        // Not idle yet: no need to fire now; the firing that was due sees it.
        #expect(!run.noteInput(at: 1))
        #expect(!run.noteInput(at: 1.5))
        var fired = run.fire(at: 2)
        #expect(fired.message == nil && fired.next == 1.5)
        fired = run.fire(at: 3.5)
        #expect(fired.message == .started)
    }

    @Test func aTimerWithNoIntervalTellsOnce() {
        let run = IdleTimerRun(now: 0, delay: 1, interval: 0)
        var fired = run.fire(at: 1)
        #expect(fired.message == .started && fired.next == nil)
        #expect(run.noteInput(at: 4))
        fired = run.fire(at: 4)
        #expect(fired.message == .stopped && fired.next == 1)
        // An interval that never comes is none.
        let forever = IdleTimerRun(now: 0, delay: 1, interval: .infinity)
        #expect(forever.fire(at: 1).next == nil)
    }

    @Test func theNextLookCanBeSet() {
        let run = IdleTimerRun(now: 0, delay: 5, interval: 0)
        run.reschedule(at: 1)
        #expect(run.fire(at: 1).message == .started)
    }
}

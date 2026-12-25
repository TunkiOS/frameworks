// An idle timer as the event loop runs it: Graphite's IdleTimer keeps
// the idle period, and this keeps the input that arrived on other
// threads until the loop's own thread fires the timer.

import Foundation
import GraphiteEvents

/// One InstallEventLoopIdleTimer timer.
public final class IdleTimerRun: @unchecked Sendable {
    private let lock = NSLock()
    private var timer: IdleTimer
    private var pendingInput: Double?

    /// A timer that first tells of an idle period after a delay with no
    /// input, then at each interval; an interval of 0 tells once.
    public init(now: Double, delay: Double, interval: Double) {
        timer = IdleTimer(now: now, delay: delay, interval: interval.isFinite ? interval : 0)
    }

    /// The user's input arrived. Answers whether the timer is to fire at
    /// once, to tell that an idle period ended.
    public func noteInput(at time: Double) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        pendingInput = max(time, pendingInput ?? time)
        return timer.isIdle
    }

    /// The timer fired. Answers what to tell its procedure, if anything,
    /// and how long until it is to fire again, if ever without input.
    public func fire(at now: Double) -> (message: IdleTimer.Message?, next: Double?) {
        lock.lock()
        defer { lock.unlock() }
        var message: IdleTimer.Message?
        if let input = pendingInput {
            pendingInput = nil
            message = timer.input(at: input)
        }
        if message == nil { message = timer.fire(at: now) }
        return (message, timer.deadline.isFinite ? max(0, timer.deadline - now) : nil)
    }

    /// SetEventLoopTimerNextFireTime: the timer next looks for an idle
    /// period at a time.
    public func reschedule(at time: Double) {
        lock.lock()
        defer { lock.unlock() }
        timer.reschedule(at: time)
    }
}

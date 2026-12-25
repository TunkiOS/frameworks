// InstallEventLoopIdleTimer for 32-bit programs: an event loop timer
// that fires only while no user input arrives, over Graphite's IdleTimer.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import Foundation
import GraphiteEvents
import HIToolboxPrivate
import HIToolboxHeaders

private typealias IdleProcedure = @convention(c) (OpaquePointer?, UInt16, UnsafeMutableRawPointer?) -> Void

/// InstallEventLoopIdleTimer: the procedure is told an idle period
/// started once no mouse or keyboard event has arrived in the main queue
/// for the delay, that it continues at each interval after, and that it
/// stopped when input arrives; the delay then starts again.
@c(InstallEventLoopIdleTimer)
public func installEventLoopIdleTimer(_ loopReference: OpaquePointer?, _ delay: Double, _ interval: Double,
                                      _ procedure: UnsafeRawPointer?, _ data: UnsafeMutableRawPointer?,
                                      _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    // The delay can't be forever; the interval can, for a timer that tells once.
    guard let loopReference, let procedure, delay >= 0, delay.isFinite, !interval.isNaN, interval >= 0 else { return -50 }
    let eventLoop = Unmanaged<HIToolboxPrivate.EventLoop>.fromOpaque(UnsafeRawPointer(loopReference)).takeUnretainedValue()
    let callback = unsafeBitCast(procedure, to: IdleProcedure.self)
    let run = IdleTimerRun(now: currentEventTime(), delay: delay, interval: interval)
    let timer = eventLoop.makeTimer(delay: delay, interval: 0) { timer in
        let fired = run.fire(at: currentEventTime())
        if let next = fired.next { _ = timer.reschedule(after: next) }
        if let message = fired.message { callback(OpaquePointer(Unmanaged.passUnretained(timer).toOpaque()), message.rawValue, data) }
    }
    let id = UInt(bitPattern: Unmanaged.passUnretained(timer).toOpaque())
    ApplicationRun.shared.observeUserInput(id: id) { [weak timer] time in
        if run.noteInput(at: time) { _ = timer?.reschedule(after: 0) }
    }
    let reference = keepTimer(timer, on: eventLoop, hooks: TimerHooks(
        removed: { ApplicationRun.shared.observeUserInput(id: id, nil) },
        rescheduled: { run.reschedule(at: currentEventTime() + $0) }))
    output?.pointee = reference
    return 0
}
#endif

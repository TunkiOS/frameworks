// HIToolbox is a macOS framework; the C interface also builds where there is no SDK.
#if os(macOS) || !canImport(Darwin)
import Foundation
import HIToolboxPrivate
#if canImport(HIToolboxHeaders)
import HIToolboxHeaders
#endif

private typealias Timer = HIToolboxPrivate.EventLoop.Timer
private typealias TimerProcedure = @convention(c) (OpaquePointer?, UnsafeMutableRawPointer?) -> Void
private let timerLock = NSLock()
nonisolated(unsafe) private var timers: [OpaquePointer: Timer] = [:]

/// What a kind of timer of its own adds to the calls every timer takes:
/// its part when the timer is removed, and when its next firing is set.
struct TimerHooks {
    var removed: () -> Void
    var rescheduled: (Double) -> Void
}
nonisolated(unsafe) private var timerHooks: [OpaquePointer: TimerHooks] = [:]

/// Keeps a timer under its reference, with its hooks, and installs it.
func keepTimer(_ timer: HIToolboxPrivate.EventLoop.Timer, on eventLoop: HIToolboxPrivate.EventLoop, hooks: TimerHooks?) -> OpaquePointer {
    let reference = OpaquePointer(Unmanaged.passUnretained(timer).toOpaque())
    timerLock.lock()
    timers[reference] = timer
    timerHooks[reference] = hooks
    timerLock.unlock()
    eventLoop.installTimer(timer)
    return reference
}

private func hooks(_ reference: OpaquePointer?, remove: Bool = false) -> TimerHooks? {
    guard let reference else { return nil }
    timerLock.lock()
    defer { timerLock.unlock() }
    return remove ? timerHooks.removeValue(forKey: reference) : timerHooks[reference]
}

private func timer(_ reference: OpaquePointer?) -> Timer? {
    guard let reference else { return nil }
    timerLock.lock()
    defer { timerLock.unlock() }
    return timers[reference]
}

@c(InstallEventLoopTimer)
public func installEventLoopTimer(_ loopReference: OpaquePointer?, _ delay: Double, _ interval: Double,
                                  _ procedure: UnsafeRawPointer?, _ data: UnsafeMutableRawPointer?,
                                  _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let eventLoop = loop(loopReference), let procedure, !delay.isNaN, !interval.isNaN else { return -50 }
    let callback = unsafeBitCast(procedure, to: TimerProcedure.self)
    let timer = eventLoop.makeTimer(delay: delay, interval: interval) { timer in
        let reference = OpaquePointer(Unmanaged.passUnretained(timer).toOpaque())
        callback(reference, data)
    }
    let reference = OpaquePointer(Unmanaged.passUnretained(timer).toOpaque())
    timerLock.lock()
    timers[reference] = timer
    timerLock.unlock()
    output?.pointee = reference
    eventLoop.installTimer(timer)
    return 0
}

@c(RemoveEventLoopTimer)
public func removeEventLoopTimer(_ reference: OpaquePointer?) -> Int32 {
    guard let reference, let timer = timer(reference), timer.remove() else { return -50 }
    timerLock.lock()
    timers.removeValue(forKey: reference)
    timerLock.unlock()
    hooks(reference, remove: true)?.removed()
    return 0
}

@c(SetEventLoopTimerNextFireTime)
public func setEventLoopTimerNextFireTime(_ reference: OpaquePointer?, _ delay: Double) -> Int32 {
    guard let timer = timer(reference), timer.reschedule(after: delay) else { return -50 }
    hooks(reference)?.rescheduled(delay)
    return 0
}
#endif

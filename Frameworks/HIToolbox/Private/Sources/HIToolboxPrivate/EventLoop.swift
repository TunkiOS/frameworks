import Foundation
import CoreFoundation
@_exported import GraphiteCore
@_exported import GraphiteEvents

/// The wait and quit state associated with a thread's Carbon event queue.
/// Graphite supplies reference ownership, event parameters and posting order.
public final class EventLoop: @unchecked Sendable {
    private let queue = EventReferenceQueue()
    private let condition = NSCondition()
    public let runLoop: CFRunLoop
    private let wakeSource: CFRunLoopSource
    private var wakeTimer: CFRunLoopTimer?
    private var quitting = false
    private var waitDepth = 0
    private var timers: [Timer] = []

    /// A timer belongs to a loop and runs on the thread that services it.
    public final class Timer {
        fileprivate weak var loop: EventLoop?
        fileprivate var schedule: EventTimerSchedule
        fileprivate let callback: (Timer) -> Void

        fileprivate init(loop: EventLoop, delay: Double, interval: Double, callback: @escaping (Timer) -> Void) {
            self.loop = loop
            schedule = EventTimerSchedule(now: EventLoop.now, delay: delay, interval: interval)
            self.callback = callback
        }

        public func remove() -> Bool { loop?.removeTimer(self) ?? false }
        public func reschedule(after delay: Double) -> Bool { loop?.rescheduleTimer(self, after: delay) ?? false }
    }

    private static var now: Double { ProcessInfo.processInfo.systemUptime }
    private static var commonMode: CFRunLoopMode {
        #if canImport(Darwin)
        .commonModes
        #else
        kCFRunLoopCommonModes
        #endif
    }
    private static var defaultMode: CFRunLoopMode {
        #if canImport(Darwin)
        .defaultMode
        #else
        kCFRunLoopDefaultMode
        #endif
    }

    public enum Result {
        case event(EventReference)
        case timedOut
        case quit
    }

    public convenience init() { self.init(runLoop: CFRunLoopGetCurrent()) }

    private init(runLoop: CFRunLoop) {
        self.runLoop = runLoop
        var context = CFRunLoopSourceContext()
        context.perform = { _ in }
        wakeSource = CFRunLoopSourceCreate(nil, 0, &context)
        CFRunLoopAddSource(runLoop, wakeSource, Self.commonMode)
    }

    deinit {
        CFRunLoopSourceInvalidate(wakeSource)
        if let wakeTimer { CFRunLoopTimerInvalidate(wakeTimer) }
    }

    /// What to do when no event is left to give, before waiting for one:
    /// drawing the windows that need it.
    public var beforeWaiting: (() -> Void)?

    public static let main = EventLoop(runLoop: CFRunLoopGetMain())
    private static let key = "HIToolbox.EventLoop"

    public static var current: EventLoop {
        if Thread.isMainThread { return main }
        if let loop = Thread.current.threadDictionary[key] as? EventLoop { return loop }
        let loop = EventLoop()
        Thread.current.threadDictionary[key] = loop
        return loop
    }

    @discardableResult
    public func post(_ event: EventReference, priority: GraphiteEvents.EventPriority) -> Bool {
        condition.lock()
        defer { condition.unlock() }
        guard queue.post(event, priority: priority) else { return false }
        wake()
        return true
    }

    public func contains(_ event: EventReference) -> Bool { queue.contains(event) }
    public func remove(_ event: EventReference) -> Bool { queue.remove(event) }
    public var count: Int { queue.count }
    public func flush(matching types: Set<EventType> = []) { queue.flush(matching: types) }

    /// The queued events in the order they would be received.
    public var events: [EventReference] { queue.references }

    /// The first queued event of the types (any, for none), left queued.
    public func first(matching types: Set<EventType>) -> EventReference? {
        queue.receive(matching: types, remove: false)
    }

    /// Removes the queued events a predicate chooses. The predicate may be
    /// application code, so it runs on a snapshot, outside any lock.
    public func remove(where shouldRemove: (EventReference) -> Bool) {
        for event in queue.references where shouldRemove(event) { queue.remove(event) }
    }

    /// FlushEvents: removes the keyboard events a classic mask selects, up
    /// to the first event the stop mask selects.
    public func flushClassic(mask: UInt16, stopMask: UInt16) {
        for event in queue.references {
            let type = event.event.type
            if KeyboardInput.classicMask(stopMask, matches: type) { break }
            if KeyboardInput.classicMask(mask, matches: type) { queue.remove(event) }
        }
    }

    /// Removes the first queued request to cancel, with the mouse and
    /// keyboard events ahead of it, and says whether there was one.
    ///
    /// QUIRK: other events ahead of it and every event after it stay;
    /// observed with CheckEventQueueForUserCancel on macOS 27.0.1, pinned by
    /// userCancelLeavesOtherEvents in KeyboardInputTests.
    public func takeUserCancel() -> Bool {
        let events = queue.references
        guard let index = events.firstIndex(where: { KeyboardInput.isUserCancel($0.event) }) else { return false }
        for event in events[..<index] where ["mous", "keyb"].contains(event.event.type.eventClass) {
            queue.remove(event)
        }
        queue.remove(events[index])
        return true
    }

    /// Prepare a timer before making it visible to the waiting event loop.
    /// The ABI adapter can publish the timer's reference before installation.
    public func makeTimer(delay: Double, interval: Double, callback: @escaping (Timer) -> Void) -> Timer {
        Timer(loop: self, delay: delay, interval: interval, callback: callback)
    }

    public func installTimer(_ timer: Timer) {
        condition.lock()
        defer { condition.unlock() }
        guard timer.loop === self, !timers.contains(where: { $0 === timer }) else { return }
        timers.append(timer)
        updateWakeTimer()
        wake()
    }

    private func removeTimer(_ timer: Timer) -> Bool {
        condition.lock()
        defer { condition.unlock() }
        guard let index = timers.firstIndex(where: { $0 === timer }) else { return false }
        timers.remove(at: index)
        updateWakeTimer()
        wake()
        return true
    }

    private func rescheduleTimer(_ timer: Timer, after delay: Double) -> Bool {
        condition.lock()
        defer { condition.unlock() }
        guard timers.contains(where: { $0 === timer }), !delay.isNaN else { return false }
        timer.schedule.reschedule(now: Self.now, delay: delay)
        updateWakeTimer()
        wake()
        return true
    }

    /// Called with the condition locked. Advance the timer first and run
    /// application code outside the lock so it can reschedule or remove it.
    private func fireDueTimer() -> Bool {
        let now = Self.now
        guard let timer = timers.filter({ ($0.schedule.deadline ?? .infinity) <= now })
            .min(by: { ($0.schedule.deadline ?? .infinity) < ($1.schedule.deadline ?? .infinity) }),
              timer.schedule.fire(at: now) else { return false }
        updateWakeTimer()
        condition.unlock()
        timer.callback(timer)
        condition.lock()
        return true
    }

    /// Called with the condition locked. The source wakes the owner thread's
    /// CF run loop even when it is being driven by a Core Foundation client.
    private func wake() {
        condition.broadcast()
        CFRunLoopSourceSignal(wakeSource)
        CFRunLoopWakeUp(runLoop)
    }

    /// Keep the native run loop's next timer in sync with Graphite's schedule.
    /// One-shot CF timers are recreated when a schedule changes so suspended
    /// Carbon timers do not keep the run loop waking up.
    private func updateWakeTimer() {
        if let wakeTimer { CFRunLoopTimerInvalidate(wakeTimer) }
        wakeTimer = nil
        guard let deadline = timers.compactMap({ $0.schedule.deadline }).min() else { return }
        let fireDate = CFAbsoluteTimeGetCurrent() + max(0, deadline - Self.now)
        let timer = CFRunLoopTimerCreateWithHandler(nil, fireDate, 0, 0, 0) { [weak self] _ in
            guard let self else { return }
            condition.lock()
            defer { condition.unlock() }
            if !fireDueTimer() { updateWakeTimer() }
        }
        wakeTimer = timer
        CFRunLoopAddTimer(runLoop, timer, Self.commonMode)
    }

    /// Runs `beforeWaiting`, once in a call that waits on this loop's own
    /// thread. Called with the condition locked; the code runs outside it.
    /// Whether it ran, so a caller can look again for what it posted.
    private func prepareToWait(_ prepared: inout Bool) -> Bool {
        guard !prepared, let beforeWaiting, CFRunLoopGetCurrent() === runLoop else { return false }
        prepared = true
        condition.unlock()
        beforeWaiting()
        condition.lock()
        return true
    }

    private func wait(until deadline: Double?) {
        let nextTimer = timers.compactMap { $0.schedule.deadline }.min()
        let wake = [deadline, nextTimer].compactMap({ $0 }).min()
        if CFRunLoopGetCurrent() === runLoop {
            let duration = wake.map { max(0, $0 - Self.now) } ?? 86400
            condition.unlock()
            CFRunLoopRunInMode(Self.defaultMode, duration, true)
            condition.lock()
        } else if let wake {
            _ = condition.wait(until: Date(timeIntervalSinceNow: max(0, wake - Self.now)))
        } else {
            condition.wait()
        }
    }

    /// Waits for a matching event without discarding unrelated events.
    /// A negative timeout means an indefinite wait.
    public func receive(matching types: Set<EventType>, timeout: Double, pull: Bool) -> Result {
        let deadline: Double? = timeout >= 0 && timeout.isFinite ? Self.now + timeout : nil
        condition.lock()
        waitDepth += 1
        defer {
            waitDepth -= 1
            if waitDepth == 0 { quitting = false }
            condition.unlock()
        }
        var prepared = false
        while !quitting {
            if let event = queue.receive(matching: types, remove: pull) { return .event(event) }
            if prepareToWait(&prepared) { continue }
            if let deadline, Self.now >= deadline { return .timedOut }
            if fireDueTimer() {
                prepared = false
                continue
            }
            wait(until: deadline)
            prepared = false
        }
        return .quit
    }

    /// Waits for quit or timeout without removing pending events.
    public func run(timeout: Double) -> Bool {
        let deadline: Double? = timeout >= 0 && timeout.isFinite ? Self.now + timeout : nil
        condition.lock()
        waitDepth += 1
        defer {
            waitDepth -= 1
            if waitDepth == 0 { quitting = false }
            condition.unlock()
        }
        var prepared = false
        while !quitting {
            if prepareToWait(&prepared) { continue }
            if let deadline, Self.now >= deadline { return false }
            if fireDueTimer() {
                prepared = false
                continue
            }
            wait(until: deadline)
            prepared = false
        }
        return true
    }

    /// Wakes a waiting event loop without leaving a pending quit for the
    /// next invocation when there was no active waiter.
    public func quit() {
        condition.lock()
        defer { condition.unlock() }
        guard waitDepth > 0 else { return }
        quitting = true
        wake()
    }
}

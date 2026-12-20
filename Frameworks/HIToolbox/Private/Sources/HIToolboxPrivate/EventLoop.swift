import Foundation
@_exported import GraphiteCore
@_exported import GraphiteEvents

/// The wait and quit state associated with a thread's Carbon event queue.
/// Graphite supplies reference ownership, event parameters and posting order.
public final class EventLoop: @unchecked Sendable {
    private let queue = EventReferenceQueue()
    private let condition = NSCondition()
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

    public enum Result {
        case event(EventReference)
        case timedOut
        case quit
    }

    public init() {}

    public static let main = EventLoop()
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
        condition.broadcast()
        return true
    }

    public func contains(_ event: EventReference) -> Bool { queue.contains(event) }
    public func remove(_ event: EventReference) -> Bool { queue.remove(event) }
    public var count: Int { queue.count }
    public func flush(matching types: Set<EventType> = []) { queue.flush(matching: types) }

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
        condition.broadcast()
    }

    private func removeTimer(_ timer: Timer) -> Bool {
        condition.lock()
        defer { condition.unlock() }
        guard let index = timers.firstIndex(where: { $0 === timer }) else { return false }
        timers.remove(at: index)
        condition.broadcast()
        return true
    }

    private func rescheduleTimer(_ timer: Timer, after delay: Double) -> Bool {
        condition.lock()
        defer { condition.unlock() }
        guard timers.contains(where: { $0 === timer }), !delay.isNaN else { return false }
        timer.schedule.reschedule(now: Self.now, delay: delay)
        condition.broadcast()
        return true
    }

    /// Called with the condition locked. Advance the timer first and run
    /// application code outside the lock so it can reschedule or remove it.
    private func fireDueTimer() -> Bool {
        let now = Self.now
        guard let timer = timers.filter({ ($0.schedule.deadline ?? .infinity) <= now })
            .min(by: { ($0.schedule.deadline ?? .infinity) < ($1.schedule.deadline ?? .infinity) }),
              timer.schedule.fire(at: now) else { return false }
        condition.unlock()
        timer.callback(timer)
        condition.lock()
        return true
    }

    private func wait(until deadline: Double?) {
        let nextTimer = timers.compactMap { $0.schedule.deadline }.min()
        if let wake = [deadline, nextTimer].compactMap({ $0 }).min() {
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
        while !quitting {
            if let event = queue.receive(matching: types, remove: pull) { return .event(event) }
            if let deadline, Self.now >= deadline { return .timedOut }
            if fireDueTimer() { continue }
            wait(until: deadline)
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
        while !quitting {
            if let deadline, Self.now >= deadline { return false }
            if fireDueTimer() { continue }
            wait(until: deadline)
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
        condition.broadcast()
    }
}

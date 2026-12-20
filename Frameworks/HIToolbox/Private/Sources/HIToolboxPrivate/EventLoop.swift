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

    /// Waits for a matching event without discarding unrelated events.
    /// A negative timeout means an indefinite wait.
    public func receive(matching types: Set<EventType>, timeout: Double, pull: Bool) -> Result {
        let deadline: Date? = timeout >= 0 ? Date(timeIntervalSinceNow: timeout) : nil
        condition.lock()
        waitDepth += 1
        defer {
            waitDepth -= 1
            if waitDepth == 0 { quitting = false }
            condition.unlock()
        }
        while !quitting {
            if let event = queue.receive(matching: types, remove: pull) { return .event(event) }
            if let deadline {
                if !condition.wait(until: deadline) { return .timedOut }
            } else {
                condition.wait()
            }
        }
        return .quit
    }

    /// Waits for quit or timeout without removing pending events.
    public func run(timeout: Double) -> Bool {
        let deadline: Date? = timeout >= 0 ? Date(timeIntervalSinceNow: timeout) : nil
        condition.lock()
        waitDepth += 1
        defer {
            waitDepth -= 1
            if waitDepth == 0 { quitting = false }
            condition.unlock()
        }
        while !quitting {
            if let deadline {
                if !condition.wait(until: deadline) { return false }
            } else {
                condition.wait()
            }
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

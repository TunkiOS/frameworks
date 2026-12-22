import Foundation
import GraphiteCore
import GraphiteEvents

/// Stable identity of a C EventHandlerUPP and its user data.
public struct EventHandlerKey: Hashable, Sendable {
    public let procedure: UInt
    public let userData: UInt

    public init(procedure: UInt, userData: UInt) {
        self.procedure = procedure
        self.userData = userData
    }
}

/// Bridges Graphite's event-target chain to mutable EventRef objects.
public final class EventDispatchTarget: @unchecked Sendable {
    public typealias Handler = (EventReference, (EventReference) -> EventHandlingResult) -> EventHandlingResult

    public static let application = EventDispatchTarget()
    public static let dispatcher = EventDispatchTarget()
    public static let monitor = EventDispatchTarget()

    /// The target an event is being sent to on this thread, while its
    /// handlers run. A delegate's handlers see the object's target here,
    /// not their own.
    @TaskLocal public static var recipient: EventDispatchTarget?

    /// The HIObject this target belongs to, if any. Its delegates see the
    /// events sent here.
    public internal(set) weak var object: HIObjectInstance?

    private let target = GraphiteEvents.EventTarget()
    private let lock = NSRecursiveLock()
    private var keys: [EventHandlerKey: UInt64] = [:]
    private var dispatchStack: [EventReference] = []

    public init() {}

    public func install(key: EventHandlerKey, types: Set<EventType>, handler: @escaping Handler) -> UInt64? {
        lock.lock()
        defer { lock.unlock() }
        guard keys[key] == nil else { return nil }
        let id = target.install(types: types) { [weak self] event, next in
            guard let self, let reference = dispatchStack.last else { return .notHandled }
            reference.event = event
            let status = handler(reference) { nextReference in
                self.dispatchStack.append(nextReference)
                defer { self.dispatchStack.removeLast() }
                var nextEvent = nextReference.event
                let result = next(&nextEvent)
                nextReference.event = nextEvent
                return result
            }
            event = reference.event
            return status
        }
        keys[key] = id
        return id
    }

    public func remove(_ id: UInt64) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        guard let key = keys.first(where: { $0.value == id })?.key else { return false }
        guard target.remove(id) else { return false }
        keys.removeValue(forKey: key)
        return true
    }

    public func addTypes(_ types: Set<EventType>, to id: UInt64) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        return target.addTypes(types, to: id)
    }

    public func removeTypes(_ types: Set<EventType>, from id: UInt64) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        return target.removeTypes(types, from: id)
    }

    /// Sends an event to the object's delegates installed before it, then
    /// to the target's own handlers, then to the delegates installed after
    /// it. Unless every handler is to see it, the first result other than
    /// "not handled" ends the delivery.
    public func send(_ reference: EventReference, toAllHandlers: Bool = false) -> EventHandlingResult {
        Self.$recipient.withValue(self) {
            let (before, after) = object?.delegateTargets ?? ([], [])
            var outcome = EventHandlingResult.notHandled
            for target in before + [self] + after {
                let result = target.sendToOwnHandlers(reference, toAllHandlers: toAllHandlers)
                if !toAllHandlers, case .notHandled = result { continue }
                if !toAllHandlers { return result }
                outcome = Self.merge(outcome, result)
            }
            return outcome
        }
    }

    /// When every handler sees an event: handled if any of them handled it,
    /// otherwise the first error.
    private static func merge(_ current: EventHandlingResult, _ next: EventHandlingResult) -> EventHandlingResult {
        switch (current, next) {
        case (.handled, _), (.error, .notHandled), (.error, .error): return current
        default: return next
        }
    }

    /// Sends an event to this target's handlers alone, without delegates.
    public func sendToOwnHandlers(_ reference: EventReference, toAllHandlers: Bool = false) -> EventHandlingResult {
        lock.lock()
        defer { lock.unlock() }
        dispatchStack.append(reference)
        defer { dispatchStack.removeLast() }
        var event = reference.event
        let result = target.send(&event, toAllHandlers: toAllHandlers)
        reference.event = event
        return result
    }
}

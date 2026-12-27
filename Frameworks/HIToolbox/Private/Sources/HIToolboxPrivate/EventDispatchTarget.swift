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

    /// Where an event goes when a target's handlers leave it: a control's
    /// window, a window's application. Asked at each sending; nil ends
    /// the chain.
    public nonisolated(unsafe) static var successor: ((EventDispatchTarget) -> EventDispatchTarget?)?

    /// What a target does itself with an event its handlers leave, before
    /// the event goes on to the next target.
    public nonisolated(unsafe) static var defaultResponse: ((EventDispatchTarget, EventReference) -> EventHandlingResult)?

    /// The target the dispatcher sends an event to when its own handlers
    /// leave it; the application for nil.
    public nonisolated(unsafe) static var route: ((EventReference) -> EventDispatchTarget?)?

    /// A target with no handlers that passes nothing on.
    public static let nowhere = EventDispatchTarget()

    private let target = GraphiteEvents.EventTarget()
    private let lock = NSRecursiveLock()
    private var keys: [EventHandlerKey: UInt64] = [:]
    /// The types each handler takes.
    private var types: [UInt64: Set<EventType>] = [:]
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
        self.types[id] = types
        return id
    }

    /// The key of a handler of the Toolbox's own that answers what a program's
    /// handlers leave.
    public static func standardKey(_ address: UInt) -> EventHandlerKey { EventHandlerKey(procedure: UInt.max, userData: address) }

    /// Whether a handler of the program's, or of a delegate, takes a type.
    public func isWatched(_ type: EventType) -> Bool {
        let (before, after) = object?.delegateTargets ?? ([], [])
        return ([self] + before + after).contains { $0.hasHandler(of: type) }
    }

    private func hasHandler(of type: EventType) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        return keys.contains { $0.key.procedure != UInt.max && types[$0.value]?.contains(type) == true }
    }

    public func remove(_ id: UInt64) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        guard let key = keys.first(where: { $0.value == id })?.key else { return false }
        guard target.remove(id) else { return false }
        keys.removeValue(forKey: key)
        types[id] = nil
        return true
    }

    public func addTypes(_ types: Set<EventType>, to id: UInt64) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        guard target.addTypes(types, to: id) else { return false }
        self.types[id, default: []].formUnion(types)
        return true
    }

    public func removeTypes(_ types: Set<EventType>, from id: UInt64) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        guard target.removeTypes(types, from: id) else { return false }
        self.types[id]?.subtract(types)
        return true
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

    /// Sends an event to this target, then to each target after it, until
    /// one answers other than "not handled": a target's handlers first,
    /// then what the target does by default. When every handler is to see
    /// it, the whole chain does.
    public func sendThroughChain(_ reference: EventReference, toAllHandlers: Bool = false) -> EventHandlingResult {
        var outcome = EventHandlingResult.notHandled
        var current: EventDispatchTarget? = self
        var visited: [EventDispatchTarget] = []
        while let target = current, !visited.contains(where: { $0 === target }) {
            visited.append(target)
            for step in 0 ..< 2 {
                let result = step == 0 ? target.send(reference, toAllHandlers: toAllHandlers)
                    : Self.defaultResponse?(target, reference) ?? .notHandled
                if case .notHandled = result { continue }
                if !toAllHandlers { return result }
                outcome = Self.merge(outcome, result)
            }
            current = target === Self.nowhere ? nil : Self.successor?(target)
        }
        return outcome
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

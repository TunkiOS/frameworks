/// The handlers a control calls for its events: target and action pairs,
/// and action objects known by an identifier.
///
/// Targets are held weakly; a pair whose target has gone away is skipped.
/// A pair with no target is kept apart from one whose target went away, so
/// it can go up the responder chain.
public struct EventHandlerTable<Action: Hashable, Handler> {
    /// One target and action pair.
    public struct TargetEntry {
        /// Whether the pair was added with no target at all.
        public let hasNoTarget: Bool
        private weak var weakTarget: AnyObject?
        /// The target, while it lives; nil for a pair added with none.
        public var target: AnyObject? { weakTarget }
        /// The action sent to the target.
        public let action: Action
        /// The events the pair answers.
        public internal(set) var events: UInt
        /// When the pair was last added, counted with the action objects.
        let order: Int

        init(target: AnyObject?, action: Action, events: UInt, order: Int) {
            hasNoTarget = target == nil
            weakTarget = target
            self.action = action
            self.events = events
            self.order = order
        }

        /// Whether the pair names this target (nil matching a pair added with none).
        func matches(_ other: AnyObject?) -> Bool {
            other == nil ? hasNoTarget : (!hasNoTarget && weakTarget === other)
        }
    }

    /// One action object and the events it answers.
    public struct HandlerEntry {
        /// The identifier the action object goes by.
        public let identifier: String
        /// The action object.
        public let handler: Handler
        /// The events the action object answers.
        public internal(set) var events: UInt
        /// When the action object was last added, counted with the pairs.
        let order: Int
    }

    /// A pair or an action object.
    public enum Entry {
        /// A target and action pair.
        case target(TargetEntry)
        /// An action object.
        case handler(HandlerEntry)
    }

    /// The target and action pairs, in the order they were last added.
    public private(set) var targets: [TargetEntry] = []
    /// The action objects, in the order they were last added.
    public private(set) var handlers: [HandlerEntry] = []

    private var additions = 0

    /// Makes an empty table.
    public init() {}

    private mutating func nextOrder() -> Int {
        additions += 1
        return additions
    }

    /// The pairs and action objects together, in the order they were last added.
    /// QUIRK: pairs and action objects are enumerated in one order, that of their last additions; observed on
    /// Mac Catalyst 27.0 through enumerateEventHandlers:, pinned by SwiftOverlayGapTests.
    public var inOrder: [Entry] {
        var merged: [(Int, Entry)] = targets.map { ($0.order, .target($0)) }
        merged += handlers.map { ($0.order, .handler($0)) }
        return merged.sorted { $0.0 < $1.0 }.map(\.1)
    }

    /// Adds a pair for events. A pair already there keeps its events, gains these, and moves to the end.
    /// QUIRK: adding a target and action again merges the events into one entry that then comes after the others; observed on Mac Catalyst 27.0 through enumerateEventHandlers:, pinned by runControlTests.
    public mutating func add(target: AnyObject?, action: Action, events: UInt) {
        guard events != 0 else { return }
        var merged = events
        if let index = targets.firstIndex(where: { $0.matches(target) && $0.action == action }) {
            merged |= targets[index].events
            targets.remove(at: index)
        }
        targets.append(TargetEntry(target: target, action: action, events: merged, order: nextOrder()))
    }

    /// Takes events from the pairs that match: a nil target matches every target and a nil action every action. A pair left with no events goes, and so does every action object when both are nil.
    /// QUIRK: removing a nil target and a nil action also removes the action objects for those events; observed on Mac Catalyst 27.0, pinned by runControlTests.
    public mutating func remove(target: AnyObject?, action: Action?, events: UInt) {
        targets = targets.compactMap { entry in
            guard target == nil || entry.matches(target), action == nil || entry.action == action else { return entry }
            var kept = entry
            kept.events &= ~events
            return kept.events == 0 ? nil : kept
        }
        if target == nil && action == nil { removeHandlers(events: events) { _ in true } }
    }

    /// Adds an action object for events. One with the same identifier is replaced, its events merged in.
    /// QUIRK: an action object whose identifier is already in use replaces the earlier one and answers the events of both; observed on Mac Catalyst 27.0 through enumerateEventHandlers:, pinned by runControlTests.
    public mutating func add(handler: Handler, identifier: String, events: UInt) {
        guard events != 0 else { return }
        var merged = events
        if let index = handlers.firstIndex(where: { $0.identifier == identifier }) {
            merged |= handlers[index].events
            handlers.remove(at: index)
        }
        handlers.append(HandlerEntry(identifier: identifier, handler: handler, events: merged, order: nextOrder()))
    }

    /// Takes events from the action object with an identifier; it goes when it has none left.
    public mutating func removeHandler(identifier: String, events: UInt) {
        removeHandlers(events: events) { $0.identifier == identifier }
    }

    private mutating func removeHandlers(events: UInt, where matches: (HandlerEntry) -> Bool) {
        handlers = handlers.compactMap { entry in
            guard matches(entry) else { return entry }
            var kept = entry
            kept.events &= ~events
            return kept.events == 0 ? nil : kept
        }
    }

    /// Every event that has a handler.
    public var allEvents: UInt {
        targets.reduce(0) { $0 | $1.events } | handlers.reduce(0) { $0 | $1.events }
    }

    /// The actions of a target (nil for pairs added with none) whose events include all of the given ones; nil when there are none.
    /// QUIRK: a pair is listed when its events contain every requested event, and an empty request lists every pair of the target; observed on Mac Catalyst 27.0 through actionsForTarget:forControlEvent:, pinned by runControlTests.
    public func actions(for target: AnyObject?, events: UInt) -> [Action]? {
        let found = targets.filter { $0.matches(target) && $0.events & events == events }.map(\.action)
        return found.isEmpty ? nil : found
    }

    /// The pairs and action objects that answer any of the events, pairs first, each in its order.
    public func entries(for events: UInt) -> (targets: [TargetEntry], handlers: [HandlerEntry]) {
        (targets.filter { $0.events & events != 0 }, handlers.filter { $0.events & events != 0 })
    }
}

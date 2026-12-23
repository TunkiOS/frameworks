/// Goes through entries of the registry one at a time.
public class EntryIterator {
    public var className: String { "IOUserIterator" }
    fileprivate var pending: ArraySlice<RegistryEntry>
    fileprivate init(_ entries: [RegistryEntry]) { pending = entries[...] }

    public func next() -> RegistryEntry? { pending.popFirst() }
    public func reset() {}
    public var isValid: Bool { true }
}

/// The services that were found for a matching dictionary.
public final class ServiceIterator: EntryIterator {
    private let all: [RegistryEntry]
    public init(services: [RegistryEntry]) {
        all = services
        super.init(services)
    }
    public override func reset() { pending = all[...] }
}

/// A walk of the registry, which can go into an entry on the way and come back.
public final class RegistryIterator: EntryIterator {
    private struct Level { var start: RegistryEntry, pending: ArraySlice<RegistryEntry>, current: RegistryEntry? }
    private let registry: Registry, plane: String, walk: RegistryWalk
    private var start: RegistryEntry, current: RegistryEntry?, outer: [Level] = [], generation: Int

    public init(registry: Registry, start: RegistryEntry, plane: String, walk: RegistryWalk) {
        (self.registry, self.start, self.plane, self.walk, generation) = (registry, start, plane, walk, registry.generation)
        super.init(registry.entries(from: start, plane: plane, walk: walk))
    }

    /// A registry that has changed makes the walk void until it starts over.
    public override var isValid: Bool { generation == registry.generation }

    public override func next() -> RegistryEntry? {
        guard isValid else { return nil }
        current = super.next()
        return current
    }

    public override func reset() {
        if let first = outer.first { start = first.start }
        outer = []
        current = nil
        generation = registry.generation
        pending = registry.entries(from: start, plane: plane, walk: walk)[...]
    }

    /// Goes on with what is below the entry that came last, or below the start if none has.
    public func enter() {
        outer.append(Level(start: start, pending: pending, current: current))
        start = current ?? start
        current = nil
        pending = registry.entries(from: start, plane: plane, walk: walk)[...]
    }

    /// Returns to where the walk was before it went into an entry. False if it hadn't.
    public func exit() -> Bool {
        guard let level = outer.popLast() else { return false }
        (start, pending, current) = (level.start, level.pending, level.current)
        return true
    }
}

/// What a program can ask to be told about services.
public enum ServiceEvent: String, Sendable {
    case published = "IOServicePublish", firstPublished = "IOServiceFirstPublish"
    case matched = "IOServiceMatched", firstMatched = "IOServiceFirstMatch"
    case terminated = "IOServiceTerminate", willTerminate = "IOServiceWillTerminate"

    public var isTermination: Bool { self == .terminated || self == .willTerminate }
}

/// Services that come or go, as a program is told of them.
///
/// It says something once, when there is a service to fetch, and again only after all of them have been fetched.
public final class ServiceNotification: EntryIterator {
    public override var className: String { "IOServiceUserNotification" }
    public let event: ServiceEvent
    private let query: [String: RegistryValue]
    private let tell: () -> Void
    private var isArmed = false

    public init(registry: Registry, event: ServiceEvent, query: [String: RegistryValue], tell: @escaping () -> Void) {
        (self.event, self.query, self.tell) = (event, query, tell)
        super.init(event.isTermination ? [] : registry.services(matching: query))
    }

    public override func next() -> RegistryEntry? {
        let entry = super.next()
        if entry == nil { isArmed = true }
        return entry
    }

    /// Takes note of a service that has come, or that is about to go.
    public func note(_ entry: RegistryEntry, terminated: Bool, in registry: Registry) {
        guard terminated == event.isTermination, registry.matches(entry, query) else { return }
        pending.append(entry)
        guard isArmed else { return }
        isArmed = false
        tell()
    }
}

import Foundation

/// The Apple event handling state of a server application: how much it may
/// interact with the user, which Apple event is being handled, and which
/// events were suspended to be resumed later.
///
/// `Event` is the host's own value for an Apple event (a descriptor);
/// `Identity` tells two values of the same Apple event apart from others,
/// since a suspended event is resumed through a copy.
public final class AppleEventSession<Event, Identity: Hashable>: @unchecked Sendable {

    /// kAEInteractWithAll, the widest interaction level.
    public static var widestLevel: Int8 { 2 }

    private let lock = NSRecursiveLock()
    // The current event of each handling level, the outermost first: the
    // first is the one outside any handler.
    private var levels: [(identity: Identity, event: Event)?] = [nil]
    private var suspended: Set<Identity> = []
    private var level: Int8 = 2

    public init() {}

    // QUIRK: the level starts at kAEInteractWithAll, not the documented
    // kAEInteractWithLocal; observed with AEGetInteractionAllowed on macOS
    // 27.0.1, pinned by interactionLevel in AppleEventSessionTests.
    /// The user interaction level.
    public var interactionLevel: Int8 {
        lock.lock()
        defer { lock.unlock() }
        return level
    }

    /// Sets the level; false for one above kAEInteractWithAll.
    ///
    /// QUIRK: negative levels are accepted; observed with
    /// AESetInteractionAllowed(-1) on macOS 27.0.1, pinned by interactionLevel.
    public func setInteractionLevel(_ newLevel: Int8) -> Bool {
        guard newLevel <= Self.widestLevel else { return false }
        lock.lock()
        defer { lock.unlock() }
        level = newLevel
        return true
    }

    /// The Apple event being handled, or nil.
    public var current: Event? {
        lock.lock()
        defer { lock.unlock() }
        return levels.last??.event
    }

    /// Calls a handler with an event current, and says whether the event
    /// was suspended while it ran.
    public func handle<Result>(_ event: Event, identity: Identity, _ body: () -> Result) -> (result: Result, suspended: Bool) {
        lock.lock()
        levels.append((identity, event))
        lock.unlock()
        let result = body()
        lock.lock()
        defer { lock.unlock() }
        levels.removeLast()
        return (result, suspended.contains(identity))
    }

    /// Suspends the current event, if it is the one given: it stops being
    /// current, and waits to be resumed. Another event is left alone.
    public func suspend(_ identity: Identity) {
        lock.lock()
        defer { lock.unlock() }
        guard let entry = levels[levels.count - 1], entry.identity == identity else { return }
        suspended.insert(identity)
        levels[levels.count - 1] = nil
    }

    /// Makes an event current in place of the one suspended.
    public func setCurrent(_ event: Event, identity: Identity) {
        lock.lock()
        defer { lock.unlock() }
        levels[levels.count - 1] = (identity, event)
    }

    /// Ends the suspension of an event; false if it was not suspended. An
    /// event made current with `setCurrent` stops being current.
    public func resume(_ identity: Identity) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        guard suspended.remove(identity) != nil else { return false }
        if levels[levels.count - 1]?.identity == identity { levels[levels.count - 1] = nil }
        return true
    }

    /// Whether an event is suspended.
    public func isSuspended(_ identity: Identity) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        return suspended.contains(identity)
    }
}

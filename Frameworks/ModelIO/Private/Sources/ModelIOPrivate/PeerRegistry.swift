import Synchronization

/// Gives each engine object one object that stands for it, for as long as that object lives, so a program that asks for
/// a material twice gets the same one.
public final class PeerRegistry<Peer: AnyObject>: @unchecked Sendable {
    private struct Entry {
        weak var peer: Peer?
    }

    private let lock = Mutex(())
    private var entries: [ObjectIdentifier: Entry] = [:]
    private var limit = 256

    /// An empty registry.
    public init() {}

    /// The live peer of `engine`, or nil. `holds` tells whether a peer still stands for it: an engine object can be made
    /// where another one was.
    public func peer<Engine: AnyObject>(of engine: Engine, holds: (Peer) -> Bool) -> Peer? {
        let found = lock.withLock { _ in entries[ObjectIdentifier(engine)]?.peer }
        return found.flatMap { holds($0) ? $0 : nil }
    }

    /// Makes `peer` the one that stands for `engine`.
    public func register<Engine: AnyObject>(_ peer: Peer, for engine: Engine) {
        lock.withLock { _ in
            if entries.count >= limit {
                entries = entries.filter { $0.value.peer != nil }
                limit = max(256, entries.count * 2)
            }
            entries[ObjectIdentifier(engine)] = Entry(peer: peer)
        }
    }
}

import class Foundation.NSLock

/// The contexts of this process, found by their ids. Ids are 32-bit
/// numbers of no order. A context is held weakly; invalidating one leaves
/// it listed.
public final class ContextRegistry: @unchecked Sendable {
    private final class Entry { weak var object: AnyObject?; init(_ object: AnyObject) { self.object = object } }

    /// The registry of the process.
    public static let shared = ContextRegistry()
    private let lock = NSLock()
    private var entries: [UInt32: Entry] = [:]

    /// Makes an empty registry.
    public init() {}

    /// Records an object under a new id and returns it.
    public func register(_ object: AnyObject) -> UInt32 {
        lock.withLock {
            var id = UInt32.random(in: 1...UInt32.max)
            while entries[id] != nil { id = UInt32.random(in: 1...UInt32.max) }
            entries[id] = Entry(object)
            return id
        }
    }

    /// Forgets an id.
    public func remove(_ id: UInt32) { lock.withLock { entries[id] = nil } }

    /// The live object with an id.
    public func object(_ id: UInt32) -> AnyObject? { lock.withLock { entries[id]?.object } }

    /// Every live object.
    public func all() -> [AnyObject] { lock.withLock { entries.values.compactMap { $0.object } } }
}

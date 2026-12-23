import Foundation

/// A value that only rises, which threads and blocks wait for.
public final class Signal: @unchecked Sendable {
    private let condition = NSCondition()
    private var reached: UInt64 = 0
    private var waiting: [(value: UInt64, block: @Sendable (UInt64) -> Void)] = []

    /// A signal at zero.
    public init() {}

    /// The highest value it was given.
    public var value: UInt64 { condition.withLock { reached } }

    /// Raises the value, and calls the blocks that waited for it, those for lower values first. A lower value changes nothing.
    public func raise(to value: UInt64) {
        let due = condition.withLock { () -> [(value: UInt64, block: @Sendable (UInt64) -> Void)] in
            guard value > reached else { return [] }
            reached = value
            condition.broadcast()
            defer { waiting.removeAll { $0.value <= value } }
            return waiting.filter { $0.value <= value }
        }
        for entry in due.enumerated().sorted(by: { ($0.element.value, $0.offset) < ($1.element.value, $1.offset) }) { entry.element.block(value) }
    }

    /// Calls a block with the value once it is at least this one: at once, if it is already.
    public func notify(at value: UInt64, _ block: @escaping @Sendable (UInt64) -> Void) {
        let now = condition.withLock { () -> UInt64? in
            if reached >= value { return reached }
            waiting.append((value, block))
            return nil
        }
        if let now { block(now) }
    }

    /// Waits until the value is at least this one, and returns whether it is before the time is up.
    public func wait(for value: UInt64, milliseconds: UInt64) -> Bool {
        // More than some years is forever.
        let limit = Date(timeIntervalSinceNow: min(Double(milliseconds) / 1000, 1e9))
        return condition.withLock {
            while reached < value { guard condition.wait(until: limit) else { return reached >= value } }
            return true
        }
    }
}

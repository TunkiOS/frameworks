import Foundation

/// Runs blocks once, when it is canceled.
public final class Cancelation: @unchecked Sendable {
    private let lock = NSLock()
    private var blocks: [() -> Void] = [], done = false

    public init() {}

    public var isCanceled: Bool { lock.withLock { done } }

    /// Runs the block at once if it already is canceled.
    public func add(_ block: @escaping () -> Void) {
        let isLate = lock.withLock {
            if !done { blocks.append(block) }
            return done
        }
        if isLate { block() }
    }
    public func cancel() {
        let blocks = lock.withLock {
            defer { self.blocks = [] }
            done = true
            return self.blocks
        }
        blocks.forEach { $0() }
    }
}

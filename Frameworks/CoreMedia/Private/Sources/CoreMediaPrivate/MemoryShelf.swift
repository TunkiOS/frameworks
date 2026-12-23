import Foundation

/// Memory that is kept for a while after it was given back, so that the next one who needs as much gets it at once.
public final class MediaMemoryShelf: @unchecked Sendable {
    private struct Block {
        var start: UnsafeMutableRawPointer
        var size: Int
        var date: TimeInterval
    }

    // The size of a block is in front of it, which leaves the block aligned as malloc aligns.
    private static let headSize = 16

    private let lock = NSLock()
    private let period: TimeInterval
    private let now: @Sendable () -> TimeInterval
    private var blocks: [Block] = []
    private var isOpen = true

    /// Keeps memory for a number of seconds.
    public init(period: TimeInterval, now: @escaping @Sendable () -> TimeInterval = { ProcessInfo.processInfo.systemUptime }) {
        (self.period, self.now) = (period, now)
    }

    deinit { for block in blocks { free(block.start) } }

    public var freeCount: Int { lock.withLock { blocks.count } }

    /// Memory of at least a size. A block that was much greater isn't wasted on it.
    public func allocate(_ size: Int) -> UnsafeMutableRawPointer? {
        guard size >= 0, size <= Int.max - Self.headSize else { return nil }
        let kept = lock.withLock { () -> UnsafeMutableRawPointer? in
            removeAged()
            guard let index = blocks.lastIndex(where: { $0.size >= size && $0.size / 2 <= size }) else { return nil }
            return blocks.remove(at: index).start
        }
        if let kept { return kept + Self.headSize }
        guard let start = malloc(size + Self.headSize) else { return nil }
        start.storeBytes(of: size, as: Int.self)
        return start + Self.headSize
    }

    public func size(of memory: UnsafeMutableRawPointer) -> Int { (memory - Self.headSize).load(as: Int.self) }

    public func giveBack(_ memory: UnsafeMutableRawPointer) {
        let start = memory - Self.headSize, size = size(of: memory)
        lock.withLock {
            guard isOpen else { return free(start) }
            removeAged()
            blocks.append(Block(start: start, size: size, date: now()))
        }
    }

    /// The caller has the lock.
    private func removeAged() {
        let date = now()
        for block in blocks where date - block.date > period { free(block.start) }
        blocks.removeAll { date - $0.date > period }
    }

    public func removeAll() {
        lock.withLock {
            for block in blocks { free(block.start) }
            blocks = []
        }
    }

    /// Keeps nothing from now on. Memory can still be had.
    public func close() {
        removeAll()
        lock.withLock { isOpen = false }
    }
}

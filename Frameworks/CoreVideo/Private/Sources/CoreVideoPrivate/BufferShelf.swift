/// The memory that a pool keeps for the next pictures.
public struct BufferShelf<Memory> {
    /// So many are kept, even if they aren't used for a long time.
    public var minimumCount: Int
    /// How long others are kept, in seconds. They are kept for good if it is 0.
    public var maximumAge: Double
    /// How many are in use.
    public private(set) var inUse = 0
    private var free: [(memory: Memory, since: Double)] = []

    /// How long one is kept if the pool doesn't say it.
    public static var standardAge: Double { 1 }

    public init(minimumCount: Int = 0, maximumAge: Double = Self.standardAge) {
        (self.minimumCount, self.maximumAge) = (minimumCount, maximumAge)
    }

    public var freeCount: Int { free.count }

    /// Counts one more in use, unless as many as the threshold are.
    public mutating func count(threshold: Int?) -> Bool {
        if let threshold, inUse >= threshold { return false }
        inUse += 1
        return true
    }

    /// The memory that was used last, or nil if there is none left that will do.
    public mutating func memory(where isReady: (Memory) -> Bool) -> Memory? {
        free.lastIndex { isReady($0.memory) }.map { free.remove(at: $0).memory }
    }

    /// One is no longer in use, or got no memory at all.
    public mutating func giveBack(_ memory: Memory?, now: Double) {
        inUse -= 1
        if let memory { free.append((memory, now)) }
        removeAged(now: now)
    }

    /// Forgets those that weren't used for too long, the oldest first.
    public mutating func removeAged(now: Double) {
        guard maximumAge > 0 else { return }
        let spare = inUse + free.count - minimumCount
        guard spare > 0 else { return }
        let aged = free.prefix(spare).prefix { now - $0.since >= maximumAge }.count
        free.removeFirst(aged)
    }

    public mutating func removeAll() { free = [] }
}

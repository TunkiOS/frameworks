/// Counts the users of data that is freed when the last one is done.
@frozen public struct UseCount: Sendable {
    public private(set) var count = 1

    public init() {}

    public var isInUse: Bool { count > 0 }

    public mutating func increment() { count += 1 }

    /// Counts one user less, and says whether it was the last.
    public mutating func decrement() -> Bool {
        guard count > 0 else { return false }
        count -= 1
        return count == 0
    }
}

import Foundation

/// A queue of a fixed size, which one thread may fill while another empties it.
public final class MediaRing<Element>: @unchecked Sendable {
    public let capacity: Int
    private let lock = NSLock()
    private var elements: [Element?]
    private var first = 0
    private var filled = 0

    public init(capacity: Int) {
        self.capacity = capacity
        elements = Array(repeating: nil, count: capacity)
    }

    public var count: Int { lock.withLock { filled } }
    public var head: Element? { lock.withLock { filled == 0 ? nil : elements[first] } }

    /// Adds one at the end, unless the queue is full.
    public func enqueue(_ element: Element) -> Bool {
        lock.withLock {
            guard filled < capacity else { return false }
            elements[(first + filled) % capacity] = element
            filled += 1
            return true
        }
    }

    public func dequeue() -> Element? {
        lock.withLock {
            guard filled > 0 else { return nil }
            defer {
                elements[first] = nil
                (first, filled) = ((first + 1) % capacity, filled - 1)
            }
            return elements[first]
        }
    }

    public func removeAll() {
        lock.withLock {
            elements = Array(repeating: nil, count: capacity)
            (first, filled) = (0, 0)
        }
    }
}

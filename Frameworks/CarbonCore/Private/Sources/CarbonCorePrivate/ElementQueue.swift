// OSUtils.h's queues: elements that a program keeps, each of which starts with
// the address of the next, and a header with the first and the last one.

/// A queue at the address of its header, whose fields are packed as a Mac's are.
public struct ElementQueue {

    /// What Dequeue gives for an element that isn't in the queue.
    public static let notFound: Int16 = -1

    private static let headOffset = 2
    private static var tailOffset: Int { headOffset + MemoryLayout<UnsafeMutableRawPointer?>.size }

    private let header: UnsafeMutableRawPointer

    public init(header: UnsafeMutableRawPointer) { self.header = header }

    private func link(at place: UnsafeMutableRawPointer) -> UnsafeMutableRawPointer? {
        place.loadUnaligned(as: UnsafeMutableRawPointer?.self)
    }

    private func setLink(at place: UnsafeMutableRawPointer, _ element: UnsafeMutableRawPointer?) {
        withUnsafeBytes(of: element) { place.copyMemory(from: $0.baseAddress!, byteCount: $0.count) }
    }

    private var head: UnsafeMutableRawPointer { header + Self.headOffset }
    private var tail: UnsafeMutableRawPointer { header + Self.tailOffset }

    /// Puts an element at the end.
    public func add(_ element: UnsafeMutableRawPointer) {
        setLink(at: element, nil)
        if let last = link(at: tail), link(at: head) != nil {
            setLink(at: last, element)
        } else {
            setLink(at: head, element)
        }
        setLink(at: tail, element)
    }

    /// Takes an element out, wherever it is.
    public func remove(_ element: UnsafeMutableRawPointer) -> Int16 {
        var place = head, before: UnsafeMutableRawPointer?
        while let current = link(at: place) {
            if current == element {
                setLink(at: place, link(at: element))
                if link(at: tail) == element { setLink(at: tail, before) }
                return 0
            }
            before = current
            place = current
        }
        return Self.notFound
    }
}

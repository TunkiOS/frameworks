/// Bytes that come in at one end and leave at the other.
public struct ByteQueue: Sendable {
    private var storage: [UInt8] = []
    private var start = 0

    public init() {}

    public var count: Int { storage.count - start }
    public var isEmpty: Bool { count == 0 }

    public mutating func append(_ bytes: some Sequence<UInt8>) { storage.append(contentsOf: bytes) }

    /// The first of the bytes, which stay.
    public func peek(_ length: Int) -> ArraySlice<UInt8> { storage[start..<(start + min(max(length, 0), count))] }

    public mutating func drop(_ length: Int) {
        start += min(max(length, 0), count)
        // What is gone is only moved over when it is most of the storage, so that each byte is moved about once.
        if start == storage.count {
            storage.removeAll(keepingCapacity: storage.count < 1 << 16)
            start = 0
        } else if start > 1 << 16, start > storage.count / 2 {
            storage.removeFirst(start)
            start = 0
        }
    }

    public mutating func take(_ length: Int) -> [UInt8] {
        let bytes = Array(peek(length))
        drop(bytes.count)
        return bytes
    }

    public mutating func takeAll() -> [UInt8] { take(count) }
}

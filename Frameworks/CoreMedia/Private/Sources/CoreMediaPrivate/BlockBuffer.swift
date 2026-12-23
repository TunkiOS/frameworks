import Foundation

/// The code a function of Core Media fails with.
public struct MediaError: Error, Equatable, Sendable {
    public var code: Int32
    public init(_ code: Int32) { self.code = code }
}

extension MediaError {
    public static let blockAllocationFailed = MediaError(-12701), badBlockSource = MediaError(-12702), badOffset = MediaError(-12703)
    public static let badLength = MediaError(-12704), badPointer = MediaError(-12705), emptyBuffer = MediaError(-12706)
    public static let unallocatedBlock = MediaError(-12707)
}

/// Memory that is allocated when it is first needed, or that a program had already. It is freed with the last buffer that uses it.
public final class MediaMemory: @unchecked Sendable {
    public typealias Allocate = (_ size: Int) -> UnsafeMutableRawPointer?
    public typealias Free = (_ memory: UnsafeMutableRawPointer, _ size: Int) -> Void

    public let size: Int
    private let lock = NSLock()
    private var start: UnsafeMutableRawPointer?
    private let allocate: Allocate?
    private let free: Free?

    public init(start: UnsafeMutableRawPointer?, size: Int, allocate: Allocate?, free: Free?) {
        (self.start, self.size, self.allocate, self.free) = (start, size, allocate, free)
    }

    deinit {
        if let start { free?(start, size) }
    }

    /// The memory, or nil as long as there is none.
    public var pointer: UnsafeMutableRawPointer? { lock.withLock { start } }

    public func assure() throws(MediaError) {
        let isThere = lock.withLock {
            if start == nil { start = allocate?(size) }
            return start != nil
        }
        if !isThere { throw .blockAllocationFailed }
    }
}

/// Bytes in one or more pieces of memory, which are its own or those of other buffers.
///
/// The buffer has no lock of its own. As with Apple's, a program must not add to one while another thread uses it.
public final class MediaBlockBuffer: @unchecked Sendable {
    private enum Source {
        case memory(MediaMemory)
        case buffer(MediaBlockBuffer)
    }

    private struct Piece {
        var source: Source
        var offset: Int
        var length: Int
    }

    private var pieces: [Piece] = []
    public private(set) var length = 0

    public init() {}

    public var isEmpty: Bool { length == 0 }

    private func append(_ piece: Piece) {
        pieces.append(piece)
        length += piece.length
    }

    /// Adds a part of some memory.
    public func append(_ memory: MediaMemory, offset: Int, length: Int) throws(MediaError) {
        try Self.checkRange(offset: offset, length: length, of: memory.size)
        append(Piece(source: .memory(memory), offset: offset, length: length))
    }

    /// Whether a range is a part of a block. Neither may be empty.
    public static func checkRange(offset: Int, length: Int, of size: Int) throws(MediaError) {
        guard size > 0 else { throw .badLength }
        guard offset >= 0, offset <= size else { throw .badOffset }
        guard length > 0, length <= size - offset else { throw .badLength }
    }

    /// Adds a part of another buffer, all that follows if the length is 0.
    public func append(_ buffer: MediaBlockBuffer, offset: Int, length: Int, mayBeEmpty: Bool) throws(MediaError) {
        if buffer.isEmpty {
            guard mayBeEmpty else { throw .emptyBuffer }
            guard length > 0 else { throw .badLength }
            append(Piece(source: .buffer(buffer), offset: offset, length: length))
        } else {
            append(Piece(source: .buffer(buffer), offset: offset, length: try buffer.checkedLength(from: offset, length: length)))
        }
    }

    /// The length of a range in which 0 stands for all that follows.
    public func checkedLength(from offset: Int, length: Int) throws(MediaError) -> Int {
        guard offset >= 0, offset < self.length else { throw .badOffset }
        guard length >= 0, length <= self.length - offset else { throw .badLength }
        return length == 0 ? self.length - offset : length
    }

    /// Allocates all memory that isn't there yet.
    public func assure() throws(MediaError) {
        if isEmpty { throw .emptyBuffer }
        for piece in pieces {
            switch piece.source {
            case .memory(let memory): try memory.assure()
            case .buffer(let buffer): if buffer !== self { try buffer.assure() }
            }
        }
    }

    /// Where the byte at an offset is, and how many follow it in the same memory.
    public func contiguousBytes(at offset: Int) throws(MediaError) -> UnsafeMutableRawBufferPointer {
        guard offset >= 0, offset < length else { throw .badOffset }
        var rest = offset
        for piece in pieces {
            guard rest >= piece.length else {
                let available = piece.length - rest
                switch piece.source {
                case .memory(let memory):
                    guard let pointer = memory.pointer else { throw .unallocatedBlock }
                    return UnsafeMutableRawBufferPointer(start: pointer + piece.offset + rest, count: available)
                case .buffer(let buffer):
                    let bytes = try buffer.contiguousBytes(at: piece.offset + rest)
                    return UnsafeMutableRawBufferPointer(start: bytes.baseAddress, count: min(bytes.count, available))
                }
            }
            rest -= piece.length
        }
        throw .badOffset
    }

    /// Whether a range is in one piece of memory. A length of 0 is for all that follows.
    public func isContiguous(offset: Int, length: Int) -> Bool {
        guard let length = try? checkedLength(from: offset, length: length), let bytes = try? contiguousBytes(at: offset) else { return false }
        return bytes.count >= length
    }

    /// Goes through the bytes of a range that was checked, one piece of memory after the other.
    private func forEachPiece(offset: Int, length: Int, _ body: (UnsafeMutableRawBufferPointer, _ done: Int) -> Void) throws(MediaError) {
        var done = 0
        while done < length {
            let bytes = try contiguousBytes(at: offset + done), count = min(bytes.count, length - done)
            body(UnsafeMutableRawBufferPointer(rebasing: bytes[..<count]), done)
            done += count
        }
    }

    /// Checks a range that a program names in full.
    private func checkFullRange(offset: Int, length: Int) throws(MediaError) {
        guard length > 0 else { throw .badLength }
        _ = try checkedLength(from: offset, length: length)
    }

    public func copyBytes(offset: Int, length: Int, to destination: UnsafeMutableRawPointer) throws(MediaError) {
        try checkFullRange(offset: offset, length: length)
        try forEachPiece(offset: offset, length: length) { bytes, done in
            (destination + done).copyMemory(from: bytes.baseAddress!, byteCount: bytes.count)
        }
    }

    /// The bytes of a range where they are, or a copy if they are in more than one piece.
    public func accessBytes(offset: Int, length: Int, temporary: UnsafeMutableRawPointer) throws(MediaError) -> UnsafeMutableRawPointer {
        try checkFullRange(offset: offset, length: length)
        let bytes = try contiguousBytes(at: offset)
        if bytes.count >= length { return bytes.baseAddress! }
        // QUIRK: memory that is missing further on counts as a wrong length. Observed on macOS 27.0; accessingUnallocated pins it.
        do { try copyBytes(offset: offset, length: length, to: temporary) } catch { throw .badLength }
        return temporary
    }

    public func replaceBytes(offset: Int, length: Int, with source: UnsafeRawPointer) throws(MediaError) {
        try checkFullRange(offset: offset, length: length)
        try assure()
        try forEachPiece(offset: offset, length: length) { bytes, done in
            bytes.baseAddress!.copyMemory(from: source + done, byteCount: bytes.count)
        }
    }

    /// Sets all bytes of a range to one value. A length of 0 is for all that follows.
    public func fill(offset: Int, length: Int, with byte: UInt8) throws(MediaError) {
        if isEmpty { throw .emptyBuffer }
        let length = try checkedLength(from: offset, length: length)
        try assure()
        try forEachPiece(offset: offset, length: length) { bytes, _ in _ = bytes.initializeMemory(as: UInt8.self, repeating: byte) }
    }

    /// A buffer with a range's bytes in one piece, which are those of this one if they are so already and needn't be copied.
    public func contiguousBuffer(offset: Int, length: Int, alwaysCopies: Bool, makeMemory: (_ size: Int) -> MediaMemory) throws(MediaError)
        -> MediaBlockBuffer {
        if isEmpty { throw .emptyBuffer }
        let length = try checkedLength(from: offset, length: length), result = MediaBlockBuffer()
        _ = try contiguousBytes(at: offset)
        if !alwaysCopies, isContiguous(offset: offset, length: length) {
            try result.append(self, offset: offset, length: length, mayBeEmpty: false)
            return result
        }
        let memory = makeMemory(length)
        try memory.assure()
        try copyBytes(offset: offset, length: length, to: memory.pointer!)
        try result.append(memory, offset: 0, length: length)
        return result
    }
}

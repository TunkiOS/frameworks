// NSFileHandle's Swift API: the methods that throw, over the Objective-C ones
// that report an NSError, whose results are nil at the end of the file; and
// the file's bytes as an asynchronous sequence.

import Darwin
import Dispatch

@available(macOS 10.15.4, iOS 13.4, tvOS 13.4, watchOS 6.2, *)
extension FileHandle {
    /// The data from the offset to the end of the file; nil when there is none.
    public func readToEnd() throws -> Data? {
        let data = try __readDataToEndOfFileAndReturnError()
        return data.isEmpty ? nil : data
    }

    /// Up to `count` bytes from the offset; nil at the end of the file.
    public func read(upToCount count: Int) throws -> Data? {
        let data = try __readDataUp(toLength: count)
        return data.isEmpty ? nil : data
    }

    /// The offset in the file.
    public func offset() throws -> UInt64 {
        var offset: UInt64 = 0
        try __getOffset(&offset)
        return offset
    }

    /// Moves the offset to the file's end, and gives it.
    @discardableResult
    public func seekToEnd() throws -> UInt64 {
        var offset: UInt64 = 0
        try __seek(toEndReturningOffset: &offset)
        return offset
    }

    /// Writes the data at the offset.
    ///
    /// QUIRK: a closed handle refuses empty data too, with an error that has
    /// none under it. Seen by calling it on macOS 27.0.1; pinned by
    /// Tests/FileHandle.swift.
    public func write<T: DataProtocol>(contentsOf data: T) throws {
        let data = Data(data)
        // Nothing to write tells nothing of the handle, but its offset does.
        let offsetError = data.isEmpty ? failure { _ = try offset() } : nil
        let writeError = failure { try __write(data, error: ()) }
        if [offsetError, writeError].contains(where: Self.isOfClosedHandle) {
            throw CocoaError(.fileWriteUnknown, userInfo: [NSDebugDescriptionErrorKey: "The file handle is closed."])
        }
        if let writeError { throw writeError }
    }

    /// The error of a call, made with errno at zero.
    private func failure(_ call: () throws -> Void) -> NSError? {
        errno = 0
        do { try call() } catch { return error as NSError }
        return nil
    }

    /// Whether an error is a closed handle's. Such a handle doesn't call the
    /// system, and reports the errno from before, a zero that no failed call
    /// leaves.
    private static func isOfClosedHandle(_ error: NSError?) -> Bool {
        (error?.userInfo[NSUnderlyingErrorKey] as? NSError)?.code == 0
    }
}

// MARK: - Bytes

@available(macOS 12.0, iOS 15.0, watchOS 8.0, tvOS 15.0, *)
extension FileHandle {
    /// A file's bytes from its offset on, as an asynchronous sequence. They
    /// are read as they are asked for, in larger pieces, so the file's offset
    /// is ahead of the last byte given.
    public struct AsyncBytes: AsyncSequence, Sendable {
        public typealias Element = UInt8
        public typealias AsyncIterator = Iterator

        let file: FileHandle

        /// An iterator over the bytes. It throws an error of
        /// NSPOSIXErrorDomain when they can't be read.
        @frozen
        public struct Iterator: AsyncIteratorProtocol, Sendable {
            public typealias Element = UInt8

            @usableFromInline
            internal var buffer: _AsyncBytesBuffer

            /// The next byte; nil at the end of the file.
            @inlinable @inline(__always)
            public mutating func next() async throws -> UInt8? {
                try await buffer.next()
            }
        }

        /// An iterator that goes on from the file's offset.
        public func makeAsyncIterator() -> Iterator {
            let file = file
            // Asked for once: a handle closed while it is read has none, and
            // raises an exception, but reading its descriptor throws EBADF.
            var descriptor: Int32?
            return Iterator(buffer: _AsyncBytesBuffer(chunks: _AsyncBytesChunks {
                try Task.checkCancellation()
                let source = descriptor ?? file.fileDescriptor
                descriptor = source
                let chunk = try await file.nextChunk(from: source)
                try Task.checkCancellation()
                return chunk
            }))
        }
    }

    /// The bytes from the offset to the end of the file.
    public var bytes: AsyncBytes {
        AsyncBytes(file: self)
    }

    /// What there is to read, up to a buffer's length; nil at the end of the
    /// file. A pipe's bytes are given as they come. The wait for them is on a
    /// dispatch queue's thread, not on one that tasks share.
    private func nextChunk(from descriptor: Int32) async throws -> Data? {
        // The null device has no descriptor.
        guard descriptor >= 0 else { return nil }
        return try await withCheckedThrowingContinuation { continuation in
            DispatchQueue.global().async {
                var chunk = Data(count: 16 * 1024)
                var count: Int, code: Int32
                repeat {
                    count = chunk.withUnsafeMutableBytes { Darwin.read(descriptor, $0.baseAddress, $0.count) }
                    code = errno
                } while count < 0 && code == EINTR
                // The file stays open for as long as it is read.
                withExtendedLifetime(self) {}
                guard count >= 0 else {
                    return continuation.resume(throwing: NSError(domain: NSPOSIXErrorDomain, code: Int(code)))
                }
                continuation.resume(returning: count == 0 ? nil : chunk.prefix(count))
            }
        }
    }
}

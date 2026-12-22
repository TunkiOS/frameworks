import Foundation
import MediaCore

/// The bytes of a file kept open, from an offset on.
///
/// A movie keeps reading the file it was opened from, even once another has taken its
/// name, which saving a movie to its own file does.
final class OpenFile: ByteSource {
    private let descriptor: Int32
    private let offset: Int64
    let count: Int64?

    init?(path: String, offset: Int64 = 0) {
        let descriptor = open(path, O_RDONLY | O_CLOEXEC)
        guard descriptor >= 0 else { return nil }
        var status = stat()
        guard fstat(descriptor, &status) == 0, status.st_mode & S_IFMT == S_IFREG, offset >= 0, offset <= Int64(status.st_size) else {
            close(descriptor)
            return nil
        }
        self.descriptor = descriptor
        self.offset = offset
        count = Int64(status.st_size) - offset
    }

    deinit { close(descriptor) }

    func read(into buffer: UnsafeMutableRawBufferPointer, at position: Int64) throws -> Int {
        guard buffer.count > 0 else { return 0 }
        while true {
            let count = pread(descriptor, buffer.baseAddress, buffer.count, off_t(offset + position))
            if count >= 0 { return count }
            guard errno == EINTR else { throw MovieError.unreadable }
        }
    }
}

/// The bytes of a movie in memory.
final class HeldBytes: ByteSource {
    let data: Data

    init(_ data: Data) { self.data = data }

    var count: Int64? { Int64(data.count) }

    func read(into buffer: UnsafeMutableRawBufferPointer, at position: Int64) throws -> Int {
        guard position >= 0, position < Int64(data.count) else { return 0 }
        let first = data.startIndex + Int(position)
        return data[first..<min(first + buffer.count, data.endIndex)].copyBytes(to: buffer)
    }
}

extension ByteSource {
    /// So many bytes from a position, or nil when there are fewer.
    func bytes(at position: Int64, count: Int) -> [UInt8]? {
        var bytes = [UInt8](repeating: 0, count: count)
        var filled = 0
        while filled < count {
            let read = bytes.withUnsafeMutableBytes { buffer in
                (try? self.read(into: UnsafeMutableRawBufferPointer(rebasing: buffer[filled...]), at: position + Int64(filled))) ?? 0
            }
            guard read > 0 else { return nil }
            filled += read
        }
        return bytes
    }
}

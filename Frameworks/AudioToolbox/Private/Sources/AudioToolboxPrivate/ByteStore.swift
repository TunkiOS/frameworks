#if canImport(Darwin)
import Darwin
#else
import Glibc
#endif

/// Where the bytes of a file are: on a disk, or behind the functions of a program.
public protocol ByteStore: AnyObject {
    var size: Int64 { get }
    var isWritable: Bool { get }
    /// As many of the bytes as there are.
    func read(_ offset: Int64, _ count: Int) throws -> [UInt8]
    func write(_ offset: Int64, _ bytes: [UInt8]) throws
    func resize(_ size: Int64) throws
}

/// A file of the system's.
public final class DiskStore: ByteStore {
    private let descriptor: Int32
    public let isWritable: Bool

    /// Opens what is there, or makes an empty file.
    public init(_ path: String, isWritable: Bool, isNew: Bool = false, erases: Bool = false) throws {
        self.isWritable = isWritable
        let flags = isNew ? O_RDWR | O_CREAT | (erases ? O_TRUNC : O_EXCL) : isWritable ? O_RDWR : O_RDONLY
        descriptor = open(path, flags | O_CLOEXEC, 0o666)
        // The system has these numbers for a file that is there already, and for one that isn't there or can't be opened.
        guard descriptor >= 0 else { throw isNew && errno == EEXIST ? AudioError(-48) : AudioError("wht?") }
    }
    deinit { close(descriptor) }

    public var size: Int64 { Int64(max(0, lseek(descriptor, 0, SEEK_END))) }
    public func read(_ offset: Int64, _ count: Int) throws -> [UInt8] {
        guard offset >= 0, count > 0 else { return [] }
        return try [UInt8](unsafeUninitializedCapacity: count) { buffer, filled in
            while filled < count {
                let got = pread(descriptor, buffer.baseAddress! + filled, count - filled, off_t(offset) + off_t(filled))
                guard got >= 0 else { throw AudioError("wht?") }
                if got == 0 { break }
                filled += got
            }
        }
    }
    public func write(_ offset: Int64, _ bytes: [UInt8]) throws {
        guard isWritable else { throw AudioError("prm?") }
        var done = 0
        while done < bytes.count {
            let got = bytes.withUnsafeBytes { pwrite(descriptor, $0.baseAddress! + done, bytes.count - done, off_t(offset) + off_t(done)) }
            guard got > 0 else { throw AudioError("wht?") }
            done += got
        }
    }
    public func resize(_ size: Int64) throws { guard ftruncate(descriptor, off_t(size)) == 0 else { throw AudioError("wht?") } }
}

/// Bytes in memory.
public final class MemoryStore: ByteStore {
    public private(set) var bytes: [UInt8]
    public let isWritable = true
    public init(_ bytes: [UInt8] = []) { self.bytes = bytes }
    public var size: Int64 { Int64(bytes.count) }
    public func read(_ offset: Int64, _ count: Int) -> [UInt8] {
        guard offset >= 0, offset < bytes.count, count > 0 else { return [] }
        return Array(bytes[Int(offset)..<min(bytes.count, Int(offset) + count)])
    }
    public func write(_ offset: Int64, _ new: [UInt8]) {
        if bytes.count < Int(offset) + new.count { bytes += [UInt8](repeating: 0, count: Int(offset) + new.count - bytes.count) }
        bytes.replaceSubrange(Int(offset)..<Int(offset) + new.count, with: new)
    }
    public func resize(_ size: Int64) { bytes = Array(bytes.prefix(Int(size))) + [UInt8](repeating: 0, count: max(0, Int(size) - bytes.count)) }
}

/// Numbers and codes in bytes, one after the other. What is past the end is zero.
struct ByteReader {
    let bytes: [UInt8]
    var at = 0
    init(_ bytes: [UInt8], at: Int = 0) { (self.bytes, self.at) = (bytes, at) }
    var left: Int { max(0, bytes.count - at) }

    mutating func number(_ count: Int, isLittle: Bool = false) -> UInt64 {
        defer { at += count }
        return (0..<count).reduce(UInt64(0)) { value, index in
            let place = at + (isLittle ? count - 1 - index : index)
            return value << 8 | UInt64(place >= 0 && place < bytes.count ? bytes[place] : 0)
        }
    }
    mutating func byte() -> Int { Int(number(1)) }
    mutating func big16() -> Int { Int(number(2)) }
    mutating func big32() -> UInt32 { UInt32(number(4)) }
    mutating func little16() -> Int { Int(number(2, isLittle: true)) }
    mutating func little32() -> UInt32 { UInt32(number(4, isLittle: true)) }
    mutating func code() -> String { String(decoding: take(4), as: UTF8.self) }
    mutating func take(_ count: Int) -> [UInt8] {
        let start = min(max(0, at), bytes.count), end = start + max(0, min(count, bytes.count - start))
        // A size that is wrong can be larger than anything there is.
        at = count > bytes.count ? max(at, bytes.count) : at + count
        return Array(bytes[start..<end])
    }
    /// The number of seven bits to a byte that Core Audio Format has for the sizes of packets.
    mutating func variable() -> Int? {
        var value = 0
        for _ in 0..<9 {
            guard left > 0 else { return nil }
            let next = byte()
            value = value << 7 | next & 0x7f
            if next & 0x80 == 0 { return value }
        }
        return nil
    }
}

func big(_ value: some BinaryInteger, _ count: Int) -> [UInt8] { (0..<count).map { UInt8(truncatingIfNeeded: value >> (8 * (count - 1 - $0))) } }
func little(_ value: some BinaryInteger, _ count: Int) -> [UInt8] { big(value, count).reversed() }
func variable(_ value: Int) -> [UInt8] {
    var out = [UInt8(value & 0x7f)], rest = value >> 7
    while rest > 0 {
        out.insert(UInt8(rest & 0x7f) | 0x80, at: 0)
        rest >>= 7
    }
    return out
}

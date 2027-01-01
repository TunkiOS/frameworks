import AEPrivate
#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

// An AEDesc is a type and a handle, packed so that the handle is 4 bytes in, whatever a pointer's size. The handle of a descriptor made
// here points to a Storage, and is nothing for a descriptor with no data of the type for no value. The functions
// take the structure by its address and read and write the two parts themselves.

/// What a descriptor's handle points to.
final class Storage {
    var value: Descriptor
    init(_ value: Descriptor) { self.value = value }
}

/// A lock for what the functions share between threads.
final class Lock: @unchecked Sendable {
    private var mutex = pthread_mutex_t()

    init() {
        var attributes = pthread_mutexattr_t()
        pthread_mutexattr_init(&attributes)
        pthread_mutexattr_settype(&attributes, Int32(PTHREAD_MUTEX_RECURSIVE))
        pthread_mutex_init(&mutex, &attributes)
    }

    func with<Result>(_ body: () throws -> Result) rethrows -> Result {
        pthread_mutex_lock(&mutex)
        defer { pthread_mutex_unlock(&mutex) }
        return try body()
    }
}

enum Desc {
    static let size = 4 + MemoryLayout<UnsafeRawPointer?>.size

    static func storage(_ pointer: UnsafeRawPointer) -> Storage? {
        pointer.loadUnaligned(fromByteOffset: 4, as: UnsafeRawPointer?.self).map { Unmanaged<Storage>.fromOpaque($0).takeUnretainedValue() }
    }

    /// The descriptor in a structure. The structure's type counts, since programs change it in place.
    static func read(_ pointer: UnsafeRawPointer?) -> Descriptor? {
        guard let pointer else { return nil }
        let type = pointer.loadUnaligned(as: UInt32.self)
        guard var value = storage(pointer)?.value else { return Descriptor(type: type, bytes: []) }
        value.type = type
        return value
    }

    /// Makes a structure hold no value, without letting go of what it held.
    static func clear(_ pointer: UnsafeMutableRawPointer?) {
        guard let pointer else { return }
        pointer.storeBytes(of: Code.null, as: UInt32.self)
        pointer.storeBytes(of: nil, toByteOffset: 4, as: UnsafeRawPointer?.self)
    }

    /// Makes a structure hold a descriptor of its own. What the structure held before is not let go of.
    static func write(_ value: Descriptor, to pointer: UnsafeMutableRawPointer?) {
        guard let pointer else { return }
        pointer.storeBytes(of: value.type, as: UInt32.self)
        var handle: UnsafeRawPointer?
        if value != .null { handle = UnsafeRawPointer(Unmanaged.passRetained(Storage(value)).toOpaque()) }
        pointer.storeBytes(of: handle, toByteOffset: 4, as: UnsafeRawPointer?.self)
    }

    /// Lets go of what a structure holds and makes it hold no value.
    static func dispose(_ pointer: UnsafeMutableRawPointer?) {
        guard let pointer else { return }
        if let handle = pointer.loadUnaligned(fromByteOffset: 4, as: UnsafeRawPointer?.self) {
            Unmanaged<Storage>.fromOpaque(handle).release()
        }
        clear(pointer)
    }

    /// Changes the descriptor a structure holds, where it is, so that copies of the structure see the change.
    static func change(_ pointer: UnsafeMutableRawPointer?, _ body: (inout Descriptor) throws(Failure) -> Void) -> Int16 {
        guard let pointer, var value = read(pointer) else { return Failure.parameter.rawValue }
        do {
            try body(&value)
        } catch {
            return error.rawValue
        }
        if let storage = storage(pointer) {
            storage.value = value
            pointer.storeBytes(of: value.type, as: UInt32.self)
        } else {
            write(value, to: pointer)
        }
        return 0
    }

    /// A structure of its own for a descriptor, for the time of a call into someone's function.
    static func withTemporary<Result>(_ value: Descriptor, _ body: (UnsafeMutableRawPointer) -> Result) -> (result: Result, value: Descriptor) {
        let pointer = UnsafeMutableRawPointer.allocate(byteCount: size, alignment: 4)
        defer { pointer.deallocate() }
        write(value, to: pointer)
        let result = body(pointer)
        let after = read(pointer) ?? .null
        dispose(pointer)
        return (result, after)
    }

    static func bytes(_ pointer: UnsafeRawPointer?, _ count: Int) -> [UInt8]? {
        guard count >= 0 else { return nil }
        guard count > 0 else { return [] }
        guard let pointer else { return nil }
        return Array(UnsafeRawBufferPointer(start: pointer, count: count))
    }

    /// Copies as much of some bytes as a place has room for.
    static func copy(_ bytes: [UInt8], to pointer: UnsafeMutableRawPointer?, limit: Int) {
        guard let pointer, limit > 0, !bytes.isEmpty else { return }
        bytes.withUnsafeBytes { pointer.copyMemory(from: $0.baseAddress!, byteCount: min(limit, bytes.count)) }
    }
}

/// Runs something that can fail, and answers the failure's number or zero.
func status(_ body: () throws(Failure) -> Void) -> Int16 {
    do {
        try body()
        return 0
    } catch {
        return error.rawValue
    }
}

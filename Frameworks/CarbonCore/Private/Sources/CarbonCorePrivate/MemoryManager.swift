// The Memory Manager's handles and pointers in the process's own memory: a
// handle is a master pointer, a cell that holds its block's address, so the
// block can move while the program keeps the handle. Mac OS X never purges
// or compacts: blocks move only when SetHandleSize grows one that isn't
// locked, and a purgeable handle keeps its block until EmptyHandle.

#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

/// The Memory Manager's result codes.
public enum MemoryStatus {
    public static let parameter: Int16 = -50
    public static let full: Int16 = -108
    public static let nilHandle: Int16 = -109
    public static let wrongZone: Int16 = -111
    public static let purged: Int16 = -112
    public static let locked: Int16 = -117
}

/// HGetState's bits.
public struct HandleState: OptionSet, Hashable, Sendable {
    public var rawValue: Int8
    public init(rawValue: Int8) { self.rawValue = rawValue }
    public static let locked = HandleState(rawValue: Int8(bitPattern: 0x80))
    public static let purgeable = HandleState(rawValue: 0x40)
    public static let resource = HandleState(rawValue: 0x20)
}

public final class MemoryManager {

    nonisolated(unsafe) public static let shared = MemoryManager()

    private struct Block {
        var size: Int
        var state: HandleState
    }

    /// Every live handle, by its master pointer's address.
    private var handles: [UInt: Block] = [:]
    /// The handle each block belongs to, for RecoverHandle.
    private var owners: [UInt: UInt] = [:]
    /// Every live pointer's size, by its address.
    private var pointers: [UInt: Int] = [:]

    /// MemError: the last call's result.
    public private(set) var lastError: Int16 = 0

    /// Called when DisposeHandle disposes of a resource's handle, so the
    /// Resource Manager forgets it.
    public var resourceDisposed: ((UInt) -> Void)?

    /// How many bytes the block at an address really has room for, when that is known: a locked block can grow
    /// that far, since it needn't move. Without it a locked block never grows.
    public var room: ((UInt) -> Int)?

    public init() {}

    private func fail(_ code: Int16) -> UInt {
        lastError = code
        return 0
    }

    private func master(_ handle: UInt) -> UnsafeMutablePointer<UInt>? {
        UnsafeMutablePointer(bitPattern: handle)
    }

    // MARK: Handles

    /// NewHandle, NewHandleClear and TempNewHandle: 0 and memFullErr when
    /// there is no room, or the size is negative.
    public func newHandle(_ size: Int, clear: Bool = false) -> UInt {
        guard size >= 0, let block = clear ? calloc(1, max(size, 1)) : malloc(max(size, 1)) else { return fail(MemoryStatus.full) }
        let cell = UnsafeMutablePointer<UInt>.allocate(capacity: 1)
        cell.pointee = UInt(bitPattern: block)
        let handle = UInt(bitPattern: cell)
        handles[handle] = Block(size: size, state: [])
        owners[UInt(bitPattern: block)] = handle
        lastError = 0
        return handle
    }

    /// NewEmptyHandle: a handle whose master pointer is nil.
    public func newEmptyHandle() -> UInt {
        let cell = UnsafeMutablePointer<UInt>.allocate(capacity: 1)
        cell.pointee = 0
        let handle = UInt(bitPattern: cell)
        handles[handle] = Block(size: 0, state: [])
        lastError = 0
        return handle
    }

    public func isHandle(_ handle: UInt) -> Bool { handles[handle] != nil }

    /// The block's address, 0 for an empty handle.
    public func block(of handle: UInt) -> UInt { handles[handle] == nil ? 0 : master(handle)!.pointee }

    /// DisposeHandle: a nil handle is noErr.
    public func disposeHandle(_ handle: UInt) {
        guard handle != 0 else { lastError = 0; return }
        guard let found = handles.removeValue(forKey: handle), let cell = master(handle) else { lastError = MemoryStatus.wrongZone; return }
        if found.state.contains(.resource) { resourceDisposed?(handle) }
        if cell.pointee != 0 {
            owners[cell.pointee] = nil
            free(UnsafeMutableRawPointer(bitPattern: cell.pointee))
        }
        cell.deallocate()
        lastError = 0
    }

    /// GetHandleSize: 0, with nilHandleErr, for an empty handle.
    public func size(of handle: UInt) -> Int {
        guard let found = handles[handle] else { lastError = MemoryStatus.nilHandle; return 0 }
        guard master(handle)!.pointee != 0 else { lastError = MemoryStatus.nilHandle; return 0 }
        lastError = 0
        return found.size
    }

    /// SetHandleSize: a locked block can shrink but not grow, since growing
    /// may move it; an empty handle has no block to size.
    @discardableResult
    public func setSize(of handle: UInt, to size: Int) -> Int16 {
        guard size >= 0 else { lastError = MemoryStatus.parameter; return lastError }
        guard var found = handles[handle], let cell = master(handle) else { lastError = MemoryStatus.nilHandle; return lastError }
        guard cell.pointee != 0 else { lastError = MemoryStatus.nilHandle; return lastError }
        if size > found.size && found.state.contains(.locked) && size > room?(cell.pointee) ?? 0 { lastError = MemoryStatus.full; return lastError }
        if size > found.size {
            guard let moved = realloc(UnsafeMutableRawPointer(bitPattern: cell.pointee), size) else {
                lastError = MemoryStatus.full
                return lastError
            }
            owners[cell.pointee] = nil
            cell.pointee = UInt(bitPattern: moved)
            owners[cell.pointee] = handle
        }
        found.size = size
        handles[handle] = found
        lastError = 0
        return 0
    }

    /// HGetState: memWZErr's state, 0, for something that isn't a handle.
    public func state(of handle: UInt) -> HandleState {
        guard let found = handles[handle] else { lastError = MemoryStatus.nilHandle; return [] }
        lastError = 0
        return found.state
    }

    public func setState(of handle: UInt, to state: HandleState) {
        guard handles[handle] != nil else { lastError = MemoryStatus.nilHandle; return }
        handles[handle]!.state = state
        lastError = 0
    }

    /// HLock, HUnlock, HPurge, HNoPurge, HSetRBit and HClrRBit. Blocks never
    /// move unasked here, so a handle another library made (QuickDraw's
    /// regions) is left as it is, without an error.
    public func change(_ handle: UInt, set: HandleState = [], clear: HandleState = []) {
        guard handle != 0 else { lastError = MemoryStatus.nilHandle; return }
        guard var found = handles[handle] else { lastError = 0; return }
        found.state.subtract(clear)
        found.state.formUnion(set)
        handles[handle] = found
        lastError = 0
    }

    /// EmptyHandle: frees the block and leaves the handle; memPurErr for a
    /// locked one.
    public func empty(_ handle: UInt) {
        guard let found = handles[handle], let cell = master(handle) else { lastError = MemoryStatus.nilHandle; return }
        guard !found.state.contains(.locked) else { lastError = MemoryStatus.purged; return }
        if cell.pointee != 0 {
            owners[cell.pointee] = nil
            free(UnsafeMutableRawPointer(bitPattern: cell.pointee))
            cell.pointee = 0
        }
        handles[handle]!.size = 0
        lastError = 0
    }

    /// ReallocateHandle: a new block of a size for a handle, its contents
    /// gone; memPurErr for a locked one.
    public func reallocate(_ handle: UInt, size: Int) {
        empty(handle)
        guard lastError == 0 else { return }
        guard size >= 0, let block = malloc(max(size, 1)) else { lastError = MemoryStatus.full; return }
        master(handle)!.pointee = UInt(bitPattern: block)
        owners[UInt(bitPattern: block)] = handle
        handles[handle]!.size = size
        lastError = 0
    }

    /// RecoverHandle: the handle whose block starts at an address.
    public func recover(_ block: UInt) -> UInt {
        guard let handle = owners[block] else { return fail(MemoryStatus.wrongZone) }
        lastError = 0
        return handle
    }

    /// The handle's bytes.
    public func bytes(of handle: UInt) -> [UInt8] {
        let count = size(of: handle)
        guard lastError == 0, let start = UnsafeRawPointer(bitPattern: block(of: handle)) else { return [] }
        return Array(UnsafeRawBufferPointer(start: start, count: count))
    }

    /// Makes the handle's contents these bytes, sizing it.
    @discardableResult
    public func setBytes(_ bytes: [UInt8], of handle: UInt) -> Int16 {
        guard let cell = master(handle), handles[handle] != nil else { lastError = MemoryStatus.nilHandle; return lastError }
        if cell.pointee == 0 { reallocate(handle, size: bytes.count) } else { setSize(of: handle, to: bytes.count) }
        guard lastError == 0 else { return lastError }
        bytes.withUnsafeBytes { source in
            if let base = source.baseAddress { UnsafeMutableRawPointer(bitPattern: cell.pointee)!.copyMemory(from: base, byteCount: source.count) }
        }
        return 0
    }

    /// PtrAndHand and HandAndHand: bytes added to the end of a handle.
    @discardableResult
    public func append(_ bytes: UnsafeRawBufferPointer, to handle: UInt) -> Int16 {
        let start = size(of: handle)
        guard lastError == 0 else { return lastError }
        guard setSize(of: handle, to: start + bytes.count) == 0 else { return lastError }
        if let base = bytes.baseAddress, bytes.count > 0 {
            UnsafeMutableRawPointer(bitPattern: block(of: handle))!.advanced(by: start).copyMemory(from: base, byteCount: bytes.count)
        }
        return 0
    }

    // MARK: Pointers

    /// NewPtr and NewPtrClear.
    public func newPointer(_ size: Int, clear: Bool = false) -> UInt {
        guard size >= 0, let block = clear ? calloc(1, max(size, 1)) : malloc(max(size, 1)) else { return fail(MemoryStatus.full) }
        let address = UInt(bitPattern: block)
        pointers[address] = size
        lastError = 0
        return address
    }

    /// Whether an address is a live pointer's.
    public func isPointer(_ pointer: UInt) -> Bool { pointers[pointer] != nil }

    public func disposePointer(_ pointer: UInt) {
        guard pointer != 0 else { lastError = 0; return }
        guard pointers.removeValue(forKey: pointer) != nil else { lastError = MemoryStatus.wrongZone; return }
        free(UnsafeMutableRawPointer(bitPattern: pointer))
        lastError = 0
    }

    public func size(ofPointer pointer: UInt) -> Int {
        guard let size = pointers[pointer] else { lastError = MemoryStatus.wrongZone; return 0 }
        lastError = 0
        return size
    }

    /// SetPtrSize: a pointer's block can't move, so it can shrink but not
    /// grow.
    public func setSize(ofPointer pointer: UInt, to size: Int) {
        guard let current = pointers[pointer] else { lastError = MemoryStatus.wrongZone; return }
        guard size >= 0 else { lastError = MemoryStatus.parameter; return }
        guard size <= current else { lastError = MemoryStatus.full; return }
        pointers[pointer] = size
        lastError = 0
    }

    /// Sets MemError for a call that only reports success.
    public func succeed() { lastError = 0 }

    /// Makes a program's own code the last result.
    public func setLastError(_ code: Int16) { lastError = code }
}

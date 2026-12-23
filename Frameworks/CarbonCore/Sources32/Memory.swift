// The Memory Manager's handles and pointers in the 32-bit CarbonCore off
// Apple platforms: thin exports over CarbonCorePrivate's MemoryManager.
// A Handle is a pointer to the master pointer, a Ptr the block itself.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CarbonCorePrivate

private var memory: MemoryManager { MemoryManager.shared }

private func address(_ handle: UnsafeMutableRawPointer?) -> UInt { handle.map { UInt(bitPattern: $0) } ?? 0 }
private func pointer(_ address: UInt) -> UnsafeMutableRawPointer? { UnsafeMutableRawPointer(bitPattern: address) }

// MARK: Handles

@c(NewHandle)
public func newHandle(_ size: Int) -> UnsafeMutableRawPointer? { pointer(memory.newHandle(size)) }

@c(NewHandleClear)
public func newHandleClear(_ size: Int) -> UnsafeMutableRawPointer? { pointer(memory.newHandle(size, clear: true)) }

@c(NewEmptyHandle)
public func newEmptyHandle() -> UnsafeMutableRawPointer? { pointer(memory.newEmptyHandle()) }

/// Temporary memory is the application's own here.
@c(TempNewHandle)
public func tempNewHandle(_ size: Int, _ result: UnsafeMutablePointer<Int16>?) -> UnsafeMutableRawPointer? {
    let handle = memory.newHandle(size)
    result?.pointee = memory.lastError
    return pointer(handle)
}

@c(DisposeHandle)
public func disposeHandle(_ handle: UnsafeMutableRawPointer?) { memory.disposeHandle(address(handle)) }

@c(GetHandleSize)
public func getHandleSize(_ handle: UnsafeMutableRawPointer?) -> Int { memory.size(of: address(handle)) }

@c(SetHandleSize)
public func setHandleSize(_ handle: UnsafeMutableRawPointer?, _ size: Int) { memory.setSize(of: address(handle), to: size) }

@c(HGetState)
public func hGetState(_ handle: UnsafeMutableRawPointer?) -> Int8 { memory.state(of: address(handle)).rawValue }

@c(HSetState)
public func hSetState(_ handle: UnsafeMutableRawPointer?, _ state: Int8) { memory.setState(of: address(handle), to: HandleState(rawValue: state)) }

@c(HLock)
public func hLock(_ handle: UnsafeMutableRawPointer?) { memory.change(address(handle), set: .locked) }

@c(HUnlock)
public func hUnlock(_ handle: UnsafeMutableRawPointer?) { memory.change(address(handle), clear: .locked) }

@c(HPurge)
public func hPurge(_ handle: UnsafeMutableRawPointer?) { memory.change(address(handle), set: .purgeable) }

@c(HNoPurge)
public func hNoPurge(_ handle: UnsafeMutableRawPointer?) { memory.change(address(handle), clear: .purgeable) }

@c(HSetRBit)
public func hSetRBit(_ handle: UnsafeMutableRawPointer?) { memory.change(address(handle), set: .resource) }

@c(HClrRBit)
public func hClrRBit(_ handle: UnsafeMutableRawPointer?) { memory.change(address(handle), clear: .resource) }

@c(EmptyHandle)
public func emptyHandle(_ handle: UnsafeMutableRawPointer?) { memory.empty(address(handle)) }

@c(ReallocateHandle)
public func reallocateHandle(_ handle: UnsafeMutableRawPointer?, _ size: Int) { memory.reallocate(address(handle), size: size) }

@c(RecoverHandle)
public func recoverHandle(_ block: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? { pointer(memory.recover(address(block))) }

/// Master pointers are made as handles are, so there are none to add.
@c(MoreMasters)
public func moreMasters() { memory.succeed() }

@c(MemError)
public func memError() -> Int16 { memory.lastError }

// MARK: Copying into handles

/// HandToHand: the handle replaced by a new copy of it.
@c(HandToHand)
public func handToHand(_ handle: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int16 {
    guard let handle, let source = handle.pointee else { return MemoryStatus.nilHandle }
    let bytes = memory.bytes(of: address(source))
    guard memory.lastError == 0 else { return memory.lastError }
    let copy = memory.newHandle(bytes.count)
    guard copy != 0 else { return memory.lastError }
    memory.setBytes(bytes, of: copy)
    handle.pointee = pointer(copy)
    return 0
}

/// PtrToHand: a new handle holding a copy of bytes.
@c(PtrToHand)
public func ptrToHand(_ source: UnsafeRawPointer?, _ handle: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ size: Int) -> Int16 {
    guard let handle, size >= 0 else { return MemoryStatus.parameter }
    let copy = memory.newHandle(size)
    guard copy != 0 else { return memory.lastError }
    if let source, size > 0 { pointer(memory.block(of: copy))!.copyMemory(from: source, byteCount: size) }
    handle.pointee = pointer(copy)
    return 0
}

/// PtrToXHand: an existing handle's contents replaced by a copy of bytes.
@c(PtrToXHand)
public func ptrToXHand(_ source: UnsafeRawPointer?, _ handle: UnsafeMutableRawPointer?, _ size: Int) -> Int16 {
    let bytes = source.map { Array(UnsafeRawBufferPointer(start: $0, count: max(size, 0))) } ?? []
    return memory.setBytes(bytes, of: address(handle))
}

@c(HandAndHand)
public func handAndHand(_ source: UnsafeMutableRawPointer?, _ destination: UnsafeMutableRawPointer?) -> Int16 {
    let bytes = memory.bytes(of: address(source))
    guard memory.lastError == 0 else { return memory.lastError }
    return bytes.withUnsafeBytes { memory.append($0, to: address(destination)) }
}

@c(PtrAndHand)
public func ptrAndHand(_ source: UnsafeRawPointer?, _ destination: UnsafeMutableRawPointer?, _ size: Int) -> Int16 {
    memory.append(UnsafeRawBufferPointer(start: source, count: source == nil ? 0 : max(size, 0)), to: address(destination))
}

// MARK: Pointers

@c(NewPtr)
public func newPtr(_ size: Int) -> UnsafeMutableRawPointer? { pointer(memory.newPointer(size)) }

@c(NewPtrClear)
public func newPtrClear(_ size: Int) -> UnsafeMutableRawPointer? { pointer(memory.newPointer(size, clear: true)) }

@c(DisposePtr)
public func disposePtr(_ block: UnsafeMutableRawPointer?) { memory.disposePointer(address(block)) }

@c(GetPtrSize)
public func getPtrSize(_ block: UnsafeMutableRawPointer?) -> Int { memory.size(ofPointer: address(block)) }

@c(SetPtrSize)
public func setPtrSize(_ block: UnsafeMutableRawPointer?, _ size: Int) { memory.setSize(ofPointer: address(block), to: size) }

/// BlockMove: overlapping ranges are copied as if through a buffer.
@c(BlockMove)
public func blockMove(_ source: UnsafeRawPointer?, _ destination: UnsafeMutableRawPointer?, _ count: Int) {
    guard let source, let destination, count > 0 else { return }
    destination.copyMemory(from: source, byteCount: count)
}
#endif

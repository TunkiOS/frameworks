// The rest of MacMemory.h in the 32-bit CarbonCore off Apple platforms: calls
// about heap zones, which Mac OS X has none of, and about moving, holding and
// clearing memory.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CarbonCorePrivate
import Foundation

private var memory: MemoryManager { MemoryManager.shared }

private func address(_ handle: UnsafeMutableRawPointer?) -> UInt { UInt(bitPattern: handle) }

/// The memory a program is told there is. Mac OS X answers a large number that never changes; which one is ours.
private let plenty = 512 << 20

private func succeed<Value>(_ value: Value) -> Value {
    memory.succeed()
    return value
}

// MARK: How much there is

/// The free memory: always the same.
@c(FreeMem) public func freeMem() -> Int { succeed(plenty) }
/// The largest block there is room for: always the same.
@c(MaxBlock) public func maxBlock() -> Int { succeed(plenty) }
/// The largest block after making room, and how much the heap can grow, which is not at all.
@c(MaxMem) public func maxMem(_ grow: UnsafeMutablePointer<Int>?) -> Int {
    grow?.pointee = 0
    return succeed(plenty)
}
/// The largest block after moving others, which nothing here needs.
@c(CompactMem) public func compactMem(_ needed: Int) -> Int { succeed(plenty) }
/// The free temporary memory, which is the program's own.
@c(TempFreeMem) public func tempFreeMem() -> Int { succeed(plenty) }
/// The largest temporary block.
@c(TempMaxMem) public func tempMaxMem(_ grow: UnsafeMutablePointer<Int>?) -> Int { maxMem(grow) }
/// What there would be if purgeable blocks were emptied.
@c(PurgeSpace) public func purgeSpace(_ total: UnsafeMutablePointer<Int>?, _ contiguous: UnsafeMutablePointer<Int>?) {
    total?.pointee = plenty
    contiguous?.pointee = succeed(plenty)
}
@c(PurgeSpaceTotal) public func purgeSpaceTotal() -> Int { succeed(plenty) }
@c(PurgeSpaceContiguous) public func purgeSpaceContiguous() -> Int { succeed(plenty) }
/// The room left on the stack: always the same.
@c(StackSpace) public func stackSpace() -> Int { succeed(512 << 10) }

// MARK: Making room, which is never needed

@c(PurgeMem) public func purgeMem(_ needed: Int) { memory.succeed() }
@c(ReserveMem) public func reserveMem(_ needed: Int) { memory.succeed() }
@c(MoreMasterPointers) public func moreMasterPointers(_ count: UInt32) { memory.succeed() }
@c(MoveHHi) public func moveHHi(_ handle: UnsafeMutableRawPointer?) { memory.succeed() }

/// The top of the program's memory and of the temporary one: there is none.
@c(TopMem) public func topMem() -> UnsafeMutableRawPointer? { nil }
@c(TempTopMem) public func tempTopMem() -> UnsafeMutableRawPointer? { nil }

// MARK: Grow zone functions, which are kept and never called

nonisolated(unsafe) private var growZone: UnsafeRawPointer?

/// Sets the function for a heap that is full.
@c(SetGrowZone) public func setGrowZone(_ function: UnsafeRawPointer?) {
    growZone = function
    memory.succeed()
}
/// The function for a heap that is full.
@c(GetGrowZone) public func getGrowZone() -> UnsafeRawPointer? { growZone }
/// The block that such a function must keep: none.
@c(GZSaveHnd) public func gzSaveHnd() -> UnsafeMutableRawPointer? { nil }

/// The pointers for the Memory Manager's callbacks are the functions themselves.
@c(NewGrowZoneUPP) public func newGrowZoneUPP(_ function: UnsafeRawPointer?) -> UnsafeRawPointer? { function }
@c(NewPurgeUPP) public func newPurgeUPP(_ function: UnsafeRawPointer?) -> UnsafeRawPointer? { function }
@c(NewUserFnUPP) public func newUserFnUPP(_ function: UnsafeRawPointer?) -> UnsafeRawPointer? { function }
@c(DisposeGrowZoneUPP) public func disposeGrowZoneUPP(_ function: UnsafeRawPointer?) {}
@c(DisposePurgeUPP) public func disposePurgeUPP(_ function: UnsafeRawPointer?) {}
@c(DisposeUserFnUPP) public func disposeUserFnUPP(_ function: UnsafeRawPointer?) {}

/// Calls a grow zone function.
@c(InvokeGrowZoneUPP)
public func invokeGrowZoneUPP(_ needed: Int, _ function: UnsafeRawPointer?) -> Int {
    guard let function else { return 0 }
    return unsafeBitCast(function, to: (@convention(c) (Int) -> Int).self)(needed)
}
/// Calls a function for a block that is purged.
@c(InvokePurgeUPP)
public func invokePurgeUPP(_ block: UnsafeMutableRawPointer?, _ function: UnsafeRawPointer?) { call(function, block) }
/// Calls a program's own function.
@c(InvokeUserFnUPP)
public func invokeUserFnUPP(_ parameter: UnsafeMutableRawPointer?, _ function: UnsafeRawPointer?) { call(function, parameter) }

private func call(_ function: UnsafeRawPointer?, _ parameter: UnsafeMutableRawPointer?) {
    guard let function else { return }
    unsafeBitCast(function, to: (@convention(c) (UnsafeMutableRawPointer?) -> Void).self)(parameter)
}

// MARK: Temporary blocks, which are blocks as any others

private func report(_ result: UnsafeMutablePointer<Int16>?) { result?.pointee = memory.lastError }

/// Locks a block where it is, which needs no moving first here.
@c(HLockHi) public func hLockHi(_ handle: UnsafeMutableRawPointer?) { hLock(handle) }
@c(TempHLock) public func tempHLock(_ handle: UnsafeMutableRawPointer?, _ result: UnsafeMutablePointer<Int16>?) {
    hLock(handle)
    report(result)
}
/// Lets a temporary block move again.
@c(TempHUnlock) public func tempHUnlock(_ handle: UnsafeMutableRawPointer?, _ result: UnsafeMutablePointer<Int16>?) {
    hUnlock(handle)
    report(result)
}
/// Disposes of a temporary block.
@c(TempDisposeHandle) public func tempDisposeHandle(_ handle: UnsafeMutableRawPointer?, _ result: UnsafeMutablePointer<Int16>?) {
    disposeHandle(handle)
    report(result)
}

// MARK: Whether memory is sound

/// Whether something is a handle that has not been disposed of.
@c(IsHandleValid) public func isHandleValid(_ handle: UnsafeMutableRawPointer?) -> UInt8 { memory.isHandle(address(handle)) ? 1 : 0 }
/// Whether something is a block that NewPtr made and nothing has disposed of.
@c(IsPointerValid) public func isPointerValid(_ pointer: UnsafeMutableRawPointer?) -> UInt8 { memory.isPointer(address(pointer)) ? 1 : 0 }
/// Whether the program's memory is sound, which it is taken to be.
@c(IsHeapValid) public func isHeapValid() -> UInt8 { 1 }
@c(CheckAllHeaps) public func checkAllHeaps() -> UInt8 { 1 }

// MARK: Copying and clearing

private func move(_ source: UnsafeRawPointer?, _ destination: UnsafeMutableRawPointer?, _ count: Int) {
    if let source, let destination, count > 0 { memmove(destination, source, count) }
}
private func clear(_ destination: UnsafeMutableRawPointer?, _ count: Int) {
    if let destination, count > 0 { memset(destination, 0, count) }
}

/// Copies bytes, which may be over each other.
@c(BlockMoveData) public func blockMoveData(_ source: UnsafeRawPointer?, _ destination: UnsafeMutableRawPointer?, _ count: Int) { move(source, destination, count) }
@c(BlockMoveUncached) public func blockMoveUncached(_ source: UnsafeRawPointer?, _ destination: UnsafeMutableRawPointer?, _ count: Int) { move(source, destination, count) }
@c(BlockMoveDataUncached) public func blockMoveDataUncached(_ source: UnsafeRawPointer?, _ destination: UnsafeMutableRawPointer?, _ count: Int) { move(source, destination, count) }
/// Makes bytes zero.
@c(BlockZero) public func blockZero(_ destination: UnsafeMutableRawPointer?, _ count: Int) { clear(destination, count) }
@c(BlockZeroUncached) public func blockZeroUncached(_ destination: UnsafeMutableRawPointer?, _ count: Int) { clear(destination, count) }

// MARK: Virtual memory, which looks after itself: these always succeed

@c(HoldMemory) public func holdMemory(_ start: UnsafeMutableRawPointer?, _ count: UInt) -> Int16 { 0 }
@c(UnholdMemory) public func unholdMemory(_ start: UnsafeMutableRawPointer?, _ count: UInt) -> Int16 { 0 }
@c(MakeMemoryResident) public func makeMemoryResident(_ start: UnsafeMutableRawPointer?, _ count: UInt) -> Int16 { 0 }
@c(MakeMemoryNonResident) public func makeMemoryNonResident(_ start: UnsafeMutableRawPointer?, _ count: UInt) -> Int16 { 0 }
@c(ReleaseMemoryData) public func releaseMemoryData(_ start: UnsafeMutableRawPointer?, _ count: UInt) -> Int16 { 0 }
@c(FlushMemory) public func flushMemory(_ start: UnsafeMutableRawPointer?, _ count: UInt) -> Int16 { 0 }
#endif

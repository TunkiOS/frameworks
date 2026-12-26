// The Memory Manager: handles and pointers. CarbonCorePrivate keeps them; this file adds what programs on macOS
// see beside it: a lock, since any thread may call, a result of its own for each thread, and macOS's result codes.
import CarbonCorePrivate
import Darwin

typealias Handle = UnsafeMutablePointer<UnsafeMutableRawPointer?>

/// The Memory Manager's result codes on macOS that differ from the older ones.
private enum MemoryCode {
    static let badZone: Int16 = -113
    static let badAddress: Int16 = -115
    static let badSize: Int16 = -116
}

// MARK: - The lock and each thread's result

/// Guards the Memory and Resource Managers. It is recursive: disposing of a resource's handle calls the Resource
/// Manager, which holds it too.
let managerLock: UnsafeMutablePointer<pthread_mutex_t> = {
    let lock = UnsafeMutablePointer<pthread_mutex_t>.allocate(capacity: 1)
    var attributes = pthread_mutexattr_t()
    pthread_mutexattr_init(&attributes)
    pthread_mutexattr_settype(&attributes, Int32(PTHREAD_MUTEX_RECURSIVE))
    pthread_mutex_init(lock, &attributes)
    pthread_mutexattr_destroy(&attributes)
    return lock
}()

/// A number each thread has its own of, 0 at first.
struct ThreadNumber: @unchecked Sendable {
    private let key: pthread_key_t
    init() {
        var key = pthread_key_t()
        pthread_key_create(&key, nil)
        self.key = key
    }
    var value: Int {
        get { Int(bitPattern: pthread_getspecific(key)) }
        nonmutating set { pthread_setspecific(key, UnsafeRawPointer(bitPattern: newValue)) }
    }
}

/// QUIRK: each thread has a Memory Manager result of its own. Observed on macOS 27.0; pinned by TestMemoryErrors.
private let memoryResult = ThreadNumber()

/// Sets the calling thread's MemError.
@discardableResult
func setMemoryError(_ code: Int16) -> Int16 {
    memoryResult.value = Int(code)
    return code
}

/// The Memory Manager, which the lock guards.
///
/// QUIRK: a locked handle grows when its block has room to spare. Observed on macOS 27.0; pinned by TestHandles.
private let memoryManager: MemoryManager = {
    let manager = MemoryManager.shared
    manager.room = { malloc_size(UnsafeRawPointer(bitPattern: $0)) }
    return manager
}()

/// Runs something on the Memory Manager, and keeps its result for the calling thread.
@discardableResult
func withMemory<Result>(_ body: (MemoryManager) -> Result) -> Result {
    pthread_mutex_lock(managerLock)
    defer { pthread_mutex_unlock(managerLock) }
    let manager = memoryManager
    let result = body(manager)
    setMemoryError(manager.lastError)
    return result
}

/// Asks the Memory Manager something without a result for the thread.
func withMemoryLock<Result>(_ body: (MemoryManager) -> Result) -> Result {
    pthread_mutex_lock(managerLock)
    defer { pthread_mutex_unlock(managerLock) }
    return body(memoryManager)
}

private func address(_ handle: Handle?) -> UInt { UInt(bitPattern: handle) }
private func handle(_ address: UInt) -> Handle? { Handle(bitPattern: address) }

/// The bytes of a handle, or nil for one that is nil or empty.
func handleBytes(_ handle: Handle?) -> [UInt8]? {
    let bytes = withMemory { $0.bytes(of: address(handle)) }
    return memoryResult.value == 0 ? bytes : nil
}

/// Makes these the bytes of a handle.
@discardableResult
func setHandleBytes(_ handle: Handle?, _ bytes: [UInt8]) -> Int16 { withMemory { $0.setBytes(bytes, of: address(handle)) } }

/// A new handle with these bytes.
func makeHandle(_ bytes: [UInt8]) -> Handle? {
    let made = NewHandle(bytes.count)
    if made != nil, !bytes.isEmpty { setHandleBytes(made, bytes) }
    return made
}

// MARK: - Results

/// What the calling thread's last call of the Memory Manager came to.
@_cdecl("MemError")
public func MemError() -> Int16 { Int16(truncatingIfNeeded: memoryResult.value) }

/// The same as MemError.
@_cdecl("LMGetMemErr")
public func LMGetMemErr() -> Int16 { MemError() }

/// Sets what MemError gives the calling thread.
@_cdecl("LMSetMemErr")
public func LMSetMemErr(_ value: Int16) { setMemoryError(value) }

// MARK: - Handles

/// A new handle to a block of a size, whose bytes may be anything; nil when there is no room.
@_cdecl("NewHandle")
public func NewHandle(_ byteCount: Int) -> UnsafeMutablePointer<UnsafeMutableRawPointer?>? { allocate(byteCount, clear: false) }

/// A new handle to a block of a size, whose bytes are 0; nil when there is no room.
@_cdecl("NewHandleClear")
public func NewHandleClear(_ byteCount: Int) -> UnsafeMutablePointer<UnsafeMutableRawPointer?>? { allocate(byteCount, clear: true) }

/// QUIRK: a size below 0 is memSCErr, not a lack of room. Observed on macOS 27.0; pinned by TestMemoryErrors.
private func allocate(_ size: Int, clear: Bool) -> Handle? {
    guard size >= 0 else { setMemoryError(MemoryCode.badSize); return nil }
    return handle(withMemory { $0.newHandle(size, clear: clear) })
}

/// A new handle that has no block yet.
@_cdecl("NewEmptyHandle")
public func NewEmptyHandle() -> UnsafeMutablePointer<UnsafeMutableRawPointer?>? { handle(withMemory { $0.newEmptyHandle() }) }

/// A new handle outside the program's own memory, which on macOS is a handle like the others.
@_cdecl("TempNewHandle")
public func TempNewHandle(_ logicalSize: Int, _ resultCode: UnsafeMutablePointer<Int16>?) -> UnsafeMutablePointer<UnsafeMutableRawPointer?>? {
    let made = NewHandle(logicalSize)
    resultCode?.pointee = MemError()
    return made
}

/// Lets go of a handle and its block.
@_cdecl("DisposeHandle")
public func DisposeHandle(_ h: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) {
    // QUIRK: a nil handle is nilHandleErr here. Observed on macOS 27.0; pinned by TestMemoryErrors.
    guard h != nil else { setMemoryError(MemoryStatus.nilHandle); return }
    withMemory { $0.disposeHandle(address(h)) }
}

/// How many bytes a handle's block has; 0 for a handle that is nil or empty.
@_cdecl("GetHandleSize")
public func GetHandleSize(_ h: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int { withMemory { $0.size(of: address(h)) } }

/// Changes how many bytes a handle's block has, which may move it unless it is locked.
@_cdecl("SetHandleSize")
public func SetHandleSize(_ h: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ newSize: Int) {
    guard h == nil || newSize >= 0 else { setMemoryError(MemoryCode.badSize); return }
    withMemory { _ = $0.setSize(of: address(h), to: newSize) }
}

/// Lets go of a handle's block and keeps the handle; a locked one stays as it is.
@_cdecl("EmptyHandle")
public func EmptyHandle(_ h: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) { withMemory { $0.empty(address(h)) } }

/// Gives a handle a new block, whose bytes may be anything.
@_cdecl("ReallocateHandle")
public func ReallocateHandle(_ h: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ byteCount: Int) {
    guard h == nil || byteCount >= 0 else { setMemoryError(MemoryCode.badSize); return }
    withMemory { $0.reallocate(address(h), size: byteCount) }
}

/// The handle whose block starts at an address.
@_cdecl("RecoverHandle")
public func RecoverHandle(_ p: UnsafeMutableRawPointer?) -> UnsafeMutablePointer<UnsafeMutableRawPointer?>? {
    guard let p else { setMemoryError(MemoryCode.badZone); return nil }
    let found = handle(withMemory { $0.recover(UInt(bitPattern: p)) })
    if found == nil { setMemoryError(MemoryCode.badAddress) }
    return found
}

/// Whether something is a handle that has not been disposed of.
@_cdecl("IsHandleValid")
public func IsHandleValid(_ h: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> UInt8 {
    h != nil && withMemoryLock { $0.isHandle(address(h)) } ? 1 : 0
}

/// Whether the program's memory is sound, which it is taken to be.
@_cdecl("IsHeapValid")
public func IsHeapValid() -> UInt8 { 1 }

// MARK: - A handle's state

/// Changes a handle's state. An empty handle has none.
private func change(_ h: Handle?, set: HandleState = [], clear: HandleState = []) {
    withMemory { manager in
        guard manager.size(of: address(h)) >= 0, manager.lastError == 0 else { return }
        manager.change(address(h), set: set, clear: clear)
    }
}

/// Keeps a handle's block where it is.
@_cdecl("HLock")
public func HLock(_ h: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) { change(h, set: .locked) }

/// Keeps a handle's block where it is, which needs no moving first here.
@_cdecl("HLockHi")
public func HLockHi(_ h: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) { change(h, set: .locked) }

/// Lets a handle's block move again.
@_cdecl("HUnlock")
public func HUnlock(_ h: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) { change(h, clear: .locked) }

/// Marks a handle as a resource's.
@_cdecl("HSetRBit")
public func HSetRBit(_ h: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) { change(h, set: .resource) }

/// Marks a handle as no resource's.
@_cdecl("HClrRBit")
public func HClrRBit(_ h: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) { change(h, clear: .resource) }

/// A handle's state: bit 7 for a locked one and bit 5 for a resource's.
@_cdecl("HGetState")
public func HGetState(_ h: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int8 { 
    withMemory { manager in
        _ = manager.size(of: address(h))
        return manager.lastError == 0 ? manager.state(of: address(h)).rawValue : 0
    }
}

/// Puts back a state HGetState gave.
///
/// QUIRK: only the locked and resource bits are kept; no handle is purgeable. Observed on macOS 27.0; pinned by
/// TestHandles.
@_cdecl("HSetState")
public func HSetState(_ h: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ flags: Int8) {
    let kept: HandleState = [.locked, .resource]
    change(h, set: HandleState(rawValue: flags).intersection(kept), clear: kept)
}

// MARK: - Copying into handles

/// Puts a copy of a handle, unlocked, in its place.
@_cdecl("HandToHand")
public func HandToHand(_ theHndl: UnsafeMutablePointer<UnsafeMutablePointer<UnsafeMutableRawPointer?>?>?) -> Int16 {
    guard let theHndl else { return setMemoryError(MemoryStatus.parameter) }
    guard let bytes = handleBytes(theHndl.pointee) else { return MemError() }
    guard let made = makeHandle(bytes) else { return MemError() }
    theHndl.pointee = made
    return 0
}

/// Makes a handle with a copy of some bytes.
@_cdecl("PtrToHand")
public func PtrToHand(_ srcPtr: UnsafeRawPointer?, _ dstHndl: UnsafeMutablePointer<UnsafeMutablePointer<UnsafeMutableRawPointer?>?>?, _ size: Int) -> Int16 {
    guard let dstHndl else { return setMemoryError(MemoryStatus.parameter) }
    dstHndl.pointee = NewHandle(size)
    guard let made = dstHndl.pointee else { return MemError() }
    if let srcPtr, size > 0 { made.pointee!.copyMemory(from: srcPtr, byteCount: size) }
    return 0
}

/// Makes a copy of some bytes the whole of a handle.
@_cdecl("PtrToXHand")
public func PtrToXHand(_ srcPtr: UnsafeRawPointer?, _ dstHndl: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ size: Int) -> Int16 {
    guard GetHandleSize(dstHndl) >= 0, MemError() == 0 else { return MemError() }
    guard size >= 0 else { return setMemoryError(MemoryCode.badSize) }
    return setHandleBytes(dstHndl, Array(UnsafeRawBufferPointer(start: srcPtr, count: srcPtr == nil ? 0 : size)))
}

/// Adds a handle's bytes to the end of another.
@_cdecl("HandAndHand")
public func HandAndHand(_ hand1: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ hand2: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int16 {
    guard let bytes = handleBytes(hand1) else { return MemError() }
    return bytes.withUnsafeBytes { added in withMemory { $0.append(added, to: address(hand2)) } }
}

/// Adds some bytes to the end of a handle.
@_cdecl("PtrAndHand")
public func PtrAndHand(_ ptr1: UnsafeRawPointer?, _ hand2: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ size: Int) -> Int16 {
    guard hand2 == nil || size >= 0 else { return setMemoryError(MemoryCode.badSize) }
    return withMemory { $0.append(UnsafeRawBufferPointer(start: ptr1, count: ptr1 == nil ? 0 : max(size, 0)), to: address(hand2)) }
}

// MARK: - Pointers

/// A new block of a size, whose bytes may be anything; nil when there is no room.
@_cdecl("NewPtr")
public func NewPtr(_ byteCount: Int) -> UnsafeMutableRawPointer? { allocateBlock(byteCount, clear: false) }

/// A new block of a size, whose bytes are 0; nil when there is no room.
@_cdecl("NewPtrClear")
public func NewPtrClear(_ byteCount: Int) -> UnsafeMutableRawPointer? { allocateBlock(byteCount, clear: true) }

private func allocateBlock(_ size: Int, clear: Bool) -> UnsafeMutableRawPointer? {
    guard size >= 0 else { setMemoryError(MemoryCode.badSize); return nil }
    return UnsafeMutableRawPointer(bitPattern: withMemory { $0.newPointer(size, clear: clear) })
}

/// Whether an address starts a block of the program's memory that NewPtr did not make.
///
/// QUIRK: NewPtr's blocks and malloc's are the same kind, so a block of malloc's is a valid pointer, whose size
/// counts as 0. Observed on macOS 27.0; pinned by TestPointers.
private func isForeignBlock(_ p: UnsafeMutableRawPointer) -> Bool {
    withMemoryLock { !$0.isPointer(UInt(bitPattern: p)) && !$0.isHandle(UInt(bitPattern: p)) } && malloc_zone_from_ptr(p) != nil
}

/// Lets go of a block NewPtr made.
@_cdecl("DisposePtr")
public func DisposePtr(_ p: UnsafeMutableRawPointer?) {
    if let p, isForeignBlock(p) {
        free(p)
        setMemoryError(0)
    } else {
        withMemory { $0.disposePointer(UInt(bitPattern: p)) }
    }
}

/// How many bytes a block NewPtr made has.
@_cdecl("GetPtrSize")
public func GetPtrSize(_ p: UnsafeMutableRawPointer?) -> Int {
    guard let p else { setMemoryError(MemoryCode.badZone); return 0 }
    if isForeignBlock(p) { setMemoryError(0); return 0 }
    return withMemory { $0.size(ofPointer: UInt(bitPattern: p)) }
}

/// Changes how many bytes a block NewPtr made has. It can't move, so it can't grow.
@_cdecl("SetPtrSize")
public func SetPtrSize(_ p: UnsafeMutableRawPointer?, _ newSize: Int) {
    guard let p else { setMemoryError(MemoryStatus.full); return }
    guard newSize >= 0 else { setMemoryError(MemoryCode.badSize); return }
    withMemory { $0.setSize(ofPointer: UInt(bitPattern: p), to: newSize) }
}

/// Whether something is a block of the program's memory that has not been disposed of.
@_cdecl("IsPointerValid")
public func IsPointerValid(_ p: UnsafeMutableRawPointer?) -> UInt8 {
    guard let p else { return 0 }
    return withMemoryLock { $0.isPointer(UInt(bitPattern: p)) } || isForeignBlock(p) ? 1 : 0
}

// The Resource Manager over CarbonCorePrivate's: its handles are the Memory Manager's, and a file's resource fork
// is the file "..namedfork/rsrc" in it.
import CarbonCorePrivate
import Darwin
import GraphiteCore

/// The Resource Manager, which `managerLock` guards. A type with a converter of the program's goes through it.
private let sharedManager: ResourceManager = {
    let manager = ResourceManager.shared
    manager.convert = { type, id, bytes, reading in
        var copy = bytes
        let status = copy.withUnsafeMutableBytes { CoreEndianFlipData(0x7273_7263, type, id, $0.baseAddress, UInt($0.count), reading ? 0 : 1) }
        return status == 0 ? copy : bytes
    }
    return manager
}()

private func with<Result>(_ body: (ResourceManager) -> Result) -> Result {
    pthread_mutex_lock(managerLock)
    defer { pthread_mutex_unlock(managerLock) }
    return body(sharedManager)
}

private func address(_ handle: Handle?) -> UInt { UInt(bitPattern: handle) }
private func handle(_ address: UInt) -> Handle? { Handle(bitPattern: address) }

private func name(_ string: UnsafePointer<UInt8>?) -> PascalString {
    string.map { PascalString(bytes: Array(UnsafeBufferPointer(start: $0 + 1, count: Int($0.pointee)))) } ?? PascalString()
}

private func count(_ value: Int) -> Int16 { Int16(clamping: value) }

/// No file, which the shared manager counts as 0, is -1 on macOS.
private func reference(_ value: Int16) -> Int32 { value == 0 ? -1 : Int32(value) }

/// A reference number as the shared manager has them; one it can't have is none.
private func short(_ value: Int32) -> Int16 { value == 0 ? .min : Int16(exactly: value) ?? .min }

// MARK: - Getting resources

/// QUIRK: looking for an ID no file has isn't an error, though looking for a name or an index is. Observed on macOS
/// 27.0; pinned by TestResources.
private func get(_ type: UInt32, _ id: Int16, oneFile: Bool) -> Handle? {
    with { manager in
        let found = manager.get(type: type, id: id, oneFile: oneFile)
        if found == 0, manager.lastError == ResourceStatus.notFound { manager.fail(0) }
        return handle(found)
    }
}

/// A resource by its type and ID, from the current file and those opened before it.
@_cdecl("GetResource")
public func GetResource(_ theType: UInt32, _ theID: Int16) -> UnsafeMutablePointer<UnsafeMutableRawPointer?>? { get(theType, theID, oneFile: false) }

/// A resource by its type and ID, from the current file only.
@_cdecl("Get1Resource")
public func Get1Resource(_ theType: UInt32, _ theID: Int16) -> UnsafeMutablePointer<UnsafeMutableRawPointer?>? { get(theType, theID, oneFile: true) }

private func get(_ type: UInt32, named name: PascalString, oneFile: Bool) -> Handle? {
    with { manager in
        let found = manager.get(type: type, named: name, oneFile: oneFile)
        guard found == 0, manager.lastError == ResourceStatus.notFound else { return handle(found) }
        // The name as it is spelled goes first; then one that differs in its case.
        func folded(_ name: PascalString) -> [UInt8] { name.bytes.map { (0x61...0x7A).contains($0) ? $0 - 32 : $0 } }
        let wanted = folded(name)
        for open in manager.chain.files.drop(while: { $0.reference != manager.currentFile }) {
            for resource in open.file.resources(ofType: FourCharCode(rawValue: type)) where resource.name.map(folded) == wanted {
                return handle(manager.get(type: type, id: resource.id, oneFile: oneFile))
            }
            if oneFile { break }
        }
        return nil
    }
}

/// A resource by its type and name; case doesn't matter.
@_cdecl("GetNamedResource")
public func GetNamedResource(_ theType: UInt32, _ string: UnsafePointer<UInt8>?) -> UnsafeMutablePointer<UnsafeMutableRawPointer?>? {
    get(theType, named: name(string), oneFile: false)
}

/// A resource by its type and name, from the current file only.
@_cdecl("Get1NamedResource")
public func Get1NamedResource(_ theType: UInt32, _ string: UnsafePointer<UInt8>?) -> UnsafeMutablePointer<UnsafeMutableRawPointer?>? {
    get(theType, named: name(string), oneFile: true)
}

/// The resource at a place among those of its type, from 1.
@_cdecl("GetIndResource")
public func GetIndResource(_ theType: UInt32, _ itemIndex: Int16) -> UnsafeMutablePointer<UnsafeMutableRawPointer?>? {
    with { handle($0.get(type: theType, index: Int(itemIndex))) }
}

/// The resource at a place among those of its type in the current file, from 1.
@_cdecl("Get1IndResource")
public func Get1IndResource(_ theType: UInt32, _ itemIndex: Int16) -> UnsafeMutablePointer<UnsafeMutableRawPointer?>? {
    with { handle($0.get(type: theType, index: Int(itemIndex), oneFile: true)) }
}

/// How many resources of a type there are from the current file on.
@_cdecl("CountResources")
public func CountResources(_ theType: UInt32) -> Int16 { with { count($0.count(type: theType)) } }

/// How many resources of a type the current file has.
@_cdecl("Count1Resources")
public func Count1Resources(_ theType: UInt32) -> Int16 { with { count($0.count(type: theType, oneFile: true)) } }

/// How many types of resource there are from the current file on.
@_cdecl("CountTypes")
public func CountTypes() -> Int16 { with { count($0.types().count) } }

/// How many types of resource the current file has.
@_cdecl("Count1Types")
public func Count1Types() -> Int16 { with { count($0.types(oneFile: true).count) } }

/// The type at a place among all, from 1; 0 past the last.
@_cdecl("GetIndType")
public func GetIndType(_ theType: UnsafeMutablePointer<UInt32>?, _ itemIndex: Int16) { theType?.pointee = with { $0.type(at: Int(itemIndex)) } }

/// The type at a place among those of the current file, from 1; 0 past the last.
@_cdecl("Get1IndType")
public func Get1IndType(_ theType: UnsafeMutablePointer<UInt32>?, _ itemIndex: Int16) { theType?.pointee = with { $0.type(at: Int(itemIndex), oneFile: true) } }

/// An ID above 127 that no resource of a type has.
@_cdecl("UniqueID")
public func UniqueID(_ theType: UInt32) -> Int16 { with { $0.uniqueID(type: theType) } }

/// An ID above 127 that no resource of a type in the current file has.
@_cdecl("Unique1ID")
public func Unique1ID(_ theType: UInt32) -> Int16 { with { $0.uniqueID(type: theType, oneFile: true) } }

/// The next font family of a family's name in the files below its own; there is none, since fonts aren't resources.
@_cdecl("GetNextFOND")
public func GetNextFOND(_ fondHandle: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> UnsafeMutablePointer<UnsafeMutableRawPointer?>? {
    with { $0.fail(ResourceStatus.notFound) }
    return nil
}

// MARK: - A resource

/// Reads a resource whose handle is empty.
@_cdecl("LoadResource")
public func LoadResource(_ theResource: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) { with { $0.load(address(theResource)) } }

/// Disposes of a resource's handle; the file keeps the resource.
@_cdecl("ReleaseResource")
public func ReleaseResource(_ theResource: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) { with { $0.release(address(theResource)) } }

/// Makes a resource's handle the program's own. One with changes that aren't written stays a resource's.
@_cdecl("DetachResource")
public func DetachResource(_ theResource: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) {
    with { $0.isChanged(address(theResource)) ? $0.fail(ResourceStatus.attributes) : $0.detach(address(theResource)) }
}

/// A resource's ID, type and name.
@_cdecl("GetResInfo")
public func GetResInfo(_ theResource: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ theID: UnsafeMutablePointer<Int16>?, _ theType: UnsafeMutablePointer<UInt32>?,
                       _ string: UnsafeMutablePointer<UInt8>?) {
    guard let info = with({ $0.info(of: address(theResource)) }) else { return }
    theID?.pointee = info.id
    theType?.pointee = info.type
    guard let string else { return }
    let bytes = Array(info.name.bytes.prefix(255))
    string[0] = UInt8(bytes.count)
    for (index, byte) in bytes.enumerated() { string[index + 1] = byte }
}

/// Gives a resource an ID, and a name where there is one.
@_cdecl("SetResInfo")
public func SetResInfo(_ theResource: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ theID: Int16, _ string: UnsafePointer<UInt8>?) {
    with { $0.setInfo(of: address(theResource), id: theID, name: string.map { name($0) }) }
}

/// A resource's attributes, resChanged for one that isn't written yet.
@_cdecl("GetResAttrs")
public func GetResAttrs(_ theResource: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int16 {
    with { manager in
        let attributes = Int16(manager.attributes(of: address(theResource))) & ~2
        return manager.isChanged(address(theResource)) ? attributes | 2 : attributes
    }
}

/// Sets a resource's attributes.
@_cdecl("SetResAttrs")
public func SetResAttrs(_ theResource: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ attrs: Int16) {
    with { $0.setAttributes(of: address(theResource), to: UInt8(truncatingIfNeeded: attrs)) }
}

/// The file a resource is from; -1 for a handle that isn't a resource's.
@_cdecl("HomeResFile")
public func HomeResFile(_ theResource: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 { with { Int32($0.home(of: address(theResource))) } }

/// A resource's size in its file; -1 for a handle that isn't a resource's.
@_cdecl("GetResourceSizeOnDisk")
public func GetResourceSizeOnDisk(_ theResource: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int { with { $0.sizeOnDisk(of: address(theResource)) } }

/// A resource's size in its file, found without reading it.
@_cdecl("GetMaxResourceSize")
public func GetMaxResourceSize(_ theResource: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int { with { $0.sizeOnDisk(of: address(theResource)) } }

/// Reads some of a resource's bytes from its file, whatever its handle holds.
@_cdecl("ReadPartialResource")
public func ReadPartialResource(_ theResource: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ offset: Int, _ buffer: UnsafeMutableRawPointer?, _ count: Int) {
    let bytes = with { $0.read(address(theResource), at: offset, count: count) }
    bytes.withUnsafeBytes { if let base = $0.baseAddress { buffer?.copyMemory(from: base, byteCount: $0.count) } }
}

/// Changes some of a resource's bytes in its file; its handle stays as it is.
@_cdecl("WritePartialResource")
public func WritePartialResource(_ theResource: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ offset: Int, _ buffer: UnsafeRawPointer?, _ count: Int) {
    with { manager in
        guard let buffer, count >= 0 else { return manager.fail(ResourceStatus.parameter) }
        manager.write(Array(UnsafeRawBufferPointer(start: buffer, count: count)), to: address(theResource), at: offset)
    }
}

/// Changes a resource's size in its file.
@_cdecl("SetResourceSize")
public func SetResourceSize(_ theResource: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ newSize: Int) { with { $0.setSizeOnDisk(of: address(theResource), to: newSize) } }

// MARK: - Changing resources

/// Makes a handle a resource of the current file.
@_cdecl("AddResource")
public func AddResource(_ theData: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ theType: UInt32, _ theID: Int16, _ string: UnsafePointer<UInt8>?) {
    with { $0.add(address(theData), type: theType, id: theID, name: string.map { name($0) }) }
}

/// Notes that a resource's handle has changes, which its file gets when it is updated or closed.
@_cdecl("ChangedResource")
public func ChangedResource(_ theResource: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) { with { $0.markChanged(address(theResource)) } }

/// Puts a changed resource into its file.
@_cdecl("WriteResource")
public func WriteResource(_ theResource: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) { with { $0.write(address(theResource)) } }

/// Takes a resource out of its file; its handle becomes the program's.
@_cdecl("RemoveResource")
public func RemoveResource(_ theResource: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) { with { $0.remove(address(theResource)) } }

/// Would write changed resources before the memory they are in is purged. No memory is.
@_cdecl("SetResPurge")
public func SetResPurge(_ install: UInt8) {}

// MARK: - The state

/// What the last call of the Resource Manager ended with.
@_cdecl("ResError")
public func ResError() -> Int16 { with { $0.lastError } }

/// What the last call of the Resource Manager ended with.
@_cdecl("LMGetResErr")
public func LMGetResErr() -> Int16 { with { $0.lastError } }

/// Sets what ResError gives.
@_cdecl("LMSetResErr")
public func LMSetResErr(_ value: Int16) { with { $0.fail(value) } }

/// Sets whether resources are read when they are got; otherwise their handles are empty.
@_cdecl("SetResLoad")
public func SetResLoad(_ load: UInt8) { with { $0.loads = load != 0 } }

/// Whether resources are read when they are got.
@_cdecl("LMGetResLoad")
public func LMGetResLoad() -> UInt8 { with { $0.loads ? 1 : 0 } }

/// Sets whether resources are read when they are got.
@_cdecl("LMSetResLoad")
public func LMSetResLoad(_ value: UInt8) { with { $0.loads = value != 0 } }

// MARK: - Files

/// The file that is searched first; -1 when none is open.
@_cdecl("CurResFile")
public func CurResFile() -> Int32 { with { manager in manager.openApplicationIfNeeded(); return reference(manager.currentFile) } }

/// Makes a file the first that is searched.
@_cdecl("UseResFile")
public func UseResFile(_ refNum: Int32) { with { $0.use(short(refNum)) } }

/// Closes a file after writing its changes. The handles of its resources go with it.
@_cdecl("CloseResFile")
public func CloseResFile(_ refNum: Int32) { with { $0.close(short(refNum)) } }

/// Writes a file's changes.
@_cdecl("UpdateResFile")
public func UpdateResFile(_ refNum: Int32) { with { $0.update(short(refNum)) } }

/// A file's attributes: mapChanged and mapCompact for one with changes.
///
/// QUIRK: a file opened only for reading doesn't have mapReadOnly. Observed on macOS 27.0; pinned by TestResources.
@_cdecl("GetResFileAttrs")
public func GetResFileAttrs(_ refNum: Int32) -> Int16 {
    with { manager in
        guard var attributes = manager.fileAttributes(of: short(refNum)) else { return 0 }
        if attributes & 0x20 != 0 { attributes |= 0x40 }
        if manager.chain.file(short(refNum))?.fork?.canWrite == false { attributes &= ~0x80 }
        return Int16(truncatingIfNeeded: attributes)
    }
}

/// Sets a file's attributes.
@_cdecl("SetResFileAttrs")
public func SetResFileAttrs(_ refNum: Int32, _ attrs: Int16) {
    with { manager in
        let isLocked = manager.chain.file(short(refNum))?.fork?.canWrite == false
        manager.setFileAttributes(of: short(refNum), to: UInt16(bitPattern: attrs) | (isLocked ? 0x80 : 0))
    }
}

/// The first file of the chain.
@_cdecl("GetTopResourceFile")
public func GetTopResourceFile(_ refNum: UnsafeMutablePointer<Int32>?) -> Int16 {
    with { manager in
        manager.openApplicationIfNeeded()
        guard let first = manager.chain.files.first else { return ResourceStatus.fileNotFound }
        refNum?.pointee = Int32(first.reference)
        return 0
    }
}

/// The file after another in the chain; 0 after the last.
@_cdecl("GetNextResourceFile")
public func GetNextResourceFile(_ curRefNum: Int32, _ nextRefNum: UnsafeMutablePointer<Int32>?) -> Int16 {
    with { manager in
        guard let index = manager.chain.files.firstIndex(where: { $0.reference == short(curRefNum) }) else { return ResourceStatus.fileNotFound }
        nextRefNum?.pointee = index + 1 < manager.chain.files.count ? Int32(manager.chain.files[index + 1].reference) : 0
        return 0
    }
}

/// Takes a file out of the chain that is searched; it stays open.
@_cdecl("DetachResourceFile")
public func DetachResourceFile(_ refNum: Int32) -> Int16 { with { $0.detachFile(short(refNum)); return $0.lastError } }

/// Puts a file into the chain that is searched, above all others or below them.
@_cdecl("InsertResourceFile")
public func InsertResourceFile(_ refNum: Int32, _ where_: Int16) -> Int16 {
    with { manager in
        // Above the application's file, or above all: there is nothing between those two but what the program opened.
        manager.insertFile(short(refNum), above: where_ == 2 || where_ == 4)
        return manager.lastError
    }
}

// MARK: - Opening and making files

private let resourceForkPath = "/..namedfork/rsrc"

private func open(_ ref: UnsafeRawPointer?, _ isDataFork: Bool, _ permission: Int8, orphan: Bool = false) -> Int32 {
    guard let path = path(of: ref) else { with { $0.fail(FileCode.badRef) }; return -1 }
    return with { manager in
        let opened = manager.open(path: isDataFork ? path : path + resourceForkPath, permission: permission, orphan: orphan)
        // The file is there: it is its fork that isn't.
        if opened == -1, manager.lastError == FileCode.notFound { manager.fail(FileCode.endOfFile) }
        return Int32(opened)
    }
}

/// Opens the resources in a file's resource fork and makes it the current file; -1, with ResError, if it has none.
@_cdecl("FSOpenResFile")
public func FSOpenResFile(_ ref: UnsafeRawPointer?, _ permission: Int8) -> Int32 { open(ref, false, permission) }

/// Opens the resources in a fork of a file and makes it the current file.
@_cdecl("FSOpenResourceFile")
public func FSOpenResourceFile(_ ref: UnsafeRawPointer?, _ forkNameLength: UInt, _ forkName: UnsafePointer<UInt16>?, _ permissions: Int8, _ refNum: UnsafeMutablePointer<Int32>?) -> Int16 {
    guard let kind = ForkName(forkNameLength, forkName) else { return FileCode.badForkName }
    let opened = open(ref, kind == .data, permissions)
    refNum?.pointee = opened
    return opened == -1 ? ResError() : 0
}

/// Opens the resources in a file's resource fork without putting the file in the chain that is searched.
@_cdecl("FSOpenOrphanResFile")
public func FSOpenOrphanResFile(_ ref: UnsafeRawPointer?, _ permission: Int8, _ refNum: UnsafeMutablePointer<Int32>?) -> Int16 {
    let opened = open(ref, false, permission, orphan: true)
    refNum?.pointee = opened
    return opened == -1 ? ResError() : 0
}

/// Whether a file's resources are open, its reference number, and whether it is in the chain that is searched.
@_cdecl("FSResourceFileAlreadyOpen")
public func FSResourceFileAlreadyOpen(_ resourceFileRef: UnsafeRawPointer?, _ inChain: UnsafeMutablePointer<UInt8>?, _ refNum: UnsafeMutablePointer<Int32>?) -> UInt8 {
    guard let path = path(of: resourceFileRef), let found = with({ $0.openFile(path: path) ?? $0.openFile(path: path + resourceForkPath) }) else { return 0 }
    inChain?.pointee = found.isSearched ? 1 : 0
    refNum?.pointee = Int32(found.reference)
    return 1
}

/// Puts an empty resource map in a fork that has nothing in it.
private func makeResources(at path: String, _ kind: ForkName) -> Int16 {
    let file = Darwin.open(kind == .data ? path : path + resourceForkPath, O_RDWR | O_CREAT, 0o644)
    guard file >= 0 else { return FileCode.current }
    defer { close(file) }
    guard lseek(file, 0, SEEK_END) == 0 else { return FileCode.forkExists }
    let map = ResourceManager.emptyFork
    return map.withUnsafeBytes { pwrite(file, $0.baseAddress, $0.count, 0) } == map.count ? 0 : FileCode.current
}

/// Makes a file with an empty resource map in one of its forks, or puts one in a file that is there.
@_cdecl("FSCreateResourceFile")
public func FSCreateResourceFile(_ parentRef: UnsafeRawPointer?, _ nameLength: UInt, _ name: UnsafePointer<UInt16>?, _ whichInfo: UInt32, _ catalogInfo: UnsafeRawPointer?,
                                 _ forkNameLength: UInt, _ forkName: UnsafePointer<UInt16>?, _ newRef: UnsafeMutableRawPointer?, _ newSpec: UnsafeMutableRawPointer?) -> Int16 {
    guard let kind = ForkName(forkNameLength, forkName) else { return FileCode.badForkName }
    guard let name else { return FileCode.badName }
    return withUnsafeTemporaryAllocation(byteCount: FileReference.size, alignment: 8) { made in
        let status = FSCreateFileUnicode(parentRef, nameLength, name, whichInfo, catalogInfo, made.baseAddress, newSpec)
        let found = status == FileCode.duplicate ? FSMakeFSRefUnicode(parentRef, nameLength, name, 0, made.baseAddress) : status
        guard found == 0, let path = path(of: made.baseAddress) else { return found }
        let result = makeResources(at: path, kind)
        if result == 0 { newRef?.copyMemory(from: made.baseAddress!, byteCount: made.count) }
        return result == FileCode.forkExists ? FileCode.duplicate : result
    }
}

/// Makes a file with an empty resource map in its resource fork; ResError tells how it went.
@_cdecl("FSCreateResFile")
public func FSCreateResFile(_ parentRef: UnsafeRawPointer?, _ nameLength: UInt, _ name: UnsafePointer<UInt16>?, _ whichInfo: UInt32, _ catalogInfo: UnsafeRawPointer?,
                            _ newRef: UnsafeMutableRawPointer?, _ newSpec: UnsafeMutableRawPointer?) {
    let fork = ForkName.resourceName
    let status = fork.withUnsafeBufferPointer { FSCreateResourceFile(parentRef, nameLength, name, whichInfo, catalogInfo, UInt($0.count), $0.baseAddress, newRef, newSpec) }
    with { $0.fail(status) }
}

/// Puts an empty resource map in a fork of a file that has none.
@_cdecl("FSCreateResourceFork")
public func FSCreateResourceFork(_ ref: UnsafeRawPointer?, _ forkNameLength: UInt, _ forkName: UnsafePointer<UInt16>?, _ flags: UInt32) -> Int16 {
    guard let kind = ForkName(forkNameLength, forkName) else { return FileCode.badForkName }
    guard let path = path(of: ref) else { return FileCode.badRef }
    return makeResources(at: path, kind)
}

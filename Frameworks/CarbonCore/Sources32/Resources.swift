// The Resource Manager in the 32-bit CarbonCore off Apple platforms: thin
// exports over CarbonCorePrivate's ResourceManager, which reads resource
// files through GraphiteResources. A resource's Handle is a Memory Manager
// handle with its resource bit set.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CarbonCorePrivate
import GraphiteCore

private var resources: ResourceManager { ResourceManager.shared }

private func address(_ handle: UnsafeMutableRawPointer?) -> UInt { handle.map { UInt(bitPattern: $0) } ?? 0 }
private func pointer(_ address: UInt) -> UnsafeMutableRawPointer? { UnsafeMutableRawPointer(bitPattern: address) }

/// A Pascal string's bytes, its length byte first.
private func pascal(_ string: UnsafePointer<UInt8>?) -> PascalString {
    guard let string else { return PascalString() }
    return PascalString(bytes: Array(UnsafeBufferPointer(start: string + 1, count: Int(string.pointee))))
}

/// Writes a Pascal string into a Str255.
private func store(_ string: PascalString, in buffer: UnsafeMutablePointer<UInt8>?) {
    guard let buffer else { return }
    let bytes = Array(string.bytes.prefix(255))
    buffer.pointee = UInt8(bytes.count)
    for (index, byte) in bytes.enumerated() { buffer[index + 1] = byte }
}

// MARK: Getting resources

@c(GetResource)
public func getResource(_ type: UInt32, _ id: Int16) -> UnsafeMutableRawPointer? { pointer(resources.get(type: type, id: id)) }

@c(Get1Resource)
public func get1Resource(_ type: UInt32, _ id: Int16) -> UnsafeMutableRawPointer? { pointer(resources.get(type: type, id: id, oneFile: true)) }

@c(GetNamedResource)
public func getNamedResource(_ type: UInt32, _ name: UnsafePointer<UInt8>?) -> UnsafeMutableRawPointer? {
    pointer(resources.get(type: type, named: pascal(name)))
}

@c(Get1NamedResource)
public func get1NamedResource(_ type: UInt32, _ name: UnsafePointer<UInt8>?) -> UnsafeMutableRawPointer? {
    pointer(resources.get(type: type, named: pascal(name), oneFile: true))
}

@c(GetIndResource)
public func getIndResource(_ type: UInt32, _ index: Int16) -> UnsafeMutableRawPointer? { pointer(resources.get(type: type, index: Int(index))) }

@c(Get1IndResource)
public func get1IndResource(_ type: UInt32, _ index: Int16) -> UnsafeMutableRawPointer? {
    pointer(resources.get(type: type, index: Int(index), oneFile: true))
}

@c(CountResources)
public func countResources(_ type: UInt32) -> Int16 { Int16(clamping: resources.count(type: type)) }

@c(Count1Resources)
public func count1Resources(_ type: UInt32) -> Int16 { Int16(clamping: resources.count(type: type, oneFile: true)) }

@c(CountTypes)
public func countTypes() -> Int16 { Int16(clamping: resources.types().count) }

@c(Count1Types)
public func count1Types() -> Int16 { Int16(clamping: resources.types(oneFile: true).count) }

@c(GetIndType)
public func getIndType(_ type: UnsafeMutablePointer<UInt32>?, _ index: Int16) { type?.pointee = resources.type(at: Int(index)) }

@c(Get1IndType)
public func get1IndType(_ type: UnsafeMutablePointer<UInt32>?, _ index: Int16) {
    type?.pointee = resources.type(at: Int(index), oneFile: true)
}

@c(UniqueID)
public func uniqueID(_ type: UInt32) -> Int16 { resources.uniqueID(type: type) }

@c(Unique1ID)
public func unique1ID(_ type: UInt32) -> Int16 { resources.uniqueID(type: type, oneFile: true) }

@c(SetResLoad)
public func setResLoad(_ load: UInt8) { resources.loads = load != 0 }

@c(LMGetResLoad)
public func lmGetResLoad() -> UInt8 { resources.loads ? 1 : 0 }

@c(LMSetResLoad)
public func lmSetResLoad(_ load: UInt8) { resources.loads = load != 0 }

// MARK: A resource's handle

@c(LoadResource)
public func loadResource(_ handle: UnsafeMutableRawPointer?) { resources.load(address(handle)) }

@c(ReleaseResource)
public func releaseResource(_ handle: UnsafeMutableRawPointer?) { resources.release(address(handle)) }

@c(DetachResource)
public func detachResource(_ handle: UnsafeMutableRawPointer?) {
    // One with changes that aren't written stays a resource's.
    resources.isChanged(address(handle)) ? resources.fail(ResourceStatus.attributes) : resources.detach(address(handle))
}

@c(GetResInfo)
public func getResInfo(_ handle: UnsafeMutableRawPointer?, _ id: UnsafeMutablePointer<Int16>?, _ type: UnsafeMutablePointer<UInt32>?, _ name: UnsafeMutablePointer<UInt8>?) {
    guard let info = resources.info(of: address(handle)) else { return }
    id?.pointee = info.id
    type?.pointee = info.type
    store(info.name, in: name)
}

@c(GetResAttrs)
public func getResAttrs(_ handle: UnsafeMutableRawPointer?) -> Int16 {
    let attributes = Int16(resources.attributes(of: address(handle))) & ~2
    return resources.isChanged(address(handle)) ? attributes | 2 : attributes
}

@c(HomeResFile)
public func homeResFile(_ handle: UnsafeMutableRawPointer?) -> Int16 { resources.home(of: address(handle)) }

@c(GetMaxResourceSize)
public func getMaxResourceSize(_ handle: UnsafeMutableRawPointer?) -> Int { resources.sizeOnDisk(of: address(handle)) }

@c(GetResourceSizeOnDisk)
public func getResourceSizeOnDisk(_ handle: UnsafeMutableRawPointer?) -> Int { resources.sizeOnDisk(of: address(handle)) }

// MARK: Changing resources

@c(AddResource)
public func addResource(_ handle: UnsafeMutableRawPointer?, _ type: UInt32, _ id: Int16, _ name: UnsafePointer<UInt8>?) {
    resources.add(address(handle), type: type, id: id, name: name.map { pascal($0) })
}

@c(ChangedResource)
public func changedResource(_ handle: UnsafeMutableRawPointer?) { resources.markChanged(address(handle)) }

@c(WriteResource)
public func writeResource(_ handle: UnsafeMutableRawPointer?) { resources.write(address(handle)) }

@c(RemoveResource)
public func removeResource(_ handle: UnsafeMutableRawPointer?) {
    resources.isResource(address(handle)) ? resources.remove(address(handle)) : resources.fail(ResourceStatus.removeFailed)
}

/// An empty name, like none, leaves the one there is.
@c(SetResInfo)
public func setResInfo(_ handle: UnsafeMutableRawPointer?, _ id: Int16, _ name: UnsafePointer<UInt8>?) {
    let name = pascal(name)
    resources.setInfo(of: address(handle), id: id, name: name.isEmpty ? nil : name)
}

@c(SetResAttrs)
public func setResAttrs(_ handle: UnsafeMutableRawPointer?, _ attributes: Int16) {
    resources.setAttributes(of: address(handle), to: UInt8(truncatingIfNeeded: attributes))
}

/// Would write changed resources before their memory is purged. None is.
@c(SetResPurge)
public func setResPurge(_ install: UInt8) {}

@c(ReadPartialResource)
public func readPartialResource(_ handle: UnsafeMutableRawPointer?, _ offset: Int, _ buffer: UnsafeMutableRawPointer?, _ count: Int) {
    guard let buffer else { return resources.fail(ResourceStatus.parameter) }
    let bytes = resources.readPart(of: address(handle), at: offset, count: count)
    bytes.withUnsafeBytes { if let base = $0.baseAddress { buffer.copyMemory(from: base, byteCount: $0.count) } }
}

@c(WritePartialResource)
public func writePartialResource(_ handle: UnsafeMutableRawPointer?, _ offset: Int, _ buffer: UnsafeRawPointer?, _ count: Int) {
    guard let buffer, count >= 0 else { return resources.fail(ResourceStatus.parameter) }
    resources.writePart(Array(UnsafeRawBufferPointer(start: buffer, count: count)), of: address(handle), at: offset)
}

@c(SetResourceSize)
public func setResourceSize(_ handle: UnsafeMutableRawPointer?, _ size: Int) { resources.setSizeOnDisk(of: address(handle), to: size) }

/// Fonts aren't resources, so there is no next one.
@c(GetNextFOND)
public func getNextFOND(_ handle: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? {
    resources.fail(ResourceStatus.notFound)
    return nil
}

// MARK: Strings

@c(GetIndString)
public func getIndString(_ string: UnsafeMutablePointer<UInt8>?, _ list: Int16, _ index: Int16) { store(resources.string(at: index, ofList: list), in: string) }

@c(GetString)
public func getString(_ id: Int16) -> UnsafeMutableRawPointer? { pointer(resources.get(type: 0x5354_5220, id: id)) }

/// A handle with a copy of a string, its length first.
@c(NewString)
public func newString(_ string: UnsafePointer<UInt8>?) -> UnsafeMutableRawPointer? {
    let bytes = pascal(string).lengthPrefixed, handle = resources.memory.newHandle(bytes.count)
    if handle != 0 { resources.memory.setBytes(bytes, of: handle) }
    return pointer(handle)
}

@c(SetString)
public func setString(_ handle: UnsafeMutableRawPointer?, _ string: UnsafePointer<UInt8>?) { resources.memory.setBytes(pascal(string).lengthPrefixed, of: address(handle)) }

// MARK: Files

@c(CurResFile)
public func curResFile() -> Int16 { resources.openApplicationIfNeeded(); return resources.currentFile }

@c(UseResFile)
public func useResFile(_ reference: Int16) { resources.use(reference) }

@c(CloseResFile)
public func closeResFile(_ reference: Int16) { resources.close(reference) }

@c(ResError)
public func resError() -> Int16 { resources.lastError }

@c(LMGetResErr)
public func lmGetResErr() -> Int16 { resources.lastError }

@c(LMSetResErr)
public func lmSetResErr(_ result: Int16) { resources.fail(result) }

@c(UpdateResFile)
public func updateResFile(_ reference: Int16) { resources.update(reference) }

/// mapChanged and mapCompact for a file with changes, and mapReadOnly.
@c(GetResFileAttrs)
public func getResFileAttrs(_ reference: Int16) -> Int16 {
    guard let attributes = resources.fileAttributes(of: reference) else { return 0 }
    return Int16(truncatingIfNeeded: attributes & 0x20 != 0 ? attributes | 0x40 : attributes)
}

/// One opened only to be read stays so. No such file isn't an error.
@c(SetResFileAttrs)
public func setResFileAttrs(_ reference: Int16, _ attributes: Int16) {
    guard let file = resources.chain.file(reference) else { return resources.fail(0) }
    resources.setFileAttributes(of: reference, to: UInt16(bitPattern: attributes) | (file.fork?.canWrite == false ? 0x80 : 0))
}

// MARK: The chain

@c(DetachResourceFile)
public func detachResourceFile(_ reference: Int16) -> Int16 {
    resources.detachFile(reference)
    return resources.lastError
}

@c(InsertResourceFile)
public func insertResourceFile(_ reference: Int16, _ place: Int16) -> Int16 {
    resources.insertFile(reference, place)
    return resources.lastError
}

@c(GetTopResourceFile)
public func getTopResourceFile(_ reference: UnsafeMutablePointer<Int16>?) -> Int16 {
    let found = resources.file(after: nil)
    if resources.lastError == 0 { reference?.pointee = found }
    return resources.lastError
}

@c(GetNextResourceFile)
public func getNextResourceFile(_ reference: Int16, _ next: UnsafeMutablePointer<Int16>?) -> Int16 {
    let found = resources.file(after: reference)
    if resources.lastError == 0 { next?.pointee = found }
    return resources.lastError
}
#endif

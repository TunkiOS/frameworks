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
public func detachResource(_ handle: UnsafeMutableRawPointer?) { resources.detach(address(handle)) }

@c(GetResInfo)
public func getResInfo(_ handle: UnsafeMutableRawPointer?, _ id: UnsafeMutablePointer<Int16>?, _ type: UnsafeMutablePointer<UInt32>?, _ name: UnsafeMutablePointer<UInt8>?) {
    guard let info = resources.info(of: address(handle)) else { return }
    id?.pointee = info.id
    type?.pointee = info.type
    store(info.name, in: name)
}

@c(GetResAttrs)
public func getResAttrs(_ handle: UnsafeMutableRawPointer?) -> Int16 { Int16(resources.attributes(of: address(handle))) }

@c(HomeResFile)
public func homeResFile(_ handle: UnsafeMutableRawPointer?) -> Int16 { resources.home(of: address(handle)) }

@c(GetMaxResourceSize)
public func getMaxResourceSize(_ handle: UnsafeMutableRawPointer?) -> Int { resources.sizeOnDisk(of: address(handle)) }

@c(GetResourceSizeOnDisk)
public func getResourceSizeOnDisk(_ handle: UnsafeMutableRawPointer?) -> Int { resources.sizeOnDisk(of: address(handle)) }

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
#endif

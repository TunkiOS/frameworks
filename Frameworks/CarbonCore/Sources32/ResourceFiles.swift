// Making and opening resource files in the 32-bit CarbonCore off Apple
// platforms, by FSRefs, by specs, and by a volume, a folder and a name.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CarbonCorePrivate
import GraphiteCore
import GraphiteFiles

private var resources: ResourceManager { ResourceManager.shared }
private var referenced: ReferencedFiles { ReferencedFiles.shared }

private let parameterError: Int16 = -50
private let duplicate: Int16 = -48
private let badForkName: Int16 = -1402
private let noFile: Int16 = -1

/// Does something with a file system's error, which is ResError's then too.
private func keep<Result>(_ failed: Result, _ body: () throws(MacError) -> Result) -> Result {
    do { return try body() } catch {
        resources.fail(Int16(truncatingIfNeeded: error.code))
        return failed
    }
}

private func path(_ ref: UnsafeRawPointer?) throws(MacError) -> String {
    guard let ref, let found = FileReference(ref) else { throw .badReference }
    return try referenced.path(of: found)
}

/// The fork a program means: the data fork where it gives no name.
private func fork(_ length: UInt, _ name: UnsafePointer<UInt16>?) throws(MacError) -> ForkKind {
    guard length > 0, let name else { return .data }
    guard length <= 255 else { throw .nameTooLong }
    return try ReferencedFiles.fork(named: Array(UnsafeBufferPointer(start: name, count: Int(length))))
}

private func pascal(_ string: UnsafePointer<UInt8>?) -> PascalString {
    guard let string else { return PascalString() }
    return PascalString(bytes: Array(UnsafeBufferPointer(start: string + 1, count: Int(string.pointee))))
}

/// The spec of a name in a folder, whether or not it is there.
private func spec(_ volume: Int16, _ folder: Int, _ name: UnsafePointer<UInt8>?) -> FileSpec? {
    let made = ClassicFiles.shared.makeSpec(volume: volume, folder: Int32(truncatingIfNeeded: folder), name: pascal(name))
    if made.spec == nil { resources.fail(made.result) }
    return made.spec
}

/// Answers a file opened, and how that went.
private func answer(_ opened: Int16, _ reference: UnsafeMutablePointer<Int16>?) -> Int16 {
    reference?.pointee = opened
    return opened == noFile ? resources.lastError : 0
}

// MARK: By FSRefs

@c(FSOpenResFile)
public func fsOpenResFile(_ ref: UnsafeRawPointer?, _ permission: Int8) -> Int16 {
    keep(noFile) { () throws(MacError) in resources.open(path: try path(ref), .resource, permission: permission) }
}

@c(FSOpenOrphanResFile)
public func fsOpenOrphanResFile(_ ref: UnsafeRawPointer?, _ permission: Int8, _ reference: UnsafeMutablePointer<Int16>?) -> Int16 {
    answer(keep(noFile) { () throws(MacError) in resources.open(path: try path(ref), .resource, permission: permission, orphan: true) }, reference)
}

@c(FSOpenResourceFile)
public func fsOpenResourceFile(_ ref: UnsafeRawPointer?, _ length: UInt, _ name: UnsafePointer<UInt16>?, _ permission: Int8, _ reference: UnsafeMutablePointer<Int16>?) -> Int16 {
    answer(keep(noFile) { () throws(MacError) in resources.open(path: try path(ref), try fork(length, name), permission: permission) }, reference)
}

private func create(_ parent: UnsafeRawPointer?, _ length: UInt, _ name: UnsafePointer<UInt16>?, _ which: UInt32, _ info: UnsafeRawPointer?, _ kind: ForkKind,
                    _ newRef: UnsafeMutableRawPointer?, _ newSpec: UnsafeMutableRawPointer?) -> Int16 {
    withUnsafeTemporaryAllocation(byteCount: FileReference.size, alignment: 4) { made in
        var found = fsCreateFileUnicode(parent, length, name, which, info, made.baseAddress, newSpec)
        // A file that is there may have no resources yet.
        if found == duplicate { found = fsMakeFSRefUnicode(parent, length, name, 0, made.baseAddress) }
        guard found == 0 else {
            resources.fail(found)
            return found
        }
        keep(()) { () throws(MacError) in
            let path = try path(made.baseAddress)
            resources.create(path: path, kind)
            guard resources.lastError == 0 else { return }
            newRef?.copyMemory(from: made.baseAddress!, byteCount: made.count)
            if let newSpec { referenced.files.spec(forPath: path).store(in: newSpec) }
        }
        return resources.lastError
    }
}

@c(FSCreateResFile)
public func fsCreateResFile(_ parent: UnsafeRawPointer?, _ length: UInt, _ name: UnsafePointer<UInt16>?, _ which: UInt32, _ info: UnsafeRawPointer?,
                            _ newRef: UnsafeMutableRawPointer?, _ newSpec: UnsafeMutableRawPointer?) {
    _ = create(parent, length, name, which, info, .resource, newRef, newSpec)
}

@c(FSCreateResourceFile)
public func fsCreateResourceFile(_ parent: UnsafeRawPointer?, _ length: UInt, _ name: UnsafePointer<UInt16>?, _ which: UInt32, _ info: UnsafeRawPointer?,
                                 _ forkLength: UInt, _ forkName: UnsafePointer<UInt16>?, _ newRef: UnsafeMutableRawPointer?, _ newSpec: UnsafeMutableRawPointer?) -> Int16 {
    guard let kind = try? fork(forkLength, forkName) else {
        resources.fail(badForkName)
        return badForkName
    }
    return create(parent, length, name, which, info, kind, newRef, newSpec)
}

@c(FSCreateResourceFork)
public func fsCreateResourceFork(_ ref: UnsafeRawPointer?, _ length: UInt, _ name: UnsafePointer<UInt16>?, _ flags: UInt32) -> Int16 {
    keep(()) { () throws(MacError) in resources.create(path: try path(ref), try fork(length, name)) }
    // errFSForkExists, where there are resources.
    return resources.lastError == duplicate ? -1421 : resources.lastError
}

private func isOpen(_ path: String?, _ inChain: UnsafeMutablePointer<UInt8>?, _ reference: UnsafeMutablePointer<Int16>?) -> UInt8 {
    inChain?.pointee = 0
    guard let path, let found = resources.openFile(path: path) else { return 0 }
    inChain?.pointee = found.isSearched ? 1 : 0
    reference?.pointee = found.reference
    return 1
}

@c(FSResourceFileAlreadyOpen)
public func fsResourceFileAlreadyOpen(_ ref: UnsafeRawPointer?, _ inChain: UnsafeMutablePointer<UInt8>?, _ reference: UnsafeMutablePointer<Int16>?) -> UInt8 {
    isOpen(try? path(ref), inChain, reference)
}

// MARK: By specs

@c(FSpOpenResFile)
public func fspOpenResFile(_ spec: UnsafeRawPointer?, _ permission: Int8) -> Int16 {
    guard let spec else { resources.fail(parameterError); return noFile }
    return resources.open(FileSpec(record: spec), permission: permission)
}

@c(FSpOpenOrphanResFile)
public func fspOpenOrphanResFile(_ spec: UnsafeRawPointer?, _ permission: Int8, _ reference: UnsafeMutablePointer<Int16>?) -> Int16 {
    guard let spec else { return parameterError }
    return answer(resources.open(FileSpec(record: spec), permission: permission, orphan: true), reference)
}

@c(FSpCreateResFile)
public func fspCreateResFile(_ spec: UnsafeRawPointer?, _ creator: UInt32, _ type: UInt32, _ script: Int16) {
    guard let spec else { return resources.fail(parameterError) }
    resources.create(FileSpec(record: spec), creator: creator, type: type)
}

@c(FSpResourceFileAlreadyOpen)
public func fspResourceFileAlreadyOpen(_ spec: UnsafeRawPointer?, _ inChain: UnsafeMutablePointer<UInt8>?, _ reference: UnsafeMutablePointer<Int16>?) -> UInt8 {
    let files = referenced.files
    return isOpen(spec.flatMap { files.path(of: FileSpec(record: $0)) }.flatMap { files.lookUp($0) }, inChain, reference)
}

// MARK: By names

@c(HOpenResFile)
public func hOpenResFile(_ volume: Int16, _ folder: Int, _ fileName: UnsafePointer<UInt8>?, _ permission: Int8) -> Int16 {
    spec(volume, folder, fileName).map { resources.open($0, permission: permission) } ?? noFile
}

@c(OpenRFPerm)
public func openRFPerm(_ fileName: UnsafePointer<UInt8>?, _ volume: Int16, _ permission: Int8) -> Int16 { hOpenResFile(volume, 0, fileName, permission) }

@c(HCreateResFile)
public func hCreateResFile(_ volume: Int16, _ folder: Int, _ fileName: UnsafePointer<UInt8>?) {
    if let spec = spec(volume, folder, fileName) { resources.create(spec) }
}
#endif

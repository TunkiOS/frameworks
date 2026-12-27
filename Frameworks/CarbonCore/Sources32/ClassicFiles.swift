// The File Manager's calls with FSSpecs, folder IDs and reference numbers in
// the 32-bit CarbonCore off Apple platforms: thin exports over
// CarbonCorePrivate's ClassicFiles. An FSSpec is 70 bytes, a name a Str255.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CarbonCorePrivate
import GraphiteCore
import GraphiteFiles

private var classic: ClassicFiles { ClassicFiles.shared }

private let parameterError: Int16 = -50

/// The string at a pointer, or none.
private func name(_ string: UnsafePointer<UInt8>?) -> PascalString {
    guard let string else { return PascalString() }
    return PascalString(bytes: Array(UnsafeBufferPointer(start: string + 1, count: Int(string.pointee))))
}

/// Does something with an FSSpec.
private func with(_ spec: UnsafeRawPointer?, _ body: (FileSpec) -> Int16) -> Int16 {
    spec.map { body(FileSpec(record: $0)) } ?? parameterError
}

/// Does something with the item of a name in a folder.
private func with(_ volume: Int16, _ folder: Int, _ string: UnsafePointer<UInt8>?, _ body: (FileSpec) -> Int16) -> Int16 {
    classic.named(volume: volume, folder: Int32(truncatingIfNeeded: folder), name: name(string), body)
}

// MARK: Specs

@c(FSMakeFSSpec)
public func fsMakeFSSpec(_ volume: Int16, _ folder: Int, _ fileName: UnsafePointer<UInt8>?, _ spec: UnsafeMutableRawPointer?) -> Int16 {
    guard let spec else { return parameterError }
    let made = classic.makeSpec(volume: volume, folder: Int32(truncatingIfNeeded: folder), name: name(fileName))
    if let found = made.spec {
        found.store(in: spec)
    } else {
        spec.initializeMemory(as: UInt8.self, repeating: 0, count: FileSpec.recordSize)
    }
    return made.result
}

@c(FSpCreate)
public func fspCreate(_ spec: UnsafeRawPointer?, _ creator: UInt32, _ type: UInt32, _ script: Int16) -> Int16 {
    with(spec) { classic.create($0, creator: creator, type: type) }
}

@c(FSpDirCreate)
public func fspDirCreate(_ spec: UnsafeRawPointer?, _ script: Int16, _ created: UnsafeMutablePointer<Int>?) -> Int16 {
    with(spec) { createFolder($0, created) }
}

private func createFolder(_ spec: FileSpec, _ created: UnsafeMutablePointer<Int>?) -> Int16 {
    let made = classic.createFolder(spec)
    if let id = made.id { created?.pointee = Int(id) }
    return made.result
}

@c(FSpDelete)
public func fspDelete(_ spec: UnsafeRawPointer?) -> Int16 { with(spec, classic.delete) }

@c(FSpRename)
public func fspRename(_ spec: UnsafeRawPointer?, _ newName: UnsafePointer<UInt8>?) -> Int16 {
    with(spec) { classic.rename($0, to: name(newName)) }
}

@c(FSpCatMove)
public func fspCatMove(_ source: UnsafeRawPointer?, _ destination: UnsafeRawPointer?) -> Int16 {
    with(source) { item in with(destination) { classic.move(item, into: $0) } }
}

@c(FSpExchangeFiles)
public func fspExchangeFiles(_ source: UnsafeRawPointer?, _ destination: UnsafeRawPointer?) -> Int16 {
    with(source) { item in with(destination) { classic.exchange(item, $0) } }
}

@c(FSpSetFLock)
public func fspSetFLock(_ spec: UnsafeRawPointer?) -> Int16 { with(spec) { classic.setLocked(true, $0) } }

@c(FSpRstFLock)
public func fspRstFLock(_ spec: UnsafeRawPointer?) -> Int16 { with(spec) { classic.setLocked(false, $0) } }

@c(FSpGetFInfo)
public func fspGetFInfo(_ spec: UnsafeRawPointer?, _ info: UnsafeMutableRawPointer?) -> Int16 { with(spec) { finderInfo($0, info) } }

@c(FSpSetFInfo)
public func fspSetFInfo(_ spec: UnsafeRawPointer?, _ info: UnsafeRawPointer?) -> Int16 { with(spec) { setFinderInfo($0, info) } }

@c(FSpOpenDF)
public func fspOpenDF(_ spec: UnsafeRawPointer?, _ permission: Int8, _ reference: UnsafeMutablePointer<Int16>?) -> Int16 {
    with(spec) { open($0, .data, permission, reference) }
}

@c(FSpOpenRF)
public func fspOpenRF(_ spec: UnsafeRawPointer?, _ permission: Int8, _ reference: UnsafeMutablePointer<Int16>?) -> Int16 {
    with(spec) { open($0, .resource, permission, reference) }
}

/// An FInfo in memory has its numbers in the machine's order.
private func swapped(_ bytes: [UInt8]) -> [UInt8] {
    #if _endian(big)
    return bytes
    #else
    return Array(FinderInformation.swapped(bytes + [UInt8](repeating: 0, count: 16), isDirectory: false).prefix(16))
    #endif
}

private func finderInfo(_ spec: FileSpec, _ info: UnsafeMutableRawPointer?) -> Int16 {
    guard let info else { return parameterError }
    let found = classic.finderInfo(spec)
    if found.result == 0 { info.copyMemory(from: swapped(found.bytes), byteCount: ClassicFiles.finderInfoSize) }
    return found.result
}

private func setFinderInfo(_ spec: FileSpec, _ info: UnsafeRawPointer?) -> Int16 {
    guard let info else { return parameterError }
    return classic.setFinderInfo(swapped(Array(UnsafeRawBufferPointer(start: info, count: ClassicFiles.finderInfoSize))), spec)
}

private func open(_ spec: FileSpec, _ kind: ForkKind, _ permission: Int8, _ reference: UnsafeMutablePointer<Int16>?) -> Int16 {
    guard let reference else { return parameterError }
    let opened = classic.open(spec, kind, permission: permission)
    reference.pointee = opened.reference
    return opened.result
}

// MARK: Names in folders

@c(HCreate)
public func hCreate(_ volume: Int16, _ folder: Int, _ fileName: UnsafePointer<UInt8>?, _ creator: UInt32, _ type: UInt32) -> Int16 {
    with(volume, folder, fileName) { classic.create($0, creator: creator, type: type) }
}

@c(DirCreate)
public func dirCreate(_ volume: Int16, _ parent: Int, _ folderName: UnsafePointer<UInt8>?, _ created: UnsafeMutablePointer<Int>?) -> Int16 {
    with(volume, parent, folderName) { createFolder($0, created) }
}

@c(HDelete)
public func hDelete(_ volume: Int16, _ folder: Int, _ fileName: UnsafePointer<UInt8>?) -> Int16 { with(volume, folder, fileName, classic.delete) }

@c(HRename)
public func hRename(_ volume: Int16, _ folder: Int, _ oldName: UnsafePointer<UInt8>?, _ newName: UnsafePointer<UInt8>?) -> Int16 {
    with(volume, folder, oldName) { classic.rename($0, to: name(newName)) }
}

@c(CatMove)
public func catMove(_ volume: Int16, _ folder: Int, _ oldName: UnsafePointer<UInt8>?, _ newFolder: Int, _ newName: UnsafePointer<UInt8>?) -> Int16 {
    with(volume, folder, oldName) { item in with(volume, newFolder, newName) { classic.move(item, into: $0) } }
}

@c(HSetFLock)
public func hSetFLock(_ volume: Int16, _ folder: Int, _ fileName: UnsafePointer<UInt8>?) -> Int16 {
    with(volume, folder, fileName) { classic.setLocked(true, $0) }
}

@c(HRstFLock)
public func hRstFLock(_ volume: Int16, _ folder: Int, _ fileName: UnsafePointer<UInt8>?) -> Int16 {
    with(volume, folder, fileName) { classic.setLocked(false, $0) }
}

@c(HGetFInfo)
public func hGetFInfo(_ volume: Int16, _ folder: Int, _ fileName: UnsafePointer<UInt8>?, _ info: UnsafeMutableRawPointer?) -> Int16 {
    with(volume, folder, fileName) { finderInfo($0, info) }
}

@c(HSetFInfo)
public func hSetFInfo(_ volume: Int16, _ folder: Int, _ fileName: UnsafePointer<UInt8>?, _ info: UnsafeRawPointer?) -> Int16 {
    with(volume, folder, fileName) { setFinderInfo($0, info) }
}

/// There are no drivers for a name with a period first to open, so this is
/// HOpenDF.
@c(HOpen)
public func hOpen(_ volume: Int16, _ folder: Int, _ fileName: UnsafePointer<UInt8>?, _ permission: Int8, _ reference: UnsafeMutablePointer<Int16>?) -> Int16 {
    with(volume, folder, fileName) { open($0, .data, permission, reference) }
}

@c(HOpenDF)
public func hOpenDF(_ volume: Int16, _ folder: Int, _ fileName: UnsafePointer<UInt8>?, _ permission: Int8, _ reference: UnsafeMutablePointer<Int16>?) -> Int16 {
    with(volume, folder, fileName) { open($0, .data, permission, reference) }
}

@c(HOpenRF)
public func hOpenRF(_ volume: Int16, _ folder: Int, _ fileName: UnsafePointer<UInt8>?, _ permission: Int8, _ reference: UnsafeMutablePointer<Int16>?) -> Int16 {
    with(volume, folder, fileName) { open($0, .resource, permission, reference) }
}

// MARK: Open files

@c(FSClose)
public func fsClose(_ reference: Int16) -> Int16 { classic.close(reference) }

/// Does something with a count that a call also answers in.
private func with(_ count: UnsafeMutablePointer<Int>?, _ body: (inout Int32) -> Int16) -> Int16 {
    guard let count else { return parameterError }
    var value = Int32(truncatingIfNeeded: count.pointee)
    let result = body(&value)
    count.pointee = Int(value)
    return result
}

@c(FSRead)
public func fsRead(_ reference: Int16, _ count: UnsafeMutablePointer<Int>?, _ buffer: UnsafeMutableRawPointer?) -> Int16 {
    with(count) { classic.read(reference, into: buffer, count: &$0) }
}

@c(FSWrite)
public func fsWrite(_ reference: Int16, _ count: UnsafeMutablePointer<Int>?, _ buffer: UnsafeRawPointer?) -> Int16 {
    with(count) { classic.write(reference, from: buffer, count: &$0) }
}

@c(Allocate)
public func allocate(_ reference: Int16, _ count: UnsafeMutablePointer<Int>?) -> Int16 {
    with(count) { classic.allocate(reference, count: &$0, contiguous: false) }
}

@c(AllocContig)
public func allocContig(_ reference: Int16, _ count: UnsafeMutablePointer<Int>?) -> Int16 {
    with(count) { classic.allocate(reference, count: &$0, contiguous: true) }
}

/// Stores a number that a call answers, when it has one.
private func store(_ found: (value: Int32, result: Int16), _ number: UnsafeMutablePointer<Int>?) -> Int16 {
    guard let number else { return parameterError }
    if found.result == 0 { number.pointee = Int(found.value) }
    return found.result
}

@c(GetEOF)
public func getEOF(_ reference: Int16, _ size: UnsafeMutablePointer<Int>?) -> Int16 { store(classic.size(reference), size) }

@c(SetEOF)
public func setEOF(_ reference: Int16, _ size: Int) -> Int16 { classic.setSize(reference, Int32(truncatingIfNeeded: size)) }

@c(GetFPos)
public func getFPos(_ reference: Int16, _ position: UnsafeMutablePointer<Int>?) -> Int16 { store(classic.position(reference), position) }

@c(SetFPos)
public func setFPos(_ reference: Int16, _ mode: Int16, _ offset: Int) -> Int16 {
    classic.setPosition(reference, mode: mode, offset: Int32(truncatingIfNeeded: offset))
}

@c(GetVRefNum)
public func getVRefNum(_ reference: Int16, _ volume: UnsafeMutablePointer<Int16>?) -> Int16 {
    guard let volume else { return parameterError }
    guard let number = classic.volume(of: reference) else { return -51 }
    volume.pointee = number
    return 0
}

// MARK: Volumes

@c(HGetVol)
public func hGetVol(_ volumeName: UnsafeMutablePointer<UInt8>?, _ volume: UnsafeMutablePointer<Int16>?, _ folder: UnsafeMutablePointer<Int>?) -> Int16 {
    let found = classic.defaultFolder
    if let volumeName {
        // A volume's name is a Str27.
        let bytes = found.name.bytes.prefix(27)
        volumeName.pointee = UInt8(bytes.count)
        for (index, byte) in bytes.enumerated() { volumeName[index + 1] = byte }
    }
    volume?.pointee = found.volume
    folder?.pointee = Int(found.folder)
    return 0
}

@c(HSetVol)
public func hSetVol(_ volumeName: UnsafePointer<UInt8>?, _ volume: Int16, _ folder: Int) -> Int16 {
    classic.setDefaultFolder(volume: volume, folder: Int32(truncatingIfNeeded: folder), name: name(volumeName))
}

@c(FlushVol)
public func flushVol(_ volumeName: UnsafePointer<UInt8>?, _ volume: Int16) -> Int16 { classic.flush(volume: volume, name: name(volumeName)) }
#endif

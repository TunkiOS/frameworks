// The File Manager's calls with FSRefs, forks and volumes that take a
// parameter block, in the 32-bit CarbonCore off Apple platforms. Each does
// what the function with the same name and separate parameters does. The
// form that a program needn't wait for is done when it returns, too.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CarbonCorePrivate

private typealias Call = (FileBlock) -> Int16
private typealias Field = FileBlock.Field
private typealias Pointer = UnsafeMutableRawPointer?
private typealias Characters = UnsafePointer<UInt16>?

private func now(_ block: UnsafeMutableRawPointer?, _ call: Call) -> Int16 { FileBlock.perform(block, asynchronously: false, call) }

private func later(_ block: UnsafeMutableRawPointer?, _ call: Call) -> Int16 {
    FileBlock.perform(block, asynchronously: true, call) { block, routine in
        guard let address = UnsafeRawPointer(bitPattern: UInt(routine)) else { return }
        unsafeBitCast(address, to: (@convention(c) (UnsafeMutableRawPointer?) -> Void).self)(block)
    }
}

// MARK: Where the fields are

private let volume = Field<Int16>(22)
private let ref = Field<Pointer>(28), which = Field<UInt32>(32), info = Field<Pointer>(36)
private let length = Field<UInt>(40), name = Field<Characters>(44), node = Field<UInt32>(48)
private let spec = Field<Pointer>(52), parentRef = Field<Pointer>(56), newRef = Field<Pointer>(60)
private let encoding = Field<UInt32>(64), outName = Field<Pointer>(68)

private enum BulkField {
    static let changed = Field<UInt8>(18), flags = Field<UInt32>(20), iterator = Field<Pointer>(24), folder = Field<Pointer>(28)
    static let maximum = Field<UInt>(32), actual = Field<UInt>(36), which = Field<UInt32>(40)
    static let infos = Field<Pointer>(44), refs = Field<Pointer>(48), specs = Field<Pointer>(52), names = Field<Pointer>(56), search = Field<Pointer>(60)
}

private enum ForkField {
    static let reference = Field<Int16>(24), permission = Field<Int8>(27), buffer = Field<Pointer>(32)
    static let requestCount = Field<UInt32>(36), actualCount = Field<UInt32>(40)
    static let mode = Field<UInt16>(44), offset = Field<Int64>(46)
    static let allocationFlags = Field<UInt16>(54), allocationAmount = Field<UInt64>(56)
    static let nameLength = Field<UInt>(64), name = Field<Characters>(68), iterator = Field<Int32>(72), outName = Field<Pointer>(88)
}

private enum OpenForkField {
    static let desired = Field<Int16>(18), volume = Field<Int16>(20), iterator = Field<Int16>(22), actual = Field<Int16>(24)
    static let ref = Field<Pointer>(26), info = Field<Pointer>(30), name = Field<Pointer>(34)
}

/// The one block for making a file and opening a fork of it.
private enum NewFileField {
    static let parent = Field<Pointer>(18), length = Field<UInt>(22), name = Field<Characters>(26)
    static let which = Field<UInt32>(30), info = Field<Pointer>(34)
    static let forkLength = Field<UInt>(38), forkName = Field<Characters>(42), permission = Field<Int8>(46)
    static let reference = Field<Int16>(48), newRef = Field<Pointer>(50)
}

private enum VolumeInfoField {
    static let index = Field<UInt32>(24), which = Field<UInt32>(28), info = Field<Pointer>(32), name = Field<Pointer>(36), top = Field<Pointer>(40)
}

// MARK: Calls that answer in the block

private func createDirectory(_ block: FileBlock) -> Int16 {
    var id: UInt32 = 0
    let result = fsCreateDirectoryUnicode(block[ref], block[length], block[name], block[which], block[info], block[newRef], block[spec], &id)
    if result == 0 { block[node] = id }
    return result
}

private func createFileAndOpenFork(_ block: FileBlock) -> Int16 {
    var reference: Int16 = 0
    let result = fsCreateFileAndOpenForkUnicode(block[NewFileField.parent], block[NewFileField.length], block[NewFileField.name], block[NewFileField.which], block[NewFileField.info],
                                                block[NewFileField.forkLength], block[NewFileField.forkName], block[NewFileField.permission], &reference, block[NewFileField.newRef])
    if result == 0 { block[NewFileField.reference] = reference }
    return Int16(truncatingIfNeeded: result)
}

private func openIterator(_ block: FileBlock) -> Int16 {
    var iterator: UnsafeMutableRawPointer?
    let result = fsOpenIterator(block[BulkField.folder], block[BulkField.flags], &iterator)
    if result == 0 { block[BulkField.iterator] = iterator }
    return result
}

private func getCatalogInfoBulk(_ block: FileBlock) -> Int16 {
    var actual: UInt = 0, changed: UInt8 = 0
    let result = fsGetCatalogInfoBulk(block[BulkField.iterator], block[BulkField.maximum], &actual, &changed, block[BulkField.which],
                                      block[BulkField.infos], block[BulkField.refs], block[BulkField.specs], block[BulkField.names])
    block[BulkField.actual] = actual
    block[BulkField.changed] = changed
    return result
}

private func catalogSearch(_ block: FileBlock) -> Int16 {
    var actual: UInt = 0, changed: UInt8 = 0
    let result = fsCatalogSearch(block[BulkField.iterator], block[BulkField.search], block[BulkField.maximum], &actual, &changed, block[BulkField.which],
                                 block[BulkField.infos], block[BulkField.refs], block[BulkField.specs], block[BulkField.names])
    block[BulkField.actual] = actual
    block[BulkField.changed] = changed
    return result
}

private func iterateForks(_ block: FileBlock) -> Int16 {
    var position = block[ForkField.iterator], size: Int64 = 0, physicalSize: UInt64 = 0
    let result = fsIterateForks(block[ref], &position, block[ForkField.outName], &size, &physicalSize)
    guard result == 0 else { return result }
    block[ForkField.iterator] = position
    block[ForkField.offset] = size
    block[ForkField.allocationAmount] = physicalSize
    return 0
}

private func openFork(_ block: FileBlock) -> Int16 {
    var reference: Int16 = 0
    let result = fsOpenFork(block[ref], block[ForkField.nameLength], block[ForkField.name], block[ForkField.permission], &reference)
    if result == 0 { block[ForkField.reference] = reference }
    return result
}

/// Answers how much was read or written, and where the mark is then.
private func finish(_ block: FileBlock, _ result: Int16, _ count: UInt) -> Int16 {
    var position: Int64 = 0
    block[ForkField.actualCount] = UInt32(count)
    if fsGetForkPosition(block[ForkField.reference], &position) == 0 { block[ForkField.offset] = position }
    return result
}

private func readFork(_ block: FileBlock) -> Int16 {
    var count: UInt = 0
    let result = fsReadFork(block[ForkField.reference], block[ForkField.mode], block[ForkField.offset], UInt(block[ForkField.requestCount]), block[ForkField.buffer], &count)
    return finish(block, result, count)
}

private func writeFork(_ block: FileBlock) -> Int16 {
    var count: UInt = 0
    let result = fsWriteFork(block[ForkField.reference], block[ForkField.mode], block[ForkField.offset], UInt(block[ForkField.requestCount]), block[ForkField.buffer], &count)
    return finish(block, result, count)
}

private func getForkPosition(_ block: FileBlock) -> Int16 {
    var position: Int64 = 0
    let result = fsGetForkPosition(block[ForkField.reference], &position)
    if result == 0 { block[ForkField.offset] = position }
    return result
}

private func getForkSize(_ block: FileBlock) -> Int16 {
    var size: Int64 = 0
    let result = fsGetForkSize(block[ForkField.reference], &size)
    if result == 0 { block[ForkField.offset] = size }
    return result
}

private func allocateFork(_ block: FileBlock) -> Int16 {
    var amount: UInt64 = 0
    let result = fsAllocateFork(block[ForkField.reference], block[ForkField.allocationFlags], block[ForkField.mode], block[ForkField.offset], block[ForkField.allocationAmount], &amount)
    block[ForkField.allocationAmount] = amount
    return result
}

private func getForkInformation(_ block: FileBlock) -> Int16 {
    var iterator = block[OpenForkField.iterator], actual: Int16 = 0
    let result = fsGetForkCBInfo(block[OpenForkField.desired], block[OpenForkField.volume], &iterator, &actual, block[OpenForkField.info], block[OpenForkField.ref], block[OpenForkField.name])
    guard result == 0 else { return result }
    block[OpenForkField.iterator] = iterator
    block[OpenForkField.actual] = actual
    return 0
}

private func getVolumeInfo(_ block: FileBlock) -> Int16 {
    var actual: Int16 = 0
    let result = fsGetVolumeInfo(block[volume], UInt(block[VolumeInfoField.index]), &actual, block[VolumeInfoField.which], block[VolumeInfoField.info],
                                 block[VolumeInfoField.name], block[VolumeInfoField.top])
    if result == 0 { block[volume] = actual }
    return result
}

// MARK: Files and folders

@c(PBGetCatalogInfoSync)
public func pbGetCatalogInfoSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block) { fsGetCatalogInfo($0[ref], $0[which], $0[info], $0[outName], $0[spec], $0[parentRef]) } }

@c(PBGetCatalogInfoAsync)
public func pbGetCatalogInfoAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block) { fsGetCatalogInfo($0[ref], $0[which], $0[info], $0[outName], $0[spec], $0[parentRef]) } }

@c(PBSetCatalogInfoSync)
public func pbSetCatalogInfoSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block) { fsSetCatalogInfo($0[ref], $0[which], $0[info]) } }

@c(PBSetCatalogInfoAsync)
public func pbSetCatalogInfoAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block) { fsSetCatalogInfo($0[ref], $0[which], $0[info]) } }

@c(PBMakeFSRefUnicodeSync)
public func pbMakeFSRefUnicodeSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block) { fsMakeFSRefUnicode($0[ref], $0[length], $0[name], $0[encoding], $0[newRef]) } }

@c(PBMakeFSRefUnicodeAsync)
public func pbMakeFSRefUnicodeAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block) { fsMakeFSRefUnicode($0[ref], $0[length], $0[name], $0[encoding], $0[newRef]) } }

@c(PBCompareFSRefsSync)
public func pbCompareFSRefsSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block) { fsCompareFSRefs($0[ref], $0[parentRef]) } }

@c(PBCompareFSRefsAsync)
public func pbCompareFSRefsAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block) { fsCompareFSRefs($0[ref], $0[parentRef]) } }

@c(PBCreateFileUnicodeSync)
public func pbCreateFileUnicodeSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block) { fsCreateFileUnicode($0[ref], $0[length], $0[name], $0[which], $0[info], $0[newRef], $0[spec]) } }

@c(PBCreateFileUnicodeAsync)
public func pbCreateFileUnicodeAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block) { fsCreateFileUnicode($0[ref], $0[length], $0[name], $0[which], $0[info], $0[newRef], $0[spec]) } }

@c(PBCreateDirectoryUnicodeSync)
public func pbCreateDirectoryUnicodeSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, createDirectory) }

@c(PBCreateDirectoryUnicodeAsync)
public func pbCreateDirectoryUnicodeAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, createDirectory) }

@c(PBDeleteObjectSync)
public func pbDeleteObjectSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block) { fsDeleteObject($0[ref]) } }

@c(PBDeleteObjectAsync)
public func pbDeleteObjectAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block) { fsDeleteObject($0[ref]) } }

@c(PBUnlinkObjectSync)
public func pbUnlinkObjectSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block) { fsUnlinkObject($0[ref]) } }

@c(PBUnlinkObjectAsync)
public func pbUnlinkObjectAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block) { fsUnlinkObject($0[ref]) } }

@c(PBMoveObjectSync)
public func pbMoveObjectSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block) { fsMoveObject($0[ref], $0[parentRef], $0[newRef]) } }

@c(PBMoveObjectAsync)
public func pbMoveObjectAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block) { fsMoveObject($0[ref], $0[parentRef], $0[newRef]) } }

@c(PBRenameUnicodeSync)
public func pbRenameUnicodeSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block) { fsRenameUnicode($0[ref], $0[length], $0[name], $0[encoding], $0[newRef]) } }

@c(PBRenameUnicodeAsync)
public func pbRenameUnicodeAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block) { fsRenameUnicode($0[ref], $0[length], $0[name], $0[encoding], $0[newRef]) } }

@c(PBExchangeObjectsSync)
public func pbExchangeObjectsSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block) { fsExchangeObjects($0[ref], $0[parentRef]) } }

@c(PBExchangeObjectsAsync)
public func pbExchangeObjectsAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block) { fsExchangeObjects($0[ref], $0[parentRef]) } }

@c(PBCreateFileAndOpenForkUnicodeSync)
public func pbCreateFileAndOpenForkUnicodeSync(_ block: UnsafeMutableRawPointer?) -> Int32 { Int32(now(block, createFileAndOpenFork)) }

@c(PBCreateFileAndOpenForkUnicodeAsync)
public func pbCreateFileAndOpenForkUnicodeAsync(_ block: UnsafeMutableRawPointer?) -> Int32 { Int32(later(block, createFileAndOpenFork)) }

@c(PBFSResolveNodeIDSync)
public func pbFSResolveNodeIDSync(_ block: UnsafeMutableRawPointer?) -> Int32 { Int32(now(block) { Int16(truncatingIfNeeded: fsResolveNodeID($0[volume], $0[node], $0[newRef])) }) }

@c(PBFSResolveNodeIDAsync)
public func pbFSResolveNodeIDAsync(_ block: UnsafeMutableRawPointer?) -> Int32 { Int32(later(block) { Int16(truncatingIfNeeded: fsResolveNodeID($0[volume], $0[node], $0[newRef])) }) }

// MARK: Going through a folder

@c(PBOpenIteratorSync)
public func pbOpenIteratorSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, openIterator) }

@c(PBOpenIteratorAsync)
public func pbOpenIteratorAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, openIterator) }

@c(PBCloseIteratorSync)
public func pbCloseIteratorSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block) { fsCloseIterator($0[BulkField.iterator]) } }

@c(PBCloseIteratorAsync)
public func pbCloseIteratorAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block) { fsCloseIterator($0[BulkField.iterator]) } }

@c(PBGetCatalogInfoBulkSync)
public func pbGetCatalogInfoBulkSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, getCatalogInfoBulk) }

@c(PBGetCatalogInfoBulkAsync)
public func pbGetCatalogInfoBulkAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, getCatalogInfoBulk) }

@c(PBCatalogSearchSync)
public func pbCatalogSearchSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, catalogSearch) }

@c(PBCatalogSearchAsync)
public func pbCatalogSearchAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, catalogSearch) }

// MARK: Forks

@c(PBCreateForkSync)
public func pbCreateForkSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block) { fsCreateFork($0[ref], $0[ForkField.nameLength], $0[ForkField.name]) } }

@c(PBCreateForkAsync)
public func pbCreateForkAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block) { fsCreateFork($0[ref], $0[ForkField.nameLength], $0[ForkField.name]) } }

@c(PBDeleteForkSync)
public func pbDeleteForkSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block) { fsDeleteFork($0[ref], $0[ForkField.nameLength], $0[ForkField.name]) } }

@c(PBDeleteForkAsync)
public func pbDeleteForkAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block) { fsDeleteFork($0[ref], $0[ForkField.nameLength], $0[ForkField.name]) } }

@c(PBIterateForksSync)
public func pbIterateForksSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, iterateForks) }

@c(PBIterateForksAsync)
public func pbIterateForksAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, iterateForks) }

@c(PBOpenForkSync)
public func pbOpenForkSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, openFork) }

@c(PBOpenForkAsync)
public func pbOpenForkAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, openFork) }

@c(PBCloseForkSync)
public func pbCloseForkSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block) { fsCloseFork($0[ForkField.reference]) } }

@c(PBCloseForkAsync)
public func pbCloseForkAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block) { fsCloseFork($0[ForkField.reference]) } }

@c(PBReadForkSync)
public func pbReadForkSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, readFork) }

@c(PBReadForkAsync)
public func pbReadForkAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, readFork) }

@c(PBWriteForkSync)
public func pbWriteForkSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, writeFork) }

@c(PBWriteForkAsync)
public func pbWriteForkAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, writeFork) }

@c(PBGetForkPositionSync)
public func pbGetForkPositionSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, getForkPosition) }

@c(PBGetForkPositionAsync)
public func pbGetForkPositionAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, getForkPosition) }

@c(PBSetForkPositionSync)
public func pbSetForkPositionSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block) { fsSetForkPosition($0[ForkField.reference], $0[ForkField.mode], $0[ForkField.offset]) } }

@c(PBSetForkPositionAsync)
public func pbSetForkPositionAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block) { fsSetForkPosition($0[ForkField.reference], $0[ForkField.mode], $0[ForkField.offset]) } }

@c(PBGetForkSizeSync)
public func pbGetForkSizeSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, getForkSize) }

@c(PBGetForkSizeAsync)
public func pbGetForkSizeAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, getForkSize) }

@c(PBSetForkSizeSync)
public func pbSetForkSizeSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block) { fsSetForkSize($0[ForkField.reference], $0[ForkField.mode], $0[ForkField.offset]) } }

@c(PBSetForkSizeAsync)
public func pbSetForkSizeAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block) { fsSetForkSize($0[ForkField.reference], $0[ForkField.mode], $0[ForkField.offset]) } }

@c(PBAllocateForkSync)
public func pbAllocateForkSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, allocateFork) }

@c(PBAllocateForkAsync)
public func pbAllocateForkAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, allocateFork) }

@c(PBFlushForkSync)
public func pbFlushForkSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block) { fsFlushFork($0[ForkField.reference]) } }

@c(PBFlushForkAsync)
public func pbFlushForkAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block) { fsFlushFork($0[ForkField.reference]) } }

@c(PBGetForkCBInfoSync)
public func pbGetForkCBInfoSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, getForkInformation) }

@c(PBGetForkCBInfoAsync)
public func pbGetForkCBInfoAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, getForkInformation) }

// MARK: Volumes

@c(PBGetVolumeInfoSync)
public func pbGetVolumeInfoSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, getVolumeInfo) }

@c(PBGetVolumeInfoAsync)
public func pbGetVolumeInfoAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, getVolumeInfo) }

@c(PBSetVolumeInfoSync)
public func pbSetVolumeInfoSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block) { fsSetVolumeInfo($0[volume], $0[VolumeInfoField.which], $0[VolumeInfoField.info]) } }

@c(PBSetVolumeInfoAsync)
public func pbSetVolumeInfoAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block) { fsSetVolumeInfo($0[volume], $0[VolumeInfoField.which], $0[VolumeInfoField.info]) } }

@c(PBFlushVolumeSync)
public func pbFlushVolumeSync(_ block: UnsafeMutableRawPointer?) -> Int32 { Int32(now(block) { Int16(truncatingIfNeeded: fsFlushVolume($0[volume])) }) }

@c(PBFlushVolumeAsync)
public func pbFlushVolumeAsync(_ block: UnsafeMutableRawPointer?) -> Int32 { Int32(later(block) { Int16(truncatingIfNeeded: fsFlushVolume($0[volume])) }) }
// MARK: Copies

private func copyFile(_ block: FileBlock) -> Int16 {
    var newName: UnsafeRawPointer?
    if let characters = block[name], block[length] > 0 {
        newName = ownedString(String(decoding: UnsafeBufferPointer(start: characters, count: Int(clamping: block[length])), as: UTF16.self))
    }
    defer { if let newName { releaseObject(newName) } }
    return Int16(truncatingIfNeeded: fsCopyObjectSync(block[ref], block[parentRef], newName, block[newRef], 0))
}

/// Copies the file of a block to the folder in its parentRef, under its name where it has one.
@c(PBFSCopyFileSync)
public func pbFSCopyFileSync(_ block: UnsafeMutableRawPointer?) -> Int32 { Int32(now(block, copyFile)) }

@c(PBFSCopyFileAsync)
public func pbFSCopyFileAsync(_ block: UnsafeMutableRawPointer?) -> Int32 { Int32(later(block, copyFile)) }
#endif

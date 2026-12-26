// The File Manager's calls on parameter blocks: each does what the call with the same name and separate parameters does, now or on another
// thread, and stores its result in the block.
import CarbonCorePrivate
import CoreFoundation
import Darwin
import Dispatch

/// A parameter block. They are packed: the fields are where the SDK's headers have them.
private struct Block: @unchecked Sendable {
    var base: UnsafeMutableRawPointer

    func value<T>(_ offset: Int, as type: T.Type = T.self) -> T { base.loadUnaligned(fromByteOffset: offset, as: T.self) }
    func set<T>(_ offset: Int, _ value: T) { base.storeBytes(of: value, toByteOffset: offset, as: T.self) }

    func pointer(_ offset: Int) -> UnsafeMutableRawPointer? { value(offset) }
    func number(_ offset: Int) -> UInt { value(offset) }
    func characters(_ offset: Int) -> UnsafePointer<UInt16>? { value(offset) }

    static let completion = 20, result = 28
}

private func now(_ block: UnsafeMutableRawPointer?, _ call: (Block) -> Int16) -> Int16 {
    guard let block = block.map(Block.init) else { return FileCode.parameter }
    let result = call(block)
    block.set(Block.result, result)
    return result
}

/// The calls that are under way, in the order they came.
private let queue = DispatchQueue(label: "CarbonCore.FileManager", attributes: .concurrent)

/// The block's result is 1 until the call is over. Then its completion procedure is called, on another thread.
private func later(_ block: UnsafeMutableRawPointer?, _ call: @escaping @Sendable (Block) -> Int16) {
    guard let block = block.map(Block.init) else { return }
    block.set(Block.result, 1 as Int16)
    queue.async {
        let result = call(block)
        let completion: UnsafeRawPointer? = block.value(Block.completion)
        block.set(Block.result, result)
        if let completion { unsafeBitCast(completion, to: (@convention(c) (UnsafeMutableRawPointer) -> Void).self)(block.base) }
    }
}

// MARK: - Files and folders

private func getCatalogInfo(_ block: Block) -> Int16 { FSGetCatalogInfo(block.pointer(44), block.value(52), block.pointer(56), block.pointer(112), block.pointer(84), block.pointer(92)) }

/// Gets catalog information, as FSGetCatalogInfo does.
@_cdecl("PBGetCatalogInfoSync")
public func PBGetCatalogInfoSync(_ paramBlock: UnsafeMutableRawPointer?) -> Int16 { now(paramBlock, getCatalogInfo) }

/// Gets catalog information, as FSGetCatalogInfo does, on another thread.
@_cdecl("PBGetCatalogInfoAsync")
public func PBGetCatalogInfoAsync(_ paramBlock: UnsafeMutableRawPointer?) { later(paramBlock, getCatalogInfo) }

private func setCatalogInfo(_ block: Block) -> Int16 { FSSetCatalogInfo(block.pointer(44), block.value(52), block.pointer(56)) }

/// Sets catalog information, as FSSetCatalogInfo does.
@_cdecl("PBSetCatalogInfoSync")
public func PBSetCatalogInfoSync(_ paramBlock: UnsafeMutableRawPointer?) -> Int16 { now(paramBlock, setCatalogInfo) }

/// Sets catalog information, as FSSetCatalogInfo does, on another thread.
@_cdecl("PBSetCatalogInfoAsync")
public func PBSetCatalogInfoAsync(_ paramBlock: UnsafeMutableRawPointer?) { later(paramBlock, setCatalogInfo) }

private func makeFSRefUnicode(_ block: Block) -> Int16 { FSMakeFSRefUnicode(block.pointer(44), block.number(64), block.characters(72), block.value(108), block.pointer(100)) }

/// Finds a file by its name in a folder, as FSMakeFSRefUnicode does.
@_cdecl("PBMakeFSRefUnicodeSync")
public func PBMakeFSRefUnicodeSync(_ paramBlock: UnsafeMutableRawPointer?) -> Int16 { now(paramBlock, makeFSRefUnicode) }

/// Finds a file by its name in a folder, as FSMakeFSRefUnicode does, on another thread.
@_cdecl("PBMakeFSRefUnicodeAsync")
public func PBMakeFSRefUnicodeAsync(_ paramBlock: UnsafeMutableRawPointer?) { later(paramBlock, makeFSRefUnicode) }

private func compareFSRefs(_ block: Block) -> Int16 { FSCompareFSRefs(block.pointer(44), block.pointer(92)) }

/// Compares two FSRefs, the second in the block's parentRef, as FSCompareFSRefs does.
@_cdecl("PBCompareFSRefsSync")
public func PBCompareFSRefsSync(_ paramBlock: UnsafeMutableRawPointer?) -> Int16 { now(paramBlock, compareFSRefs) }

/// Compares two FSRefs, the second in the block's parentRef, as FSCompareFSRefs does, on another thread.
@_cdecl("PBCompareFSRefsAsync")
public func PBCompareFSRefsAsync(_ paramBlock: UnsafeMutableRawPointer?) { later(paramBlock, compareFSRefs) }

private func createFileUnicode(_ block: Block) -> Int16 { FSCreateFileUnicode(block.pointer(44), block.number(64), block.characters(72), block.value(52), block.pointer(56), block.pointer(100), block.pointer(84)) }

/// Makes a file, as FSCreateFileUnicode does.
@_cdecl("PBCreateFileUnicodeSync")
public func PBCreateFileUnicodeSync(_ paramBlock: UnsafeMutableRawPointer?) -> Int16 { now(paramBlock, createFileUnicode) }

/// Makes a file, as FSCreateFileUnicode does, on another thread.
@_cdecl("PBCreateFileUnicodeAsync")
public func PBCreateFileUnicodeAsync(_ paramBlock: UnsafeMutableRawPointer?) { later(paramBlock, createFileUnicode) }

private func createDirectoryUnicode(_ block: Block) -> Int16 {
    var folder: UInt32 = 0
    let status = FSCreateDirectoryUnicode(block.pointer(44), block.number(64), block.characters(72), block.value(52), block.pointer(56), block.pointer(100), block.pointer(84), &folder)
    if status == 0 { block.set(80, folder) }
    return status
}

/// Makes a folder, as FSCreateDirectoryUnicode does.
@_cdecl("PBCreateDirectoryUnicodeSync")
public func PBCreateDirectoryUnicodeSync(_ paramBlock: UnsafeMutableRawPointer?) -> Int16 { now(paramBlock, createDirectoryUnicode) }

/// Makes a folder, as FSCreateDirectoryUnicode does, on another thread.
@_cdecl("PBCreateDirectoryUnicodeAsync")
public func PBCreateDirectoryUnicodeAsync(_ paramBlock: UnsafeMutableRawPointer?) { later(paramBlock, createDirectoryUnicode) }

private func deleteObject(_ block: Block) -> Int16 { FSDeleteObject(block.pointer(44)) }

/// Deletes a file or an empty folder, as FSDeleteObject does.
@_cdecl("PBDeleteObjectSync")
public func PBDeleteObjectSync(_ paramBlock: UnsafeMutableRawPointer?) -> Int16 { now(paramBlock, deleteObject) }

/// Deletes a file or an empty folder, as FSDeleteObject does, on another thread.
@_cdecl("PBDeleteObjectAsync")
public func PBDeleteObjectAsync(_ paramBlock: UnsafeMutableRawPointer?) { later(paramBlock, deleteObject) }

private func unlinkObject(_ block: Block) -> Int16 { FSUnlinkObject(block.pointer(44)) }

/// Deletes a file that may be open, as FSUnlinkObject does.
@_cdecl("PBUnlinkObjectSync")
public func PBUnlinkObjectSync(_ paramBlock: UnsafeMutableRawPointer?) -> Int16 { now(paramBlock, unlinkObject) }

/// Deletes a file that may be open, as FSUnlinkObject does, on another thread.
@_cdecl("PBUnlinkObjectAsync")
public func PBUnlinkObjectAsync(_ paramBlock: UnsafeMutableRawPointer?) { later(paramBlock, unlinkObject) }

private func moveObject(_ block: Block) -> Int16 { FSMoveObject(block.pointer(44), block.pointer(92), block.pointer(100)) }

/// Moves a file to the folder in the block's parentRef, as FSMoveObject does.
@_cdecl("PBMoveObjectSync")
public func PBMoveObjectSync(_ paramBlock: UnsafeMutableRawPointer?) -> Int16 { now(paramBlock, moveObject) }

/// Moves a file to the folder in the block's parentRef, as FSMoveObject does, on another thread.
@_cdecl("PBMoveObjectAsync")
public func PBMoveObjectAsync(_ paramBlock: UnsafeMutableRawPointer?) { later(paramBlock, moveObject) }

private func renameUnicode(_ block: Block) -> Int16 { FSRenameUnicode(block.pointer(44), block.number(64), block.characters(72), block.value(108), block.pointer(100)) }

/// Renames a file, as FSRenameUnicode does.
@_cdecl("PBRenameUnicodeSync")
public func PBRenameUnicodeSync(_ paramBlock: UnsafeMutableRawPointer?) -> Int16 { now(paramBlock, renameUnicode) }

/// Renames a file, as FSRenameUnicode does, on another thread.
@_cdecl("PBRenameUnicodeAsync")
public func PBRenameUnicodeAsync(_ paramBlock: UnsafeMutableRawPointer?) { later(paramBlock, renameUnicode) }

private func exchangeObjects(_ block: Block) -> Int16 { FSExchangeObjects(block.pointer(44), block.pointer(92)) }

/// Exchanges the bytes of two files, the second in the block's parentRef, as FSExchangeObjects does.
@_cdecl("PBExchangeObjectsSync")
public func PBExchangeObjectsSync(_ paramBlock: UnsafeMutableRawPointer?) -> Int16 { now(paramBlock, exchangeObjects) }

/// Exchanges the bytes of two files, the second in the block's parentRef, as FSExchangeObjects does, on another thread.
@_cdecl("PBExchangeObjectsAsync")
public func PBExchangeObjectsAsync(_ paramBlock: UnsafeMutableRawPointer?) { later(paramBlock, exchangeObjects) }

// MARK: - Going through a folder

private func openIterator(_ block: Block) -> Int16 {
    var iterator: UnsafeMutableRawPointer?
    let status = FSOpenIterator(block.pointer(44), block.value(32), &iterator)
    if status == 0 { block.set(36, iterator) }
    return status
}

/// Starts to go through a folder, as FSOpenIterator does.
@_cdecl("PBOpenIteratorSync")
public func PBOpenIteratorSync(_ paramBlock: UnsafeMutableRawPointer?) -> Int16 { now(paramBlock, openIterator) }

/// Starts to go through a folder, as FSOpenIterator does, on another thread.
@_cdecl("PBOpenIteratorAsync")
public func PBOpenIteratorAsync(_ paramBlock: UnsafeMutableRawPointer?) { later(paramBlock, openIterator) }

private func closeIterator(_ block: Block) -> Int16 { FSCloseIterator(block.pointer(36)) }

/// Ends going through a folder, as FSCloseIterator does.
@_cdecl("PBCloseIteratorSync")
public func PBCloseIteratorSync(_ paramBlock: UnsafeMutableRawPointer?) -> Int16 { now(paramBlock, closeIterator) }

/// Ends going through a folder, as FSCloseIterator does, on another thread.
@_cdecl("PBCloseIteratorAsync")
public func PBCloseIteratorAsync(_ paramBlock: UnsafeMutableRawPointer?) { later(paramBlock, closeIterator) }

private func getCatalogInfoBulk(_ block: Block) -> Int16 {
    var actual: UInt = 0, changed: UInt8 = 0
    let status = FSGetCatalogInfoBulk(block.pointer(36), block.number(52), &actual, &changed, block.value(68), block.pointer(72), block.pointer(80), block.pointer(88), block.pointer(96))
    block.set(60, actual)
    block.set(30, changed)
    return status
}

/// Gets the next items of a folder, as FSGetCatalogInfoBulk does.
@_cdecl("PBGetCatalogInfoBulkSync")
public func PBGetCatalogInfoBulkSync(_ paramBlock: UnsafeMutableRawPointer?) -> Int16 { now(paramBlock, getCatalogInfoBulk) }

/// Gets the next items of a folder, as FSGetCatalogInfoBulk does, on another thread.
@_cdecl("PBGetCatalogInfoBulkAsync")
public func PBGetCatalogInfoBulkAsync(_ paramBlock: UnsafeMutableRawPointer?) { later(paramBlock, getCatalogInfoBulk) }

private func catalogSearch(_ block: Block) -> Int16 {
    var actual: UInt = 0, changed: UInt8 = 0
    let status = FSCatalogSearch(block.pointer(36), block.pointer(104), block.number(52), &actual, &changed, block.value(68), block.pointer(72), block.pointer(80), block.pointer(88), block.pointer(96))
    block.set(60, actual)
    block.set(30, changed)
    return status
}

/// Looks for files on a volume, as FSCatalogSearch does.
@_cdecl("PBCatalogSearchSync")
public func PBCatalogSearchSync(_ paramBlock: UnsafeMutableRawPointer?) -> Int16 { now(paramBlock, catalogSearch) }

/// Looks for files on a volume, as FSCatalogSearch does, on another thread.
@_cdecl("PBCatalogSearchAsync")
public func PBCatalogSearchAsync(_ paramBlock: UnsafeMutableRawPointer?) { later(paramBlock, catalogSearch) }

// MARK: - Forks

/// Stores how many bytes a call read or wrote, and where the fork's mark is.
private func finish(_ block: Block, _ status: Int16, _ actual: UInt) -> Int16 {
    block.set(66, UInt32(clamping: actual))
    if let fork = Forks.fork(block.value(40)) { block.set(72, fork.mark) }
    return status
}

private func createFork(_ block: Block) -> Int16 { FSCreateFork(block.pointer(46), block.number(90), block.characters(98)) }

/// Makes a fork, as FSCreateFork does.
@_cdecl("PBCreateForkSync")
public func PBCreateForkSync(_ paramBlock: UnsafeMutableRawPointer?) -> Int16 { now(paramBlock, createFork) }

/// Makes a fork, as FSCreateFork does, on another thread.
@_cdecl("PBCreateForkAsync")
public func PBCreateForkAsync(_ paramBlock: UnsafeMutableRawPointer?) { later(paramBlock, createFork) }

private func deleteFork(_ block: Block) -> Int16 { FSDeleteFork(block.pointer(46), block.number(90), block.characters(98)) }

/// Empties a fork, as FSDeleteFork does.
@_cdecl("PBDeleteForkSync")
public func PBDeleteForkSync(_ paramBlock: UnsafeMutableRawPointer?) -> Int16 { now(paramBlock, deleteFork) }

/// Empties a fork, as FSDeleteFork does, on another thread.
@_cdecl("PBDeleteForkAsync")
public func PBDeleteForkAsync(_ paramBlock: UnsafeMutableRawPointer?) { later(paramBlock, deleteFork) }

private func iterateForks(_ block: Block) -> Int16 {
    var size: Int64 = 0, physicalSize: UInt64 = 0
    let status = FSIterateForks(block.pointer(46), block.base + 106, block.pointer(122), &size, &physicalSize)
    guard status == 0 else { return status }
    block.set(72, size)
    block.set(82, physicalSize)
    return 0
}

/// Gets the next fork of a file and its size, as FSIterateForks does.
@_cdecl("PBIterateForksSync")
public func PBIterateForksSync(_ paramBlock: UnsafeMutableRawPointer?) -> Int16 { now(paramBlock, iterateForks) }

/// Gets the next fork of a file and its size, as FSIterateForks does, on another thread.
@_cdecl("PBIterateForksAsync")
public func PBIterateForksAsync(_ paramBlock: UnsafeMutableRawPointer?) { later(paramBlock, iterateForks) }

private func openFork(_ block: Block) -> Int16 {
    var fork: Int32 = 0
    let status = FSOpenFork(block.pointer(46), block.number(90), block.characters(98), block.value(45), &fork)
    if status == 0 { block.set(40, fork) }
    return status
}

/// Opens a fork, as FSOpenFork does.
@_cdecl("PBOpenForkSync")
public func PBOpenForkSync(_ paramBlock: UnsafeMutableRawPointer?) -> Int16 { now(paramBlock, openFork) }

/// Opens a fork, as FSOpenFork does, on another thread.
@_cdecl("PBOpenForkAsync")
public func PBOpenForkAsync(_ paramBlock: UnsafeMutableRawPointer?) { later(paramBlock, openFork) }

private func closeFork(_ block: Block) -> Int16 { FSCloseFork(block.value(40)) }

/// Closes a fork, as FSCloseFork does.
@_cdecl("PBCloseForkSync")
public func PBCloseForkSync(_ paramBlock: UnsafeMutableRawPointer?) -> Int16 { now(paramBlock, closeFork) }

/// Closes a fork, as FSCloseFork does, on another thread.
@_cdecl("PBCloseForkAsync")
public func PBCloseForkAsync(_ paramBlock: UnsafeMutableRawPointer?) { later(paramBlock, closeFork) }

private func readFork(_ block: Block) -> Int16 {
    var actual: UInt = 0
    let status = FSReadFork(block.value(40), block.value(70), block.value(72), UInt(block.value(62, as: UInt32.self)), block.pointer(54), &actual)
    return finish(block, status, actual)
}

/// Reads from a fork, as FSReadFork does. The block gets the count and where the mark is after.
@_cdecl("PBReadForkSync")
public func PBReadForkSync(_ paramBlock: UnsafeMutableRawPointer?) -> Int16 { now(paramBlock, readFork) }

/// Reads from a fork, as FSReadFork does. The block gets the count and where the mark is after, on another thread.
@_cdecl("PBReadForkAsync")
public func PBReadForkAsync(_ paramBlock: UnsafeMutableRawPointer?) { later(paramBlock, readFork) }

private func writeFork(_ block: Block) -> Int16 {
    var actual: UInt = 0
    let status = FSWriteFork(block.value(40), block.value(70), block.value(72), UInt(block.value(62, as: UInt32.self)), block.pointer(54), &actual)
    return finish(block, status, actual)
}

/// Writes to a fork, as FSWriteFork does. The block gets the count and where the mark is after.
@_cdecl("PBWriteForkSync")
public func PBWriteForkSync(_ paramBlock: UnsafeMutableRawPointer?) -> Int16 { now(paramBlock, writeFork) }

/// Writes to a fork, as FSWriteFork does. The block gets the count and where the mark is after, on another thread.
@_cdecl("PBWriteForkAsync")
public func PBWriteForkAsync(_ paramBlock: UnsafeMutableRawPointer?) { later(paramBlock, writeFork) }

private func getForkPosition(_ block: Block) -> Int16 {
    var position: Int64 = 0
    let status = FSGetForkPosition(block.value(40), &position)
    if status == 0 { block.set(72, position) }
    return status
}

/// Gets where a fork's mark is, as FSGetForkPosition does.
@_cdecl("PBGetForkPositionSync")
public func PBGetForkPositionSync(_ paramBlock: UnsafeMutableRawPointer?) -> Int16 { now(paramBlock, getForkPosition) }

/// Gets where a fork's mark is, as FSGetForkPosition does, on another thread.
@_cdecl("PBGetForkPositionAsync")
public func PBGetForkPositionAsync(_ paramBlock: UnsafeMutableRawPointer?) { later(paramBlock, getForkPosition) }

private func setForkPosition(_ block: Block) -> Int16 { FSSetForkPosition(block.value(40), block.value(70), block.value(72)) }

/// Moves a fork's mark, as FSSetForkPosition does.
@_cdecl("PBSetForkPositionSync")
public func PBSetForkPositionSync(_ paramBlock: UnsafeMutableRawPointer?) -> Int16 { now(paramBlock, setForkPosition) }

/// Moves a fork's mark, as FSSetForkPosition does, on another thread.
@_cdecl("PBSetForkPositionAsync")
public func PBSetForkPositionAsync(_ paramBlock: UnsafeMutableRawPointer?) { later(paramBlock, setForkPosition) }

private func getForkSize(_ block: Block) -> Int16 {
    var size: Int64 = 0
    let status = FSGetForkSize(block.value(40), &size)
    if status == 0 { block.set(72, size) }
    return status
}

/// Gets the size of a fork, as FSGetForkSize does.
@_cdecl("PBGetForkSizeSync")
public func PBGetForkSizeSync(_ paramBlock: UnsafeMutableRawPointer?) -> Int16 { now(paramBlock, getForkSize) }

/// Gets the size of a fork, as FSGetForkSize does, on another thread.
@_cdecl("PBGetForkSizeAsync")
public func PBGetForkSizeAsync(_ paramBlock: UnsafeMutableRawPointer?) { later(paramBlock, getForkSize) }

private func setForkSize(_ block: Block) -> Int16 { FSSetForkSize(block.value(40), block.value(70), block.value(72)) }

/// Sets the size of a fork, as FSSetForkSize does.
@_cdecl("PBSetForkSizeSync")
public func PBSetForkSizeSync(_ paramBlock: UnsafeMutableRawPointer?) -> Int16 { now(paramBlock, setForkSize) }

/// Sets the size of a fork, as FSSetForkSize does, on another thread.
@_cdecl("PBSetForkSizeAsync")
public func PBSetForkSizeAsync(_ paramBlock: UnsafeMutableRawPointer?) { later(paramBlock, setForkSize) }

private func allocateFork(_ block: Block) -> Int16 {
    var actual: UInt64 = 0
    let status = FSAllocateFork(block.value(40), block.value(80), block.value(70), block.value(72), block.value(82), &actual)
    block.set(82, actual)
    return status
}

/// Sets disk space aside for a fork, as FSAllocateFork does.
@_cdecl("PBAllocateForkSync")
public func PBAllocateForkSync(_ paramBlock: UnsafeMutableRawPointer?) -> Int16 { now(paramBlock, allocateFork) }

/// Sets disk space aside for a fork, as FSAllocateFork does, on another thread.
@_cdecl("PBAllocateForkAsync")
public func PBAllocateForkAsync(_ paramBlock: UnsafeMutableRawPointer?) { later(paramBlock, allocateFork) }

private func flushFork(_ block: Block) -> Int16 { FSFlushFork(block.value(40)) }

/// Writes a fork to its disk, as FSFlushFork does.
@_cdecl("PBFlushForkSync")
public func PBFlushForkSync(_ paramBlock: UnsafeMutableRawPointer?) -> Int16 { now(paramBlock, flushFork) }

/// Writes a fork to its disk, as FSFlushFork does, on another thread.
@_cdecl("PBFlushForkAsync")
public func PBFlushForkAsync(_ paramBlock: UnsafeMutableRawPointer?) { later(paramBlock, flushFork) }

private func getForkCBInfo(_ block: Block) -> Int16 {
    var iterator = Int16(clamping: block.value(36, as: Int32.self)), actual: Int32 = 0
    let status = FSGetForkCBInfo(block.value(30), block.value(34), &iterator, &actual, block.pointer(50), block.pointer(42), block.pointer(58))
    guard status == 0 else { return status }
    block.set(36, Int32(iterator))
    block.set(40, Int16(clamping: actual))
    return 0
}

/// Gets what there is to know of an open fork, as FSGetForkCBInfo does.
@_cdecl("PBGetForkCBInfoSync")
public func PBGetForkCBInfoSync(_ paramBlock: UnsafeMutableRawPointer?) -> Int16 { now(paramBlock, getForkCBInfo) }

/// Gets what there is to know of an open fork, as FSGetForkCBInfo does, on another thread.
@_cdecl("PBGetForkCBInfoAsync")
public func PBGetForkCBInfoAsync(_ paramBlock: UnsafeMutableRawPointer?) { later(paramBlock, getForkCBInfo) }

// MARK: - Volumes

private func getVolumeInfo(_ block: Block) -> Int16 {
    var actual: Int16 = 0
    let status = FSGetVolumeInfo(block.value(38), UInt(block.value(40, as: UInt32.self)), &actual, block.value(44), block.pointer(48), block.pointer(56), block.pointer(64))
    if status == 0 { block.set(38, actual) }
    return status
}

/// Gets what there is to know of a volume, as FSGetVolumeInfo does.
@_cdecl("PBGetVolumeInfoSync")
public func PBGetVolumeInfoSync(_ paramBlock: UnsafeMutableRawPointer?) -> Int16 { now(paramBlock, getVolumeInfo) }

/// Gets what there is to know of a volume, as FSGetVolumeInfo does, on another thread.
@_cdecl("PBGetVolumeInfoAsync")
public func PBGetVolumeInfoAsync(_ paramBlock: UnsafeMutableRawPointer?) { later(paramBlock, getVolumeInfo) }

private func setVolumeInfo(_ block: Block) -> Int16 { FSSetVolumeInfo(block.value(38), block.value(44), block.pointer(48)) }

/// Sets what a volume keeps, as FSSetVolumeInfo does.
@_cdecl("PBSetVolumeInfoSync")
public func PBSetVolumeInfoSync(_ paramBlock: UnsafeMutableRawPointer?) -> Int16 { now(paramBlock, setVolumeInfo) }

/// Sets what a volume keeps, as FSSetVolumeInfo does, on another thread.
@_cdecl("PBSetVolumeInfoAsync")
public func PBSetVolumeInfoAsync(_ paramBlock: UnsafeMutableRawPointer?) { later(paramBlock, setVolumeInfo) }

// MARK: - Calls that give an OSStatus

private func createFileAndOpenForkUnicode(_ block: Block) -> Int16 {
    var fork: Int32 = 0
    let status = FSCreateFileAndOpenForkUnicode(block.pointer(30), block.number(38), block.characters(46), block.value(54), block.pointer(58), block.number(66), block.characters(74), block.value(82), &fork, block.pointer(88))
    if status == 0 { block.set(84, fork) }
    return Int16(clamping: status)
}

/// Makes a file and opens one of its forks, as FSCreateFileAndOpenForkUnicode does.
@_cdecl("PBCreateFileAndOpenForkUnicodeSync")
public func PBCreateFileAndOpenForkUnicodeSync(_ paramBlock: UnsafeMutableRawPointer?) -> Int32 { Int32(now(paramBlock, createFileAndOpenForkUnicode)) }

/// Makes a file and opens one of its forks, as FSCreateFileAndOpenForkUnicode does, on another thread.
@_cdecl("PBCreateFileAndOpenForkUnicodeAsync")
public func PBCreateFileAndOpenForkUnicodeAsync(_ paramBlock: UnsafeMutableRawPointer?) { later(paramBlock, createFileAndOpenForkUnicode) }

private func copyFile(_ block: Block) -> Int16 {
    let name = fileName(block.number(64), block.characters(72))
    return FileOperations.perform(.copy, block.pointer(44), block.pointer(92), name, block.pointer(100), 0)
}

/// Copies the file in the block's ref to the folder in its parentRef, under its name where it has one.
@_cdecl("PBFSCopyFileSync")
public func PBFSCopyFileSync(_ paramBlock: UnsafeMutableRawPointer?) -> Int32 { Int32(now(paramBlock, copyFile)) }

/// Copies the file in the block's ref to the folder in its parentRef, under its name where it has one, on another thread.
@_cdecl("PBFSCopyFileAsync")
public func PBFSCopyFileAsync(_ paramBlock: UnsafeMutableRawPointer?) -> Int32 {
    later(paramBlock, copyFile)
    return paramBlock == nil ? Int32(FileCode.parameter) : 0
}

private func resolveNodeID(_ block: Block) -> Int16 { Int16(clamping: FSResolveNodeID(block.value(38), block.value(80), block.pointer(100))) }

/// Finds a file by its number on a volume, as FSResolveNodeID does.
@_cdecl("PBFSResolveNodeIDSync")
public func PBFSResolveNodeIDSync(_ paramBlock: UnsafeMutableRawPointer?) -> Int32 { Int32(now(paramBlock, resolveNodeID)) }

/// Finds a file by its number on a volume, as FSResolveNodeID does, on another thread.
@_cdecl("PBFSResolveNodeIDAsync")
public func PBFSResolveNodeIDAsync(_ paramBlock: UnsafeMutableRawPointer?) -> Int32 {
    later(paramBlock, resolveNodeID)
    return paramBlock == nil ? Int32(FileCode.parameter) : 0
}

private func flushVolume(_ block: Block) -> Int16 { Int16(clamping: FSFlushVolume(block.value(38))) }

/// Writes a volume to its disk, as FSFlushVolume does.
@_cdecl("PBFlushVolumeSync")
public func PBFlushVolumeSync(_ paramBlock: UnsafeMutableRawPointer?) -> Int32 { Int32(now(paramBlock, flushVolume)) }

/// Writes a volume to its disk, as FSFlushVolume does, on another thread.
@_cdecl("PBFlushVolumeAsync")
public func PBFlushVolumeAsync(_ paramBlock: UnsafeMutableRawPointer?) -> Int32 {
    later(paramBlock, flushVolume)
    return paramBlock == nil ? Int32(FileCode.parameter) : 0
}

private func lockRange(_ block: Block) -> Int16 { Int16(clamping: FSLockRange(block.value(30), block.value(42), block.value(44), block.value(34), nil)) }

/// Keeps others from a part of a fork, as FSLockRange does.
@_cdecl("PBXLockRangeSync")
public func PBXLockRangeSync(_ paramBlock: UnsafeMutableRawPointer?) -> Int32 { Int32(now(paramBlock, lockRange)) }

/// Keeps others from a part of a fork, as FSLockRange does, on another thread.
@_cdecl("PBXLockRangeAsync")
public func PBXLockRangeAsync(_ paramBlock: UnsafeMutableRawPointer?) -> Int32 {
    later(paramBlock, lockRange)
    return paramBlock == nil ? Int32(FileCode.parameter) : 0
}

private func unlockRange(_ block: Block) -> Int16 { Int16(clamping: FSUnlockRange(block.value(30), block.value(42), block.value(44), block.value(34), nil)) }

/// Lets others at a part of a fork again, as FSUnlockRange does.
@_cdecl("PBXUnlockRangeSync")
public func PBXUnlockRangeSync(_ paramBlock: UnsafeMutableRawPointer?) -> Int32 { Int32(now(paramBlock, unlockRange)) }

/// Lets others at a part of a fork again, as FSUnlockRange does, on another thread.
@_cdecl("PBXUnlockRangeAsync")
public func PBXUnlockRangeAsync(_ paramBlock: UnsafeMutableRawPointer?) -> Int32 {
    later(paramBlock, unlockRange)
    return paramBlock == nil ? Int32(FileCode.parameter) : 0
}

// The File Manager's blocks for searching, ranges of files, access and volumes,
// and the calls of file servers, in the 32-bit CarbonCore off Apple platforms.
// Each call has a form that a program needn't wait for, which here is done when
// it returns.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CarbonCorePrivate
import GraphiteCore

private typealias Call = (FileBlock) -> Int16

private var calls: FileBlockCalls { FileBlockCalls.shared }

private func now(_ block: UnsafeMutableRawPointer?, _ call: Call) -> Int16 { FileBlock.perform(block, asynchronously: false, call) }

private func later(_ block: UnsafeMutableRawPointer?, _ call: Call) -> Int16 {
    FileBlock.perform(block, asynchronously: true, call) { block, routine in
        guard let address = UnsafeRawPointer(bitPattern: UInt(routine)) else { return }
        unsafeBitCast(address, to: (@convention(c) (UnsafeMutableRawPointer?) -> Void).self)(block)
    }
}

/// Searches the volume for items like those that two blocks describe.
@c(PBCatSearchSync)
public func pbCatSearchSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, CatalogSearches.shared.search) }

@c(PBCatSearchAsync)
public func pbCatSearchAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, CatalogSearches.shared.search) }

/// The FSRef of a named item.
@c(PBMakeFSRefSync)
public func pbMakeFSRefSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.makeReference) }

@c(PBMakeFSRefAsync)
public func pbMakeFSRefAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.makeReference) }

// MARK: Ranges, which no other program is kept from

/// Locks and unlocks part of an open file.
@c(PBLockRangeSync)
public func pbLockRangeSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.checkRange) }

@c(PBLockRangeAsync)
public func pbLockRangeAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.checkRange) }

@c(PBUnlockRangeSync)
public func pbUnlockRangeSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.checkRange) }

@c(PBUnlockRangeAsync)
public func pbUnlockRangeAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.checkRange) }

/// The same with 64-bit numbers.
@c(PBXLockRangeSync)
public func pbXLockRangeSync(_ block: UnsafeMutableRawPointer?) -> Int32 { Int32(now(block, calls.checkLargeRange)) }

@c(PBXLockRangeAsync)
public func pbXLockRangeAsync(_ block: UnsafeMutableRawPointer?) -> Int32 { Int32(later(block, calls.checkLargeRange)) }

@c(PBXUnlockRangeSync)
public func pbXUnlockRangeSync(_ block: UnsafeMutableRawPointer?) -> Int32 { Int32(now(block, calls.checkLargeRange)) }

@c(PBXUnlockRangeAsync)
public func pbXUnlockRangeAsync(_ block: UnsafeMutableRawPointer?) -> Int32 { Int32(later(block, calls.checkLargeRange)) }

/// The same for an open file and a place in it.
@c(FSLockRange)
public func fsLockRange(_ reference: Int16, _ mode: UInt16, _ offset: Int64, _ count: UInt64, _ start: UnsafeMutablePointer<UInt64>?) -> Int32 { range(reference, mode, offset, start) }

@c(FSUnlockRange)
public func fsUnlockRange(_ reference: Int16, _ mode: UInt16, _ offset: Int64, _ count: UInt64, _ start: UnsafeMutablePointer<UInt64>?) -> Int32 { range(reference, mode, offset, start) }

private func range(_ reference: Int16, _ mode: UInt16, _ offset: Int64, _ start: UnsafeMutablePointer<UInt64>?) -> Int32 {
    let checked = calls.checkRange(reference, mode: mode, offset: offset)
    if let place = checked.start { start?.pointee = place }
    return Int32(checked.result)
}

// MARK: Access

/// The owner, the group and the rights of an item.
@c(PBHGetDirAccessSync)
public func pbHGetDirAccessSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.access) }

@c(PBHGetDirAccessAsync)
public func pbHGetDirAccessAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.access) }

/// Sets them.
@c(PBHSetDirAccessSync)
public func pbHSetDirAccessSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.setAccess) }

@c(PBHSetDirAccessAsync)
public func pbHSetDirAccessAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.setAccess) }

/// The name of a user or a group with a number.
@c(PBHMapIDSync)
public func pbHMapIDSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.accountName) }

@c(PBHMapIDAsync)
public func pbHMapIDAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.accountName) }

/// The number of one with a name.
@c(PBHMapNameSync)
public func pbHMapNameSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.accountNumber) }

@c(PBHMapNameAsync)
public func pbHMapNameAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.accountNumber) }

// MARK: Volumes

/// Accepts information about the volume, which nothing here keeps.
@c(PBSetVInfoSync)
public func pbSetVInfoSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.setVolume) }

@c(PBSetVInfoAsync)
public func pbSetVInfoAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.setVolume) }

/// Unmounts a volume, which the only one here never lets happen.
@c(PBUnmountVol)
public func pbUnmountVol(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.unmount) }

@c(UnmountVol)
public func unmountVol(_ name: UnsafePointer<UInt8>?, _ volume: Int16) -> Int16 {
    calls.unmount(volume: volume, name: PascalString(bytes: UnsafeBufferPointer(start: name.map { $0 + 1 }, count: name.map { Int($0.pointee) } ?? 0)))
}

/// The result of a call, which is always done.
@c(PBWaitIOComplete)
public func pbWaitIOComplete(_ block: UnsafeMutableRawPointer?, _ timeout: Int32) -> Int16 { block?.loadUnaligned(fromByteOffset: 16, as: Int16.self) ?? -50 }

// MARK: File servers, which there are none of

/// A call that the volume can't do.
@c(PBHGetLogInInfoSync)
public func pbHGetLogInInfoSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.notThere) }

@c(PBHGetLogInInfoAsync)
public func pbHGetLogInInfoAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.notThere) }

@c(PBGetUGEntrySync)
public func pbGetUGEntrySync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.notThere) }

@c(PBGetUGEntryAsync)
public func pbGetUGEntryAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.notThere) }

@c(PBShareSync)
public func pbShareSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.notThere) }

@c(PBShareAsync)
public func pbShareAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.notThere) }

@c(PBUnshareSync)
public func pbUnshareSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.notThere) }

@c(PBUnshareAsync)
public func pbUnshareAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.notThere) }

@c(PBGetForeignPrivsSync)
public func pbGetForeignPrivsSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.notThere) }

@c(PBGetForeignPrivsAsync)
public func pbGetForeignPrivsAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.notThere) }

@c(PBSetForeignPrivsSync)
public func pbSetForeignPrivsSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.notThere) }

@c(PBSetForeignPrivsAsync)
public func pbSetForeignPrivsAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.notThere) }

@c(PBGetXCatInfoSync)
public func pbGetXCatInfoSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.notThere) }

@c(PBGetXCatInfoAsync)
public func pbGetXCatInfoAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.notThere) }

@c(PBGetVolMountInfoSize)
public func pbGetVolMountInfoSize(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.notThere) }

@c(PBGetVolMountInfo)
public func pbGetVolMountInfo(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.notThere) }

@c(PBVolumeMount)
public func pbVolumeMount(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.notThere) }
#endif

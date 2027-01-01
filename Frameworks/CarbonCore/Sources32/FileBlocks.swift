// The File Manager's calls with parameter blocks in the 32-bit CarbonCore off
// Apple platforms: thin exports over CarbonCorePrivate's FileBlockCalls. Each
// call has a form that a program needn't wait for, whose completion routine
// is called when it is done, which here is before it returns.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CarbonCorePrivate

private typealias Call = (FileBlock) -> Int16

private var calls: FileBlockCalls { FileBlockCalls.shared }

private func now(_ block: UnsafeMutableRawPointer?, _ call: Call) -> Int16 { FileBlock.perform(block, asynchronously: false, call) }

private func later(_ block: UnsafeMutableRawPointer?, _ call: Call) -> Int16 {
    FileBlock.perform(block, asynchronously: true, call) { block, routine in
        guard let address = UnsafeRawPointer(bitPattern: UInt(routine)) else { return }
        unsafeBitCast(address, to: (@convention(c) (UnsafeMutableRawPointer?) -> Void).self)(block)
    }
}

// MARK: Reading, writing and closing

@c(PBReadSync)
public func pbReadSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.read) }

@c(PBReadAsync)
public func pbReadAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.read) }

@c(PBWriteSync)
public func pbWriteSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.write) }

@c(PBWriteAsync)
public func pbWriteAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.write) }

@c(PBGetEOFSync)
public func pbGetEOFSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.size) }

@c(PBGetEOFAsync)
public func pbGetEOFAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.size) }

@c(PBSetEOFSync)
public func pbSetEOFSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.setSize) }

@c(PBSetEOFAsync)
public func pbSetEOFAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.setSize) }

@c(PBGetFPosSync)
public func pbGetFPosSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.position) }

@c(PBGetFPosAsync)
public func pbGetFPosAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.position) }

@c(PBSetFPosSync)
public func pbSetFPosSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.setPosition) }

@c(PBSetFPosAsync)
public func pbSetFPosAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.setPosition) }

@c(PBAllocateSync)
public func pbAllocateSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.allocate) }

@c(PBAllocateAsync)
public func pbAllocateAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.allocate) }

@c(PBAllocContigSync)
public func pbAllocContigSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.allocateContiguously) }

@c(PBAllocContigAsync)
public func pbAllocContigAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.allocateContiguously) }

@c(PBCloseSync)
public func pbCloseSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.close) }

@c(PBCloseAsync)
public func pbCloseAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.close) }

@c(PBFlushFileSync)
public func pbFlushFileSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.flushFile) }

@c(PBFlushFileAsync)
public func pbFlushFileAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.flushFile) }

// MARK: Files and folders

@c(PBHCreateSync)
public func pbHCreateSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.create) }

@c(PBHCreateAsync)
public func pbHCreateAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.create) }

@c(PBDirCreateSync)
public func pbDirCreateSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.createFolder) }

@c(PBDirCreateAsync)
public func pbDirCreateAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.createFolder) }

@c(PBHDeleteSync)
public func pbHDeleteSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.delete) }

@c(PBHDeleteAsync)
public func pbHDeleteAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.delete) }

@c(PBHRenameSync)
public func pbHRenameSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.rename) }

@c(PBHRenameAsync)
public func pbHRenameAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.rename) }

@c(PBCatMoveSync)
public func pbCatMoveSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.move) }

@c(PBCatMoveAsync)
public func pbCatMoveAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.move) }

@c(PBExchangeFilesSync)
public func pbExchangeFilesSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.exchange) }

@c(PBExchangeFilesAsync)
public func pbExchangeFilesAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.exchange) }

@c(PBHSetFLockSync)
public func pbHSetFLockSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.lock) }

@c(PBHSetFLockAsync)
public func pbHSetFLockAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.lock) }

@c(PBHRstFLockSync)
public func pbHRstFLockSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.unlock) }

@c(PBHRstFLockAsync)
public func pbHRstFLockAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.unlock) }

@c(PBHOpenSync)
public func pbHOpenSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.openData) }

@c(PBHOpenAsync)
public func pbHOpenAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.openData) }

@c(PBHOpenDFSync)
public func pbHOpenDFSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.openData) }

@c(PBHOpenDFAsync)
public func pbHOpenDFAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.openData) }

@c(PBHOpenRFSync)
public func pbHOpenRFSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.openResources) }

@c(PBHOpenRFAsync)
public func pbHOpenRFAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.openResources) }

@c(PBHOpenDenySync)
public func pbHOpenDenySync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.openDataDenying) }

@c(PBHOpenDenyAsync)
public func pbHOpenDenyAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.openDataDenying) }

@c(PBHOpenRFDenySync)
public func pbHOpenRFDenySync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.openResourcesDenying) }

@c(PBHOpenRFDenyAsync)
public func pbHOpenRFDenyAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.openResourcesDenying) }

@c(PBMakeFSSpecSync)
public func pbMakeFSSpecSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.makeSpec) }

@c(PBMakeFSSpecAsync)
public func pbMakeFSSpecAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.makeSpec) }

@c(PBHMoveRenameSync)
public func pbHMoveRenameSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.notThere) }

@c(PBHMoveRenameAsync)
public func pbHMoveRenameAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.notThere) }

@c(PBHCopyFileSync)
public func pbHCopyFileSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.notThere) }

@c(PBHCopyFileAsync)
public func pbHCopyFileAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.notThere) }

// MARK: Information

@c(PBHGetFInfoSync)
public func pbHGetFInfoSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.fileInformation) }

@c(PBHGetFInfoAsync)
public func pbHGetFInfoAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.fileInformation) }

@c(PBHSetFInfoSync)
public func pbHSetFInfoSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.setFileInformation) }

@c(PBHSetFInfoAsync)
public func pbHSetFInfoAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.setFileInformation) }

@c(PBGetCatInfoSync)
public func pbGetCatInfoSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.catalogInformation) }

@c(PBGetCatInfoAsync)
public func pbGetCatInfoAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.catalogInformation) }

@c(PBSetCatInfoSync)
public func pbSetCatInfoSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.setCatalogInformation) }

@c(PBSetCatInfoAsync)
public func pbSetCatInfoAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.setCatalogInformation) }

@c(PBGetFCBInfoSync)
public func pbGetFCBInfoSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.openFile) }

@c(PBGetFCBInfoAsync)
public func pbGetFCBInfoAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.openFile) }

@c(PBCreateFileIDRefSync)
public func pbCreateFileIDRefSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.createFileID) }

@c(PBCreateFileIDRefAsync)
public func pbCreateFileIDRefAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.createFileID) }

@c(PBResolveFileIDRefSync)
public func pbResolveFileIDRefSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.resolveFileID) }

@c(PBResolveFileIDRefAsync)
public func pbResolveFileIDRefAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.resolveFileID) }

@c(PBDeleteFileIDRefSync)
public func pbDeleteFileIDRefSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.deleteFileID) }

@c(PBDeleteFileIDRefAsync)
public func pbDeleteFileIDRefAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.deleteFileID) }

// MARK: Volumes

@c(PBHGetVolSync)
public func pbHGetVolSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.defaultFolder) }

@c(PBHGetVolAsync)
public func pbHGetVolAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.defaultFolder) }

@c(PBHSetVolSync)
public func pbHSetVolSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.setDefaultFolder) }

@c(PBHSetVolAsync)
public func pbHSetVolAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.setDefaultFolder) }

@c(PBHGetVInfoSync)
public func pbHGetVInfoSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.volume) }

/// The same as PBHGetVInfoSync in the first 64 bytes of the block, which are all that this call's has.
@c(PBGetVInfoSync)
public func pbGetVInfoSync(_ block: UnsafeMutableRawPointer?) -> Int16 {
    guard let block else { return now(nil, calls.volume) }
    return withUnsafeTemporaryAllocation(byteCount: 122, alignment: 4) { whole in
        let bytes = whole.baseAddress!
        bytes.initializeMemory(as: UInt8.self, repeating: 0, count: 122)
        bytes.copyMemory(from: block, byteCount: 64)
        defer { block.copyMemory(from: bytes, byteCount: 64) }
        return now(bytes, calls.volume)
    }
}

@c(PBHGetVInfoAsync)
public func pbHGetVInfoAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.volume) }

@c(PBXGetVolInfoSync)
public func pbXGetVolInfoSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.largeVolume) }

@c(PBXGetVolInfoAsync)
public func pbXGetVolInfoAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.largeVolume) }

@c(PBHGetVolParmsSync)
public func pbHGetVolParmsSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.volumeParameters) }

@c(PBHGetVolParmsAsync)
public func pbHGetVolParmsAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.volumeParameters) }

@c(PBFlushVolSync)
public func pbFlushVolSync(_ block: UnsafeMutableRawPointer?) -> Int16 { now(block, calls.flushVolume) }

@c(PBFlushVolAsync)
public func pbFlushVolAsync(_ block: UnsafeMutableRawPointer?) -> Int16 { later(block, calls.flushVolume) }
#endif

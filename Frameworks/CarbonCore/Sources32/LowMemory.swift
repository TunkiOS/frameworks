// LowMem.h in the 32-bit CarbonCore off Apple platforms: what were a Mac's
// globals at fixed addresses. Each is a variable of the program's own here, with
// the value a Mac starts with. Nothing else reads one that a program sets, but
// for the Memory Manager's result.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CarbonCorePrivate
import Foundation

private struct LowMemory {
    var memTop: UnsafeMutableRawPointer? = nil
    var bufPtr: UnsafeMutableRawPointer? = nil
    var heapEnd: UnsafeMutableRawPointer? = nil
    var cpuFlag: UInt8 = 0
    var rndSeed: Int32 = 0
    var sEvtEnb: UInt8 = 0
    var bootDrive: Int16 = 0
    var sdVolume: UInt8 = 0
    var soundPtr: UnsafeMutableRawPointer? = nil
    var soundBase: UnsafeMutableRawPointer? = nil
    var soundLevel: UInt8 = 0
    var curPitch: Int16 = 0
    var sysZone: UnsafeMutableRawPointer? = nil
    var applZone: UnsafeMutableRawPointer? = nil
    var scrDmpEnb: UInt8 = 0
    var bufTgFNum: Int32 = 0
    var bufTgFFlg: Int16 = 0
    var bufTgFBkNum: Int16 = 0
    var bufTgDate: Int32 = 0
    var minStack: Int32 = 0
    var defltStack: Int32 = 0
    var gZRootHnd: UnsafeMutableRawPointer? = nil
    var gZMoveHnd: UnsafeMutableRawPointer? = nil
    var toExtFS: UnsafeMutableRawPointer? = nil
    var jStash: UnsafeMutableRawPointer? = nil
    var curApRefNum: Int16 = 0
    var curStackBase: UnsafeMutableRawPointer? = nil
    var curPageOption: Int16 = 0
    var printErr: Int16 = 0
    var apFontID: Int16 = 3
    var oneOne: Int32 = 0x0001_0001
    var minusOne: Int32 = -1
    var sysMap: Int16 = 0
    var tmpResLoad: UInt8 = 0
    var intlSpec: UnsafeMutableRawPointer? = nil
    var sysFontFam: Int16 = 0
    var sysFontSize: Int16 = 12
    var highHeapMark: UnsafeMutableRawPointer? = nil
    var stackLowPoint: UnsafeMutableRawPointer? = nil
    var diskFormatingHFSDefaults: UnsafeMutableRawPointer? = nil
    var level2Vectors = [UnsafeMutableRawPointer?](repeating: nil, count: 8)

    // These stay where they are, since programs keep the pointers to them.
    let currentName = name(CommandLine.arguments.first.map { ($0 as NSString).lastPathComponent } ?? "", capacity: 32)
    let systemName = name("System", capacity: 16)
    let finderName = name("Finder", capacity: 16)
    let toolScratch = UnsafeMutableRawPointer.allocate(byteCount: 8, alignment: 8)

    private static func name(_ text: String, capacity: Int) -> UnsafeMutablePointer<UInt8> {
        let bytes = UnsafeMutablePointer<UInt8>.allocate(capacity: capacity)
        bytes.initialize(repeating: 0, count: capacity)
        let characters = Array(text.utf8.prefix(capacity - 1))
        bytes.pointee = UInt8(characters.count)
        (bytes + 1).update(from: characters, count: characters.count)
        return bytes
    }
}

nonisolated(unsafe) private var globals = LowMemory()

/// Copies a string with a length byte, as much as there is room for.
private func copy(_ string: UnsafePointer<UInt8>?, to name: UnsafeMutablePointer<UInt8>, capacity: Int) {
    let count = min(Int(string?.pointee ?? 0), capacity - 1)
    if let string { memmove(name + 1, string + 1, count) }
    name.pointee = UInt8(count)
}

// MARK: The variables

/// Tells and sets the top of memory.
@c(LMGetMemTop) public func lmGetMemTop() -> UnsafeMutableRawPointer? { globals.memTop }
@c(LMSetMemTop) public func lmSetMemTop(_ value: UnsafeMutableRawPointer?) { globals.memTop = value }

/// Tells and sets the end of the memory a program may use.
@c(LMGetBufPtr) public func lmGetBufPtr() -> UnsafeMutableRawPointer? { globals.bufPtr }
@c(LMSetBufPtr) public func lmSetBufPtr(_ value: UnsafeMutableRawPointer?) { globals.bufPtr = value }

/// Tells and sets the end of the heap.
@c(LMGetHeapEnd) public func lmGetHeapEnd() -> UnsafeMutableRawPointer? { globals.heapEnd }
@c(LMSetHeapEnd) public func lmSetHeapEnd(_ value: UnsafeMutableRawPointer?) { globals.heapEnd = value }

/// Tells and sets the kind of processor.
@c(LMGetCPUFlag) public func lmGetCPUFlag() -> UInt8 { globals.cpuFlag }
@c(LMSetCPUFlag) public func lmSetCPUFlag(_ value: UInt8) { globals.cpuFlag = value }

/// Tells and sets the seed of random numbers.
@c(LMGetRndSeed) public func lmGetRndSeed() -> Int32 { globals.rndSeed }
@c(LMSetRndSeed) public func lmSetRndSeed(_ value: Int32) { globals.rndSeed = value }

/// Tells and sets whether system events are on.
@c(LMGetSEvtEnb) public func lmGetSEvtEnb() -> UInt8 { globals.sEvtEnb }
@c(LMSetSEvtEnb) public func lmSetSEvtEnb(_ value: UInt8) { globals.sEvtEnb = value }

/// Tells and sets the drive of the system.
@c(LMGetBootDrive) public func lmGetBootDrive() -> Int16 { globals.bootDrive }
@c(LMSetBootDrive) public func lmSetBootDrive(_ value: Int16) { globals.bootDrive = value }

/// Tells and sets the volume of sound.
@c(LMGetSdVolume) public func lmGetSdVolume() -> UInt8 { globals.sdVolume }
@c(LMSetSdVolume) public func lmSetSdVolume(_ value: UInt8) { globals.sdVolume = value }

/// Tells and sets the sound that plays.
@c(LMGetSoundPtr) public func lmGetSoundPtr() -> UnsafeMutableRawPointer? { globals.soundPtr }
@c(LMSetSoundPtr) public func lmSetSoundPtr(_ value: UnsafeMutableRawPointer?) { globals.soundPtr = value }

/// Tells and sets the buffer of sound.
@c(LMGetSoundBase) public func lmGetSoundBase() -> UnsafeMutableRawPointer? { globals.soundBase }
@c(LMSetSoundBase) public func lmSetSoundBase(_ value: UnsafeMutableRawPointer?) { globals.soundBase = value }

/// Tells and sets the level of sound.
@c(LMGetSoundLevel) public func lmGetSoundLevel() -> UInt8 { globals.soundLevel }
@c(LMSetSoundLevel) public func lmSetSoundLevel(_ value: UInt8) { globals.soundLevel = value }

/// Tells and sets the pitch of sound.
@c(LMGetCurPitch) public func lmGetCurPitch() -> Int16 { globals.curPitch }
@c(LMSetCurPitch) public func lmSetCurPitch(_ value: Int16) { globals.curPitch = value }

/// Tells and sets the system's heap.
@c(LMGetSysZone) public func lmGetSysZone() -> UnsafeMutableRawPointer? { globals.sysZone }
@c(LMSetSysZone) public func lmSetSysZone(_ value: UnsafeMutableRawPointer?) { globals.sysZone = value }

/// Tells and sets the program's heap.
@c(LMGetApplZone) public func lmGetApplZone() -> UnsafeMutableRawPointer? { globals.applZone }
@c(LMSetApplZone) public func lmSetApplZone(_ value: UnsafeMutableRawPointer?) { globals.applZone = value }

/// Tells and sets whether keys make pictures of the screen.
@c(LMGetScrDmpEnb) public func lmGetScrDmpEnb() -> UInt8 { globals.scrDmpEnb }
@c(LMSetScrDmpEnb) public func lmSetScrDmpEnb(_ value: UInt8) { globals.scrDmpEnb = value }

/// Tells and sets the file number of the disk buffer.
@c(LMGetBufTgFNum) public func lmGetBufTgFNum() -> Int32 { globals.bufTgFNum }
@c(LMSetBufTgFNum) public func lmSetBufTgFNum(_ value: Int32) { globals.bufTgFNum = value }

/// Tells and sets the flags of the disk buffer.
@c(LMGetBufTgFFlg) public func lmGetBufTgFFlg() -> Int16 { globals.bufTgFFlg }
@c(LMSetBufTgFFlg) public func lmSetBufTgFFlg(_ value: Int16) { globals.bufTgFFlg = value }

/// Tells and sets the block of the disk buffer.
@c(LMGetBufTgFBkNum) public func lmGetBufTgFBkNum() -> Int16 { globals.bufTgFBkNum }
@c(LMSetBufTgFBkNum) public func lmSetBufTgFBkNum(_ value: Int16) { globals.bufTgFBkNum = value }

/// Tells and sets the date of the disk buffer.
@c(LMGetBufTgDate) public func lmGetBufTgDate() -> Int32 { globals.bufTgDate }
@c(LMSetBufTgDate) public func lmSetBufTgDate(_ value: Int32) { globals.bufTgDate = value }

/// Tells and sets the smallest stack.
@c(LMGetMinStack) public func lmGetMinStack() -> Int32 { globals.minStack }
@c(LMSetMinStack) public func lmSetMinStack(_ value: Int32) { globals.minStack = value }

/// Tells and sets the usual stack.
@c(LMGetDefltStack) public func lmGetDefltStack() -> Int32 { globals.defltStack }
@c(LMSetDefltStack) public func lmSetDefltStack(_ value: Int32) { globals.defltStack = value }

/// Tells and sets the block a grow zone function must keep.
@c(LMGetGZRootHnd) public func lmGetGZRootHnd() -> UnsafeMutableRawPointer? { globals.gZRootHnd }
@c(LMSetGZRootHnd) public func lmSetGZRootHnd(_ value: UnsafeMutableRawPointer?) { globals.gZRootHnd = value }

/// Tells and sets the block that moves as a heap grows.
@c(LMGetGZMoveHnd) public func lmGetGZMoveHnd() -> UnsafeMutableRawPointer? { globals.gZMoveHnd }
@c(LMSetGZMoveHnd) public func lmSetGZMoveHnd(_ value: UnsafeMutableRawPointer?) { globals.gZMoveHnd = value }

/// Tells and sets the function of other file systems.
@c(LMGetToExtFS) public func lmGetToExtFS() -> UnsafeMutableRawPointer? { globals.toExtFS }
@c(LMSetToExtFS) public func lmSetToExtFS(_ value: UnsafeMutableRawPointer?) { globals.toExtFS = value }

/// Tells and sets the function that keeps cursors.
@c(LMGetJStash) public func lmGetJStash() -> UnsafeMutableRawPointer? { globals.jStash }
@c(LMSetJStash) public func lmSetJStash(_ value: UnsafeMutableRawPointer?) { globals.jStash = value }

/// Tells and sets the program's resource file.
@c(LMGetCurApRefNum) public func lmGetCurApRefNum() -> Int16 { globals.curApRefNum }
@c(LMSetCurApRefNum) public func lmSetCurApRefNum(_ value: Int16) { globals.curApRefNum = value }

/// Tells and sets the base of the stack.
@c(LMGetCurStackBase) public func lmGetCurStackBase() -> UnsafeMutableRawPointer? { globals.curStackBase }
@c(LMSetCurStackBase) public func lmSetCurStackBase(_ value: UnsafeMutableRawPointer?) { globals.curStackBase = value }

/// Tells and sets the pages of the program's launch.
@c(LMGetCurPageOption) public func lmGetCurPageOption() -> Int16 { globals.curPageOption }
@c(LMSetCurPageOption) public func lmSetCurPageOption(_ value: Int16) { globals.curPageOption = value }

/// Tells and sets the result of printing.
@c(LMGetPrintErr) public func lmGetPrintErr() -> Int16 { globals.printErr }
@c(LMSetPrintErr) public func lmSetPrintErr(_ value: Int16) { globals.printErr = value }

/// Tells and sets the font of programs.
@c(LMGetApFontID) public func lmGetApFontID() -> Int16 { globals.apFontID }
@c(LMSetApFontID) public func lmSetApFontID(_ value: Int16) { globals.apFontID = value }

/// Tells and sets the number 0x00010001.
@c(LMGetOneOne) public func lmGetOneOne() -> Int32 { globals.oneOne }
@c(LMSetOneOne) public func lmSetOneOne(_ value: Int32) { globals.oneOne = value }

/// Tells and sets the number -1.
@c(LMGetMinusOne) public func lmGetMinusOne() -> Int32 { globals.minusOne }
@c(LMSetMinusOne) public func lmSetMinusOne(_ value: Int32) { globals.minusOne = value }

/// Tells and sets the system's resource file.
@c(LMGetSysMap) public func lmGetSysMap() -> Int16 { globals.sysMap }
@c(LMSetSysMap) public func lmSetSysMap(_ value: Int16) { globals.sysMap = value }

/// Tells and sets a passing ResLoad.
@c(LMGetTmpResLoad) public func lmGetTmpResLoad() -> UInt8 { globals.tmpResLoad }
@c(LMSetTmpResLoad) public func lmSetTmpResLoad(_ value: UInt8) { globals.tmpResLoad = value }

/// Tells and sets the international tables.
@c(LMGetIntlSpec) public func lmGetIntlSpec() -> UnsafeMutableRawPointer? { globals.intlSpec }
@c(LMSetIntlSpec) public func lmSetIntlSpec(_ value: UnsafeMutableRawPointer?) { globals.intlSpec = value }

/// Tells and sets the system font.
@c(LMGetSysFontFam) public func lmGetSysFontFam() -> Int16 { globals.sysFontFam }
@c(LMSetSysFontFam) public func lmSetSysFontFam(_ value: Int16) { globals.sysFontFam = value }

/// Tells and sets the size of the system font.
@c(LMGetSysFontSize) public func lmGetSysFontSize() -> Int16 { globals.sysFontSize }
@c(LMSetSysFontSize) public func lmSetSysFontSize(_ value: Int16) { globals.sysFontSize = value }

/// Tells and sets the highest place the heap came to.
@c(LMGetHighHeapMark) public func lmGetHighHeapMark() -> UnsafeMutableRawPointer? { globals.highHeapMark }
@c(LMSetHighHeapMark) public func lmSetHighHeapMark(_ value: UnsafeMutableRawPointer?) { globals.highHeapMark = value }

/// Tells and sets the lowest place the stack came to.
@c(LMGetStackLowPoint) public func lmGetStackLowPoint() -> UnsafeMutableRawPointer? { globals.stackLowPoint }
@c(LMSetStackLowPoint) public func lmSetStackLowPoint(_ value: UnsafeMutableRawPointer?) { globals.stackLowPoint = value }

/// Tells and sets the defaults of new HFS disks.
@c(LMGetDiskFormatingHFSDefaults) public func lmGetDiskFormatingHFSDefaults() -> UnsafeMutableRawPointer? { globals.diskFormatingHFSDefaults }
@c(LMSetDiskFormatingHFSDefaults) public func lmSetDiskFormatingHFSDefaults(_ value: UnsafeMutableRawPointer?) { globals.diskFormatingHFSDefaults = value }

/// Tells and sets what MemError gives.
@c(LMGetMemErr) public func lmGetMemErr() -> Int16 { MemoryManager.shared.lastError }
@c(LMSetMemErr) public func lmSetMemErr(_ value: Int16) { MemoryManager.shared.setLastError(value) }

/// Tells and sets a function of the second serial port's interrupts, of which there are eight.
@c(LMGetLvl2DT)
public func lmGetLvl2DT(_ number: Int16) -> UnsafeMutableRawPointer? {
    globals.level2Vectors.indices.contains(Int(number)) ? globals.level2Vectors[Int(number)] : nil
}
@c(LMSetLvl2DT)
public func lmSetLvl2DT(_ value: UnsafeMutableRawPointer?, _ number: Int16) {
    if globals.level2Vectors.indices.contains(Int(number)) { globals.level2Vectors[Int(number)] = value }
}

// MARK: The names and the scratch bytes

/// Tells and sets the program's name, which is its file's.
@c(LMGetCurApName) public func lmGetCurApName() -> UnsafeMutablePointer<UInt8>? { globals.currentName }
@c(LMSetCurApName) public func lmSetCurApName(_ name: UnsafePointer<UInt8>?) { copy(name, to: globals.currentName, capacity: 32) }

/// Tells and sets the name of the system's file.
@c(LMGetSysResName) public func lmGetSysResName() -> UnsafeMutablePointer<UInt8>? { globals.systemName }
@c(LMSetSysResName) public func lmSetSysResName(_ name: UnsafePointer<UInt8>?) { copy(name, to: globals.systemName, capacity: 16) }

/// Tells and sets the name of the Finder.
@c(LMGetFinderName) public func lmGetFinderName() -> UnsafeMutablePointer<UInt8>? { globals.finderName }
@c(LMSetFinderName) public func lmSetFinderName(_ name: UnsafePointer<UInt8>?) { copy(name, to: globals.finderName, capacity: 16) }

/// Tells where the eight scratch bytes are, and fills them.
@c(LMGetToolScratch) public func lmGetToolScratch() -> UnsafeMutableRawPointer? { globals.toolScratch }
@c(LMSetToolScratch) public func lmSetToolScratch(_ bytes: UnsafeRawPointer?) { if let bytes { memmove(globals.toolScratch, bytes, 8) } }
#endif

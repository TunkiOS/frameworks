// What older programs read of the system: OSUtils' queues, names and place, the Script Manager's variables, the
// low-memory globals, machine exceptions and the functions that swap the bytes of data.
import CarbonCorePrivate
import CoreFoundation
import Darwin
import Foundation

// MARK: - Queues

// A queue's header is packed: its flags, its first element and its last. An element starts with the next one.
private let firstElement = 2, lastElement = 10

private let queueLock = Locked(())

private func link(_ place: UnsafeMutableRawPointer) -> UnsafeMutableRawPointer? { place.loadUnaligned(as: UnsafeMutableRawPointer?.self) }
private func setLink(_ place: UnsafeMutableRawPointer, _ element: UnsafeMutableRawPointer?) { place.storeBytes(of: element, as: UnsafeMutableRawPointer?.self) }

/// Adds an element to the end of a queue.
@_cdecl("Enqueue")
public func Enqueue(_ qElement: UnsafeMutableRawPointer?, _ qHeader: UnsafeMutableRawPointer?) {
    guard let qElement, let qHeader else { return }
    queueLock.with { _ in
        setLink(qElement, nil)
        setLink(link(qHeader + lastElement) ?? qHeader + firstElement, qElement)
        setLink(qHeader + lastElement, qElement)
    }
}

/// Takes an element out of a queue; qErr when it isn't there. The element keeps its link.
@_cdecl("Dequeue")
public func Dequeue(_ qElement: UnsafeMutableRawPointer?, _ qHeader: UnsafeMutableRawPointer?) -> Int16 {
    guard let qElement, let qHeader else { return -1 }
    return queueLock.with { _ in
        var place = qHeader + firstElement, previous: UnsafeMutableRawPointer?
        while let element = link(place) {
            if element == qElement {
                setLink(place, link(element))
                if link(qHeader + lastElement) == element { setLink(qHeader + lastElement, previous) }
                return 0
            }
            previous = element
            place = element
        }
        return -1
    }
}

// MARK: - The user and the place

/// The name of the program's user, the short one or the full one.
@_cdecl("CSCopyUserName")
public func CSCopyUserName(_ useShortName: UInt8) -> Unmanaged<CFString>? {
    Unmanaged.passRetained((useShortName != 0 ? NSUserName() : NSFullUserName()) as CFString)
}

/// The computer's name.
@_cdecl("CSCopyMachineName")
public func CSCopyMachineName() -> Unmanaged<CFString>? {
    #if os(macOS)
    if let name = Host.current().localizedName { return Unmanaged.passRetained(name as CFString) }
    #endif
    return Unmanaged.passRetained(ProcessInfo.processInfo.hostName as CFString)
}

/// Whether the user's region measures in metric units.
@_cdecl("IsMetric")
public func IsMetric() -> UInt8 {
    CFLocaleGetValue(CFLocaleCopyCurrent(), .usesMetricSystem).map { CFBooleanGetValue(unsafeDowncast($0, to: CFBoolean.self)) } == true ? 1 : 0
}

/// Where the computer is, of which only the time zone is known.
///
/// QUIRK: the offset from Greenwich keeps its sign in the upper half of the long, while the top byte of the lower
/// half is 0x80 in summer time and 0 otherwise. Observed on macOS 27.0; pinned by TestSystem.
@_cdecl("ReadLocation")
public func ReadLocation(_ loc: UnsafeMutableRawPointer?) {
    guard let loc else { return }
    let zone = TimeZone.current
    let offset = Int64(zone.secondsFromGMT()) & ~0xFF00_0000 | (zone.isDaylightSavingTime() ? 0x8000_0000 : 0)
    loc.storeBytes(of: 0, as: UInt64.self)
    loc.storeBytes(of: offset, toByteOffset: 8, as: Int64.self)
}

// MARK: - The Script Manager's variables

/// The variables with an even number from 0 (smVersion) to 42 (smDefaultKeyScript).
///
/// QUIRK: which ones aren't 0 at first, and that a program can set them, was observed on macOS 27.0; pinned by
/// TestSystem. The keyboard layout's cache, 38, is 0 here.
private let scriptVariables = Locked([Int](unsafeUninitializedCapacity: 22) { values, count in
    values.initialize(repeating: 0)
    values[0] = 0x1000
    values[2] = 7
    for allOn in [5, 18, 21] { values[allOn] = 0xFF }
    count = 22
})

private func scriptVariable(_ selector: Int16) -> Int? { selector % 2 == 0 && (0...42).contains(selector) ? Int(selector) / 2 : nil }

/// One of the Script Manager's variables, 0 for a number that has none.
@_cdecl("GetScriptManagerVariable")
public func GetScriptManagerVariable(_ selector: Int16) -> Int { scriptVariable(selector).map { index in scriptVariables.with { $0[index] } } ?? 0 }

/// Sets one of the Script Manager's variables; smVerbNotFound for a number that has none.
@_cdecl("SetScriptManagerVariable")
public func SetScriptManagerVariable(_ selector: Int16, _ param: Int) -> Int16 {
    guard let index = scriptVariable(selector) else { return -1 }
    scriptVariables.with { $0[index] = param }
    return 0
}

// MARK: - Low-memory globals

/// The globals that are only numbers a program can set and read back.
///
/// QUIRK: their first values were observed on macOS 27.0; pinned by TestLowMemory.
private struct Globals {
    var applicationFont: Int16 = 3
    var bootDrive: Int16 = -100
    var systemFont: Int16 = 0
    var systemFontSize: Int16 = 13
    var systemMap: Int16 = 8
    var temporaryLoad: UInt8 = 0
    var internationalSpec: UnsafeMutableRawPointer?
}

nonisolated(unsafe) private let globals = Locked(Globals(internationalSpec: calloc(1, 64)))

/// The number of the application font.
@_cdecl("LMGetApFontID")
public func LMGetApFontID() -> Int16 { globals.with { $0.applicationFont } }

/// Sets the number of the application font.
@_cdecl("LMSetApFontID")
public func LMSetApFontID(_ value: Int16) { globals.with { $0.applicationFont = value } }

/// The volume the system started from.
@_cdecl("LMGetBootDrive")
public func LMGetBootDrive() -> Int16 { globals.with { $0.bootDrive } }

/// Sets the volume the system is said to have started from.
@_cdecl("LMSetBootDrive")
public func LMSetBootDrive(_ value: Int16) { globals.with { $0.bootDrive = value } }

/// The international resources in use.
@_cdecl("LMGetIntlSpec")
public func LMGetIntlSpec() -> UnsafeMutableRawPointer? { globals.with { $0.internationalSpec } }

/// Sets the international resources in use.
@_cdecl("LMSetIntlSpec")
public func LMSetIntlSpec(_ value: UnsafeMutableRawPointer?) { globals.with { $0.internationalSpec = value } }

/// The size of the system font.
@_cdecl("LMGetSysFontSize")
public func LMGetSysFontSize() -> Int16 { globals.with { $0.systemFontSize } }

/// Sets the size of the system font.
@_cdecl("LMSetSysFontSize")
public func LMSetSysFontSize(_ value: Int16) { globals.with { $0.systemFontSize = value } }

/// Sets the number of the system font.
@_cdecl("LMSetSysFontFam")
public func LMSetSysFontFam(_ value: Int16) { globals.with { $0.systemFont = value } }

/// The system's resource file.
@_cdecl("LMGetSysMap")
public func LMGetSysMap() -> Int16 { globals.with { $0.systemMap } }

/// Sets which resource file is said to be the system's.
@_cdecl("LMSetSysMap")
public func LMSetSysMap(_ value: Int16) { globals.with { $0.systemMap = value } }

/// Whether resources are loaded for the time being, whatever SetResLoad said.
@_cdecl("LMGetTmpResLoad")
public func LMGetTmpResLoad() -> UInt8 { globals.with { $0.temporaryLoad } }

/// Sets what LMGetTmpResLoad gives.
@_cdecl("LMSetTmpResLoad")
public func LMSetTmpResLoad(_ value: UInt8) { globals.with { $0.temporaryLoad = value } }

// MARK: - Exceptions

/// Installs the calling program's handler of machine exceptions, which is never called here.
///
/// QUIRK: the result is nil and no handler is kept. Observed on macOS 27.0; pinned by TestSystem.
@_cdecl("InstallExceptionHandler")
public func InstallExceptionHandler(_ theHandler: UnsafeRawPointer?) -> UnsafeRawPointer? { nil }

// MARK: - Swapping the bytes of data

private typealias FlipProc = @convention(c) (UInt32, UInt32, Int16, UnsafeMutableRawPointer?, UInt, UInt8, UnsafeMutableRawPointer?) -> Int32

private struct Flipper {
    var proc: UnsafeRawPointer?
    var refcon: UnsafeMutableRawPointer?
}

nonisolated(unsafe) private let flippers = Locked([UInt64: Flipper]())

private func flipper(_ domain: UInt32, _ type: UInt32) -> Flipper? { flippers.with { $0[UInt64(domain) << 32 | UInt64(type)] } }

private let handlerNotFound: Int32 = -1856

/// Sets the function that swaps the bytes of a type of data.
@_cdecl("CoreEndianInstallFlipper")
public func CoreEndianInstallFlipper(_ dataDomain: UInt32, _ dataType: UInt32, _ proc: UnsafeRawPointer?, _ refcon: UnsafeMutableRawPointer?) -> Int32 {
    flippers.with { $0[UInt64(dataDomain) << 32 | UInt64(dataType)] = Flipper(proc: proc, refcon: refcon) }
    return 0
}

/// The function that swaps the bytes of a type of data.
@_cdecl("CoreEndianGetFlipper")
public func CoreEndianGetFlipper(_ dataDomain: UInt32, _ dataType: UInt32, _ proc: UnsafeMutablePointer<UnsafeRawPointer?>?, _ refcon: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    guard let found = flipper(dataDomain, dataType) else { return handlerNotFound }
    proc?.pointee = found.proc
    refcon?.pointee = found.refcon
    return 0
}

/// Swaps the bytes of some data, by the function installed for its type.
@_cdecl("CoreEndianFlipData")
public func CoreEndianFlipData(_ dataDomain: UInt32, _ dataType: UInt32, _ id: Int16, _ data: UnsafeMutableRawPointer?, _ dataLen: UInt, _ currentlyNative: UInt8) -> Int32 {
    guard let found = flipper(dataDomain, dataType), let proc = found.proc else { return handlerNotFound }
    return unsafeBitCast(proc, to: FlipProc.self)(dataDomain, dataType, id, data, dataLen, currentlyNative, found.refcon)
}

// MARK: - Finding and replacing in a handle

/// Finds bytes in a handle from an offset on, and replaces them. Without bytes to find, a length says how many
/// bytes at the offset are replaced, all of them when it is below 0; without a replacement, nothing changes.
/// The result is the offset after the replacement, or where the bytes were found, or -1.
@_cdecl("Munger")
public func Munger(_ h: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ offset: Int, _ ptr1: UnsafeRawPointer?, _ len1: Int, _ ptr2: UnsafeRawPointer?, _ len2: Int) -> Int {
    guard var bytes = handleBytes(h), offset >= 0, offset <= bytes.count else { return -1 }
    var range = offset..<(len1 < 0 ? bytes.count : min(bytes.count, offset + len1))
    if let ptr1, len1 > 0 {
        let target = UnsafeRawBufferPointer(start: ptr1, count: len1)
        guard bytes.count - offset >= len1,
              let found = (offset...bytes.count - len1).first(where: { bytes[$0..<$0 + len1].elementsEqual(target) }) else { return -1 }
        range = found..<found + len1
    }
    guard let ptr2 else { return range.lowerBound }
    let replacement = UnsafeRawBufferPointer(start: ptr2, count: max(len2, 0))
    bytes.replaceSubrange(range, with: replacement)
    guard setHandleBytes(h, bytes) == 0 else { return -1 }
    return range.lowerBound + replacement.count
}

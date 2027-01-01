// Endian.h: the functions that swap the bytes of data from another processor, which a program installs by the data's type.
import CarbonCorePrivate

private typealias FlipProc = @convention(c) (UInt32, UInt32, Int16, UnsafeMutableRawPointer?, UInt, UInt8, UnsafeMutableRawPointer?) -> Int32

private struct Flipper {
    var proc: UnsafeRawPointer?
    var refcon: UnsafeMutableRawPointer?
}

nonisolated(unsafe) private let flippers = Locked([UInt64: Flipper]())

private func flipper(_ domain: UInt32, _ type: UInt32) -> Flipper? { flippers.with { $0[UInt64(domain) << 32 | UInt64(type)] } }

private let handlerNotFound: Int32 = -1856

/// The domain of resources.
private let resourceDomain: UInt32 = 0x7273_7263

/// A resource's bytes in the order of this processor, or in a file's, if the program installed a function for its type.
func swapResource(_ type: UInt32, _ id: Int16, _ bytes: [UInt8], reading: Bool) -> [UInt8] {
    var copy = bytes
    let status = copy.withUnsafeMutableBytes { CoreEndianFlipData(resourceDomain, type, id, $0.baseAddress, UInt($0.count), reading ? 0 : 1) }
    return status == 0 ? copy : bytes
}

/// Sets the function that swaps the bytes of a type of data.
@_cdecl("CoreEndianInstallFlipper")
public func CoreEndianInstallFlipper(_ dataDomain: UInt32, _ dataType: UInt32, _ proc: UnsafeRawPointer?, _ refcon: UnsafeMutableRawPointer?) -> Int32 {
    flippers.with { $0[UInt64(dataDomain) << 32 | UInt64(dataType)] = Flipper(proc: proc, refcon: refcon) }
    #if !canImport(Darwin) && _endian(little)
    // From now on resources are swapped as they are read and written.
    if dataDomain == resourceDomain { ResourceManager.shared.convert = swapResource }
    #endif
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

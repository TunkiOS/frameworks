// The File Manager's calls on volumes in the 32-bit CarbonCore off Apple
// platforms, over CarbonCorePrivate.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CarbonCorePrivate
import GraphiteCore

private var referenced: ReferencedFiles { ReferencedFiles.shared }

private let parameterError: Int16 = -50

private func result(_ body: () throws(MacError) -> Void) -> Int16 {
    do {
        try body()
        return 0
    } catch {
        return Int16(truncatingIfNeeded: error.code)
    }
}

@c(FSGetVolumeInfo)
public func fsGetVolumeInfo(_ volume: Int16, _ index: UInt, _ actual: UnsafeMutablePointer<Int16>?, _ which: UInt32, _ info: UnsafeMutableRawPointer?,
                            _ name: UnsafeMutableRawPointer?, _ top: UnsafeMutableRawPointer?) -> Int16 {
    result { () throws(MacError) in
        let found = try referenced.volume(volume, index: UInt32(index))
        actual?.pointee = found.number
        if let name {
            name.storeBytes(of: UInt16(found.name.count), as: UInt16.self)
            for (index, unit) in found.name.enumerated() { name.storeBytes(of: unit, toByteOffset: 2 + 2 * index, as: UInt16.self) }
        }
        if let top { found.top.store(in: top) }
        if let info { try referenced.volumeInformation(VolumeFields(rawValue: which), in: info) }
    }
}

@c(FSSetVolumeInfo)
public func fsSetVolumeInfo(_ volume: Int16, _ which: UInt32, _ info: UnsafeRawPointer?) -> Int16 {
    result { () throws(MacError) in try referenced.setVolumeInformation(volume, VolumeFields(rawValue: which)) }
}

@c(FSGetVolumeParms)
public func fsGetVolumeParms(_ volume: Int16, _ buffer: UnsafeMutableRawPointer?, _ size: UInt) -> Int32 {
    let found = result { () throws(MacError) in _ = try referenced.volume(volume, index: 0) }
    guard found == 0 else { return Int32(found) }
    guard let buffer else { return Int32(parameterError) }
    for (index, byte) in FileBlockCalls.volumeParameters.prefix(Int(clamping: size)).enumerated() { buffer.storeBytes(of: byte, toByteOffset: index, as: UInt8.self) }
    return 0
}

@c(FSFlushVolume)
public func fsFlushVolume(_ volume: Int16) -> Int32 {
    let found = result { () throws(MacError) in _ = try referenced.volume(volume, index: 0) }
    return Int32(found == 0 ? ClassicFiles.shared.flush(volume: volume, name: PascalString()) : found)
}
#endif

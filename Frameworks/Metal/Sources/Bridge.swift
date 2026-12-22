internal import MetalPrivate
import Foundation

@_cdecl("MTLMipmapLevels") func MTLMipmapLevels(_ width: UInt, _ height: UInt, _ depth: UInt) -> UInt {
    UInt(mipmapLevels(width: Int(width), height: Int(height), depth: Int(depth)))
}

@_cdecl("MTLTransferLength") func MTLTransferLength(_ format: UInt, _ width: UInt, _ height: UInt, _ depth: UInt, _ bytesPerRow: UInt, _ bytesPerImage: UInt) -> UInt {
    let format = PixelFormat(rawValue: Int(format)) ?? PixelFormat(rawValue: 1)!
    return UInt(format.transferLength(width: Int(width), height: Int(height), depth: Int(depth), bytesPerRow: Int(bytesPerRow), bytesPerImage: Int(bytesPerImage)))
}

@_cdecl("MTLTextureLength")
func MTLTextureLength(_ type: UInt, _ format: UInt, _ width: UInt, _ height: UInt, _ depth: UInt, _ levels: UInt, _ samples: UInt, _ length: UInt) -> UInt {
    // A cube, or an array of them, has six slices for each.
    let isCube = type == 5 || type == 6
    return UInt(textureLength(format: Int(format), width: Int(width), height: Int(height), depth: Int(depth), levels: Int(levels), samples: Int(samples),
                              slices: Int(length) * (isCube ? 6 : 1)))
}

@_cdecl("MTLConstantLength") func MTLConstantLength(_ type: UInt) -> UInt { UInt(constantLength(dataType: Int(type))) }

@_cdecl("MTLFamilyOfFeatureSet") func MTLFamilyOfFeatureSet(_ featureSet: UInt) -> Int { family(ofFeatureSet: Int(featureSet)) ?? 0 }

@_cdecl("MTLStandardSamplePositions") func MTLStandardSamplePositions(_ count: UInt, _ positions: UnsafeMutablePointer<Float>) -> ObjCBool {
    guard let standard = standardSamplePositions(count: Int(count)) else { return false }
    for (index, position) in standard.enumerated() { (positions[index * 2], positions[index * 2 + 1]) = (position.x, position.y) }
    return true
}

@_cdecl("MTLSignalCreate") func MTLSignalCreate() -> UnsafeMutableRawPointer { Unmanaged.passRetained(Signal() as AnyObject).toOpaque() }
@_cdecl("MTLSignalGetValue") func MTLSignalGetValue(_ signal: AnyObject) -> UInt64 { (signal as! Signal).value }
@_cdecl("MTLSignalSetValue") func MTLSignalSetValue(_ signal: AnyObject, _ value: UInt64) { (signal as! Signal).raise(to: value) }
@_cdecl("MTLSignalNotify") func MTLSignalNotify(_ signal: AnyObject, _ value: UInt64, _ block: @escaping @convention(block) @Sendable (UInt64) -> Void) {
    (signal as! Signal).notify(at: value) { block($0) }
}
@_cdecl("MTLSignalWait") func MTLSignalWait(_ signal: AnyObject, _ value: UInt64, _ milliseconds: UInt64) -> ObjCBool {
    ObjCBool((signal as! Signal).wait(for: value, milliseconds: milliseconds))
}

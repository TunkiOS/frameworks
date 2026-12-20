import CoreFoundation
import ColorSync
import CoreGraphicsPrivate
import Foundation

final class NativeColorSpace: NSObject {
    let descriptor: ColorSpaceDescriptor
    let base: NativeColorSpace?
    let table: [UInt8]
    let name: CFString?
    @objc(_cfTypeID) func cfTypeID() -> UInt { NativeGraphicsTypeID.colorSpace }

    init(_ descriptor: ColorSpaceDescriptor, base: NativeColorSpace? = nil, table: [UInt8] = []) {
        self.descriptor = descriptor
        self.base = base
        self.table = table
        self.name = descriptor.name.map { $0 as CFString }
    }

    var components: Int { descriptor.components }

    override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NativeColorSpace else { return false }
        return descriptor == other.descriptor && table == other.table && base == other.base
    }

    override var hash: Int {
        var hasher = Hasher()
        hasher.combine(descriptor)
        hasher.combine(table)
        hasher.combine(base?.hash)
        return hasher.finalize()
    }
}

func colorSpace(_ value: OpaquePointer?) -> NativeColorSpace? {
    value.map { Unmanaged<NativeColorSpace>.fromOpaque(UnsafeRawPointer($0)).takeUnretainedValue() }
}

private func makeColorSpace(_ descriptor: ColorSpaceDescriptor?, base: NativeColorSpace? = nil, table: [UInt8] = []) -> OpaquePointer? {
    guard let descriptor else { return nil }
    return OpaquePointer(Unmanaged.passRetained(NativeColorSpace(descriptor, base: base, table: table)).toOpaque())
}

@c(CGColorSpaceGetTypeID)
public func colorSpaceTypeID() -> UInt { NativeGraphicsTypeID.colorSpace }

@c(CGColorSpaceCreateDeviceRGB)
public func createDeviceRGB() -> OpaquePointer? { makeColorSpace(.device(model: 1)) }

@c(CGColorSpaceCreateDeviceGray)
public func createDeviceGray() -> OpaquePointer? { makeColorSpace(.device(model: 0)) }

@c(CGColorSpaceCreateDeviceCMYK)
public func createDeviceCMYK() -> OpaquePointer? { makeColorSpace(.device(model: 2)) }

@c(CGColorSpaceCreateWithName)
public func createNamedColorSpace(_ name: UnsafeRawPointer?) -> OpaquePointer? {
    guard let name else { return nil }
    return makeColorSpace(ColorSpaceDescriptor(named: Unmanaged<CFString>.fromOpaque(name).takeUnretainedValue() as String))
}

@c(CGColorSpaceRetain)
public func retainColorSpace(_ value: OpaquePointer?) -> OpaquePointer? {
    if let value { _ = Unmanaged<NativeColorSpace>.fromOpaque(UnsafeRawPointer(value)).retain() }
    return value
}

@c(CGColorSpaceRelease)
public func releaseColorSpace(_ value: OpaquePointer?) {
    if let value { Unmanaged<NativeColorSpace>.fromOpaque(UnsafeRawPointer(value)).release() }
}

@c(CGColorSpaceGetName)
public func colorSpaceName(_ value: OpaquePointer?) -> UnsafeMutableRawPointer? {
    colorSpace(value)?.name.map { Unmanaged.passUnretained($0).toOpaque() }
}

@c(CGColorSpaceCopyName)
public func copyColorSpaceName(_ value: OpaquePointer?) -> UnsafeMutableRawPointer? {
    colorSpace(value)?.name.map { Unmanaged.passRetained($0).toOpaque() }
}

@c(CGColorSpaceGetNumberOfComponents)
public func colorSpaceComponents(_ value: OpaquePointer?) -> Int { colorSpace(value)?.components ?? 0 }

@c(CGColorSpaceGetModel)
public func colorSpaceModel(_ value: OpaquePointer?) -> Int32 { colorSpace(value)?.descriptor.model ?? -1 }

private func bytes(_ data: UnsafeRawPointer?) -> [UInt8]? {
    guard let data else { return nil }
    let object = Unmanaged<AnyObject>.fromOpaque(data).takeUnretainedValue()
    if let provider = object as? NativeDataProvider { return provider.storage.data().map(Array.init) }
    if let data = object as? NSData { return Array(data as Data) }
    return nil
}

@c(CGColorSpaceCreateWithICCData)
public func createICCColorSpace(_ data: UnsafeRawPointer?) -> OpaquePointer? {
    guard let data = bytes(data) else { return nil }
    return makeColorSpace(ColorSpaceDescriptor(iccData: data))
}

@c(CGColorSpaceCreateWithICCProfile)
public func createICCProfileColorSpace(_ data: UnsafeRawPointer?) -> OpaquePointer? { createICCColorSpace(data) }

@c(CGColorSpaceCreateICCBased)
public func createICCBasedColorSpace(_ components: Int, _ range: UnsafePointer<Double>?, _ provider: OpaquePointer?, _ alternate: OpaquePointer?) -> OpaquePointer? {
    if let data = dataProvider(provider)?.storage.data(), let descriptor = ColorSpaceDescriptor(iccData: Array(data)),
       descriptor.components == components { return makeColorSpace(descriptor) }
    return retainColorSpace(alternate)
}

@c(CGColorSpaceCopyICCData)
public func copyICCData(_ value: OpaquePointer?) -> UnsafeMutableRawPointer? {
    colorSpace(value)?.descriptor.iccData.map { Unmanaged.passRetained(Data($0) as CFData).toOpaque() }
}

@c(CGColorSpaceCopyICCProfile)
public func copyICCProfile(_ value: OpaquePointer?) -> UnsafeMutableRawPointer? { copyICCData(value) }

@c(CGColorSpaceCreateCalibratedGray)
public func calibratedGray(_ white: UnsafePointer<Double>?, _ black: UnsafePointer<Double>?, _ gamma: Double) -> OpaquePointer? {
    guard white != nil, let profile = ICCProfiles.calibratedGray(gamma: gamma) else { return nil }
    return makeColorSpace(ColorSpaceDescriptor(model: 0, profile: profile))
}

@c(CGColorSpaceCreateCalibratedRGB)
public func calibratedRGB(_ white: UnsafePointer<Double>?, _ black: UnsafePointer<Double>?, _ gamma: UnsafePointer<Double>?, _ matrix: UnsafePointer<Double>?) -> OpaquePointer? {
    guard white != nil else { return nil }
    let values = gamma.map { Array(UnsafeBufferPointer(start: $0, count: 3)) } ?? [1, 1, 1]
    let matrix = matrix.map { Array(UnsafeBufferPointer(start: $0, count: 9)) }
    guard let profile = ICCProfiles.calibratedRGB(gamma: values, matrix: matrix) else { return nil }
    return makeColorSpace(ColorSpaceDescriptor(model: 1, profile: profile))
}

@c(CGColorSpaceCreateLab)
public func labColorSpace(_ white: UnsafePointer<Double>?, _ black: UnsafePointer<Double>?, _ range: UnsafePointer<Double>?) -> OpaquePointer? {
    guard white != nil else { return nil }
    return makeColorSpace(ColorSpaceDescriptor(model: 3))
}

@c(CGColorSpaceCreateIndexed)
public func indexedColorSpace(_ base: OpaquePointer?, _ lastIndex: Int, _ table: UnsafePointer<UInt8>?) -> OpaquePointer? {
    guard let base = colorSpace(base), base.descriptor.model != 5, base.descriptor.model != 6,
          (0...255).contains(lastIndex), let table else { return nil }
    let bytes = Array(UnsafeBufferPointer(start: table, count: (lastIndex + 1) * base.components))
    return makeColorSpace(ColorSpaceDescriptor(model: 5), base: base, table: bytes)
}

@c(CGColorSpaceCreatePattern)
public func patternColorSpace(_ base: OpaquePointer?) -> OpaquePointer? {
    let base = colorSpace(base)
    let descriptor = ColorSpaceDescriptor(model: 6, name: base == nil ? "kCGColorSpaceColoredPattern" : nil, components: base?.components ?? 0)
    return makeColorSpace(descriptor, base: base)
}

@c(CGColorSpaceGetBaseColorSpace)
public func baseColorSpace(_ value: OpaquePointer?) -> OpaquePointer? {
    colorSpace(value)?.base.map { OpaquePointer(Unmanaged.passUnretained($0).toOpaque()) }
}

@c(CGColorSpaceCopyBaseColorSpace)
public func copyBaseColorSpace(_ value: OpaquePointer?) -> OpaquePointer? {
    retainColorSpace(baseColorSpace(value))
}

@c(CGColorSpaceGetColorTableCount)
public func colorTableCount(_ value: OpaquePointer?) -> Int {
    guard let space = colorSpace(value), let base = space.base, base.components > 0 else { return 0 }
    return space.table.count / base.components
}

@c(CGColorSpaceGetColorTable)
public func colorTable(_ value: OpaquePointer?, _ table: UnsafeMutablePointer<UInt8>?) {
    guard let space = colorSpace(value), let table else { return }
    table.update(from: space.table, count: space.table.count)
}

@c(CGColorSpaceIsWideGamutRGB)
public func wideGamutColorSpace(_ value: OpaquePointer?) -> Bool { colorSpace(value)?.descriptor.isWideGamutRGB ?? false }

@c(CGColorSpaceIsHDR)
public func hdrColorSpace(_ value: OpaquePointer?) -> Bool { colorSpace(value)?.descriptor.isHDR ?? false }

@c(CGColorSpaceUsesITUR_2100TF)
public func itur2100ColorSpace(_ value: OpaquePointer?) -> Bool { colorSpace(value)?.descriptor.usesITUR2100TransferFunction ?? false }

@c(CGColorSpaceIsPQBased)
public func pqColorSpace(_ value: OpaquePointer?) -> Bool { colorSpace(value)?.descriptor.isPQBased ?? false }

@c(CGColorSpaceIsHLGBased)
public func hlgColorSpace(_ value: OpaquePointer?) -> Bool { colorSpace(value)?.descriptor.isHLGBased ?? false }

@c(CGColorSpaceSupportsOutput)
public func outputColorSpace(_ value: OpaquePointer?) -> Bool { colorSpace(value)?.descriptor.supportsOutput ?? false }

@c(CGColorSpaceUsesExtendedRange)
public func extendedRangeColorSpace(_ value: OpaquePointer?) -> Bool { colorSpace(value)?.descriptor.usesExtendedRange ?? false }

@c(CGColorSpaceCreateLinearized)
public func linearizedColorSpace(_ value: OpaquePointer?) -> OpaquePointer? {
    makeColorSpace(colorSpace(value)?.descriptor.linearized)
}

@c(CGColorSpaceCreateExtended)
public func extendedColorSpace(_ value: OpaquePointer?) -> OpaquePointer? {
    makeColorSpace(colorSpace(value)?.descriptor.extended)
}

@c(CGColorSpaceCreateExtendedLinearized)
public func extendedLinearizedColorSpace(_ value: OpaquePointer?) -> OpaquePointer? {
    makeColorSpace(colorSpace(value)?.descriptor.extendedLinearized)
}

@c(CGColorSpaceCreateCopyWithStandardRange)
public func standardRangeColorSpace(_ value: OpaquePointer?) -> OpaquePointer? {
    guard let space = colorSpace(value) else { return nil }
    if space.descriptor.standardRange == space.descriptor { return retainColorSpace(value) }
    return makeColorSpace(space.descriptor.standardRange)
}

private func propertyList(_ space: NativeColorSpace) -> AnyObject? {
    if let name = space.descriptor.propertyListName, space.descriptor.model != 6 { return name as NSString }
    if let profile = space.descriptor.profile { return Data(profile) as NSData }
    if space.descriptor.model == 5, let base = space.base, let baseList = propertyList(base), base.components > 0 {
        return ["kCGIndexedBaseColorSpaceKey": baseList,
                "kCGIndexedColorTableKey": Data(space.table),
                "kCGLastIndexKey": space.table.count / base.components - 1] as NSDictionary
    }
    return nil
}

@c(CGColorSpaceCopyPropertyList)
public func copyColorSpacePropertyList(_ value: OpaquePointer?) -> UnsafeMutableRawPointer? {
    colorSpace(value).flatMap(propertyList).map { Unmanaged.passRetained($0).toOpaque() }
}

private func spaceFromPropertyList(_ plist: AnyObject) -> NativeColorSpace? {
    if let name = plist as? String, let descriptor = ColorSpaceDescriptor(named: name) {
        return NativeColorSpace(descriptor)
    }
    if let data = plist as? Data, let descriptor = ColorSpaceDescriptor(iccData: Array(data)) {
        return NativeColorSpace(descriptor)
    }
    guard let dict = plist as? NSDictionary, let baseList = dict["kCGIndexedBaseColorSpaceKey"],
          let base = spaceFromPropertyList(baseList as AnyObject), let table = dict["kCGIndexedColorTableKey"] as? Data,
          let lastIndex = dict["kCGLastIndexKey"] as? Int, (0...255).contains(lastIndex),
          table.count == (lastIndex + 1) * base.components else { return nil }
    return NativeColorSpace(ColorSpaceDescriptor(model: 5), base: base, table: Array(table))
}

@c(CGColorSpaceCreateWithPropertyList)
public func createColorSpacePropertyList(_ value: UnsafeRawPointer?) -> OpaquePointer? {
    guard let value, let space = spaceFromPropertyList(Unmanaged<AnyObject>.fromOpaque(value).takeUnretainedValue()) else { return nil }
    return OpaquePointer(Unmanaged.passRetained(space).toOpaque())
}

@c(CGColorSpaceCreateWithColorSyncProfile)
public func colorSyncColorSpace(_ profile: UnsafeRawPointer?, _ options: UnsafeRawPointer?) -> OpaquePointer? {
    guard let profile else { return nil }
    let value = Unmanaged<ColorSyncProfile>.fromOpaque(profile).takeUnretainedValue()
    guard let data = ColorSyncProfileCopyData(value, nil)?.takeRetainedValue() else { return nil }
    return makeColorSpace(ColorSpaceDescriptor(iccData: Array(data as Data)))
}

@c(CGColorSpaceCreateWithPlatformColorSpace)
public func platformColorSpace(_ value: UnsafeRawPointer?) -> OpaquePointer? { nil }

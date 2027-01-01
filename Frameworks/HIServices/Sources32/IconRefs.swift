// Icon Services for the 32-bit processors, where Icons.h declared all of it:
// IconRefs registered by creator and type, counted by their owners,
// overridden, composited and varied, what they have, plotting and hit testing
// them, and icon files.
//
// An IconRef is the address of one of Graphite's icon references, in the table
// that a process shares (`IconReferenceTable.shared`), whose registry follows
// Mac OS X 10.5.8. What is here finds the files, reads the resources and
// handles, and draws: in the current port through Graphite's QuickDraw, and in
// a context through Core Graphics (Icons.c).
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import Foundation
import Graphite2D
import GraphiteCore
import GraphiteQuickDrawABI

private let noError: Int16 = 0
private let parameterError: Int16 = -50
private let fileNotFound: Int16 = -43
private let memoryFull: Int16 = -108
private let noMaskFound: Int16 = -1000
private let invalidIconRef: Int16 = -2580
private let noSuchIcon: Int16 = -2581
private let noIconDataAvailable: Int16 = -2582
/// resourceNotFoundErr, which Mac OS X 10.5.8 answers for a file with no icon resources of an ID.
private let resourceNotFound: Int16 = -5012

// CarbonCore's.
@_silgen_name("FSRefMakePath")
private func makePath(_ ref: UnsafeRawPointer?, _ path: UnsafeMutablePointer<UInt8>?, _ size: UInt32) -> Int32
@_silgen_name("FSpMakeFSRef")
private func makeRef(_ spec: UnsafeRawPointer?, _ ref: UnsafeMutableRawPointer?) -> Int16
@_silgen_name("FSpCreate")
private func createFile(_ spec: UnsafeRawPointer?, _ creator: UInt32, _ type: UInt32, _ script: Int16) -> Int16
@_silgen_name("FSpOpenResFile")
private func openResourceFile(_ spec: UnsafeRawPointer?, _ permission: Int8) -> Int16
@_silgen_name("CurResFile")
private func currentResourceFile() -> Int16
@_silgen_name("UseResFile")
private func useResourceFile(_ reference: Int16)
@_silgen_name("CloseResFile")
private func closeResourceFile(_ reference: Int16)
@_silgen_name("Get1Resource")
private func getOneResource(_ type: UInt32, _ id: Int16) -> UnsafeMutableRawPointer?

// Icons.c's, which draws pixels in a context.
@_silgen_name("HIServicesDrawIconPixels")
private func drawPixels(_ context: UnsafeMutableRawPointer, _ rect: UnsafePointer<Float>, _ pixels: UnsafePointer<UInt8>, _ width: Int, _ height: Int) -> UInt8

/// An IconRef.
public typealias IconReferencePointer = UnsafeMutableRawPointer

private let icons = IconReferenceTable.shared

private func address(_ icon: IconReferencePointer?) -> UInt { UInt(bitPattern: icon) }

private func result(_ body: () throws(MacError) -> Void) -> Int16 {
    do {
        try body()
        return noError
    } catch {
        return Int16(truncatingIfNeeded: error.code)
    }
}

/// Hands out the IconRef of a reference the registry makes or finds.
private func give(_ icon: UnsafeMutablePointer<IconReferencePointer?>?, _ make: (IconRegistry) throws(MacError) -> IconReference) -> Int16 {
    guard let icon else { return parameterError }
    return result { () throws(MacError) in icon.pointee = IconReferencePointer(bitPattern: try icons.address(of: make)) }
}

/// Runs `body` with a valid IconRef's reference; nil for any other.
private func read<Result>(_ icon: IconReferencePointer?, _ body: (IconReference) -> Result) -> Result? {
    try? icons.with(address(icon)) { reference, _ in body(reference) }
}

// MARK: Files

/// An FSRef's path.
private func path(ofRef ref: UnsafeRawPointer?) -> String? {
    guard let ref else { return nil }
    var buffer = [UInt8](repeating: 0, count: 1024)
    guard makePath(ref, &buffer, UInt32(buffer.count)) == 0 else { return nil }
    return String(decoding: buffer.prefix { $0 != 0 }, as: UTF8.self)
}

/// The path of an FSSpec's file, which has to be there.
private func path(ofSpec spec: UnsafeRawPointer?) -> String? {
    guard let spec else { return nil }
    var ref = [UInt8](repeating: 0, count: 80)
    guard ref.withUnsafeMutableBytes({ makeRef(spec, $0.baseAddress) }) == 0 else { return nil }
    return ref.withUnsafeBytes { path(ofRef: $0.baseAddress) }
}

/// The icon family in a .icns file: fnfErr with no file, paramErr if it isn't one.
private func readFamily(_ path: String?) throws(MacError) -> IconFamily {
    guard let path, let data = FileManager.default.contents(atPath: path) else { throw .fileNotFound }
    do { return try IconFamily(icns: data) } catch { throw .parameter }
}

/// The icon resources of an ID in a file's resource fork, as GetIconSuite would take them; nil if it has none.
private func resourceFamily(_ spec: UnsafeRawPointer?, _ id: Int16) -> IconFamily? {
    let current = currentResourceFile()
    let file = openResourceFile(spec, 1)
    guard file != -1 else { return nil }
    defer {
        closeResourceFile(file)
        useResourceFile(current)
    }
    useResourceFile(file)
    var family = IconFamily()
    for (type, _) in IconKind.suiteTypes {
        if let resource = getOneResource(type.rawValue, id) { family.setData(IconSupport.bytes(of: resource), for: type) }
    }
    return family.members.isEmpty ? nil : family
}

// MARK: Getting IconRefs

/// GetIconRef: the IconRef registered under a creator and type, or a generic one; either gains an owner.
@c(GetIconRef)
public func getIconRef(_ volume: Int16, _ creator: UInt32, _ type: UInt32, _ icon: UnsafeMutablePointer<IconReferencePointer?>?) -> Int16 {
    give(icon) { $0.reference(creator: GraphiteCore.FourCharCode(creator), type: GraphiteCore.FourCharCode(type)) }
}

/// GetIconRefFromTypeInfo: as GetIconRef for the creator and type. Extensions and MIME types find nothing here.
@c(GetIconRefFromTypeInfo)
public func getIconRefFromTypeInfo(_ creator: UInt32, _ type: UInt32, _ fileExtension: UnsafeRawPointer?, _ mimeType: UnsafeRawPointer?,
                                   _ usage: UInt32, _ icon: UnsafeMutablePointer<IconReferencePointer?>?) -> Int16 {
    getIconRef(0, creator, type, icon)
}

/// GetIconRefFromFolder: the generic folder's IconRef, whatever the folder.
@c(GetIconRefFromFolder)
public func getIconRefFromFolder(_ volume: Int16, _ parent: Int32, _ folder: Int32, _ attributes: Int8, _ access: Int8,
                                 _ icon: UnsafeMutablePointer<IconReferencePointer?>?) -> Int16 {
    getIconRef(volume, GraphiteCore.FourCharCode("macs").rawValue, GraphiteCore.FourCharCode("fldr").rawValue, icon)
}

/// GetIconRefFromComponent: a generic IconRef, since there are no components' icons here.
@c(GetIconRefFromComponent)
public func getIconRefFromComponent(_ component: UnsafeRawPointer?, _ icon: UnsafeMutablePointer<IconReferencePointer?>?) -> Int32 {
    Int32(getIconRef(0, 0, 0, icon))
}

/// A new IconRef of the icon an item has of its own: noSuchIconErr for one with none.
private func giveIcon(ofItemAt path: String?, _ icon: UnsafeMutablePointer<IconReferencePointer?>?, _ label: UnsafeMutablePointer<Int16>?) -> Int16 {
    guard let icon else { return parameterError }
    icon.pointee = nil
    label?.pointee = 0
    guard let path else { return fileNotFound }
    guard let family = IconFamily(ofItemAt: path) else { return noSuchIcon }
    return give(icon) { $0.reference(family: family) }
}

/// GetIconRefFromFileInfo: an IconRef of a file's own icon (its custom icon, its bundle's, or the .icns file it is), and
/// label 0. The name and catalog information aren't looked at.
@c(GetIconRefFromFileInfo)
public func getIconRefFromFileInfo(_ ref: UnsafeRawPointer?, _ nameLength: UInt, _ name: UnsafePointer<UInt16>?, _ whichInfo: UInt32,
                                   _ catalogInfo: UnsafeRawPointer?, _ usage: UInt32, _ icon: UnsafeMutablePointer<IconReferencePointer?>?,
                                   _ label: UnsafeMutablePointer<Int16>?) -> Int32 {
    Int32(giveIcon(ofItemAt: path(ofRef: ref), icon, label))
}

/// GetIconRefFromFile: as GetIconRefFromFileInfo, for an FSSpec.
@c(GetIconRefFromFile)
public func getIconRefFromFile(_ spec: UnsafeRawPointer?, _ icon: UnsafeMutablePointer<IconReferencePointer?>?,
                               _ label: UnsafeMutablePointer<Int16>?) -> Int16 {
    giveIcon(ofItemAt: path(ofSpec: spec), icon, label)
}

/// GetIconRefFromIconFamilyPtr: a new IconRef of an icon family's bytes, noIconDataAvailableErr for bytes that aren't one.
@c(GetIconRefFromIconFamilyPtr)
public func getIconRefFromIconFamilyPtr(_ bytes: UnsafeRawPointer?, _ size: Int, _ icon: UnsafeMutablePointer<IconReferencePointer?>?) -> Int32 {
    guard icon != nil else { return Int32(parameterError) }
    guard let bytes, size >= 8, let family = try? IconFamily(icns: UnsafeRawBufferPointer(start: bytes, count: size)) else {
        return Int32(noIconDataAvailable)
    }
    return Int32(give(icon) { $0.reference(family: family) })
}

// MARK: Registering

private func register(_ family: IconFamily, _ creator: UInt32, _ type: UInt32, _ icon: UnsafeMutablePointer<IconReferencePointer?>?,
                      file: String? = nil) -> Int16 {
    let creator = GraphiteCore.FourCharCode(creator), type = GraphiteCore.FourCharCode(type)
    let made = result { () throws(MacError) in
        let address = try icons.address { registry in
            file.map { registry.register(file: $0, family: family, creator: creator, type: type) }
                ?? registry.register(family, creator: creator, type: type)
        }
        icon?.pointee = IconReferencePointer(bitPattern: address)
    }
    return made
}

/// RegisterIconRefFromIconFamily: a new IconRef of the family under a creator and type, in place of any before.
@c(RegisterIconRefFromIconFamily)
public func registerIconRefFromIconFamily(_ creator: UInt32, _ type: UInt32, _ family: UnsafeMutableRawPointer?,
                                          _ icon: UnsafeMutablePointer<IconReferencePointer?>?) -> Int16 {
    guard let parsed = IconSupport.family(in: family) else { return noIconDataAvailable }
    return register(parsed, creator, type, icon)
}

/// RegisterIconRefFromResource: the same, of a file's icon resources of an ID.
@c(RegisterIconRefFromResource)
public func registerIconRefFromResource(_ creator: UInt32, _ type: UInt32, _ spec: UnsafeRawPointer?, _ id: Int16,
                                        _ icon: UnsafeMutablePointer<IconReferencePointer?>?) -> Int16 {
    guard let family = resourceFamily(spec, id) else { return resourceNotFound }
    return register(family, creator, type, icon)
}

private func registerFile(_ path: String?, _ creator: UInt32, _ type: UInt32, _ icon: UnsafeMutablePointer<IconReferencePointer?>?) -> Int16 {
    do {
        return register(try readFamily(path), creator, type, icon, file: path)
    } catch {
        return Int16(truncatingIfNeeded: error.code)
    }
}

/// RegisterIconRefFromFSRef: the same, of a .icns file; a file registered before gives its IconRef again.
@c(RegisterIconRefFromFSRef)
public func registerIconRefFromFSRef(_ creator: UInt32, _ type: UInt32, _ ref: UnsafeRawPointer?,
                                     _ icon: UnsafeMutablePointer<IconReferencePointer?>?) -> Int32 {
    Int32(registerFile(path(ofRef: ref), creator, type, icon))
}

/// RegisterIconRefFromIconFile: as RegisterIconRefFromFSRef, for an FSSpec.
@c(RegisterIconRefFromIconFile)
public func registerIconRefFromIconFile(_ creator: UInt32, _ type: UInt32, _ spec: UnsafeRawPointer?,
                                        _ icon: UnsafeMutablePointer<IconReferencePointer?>?) -> Int16 {
    registerFile(path(ofSpec: spec), creator, type, icon)
}

/// UnregisterIconRef: the IconRef of a creator and type is invalid from then on; noSuchIconErr with none registered.
@c(UnregisterIconRef)
public func unregisterIconRef(_ creator: UInt32, _ type: UInt32) -> Int16 {
    result { () throws(MacError) in
        try icons.withRegistry { (registry) throws(MacError) in
            try registry.unregister(creator: GraphiteCore.FourCharCode(creator), type: GraphiteCore.FourCharCode(type))
        }
    }
}

// MARK: Owners

/// GetIconRefOwners.
@c(GetIconRefOwners)
public func getIconRefOwners(_ icon: IconReferencePointer?, _ owners: UnsafeMutablePointer<UInt16>?) -> Int16 {
    result { () throws(MacError) in
        let count = try icons.with(address(icon)) { reference, _ in reference.owners }
        owners?.pointee = count
    }
}

/// AcquireIconRef: one more owner.
@c(AcquireIconRef)
public func acquireIconRef(_ icon: IconReferencePointer?) -> Int16 {
    result { () throws(MacError) in try icons.with(address(icon)) { (reference, registry) throws(MacError) in try registry.acquire(reference) } }
}

/// ReleaseIconRef: one owner fewer; the last one's release makes the IconRef invalid.
@c(ReleaseIconRef)
public func releaseIconRef(_ icon: IconReferencePointer?) -> Int16 {
    result { () throws(MacError) in try icons.with(address(icon)) { (reference, registry) throws(MacError) in try registry.release(reference) } }
}

/// IsValidIconRef.
@c(IsValidIconRef)
public func isValidIconRef(_ icon: IconReferencePointer?) -> UInt8 { icons.isValid(address(icon)) ? 1 : 0 }

// MARK: Overrides, composites and variants

private func override(_ icon: IconReferencePointer?, with family: IconFamily) -> Int16 {
    result { () throws(MacError) in
        try icons.with(address(icon)) { (reference, registry) throws(MacError) in try registry.override(reference, with: family) }
    }
}

/// OverrideIconRef: an IconRef draws with another's data until RemoveIconRefOverride.
@c(OverrideIconRef)
public func overrideIconRef(_ icon: IconReferencePointer?, _ newIcon: IconReferencePointer?) -> Int16 {
    guard let family = read(newIcon, { $0.data }) else { return invalidIconRef }
    return override(icon, with: family)
}

/// OverrideIconRefFromResource: the same, with a file's icon resources of an ID.
@c(OverrideIconRefFromResource)
public func overrideIconRefFromResource(_ icon: IconReferencePointer?, _ spec: UnsafeRawPointer?, _ id: Int16) -> Int16 {
    guard let family = resourceFamily(spec, id) else { return icons.isValid(address(icon)) ? resourceNotFound : invalidIconRef }
    return override(icon, with: family)
}

/// RemoveIconRefOverride: noErr whether or not the IconRef had one.
@c(RemoveIconRefOverride)
public func removeIconRefOverride(_ icon: IconReferencePointer?) -> Int16 {
    result { () throws(MacError) in
        try icons.with(address(icon)) { (reference, registry) throws(MacError) in try registry.removeOverride(reference) }
    }
}

/// UpdateIconRef: noSuchIconErr for a registered icon, which has nothing to read again.
@c(UpdateIconRef)
public func updateIconRef(_ icon: IconReferencePointer?) -> Int16 {
    result { () throws(MacError) in try icons.with(address(icon)) { (reference, registry) throws(MacError) in try registry.update(reference) } }
}

/// CompositeIconRef: a new IconRef that draws one icon over another, each of which gains an owner.
@c(CompositeIconRef)
public func compositeIconRef(_ background: IconReferencePointer?, _ foreground: IconReferencePointer?,
                             _ composite: UnsafeMutablePointer<IconReferencePointer?>?) -> Int16 {
    guard let composite else { return parameterError }
    return result { () throws(MacError) in
        composite.pointee = IconReferencePointer(bitPattern: try icons.composite(background: address(background), foreground: address(foreground)))
    }
}

/// IsIconRefComposite: a composite's two IconRefs, NULL for both of an IconRef that isn't one.
@c(IsIconRefComposite)
public func isIconRefComposite(_ icon: IconReferencePointer?, _ background: UnsafeMutablePointer<IconReferencePointer?>?,
                               _ foreground: UnsafeMutablePointer<IconReferencePointer?>?) -> Int16 {
    result { () throws(MacError) in
        let parts = try icons.parts(of: address(icon))
        background?.pointee = parts.flatMap { IconReferencePointer(bitPattern: $0.background) }
        foreground?.pointee = parts.flatMap { IconReferencePointer(bitPattern: $0.foreground) }
    }
}

/// GetIconRefVariant: the IconRef to plot a variant with, which gains an owner, and the transform to plot it with. NULL
/// for an IconRef that isn't valid.
@c(GetIconRefVariant)
public func getIconRefVariant(_ icon: IconReferencePointer?, _ variant: UInt32, _ transform: UnsafeMutablePointer<Int16>?) -> IconReferencePointer? {
    guard let (made, with) = try? icons.variant(of: address(icon), kind: GraphiteCore.FourCharCode(variant)) else { return nil }
    transform?.pointee = with.rawValue
    return IconReferencePointer(bitPattern: made)
}

// MARK: What an IconRef has

/// GetIconSizesFromIconRef: the selector's bits that the IconRef has data for.
@c(GetIconSizesFromIconRef)
public func getIconSizesFromIconRef(_ selector: UInt32, _ sizes: UnsafeMutablePointer<UInt32>?, _ usage: UInt32, _ icon: IconReferencePointer?) -> Int16 {
    guard let found = read(icon, { $0.sizes(IconSelector(rawValue: selector)).rawValue }) else { return invalidIconRef }
    sizes?.pointee = found
    return noError
}

/// IsDataAvailableInIconRef.
@c(IsDataAvailableInIconRef)
public func isDataAvailableInIconRef(_ type: UInt32, _ icon: IconReferencePointer?) -> UInt8 {
    read(icon) { $0.hasData(GraphiteCore.FourCharCode(type)) } == true ? 1 : 0
}

/// IsIconRefMaskEmpty: whether the IconRef has no mask of any size, as one that isn't valid hasn't.
@c(IsIconRefMaskEmpty)
public func isIconRefMaskEmpty(_ icon: IconReferencePointer?) -> UInt8 { read(icon) { $0.isMaskEmpty } ?? true ? 1 : 0 }

/// IconRefToIconFamily: a new icon family of the members of the selector's sizes.
@c(IconRefToIconFamily)
public func iconRefToIconFamily(_ icon: IconReferencePointer?, _ selector: UInt32, _ family: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int16 {
    guard let family else { return parameterError }
    family.pointee = nil
    guard let made = read(icon, { $0.family(IconSelector(rawValue: selector)) }) else { return invalidIconRef }
    guard let handle = IconSupport.handle(of: made.icnsBytes) else { return memoryFull }
    family.pointee = handle
    return noError
}

// MARK: Plotting and hit testing

/// PlotIconRef: plots the IconRef in the current port, a composite's background and then its foreground.
/// noMaskFoundErr for one with nothing to plot, unless it is a composite.
@c(PlotIconRef)
public func plotIconRef(_ rect: IconRectangle?, _ alignment: Int16, _ transform: Int16, _ usage: UInt32, _ icon: IconReferencePointer?) -> Int16 {
    guard let rect else { return parameterError }
    let area = IconSupport.rectangle(rect)
    let found = read(icon) { reference in
        (reference.plots(in: area, alignment: IconAlignment(rawValue: alignment), transform: IconTransform(rawValue: transform)),
         reference.composite != nil)
    }
    guard let (plots, isComposite) = found else { return invalidIconRef }
    for plot in plots { QuickDrawPorts.draw(plot) }
    return plots.isEmpty && !isComposite ? noMaskFound : noError
}

/// PtInIconRef: whether a point is on the icon's mask.
@c(PtInIconRef)
public func pointInIconRef(_ point: UnsafePointer<Int16>?, _ rect: IconRectangle?, _ alignment: Int16, _ usage: UInt32,
                           _ icon: IconReferencePointer?) -> UInt8 {
    guard let point, let rect else { return 0 }
    let at = GraphiteCore.Point(v: point[0], h: point[1]), area = IconSupport.rectangle(rect)
    return read(icon) { IconDrawing.contains(at, iconRect: area, alignment: IconAlignment(rawValue: alignment), data: $0.plottingData) } == true ? 1 : 0
}

/// RectInIconRef: whether any of a rectangle is on the icon's mask.
@c(RectInIconRef)
public func rectInIconRef(_ test: IconRectangle?, _ rect: IconRectangle?, _ alignment: Int16, _ usage: UInt32, _ icon: IconReferencePointer?) -> UInt8 {
    guard let test, let rect else { return 0 }
    let tested = IconSupport.rectangle(test), area = IconSupport.rectangle(rect)
    let hit = read(icon) { IconDrawing.intersects(tested, iconRect: area, alignment: IconAlignment(rawValue: alignment), data: $0.plottingData) }
    return hit == true ? 1 : 0
}

/// IconRefToRgn: makes a region the icon's mask, and empty for an icon with none.
@c(IconRefToRgn)
public func iconRefToRgn(_ region: UnsafeMutableRawPointer?, _ rect: IconRectangle?, _ alignment: Int16, _ usage: UInt32,
                         _ icon: IconReferencePointer?) -> Int16 {
    guard let region, let rect else { return parameterError }
    let area = IconSupport.rectangle(rect)
    guard let mask = read(icon, { $0.maskRegion(in: area, alignment: IconAlignment(rawValue: alignment)) }) else { return invalidIconRef }
    QuickDrawPorts.setRegion(region, to: mask ?? Graphite2D.Region())
    return noError
}

// MARK: Core Graphics' coordinates

private func whole(_ value: Float) -> Int16 { Int16(clamping: Int(value.rounded(.down))) }

/// A CGRect as the QuickDraw rectangle of the pixels it starts in.
private func rectangle(_ rect: UnsafePointer<Float>?) -> GraphiteCore.Rect? {
    guard let rect, rect[0].isFinite, rect[1].isFinite, rect[2].isFinite, rect[3].isFinite else { return nil }
    return GraphiteCore.Rect(top: whole(rect[1]), left: whole(rect[0]), bottom: whole(rect[1] + rect[3]), right: whole(rect[0] + rect[2]))
}

/// IconRefContainsCGPoint: PtInIconRef for Core Graphics' point and rectangle.
@c(IconRefContainsCGPoint)
public func iconRefContains(_ point: UnsafePointer<Float>?, _ rect: UnsafePointer<Float>?, _ alignment: Int16, _ usage: UInt32,
                            _ icon: IconReferencePointer?) -> UInt8 {
    guard let point, point[0].isFinite, point[1].isFinite, let area = rectangle(rect) else { return 0 }
    let at = GraphiteCore.Point(v: whole(point[1]), h: whole(point[0]))
    return read(icon) { IconDrawing.contains(at, iconRect: area, alignment: IconAlignment(rawValue: alignment), data: $0.plottingData) } == true ? 1 : 0
}

/// IconRefIntersectsCGRect: RectInIconRef for Core Graphics' rectangles.
@c(IconRefIntersectsCGRect)
public func iconRefIntersects(_ test: UnsafePointer<Float>?, _ rect: UnsafePointer<Float>?, _ alignment: Int16, _ usage: UInt32,
                              _ icon: IconReferencePointer?) -> UInt8 {
    guard let tested = rectangle(test), let area = rectangle(rect) else { return 0 }
    let hit = read(icon) { IconDrawing.intersects(tested, iconRect: area, alignment: IconAlignment(rawValue: alignment), data: $0.plottingData) }
    return hit == true ? 1 : 0
}

/// IconRefToHIShape: a new shape of the icon's mask, empty for an icon with none; NULL for an IconRef that isn't valid.
@c(IconRefToHIShape)
public func iconRefToShape(_ rect: UnsafePointer<Float>?, _ alignment: Int16, _ usage: UInt32, _ icon: IconReferencePointer?) -> ShapeReference? {
    guard let area = rectangle(rect),
          let mask = read(icon, { IconDrawing.region(iconRect: area, alignment: IconAlignment(rawValue: alignment), data: $0.plottingData) }) else {
        return nil
    }
    return shapeObject(of: mask ?? Graphite2D.Region())
}

/// PlotIconRefInContext: draws the IconRef in a rectangle of a Core Graphics context, a composite's background and then
/// its foreground, each as an image. noSuchIconErr for an icon with nothing to plot. The label color and the flags
/// aren't looked at.
@c(PlotIconRefInContext)
public func plotIconRefInContext(_ context: UnsafeMutableRawPointer?, _ rect: UnsafePointer<Float>?, _ alignment: Int16, _ transform: Int16,
                                 _ labelColor: UnsafeRawPointer?, _ flags: UInt32, _ icon: IconReferencePointer?) -> Int32 {
    guard icons.isValid(address(icon)) else { return Int32(invalidIconRef) }
    guard let context, let rect, rect[2].isFinite, rect[3].isFinite else { return Int32(parameterError) }
    let width = Int(rect[2].rounded()), height = Int(rect[3].rounded())
    guard width > 0, height > 0, width <= 4096, height <= 4096 else { return Int32(parameterError) }
    let area = GraphiteCore.Rect(top: 0, left: 0, bottom: Int16(height), right: Int16(width))
    let found = read(icon) { $0.plots(in: area, alignment: IconAlignment(rawValue: alignment), transform: IconTransform(rawValue: transform)) }
    guard let plots = found else { return Int32(invalidIconRef) }
    var drawn = false
    for plot in plots {
        let columns = plot.bounds.width, rows = plot.bounds.height
        guard columns > 0, rows > 0 else { continue }
        // Alpha first and the colors multiplied by it, as Core Graphics takes an image's pixels.
        var pixels = [UInt8](repeating: 0, count: columns * rows * 4)
        for row in 0 ..< rows {
            for column in 0 ..< columns {
                let value = plot.image.value(column: column, row: row), alpha = value >> 24
                let at = (row * columns + column) * 4
                pixels[at] = UInt8(alpha)
                for (index, shift) in [16, 8, 0].enumerated() {
                    pixels[at + 1 + index] = UInt8(((value >> UInt32(shift) & 0xFF) * alpha + 127) / 255)
                }
            }
        }
        // The plot's place in the rectangle, whose rows go up in Core Graphics' coordinates.
        let place: [Float] = [rect[0] + Float(plot.bounds.left), rect[1] + Float(height - Int(plot.bounds.bottom)), Float(columns), Float(rows)]
        if drawPixels(context, place, pixels, columns, rows) != 0 { drawn = true }
    }
    return drawn ? 0 : Int32(noSuchIcon)
}

// MARK: Icon files

private func readIcon(_ path: String?, _ family: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int16 {
    guard let family else { return parameterError }
    do {
        guard let handle = IconSupport.handle(of: try readFamily(path).icnsBytes) else { return memoryFull }
        family.pointee = handle
        return noError
    } catch {
        return Int16(truncatingIfNeeded: error.code)
    }
}

/// ReadIconFile: a new icon family of a .icns file.
@c(ReadIconFile)
public func readIconFile(_ spec: UnsafeRawPointer?, _ family: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int16 {
    readIcon(path(ofSpec: spec), family)
}

/// ReadIconFromFSRef: the same, for an FSRef.
@c(ReadIconFromFSRef)
public func readIconFromFSRef(_ ref: UnsafeRawPointer?, _ family: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    Int32(readIcon(path(ofRef: ref), family))
}

/// WriteIconFile: writes an icon family as a .icns file, which is made if it isn't there.
@c(WriteIconFile)
public func writeIconFile(_ family: UnsafeMutableRawPointer?, _ spec: UnsafeRawPointer?) -> Int16 {
    guard let family, let spec else { return parameterError }
    if path(ofSpec: spec) == nil { _ = createFile(spec, GraphiteCore.FourCharCode("????").rawValue, GraphiteCore.FourCharCode("icns").rawValue, 0) }
    guard let path = path(ofSpec: spec) else { return fileNotFound }
    return FileManager.default.createFile(atPath: path, contents: Data(IconSupport.bytes(of: family))) ? noError : fileNotFound
}

// MARK: Settings

/// FlushIconRefs: nothing is cached to flush.
@c(FlushIconRefs)
public func flushIconRefs(_ creator: UInt32, _ type: UInt32) -> Int16 { noError }

/// FlushIconRefsByVolume: nothing is cached to flush.
@c(FlushIconRefsByVolume)
public func flushIconRefsByVolume(_ volume: Int16) -> Int16 { noError }

/// GetCustomIconsEnabled: whether a volume's custom icons are on, as they are until SetCustomIconsEnabled turns them off.
@c(GetCustomIconsEnabled)
public func getCustomIconsEnabled(_ volume: Int16, _ enabled: UnsafeMutablePointer<UInt8>?) -> Int16 {
    guard let enabled else { return parameterError }
    enabled.pointee = (try? icons.withRegistry { $0.customIconsEnabled(volume: volume) }) ?? true ? 1 : 0
    return noError
}

/// SetCustomIconsEnabled: remembers the setting for the process; it changes no icon a file gives.
@c(SetCustomIconsEnabled)
public func setCustomIconsEnabled(_ volume: Int16, _ enabled: UInt8) -> Int16 {
    _ = try? icons.withRegistry { $0.setCustomIconsEnabled(enabled != 0, volume: volume) }
    return noError
}
#endif

// Icons.h's Icon Utilities in the 32-bit HIServices on Linux: icon suites and
// caches, plotting them and the icons of resources in the current port, hit
// testing them, their regions, the labels, the data of icon families, and
// color icons.
// What they do is Graphite's (IconSuite, IconDrawing, IconFamily, IconLabel),
// which follows Mac OS X 10.5.8; here are the handles. An IconSuiteRef is a
// handle of its own, and its members are the program's handles, kept here by
// the suite's address.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import Foundation
import Graphite2D
import GraphiteCore
import GraphiteQuickDrawABI

private let noError: Int16 = 0
private let parameterError: Int16 = -50
private let memoryFull: Int16 = -108
/// noMaskFoundErr: an icon with nothing to plot.
private let noMaskFound: Int16 = -1000

// CarbonCore's Memory Manager and Resource Manager.
@_silgen_name("NewHandle")
private func newHandle(_ size: Int) -> UnsafeMutableRawPointer?
@_silgen_name("DisposeHandle")
private func disposeHandle(_ handle: UnsafeMutableRawPointer?)
@_silgen_name("GetHandleSize")
private func handleSize(_ handle: UnsafeMutableRawPointer?) -> Int
@_silgen_name("SetHandleSize")
private func setHandleSize(_ handle: UnsafeMutableRawPointer?, _ size: Int)
@_silgen_name("GetResource")
private func getResource(_ type: UInt32, _ id: Int16) -> UnsafeMutableRawPointer?
@_silgen_name("HomeResFile")
private func homeFile(_ handle: UnsafeMutableRawPointer?) -> Int16
@_silgen_name("ReleaseResource")
private func releaseResource(_ handle: UnsafeMutableRawPointer?)

/// A Rect: top, left, bottom and right. C's structures can't be named in a function Swift exports to it.
public typealias IconRectangle = UnsafePointer<Int16>
/// An IconActionProcPtr: a type, the member's handle, which it may change, and the caller's data.
public typealias IconAction = @convention(c) (UInt32, UnsafeMutablePointer<UnsafeMutableRawPointer?>?, UnsafeMutableRawPointer?) -> Int16
/// An IconGetterProcPtr: the handle of a type's data, for the caller's data.
public typealias IconGetter = @convention(c) (UInt32, UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer?

// MARK: Handles

private func address(_ pointer: UnsafeMutableRawPointer?) -> UInt { UInt(bitPattern: pointer) }
private func address(_ pointer: UnsafeRawPointer?) -> UInt { UInt(bitPattern: pointer) }
private func handle(_ address: UInt) -> UnsafeMutableRawPointer? { UnsafeMutableRawPointer(bitPattern: address) }

private func bytes(_ handle: UnsafeMutableRawPointer) -> [UInt8] {
    let size = handleSize(handle)
    guard size > 0, let block = handle.load(as: UnsafeRawPointer?.self) else { return [] }
    return Array(UnsafeRawBufferPointer(start: block, count: size))
}

/// Makes a handle's data the bytes given; false if it can't be that long.
private func set(_ handle: UnsafeMutableRawPointer, to bytes: [UInt8]) -> Bool {
    setHandleSize(handle, bytes.count)
    guard handleSize(handle) == bytes.count else { return false }
    guard !bytes.isEmpty else { return true }
    guard let block = handle.load(as: UnsafeMutableRawPointer?.self) else { return false }
    bytes.withUnsafeBytes { block.copyMemory(from: $0.baseAddress!, byteCount: $0.count) }
    return true
}

private func makeHandle(_ bytes: [UInt8]) -> UnsafeMutableRawPointer? {
    guard let made = newHandle(bytes.count) else { return nil }
    guard set(made, to: bytes) else {
        disposeHandle(made)
        return nil
    }
    return made
}

private func rectangle(_ rect: IconRectangle) -> GraphiteCore.Rect {
    GraphiteCore.Rect(top: rect[0], left: rect[1], bottom: rect[2], right: rect[3])
}

private func contents(of handle: UnsafeMutableRawPointer) -> [UInt8] { bytes(handle) }

/// What the Icon Services exports (IconRefs.swift) share with these.
enum IconSupport {
    static func bytes(of handle: UnsafeMutableRawPointer) -> [UInt8] { contents(of: handle) }
    static func handle(of bytes: [UInt8]) -> UnsafeMutableRawPointer? { makeHandle(bytes) }
    static func family(in handle: UnsafeMutableRawPointer?) -> IconFamily? { handle.flatMap { try? IconFamily(icns: contents(of: $0)) } }
    static func rectangle(_ rect: IconRectangle) -> GraphiteCore.Rect { GraphiteCore.Rect(top: rect[0], left: rect[1], bottom: rect[2], right: rect[3]) }
}

private func status(_ error: any Error) -> Int16 { Int16(truncatingIfNeeded: (error as? MacError)?.code ?? -50) }

// MARK: Suites

private struct SuiteRecord {
    var suite = IconSuite<UInt>()
    /// An icon cache's getter and its data; nil for a plain suite.
    var cache: (getter: UInt, data: UInt)?
}

/// The suites there are, by their handles' addresses. A program's procedures are called with it unlocked.
private final class SuiteTable: @unchecked Sendable {
    private var records: [UInt: SuiteRecord] = [:]
    private let lock = NSLock()

    func with<Result>(_ body: (inout [UInt: SuiteRecord]) -> Result) -> Result {
        lock.lock()
        defer { lock.unlock() }
        return body(&records)
    }
}

private let suites = SuiteTable()

private func getter(_ address: UInt) -> IconGetter? {
    handle(address).map { unsafeBitCast($0, to: IconGetter.self) }
}

/// A suite's member, or nil for one it hasn't or has as NULL.
private func member(of suite: UInt, _ type: GraphiteCore.FourCharCode) -> UnsafeMutableRawPointer? {
    suites.with { $0[suite]?.suite.members[type].flatMap { $0 } }.flatMap(handle)
}

/// A suite's members as plotting asks for them: its own, and for an icon
/// cache those its getter gives for what it hasn't, which are kept if
/// `keeping`. Nil for what isn't a suite.
private func data(of suite: UInt, keeping: Bool = false) -> IconDrawing.Data? {
    guard suites.with({ $0[suite] != nil }) else { return nil }
    return { type in
        if let member = member(of: suite, type) { return bytes(member) }
        guard let cache = suites.with({ $0[suite]?.cache }), let procedure = getter(cache.getter) else { return nil }
        let fetched = procedure(type.rawValue, handle(cache.data))
        if keeping, let fetched {
            suites.with { _ = try? $0[suite]?.suite.add(address(fetched), type: type) }
        }
        return fetched.map(bytes)
    }
}

/// What an IconGetterUPP gives, as plotting asks for it.
private func data(getter procedure: UnsafeRawPointer?, _ refCon: UnsafeMutableRawPointer?) -> IconDrawing.Data? {
    guard let procedure = getter(address(procedure)) else { return nil }
    return { type in procedure(type.rawValue, refCon).map(bytes) }
}

/// NewIconSuite: an empty suite with no label.
// QUIRK: the handle is of 76 bytes, as Mac OS X 10.5.8's was: observed there
// with GetHandleSize on a new suite, by the reference implementation this is
// ported from; pinned by Load32.c.
@c(NewIconSuite)
public func newIconSuite(_ suite: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int16 {
    guard let suite else { return parameterError }
    guard let made = makeHandle([UInt8](repeating: 0, count: 76)) else { return memoryFull }
    suites.with { $0[address(made)] = SuiteRecord() }
    suite.pointee = made
    return noError
}

/// AddIconToSuite: the handle takes the place of the one the suite had for
/// the type, which isn't disposed of. paramErr for a type no suite holds; a
/// NULL handle is a member too.
@c(AddIconToSuite)
public func addIconToSuite(_ data: UnsafeMutableRawPointer?, _ suite: UnsafeMutableRawPointer?, _ type: UInt32) -> Int16 {
    suites.with { records in
        guard records[address(suite)] != nil else { return parameterError }
        do {
            try records[address(suite)]!.suite.add(data.map { address($0) }, type: GraphiteCore.FourCharCode(rawValue: type))
            return noError
        } catch {
            return status(error)
        }
    }
}

/// GetIconFromSuite: the handle of a type's data, NULL for one the suite
/// hasn't. An icon cache's getter isn't asked.
@c(GetIconFromSuite)
public func getIconFromSuite(_ data: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ suite: UnsafeMutableRawPointer?, _ type: UInt32) -> Int16 {
    guard let data else { return parameterError }
    let found: Result<UInt?, MacError> = suites.with { records in
        guard let record = records[address(suite)] else { return .failure(.parameter) }
        do {
            return .success(try record.suite.member(GraphiteCore.FourCharCode(rawValue: type)))
        } catch {
            return .failure(error as? MacError ?? .parameter)
        }
    }
    switch found {
    case .success(let member):
        data.pointee = member.flatMap(handle)
        return noError
    case .failure(let error):
        data.pointee = nil
        return status(error)
    }
}

/// ForEachIconDo: the action for each type of the selector, in order, with
/// NULL for a member the suite hasn't. An action's error stops the walk and
/// is the result. The handle an action leaves is the member.
@c(ForEachIconDo)
public func forEachIconDo(_ suite: UnsafeMutableRawPointer?, _ selector: UInt32, _ action: IconAction?, _ refCon: UnsafeMutableRawPointer?) -> Int16 {
    guard let action, let visits = suites.with({ $0[address(suite)]?.suite.visits(IconSelector(rawValue: selector)) }) else {
        return parameterError
    }
    for visit in visits {
        var member = visit.member.flatMap(handle)
        let before = member
        let result = action(visit.type.rawValue, &member, refCon)
        if member != before {
            suites.with { _ = try? $0[address(suite)]?.suite.add(member.map { address($0) }, type: visit.type) }
        }
        if result != noError { return result }
    }
    return noError
}

/// DisposeIconSuite: the suite goes, and its members too if asked: a
/// resource is released and any other handle disposed of.
@c(DisposeIconSuite)
public func disposeIconSuite(_ suite: UnsafeMutableRawPointer?, _ disposeData: UInt8) -> Int16 {
    let members: [UInt]? = suites.with { records in
        guard var record = records.removeValue(forKey: address(suite)) else { return nil }
        return record.suite.removeAll()
    }
    guard let suite, let members else { return parameterError }
    if disposeData != 0 {
        for member in Set(members) {
            guard let member = handle(member) else { continue }
            if homeFile(member) != -1 { releaseResource(member) } else { disposeHandle(member) }
        }
    }
    disposeHandle(suite)
    return noError
}

/// GetSuiteLabel: the suite's label, 0 for none.
@c(GetSuiteLabel)
public func getSuiteLabel(_ suite: UnsafeMutableRawPointer?) -> Int16 {
    suites.with { $0[address(suite)]?.suite.label ?? 0 }
}

/// SetSuiteLabel: the label a plot of the suite takes when its transform names none. paramErr past 7.
@c(SetSuiteLabel)
public func setSuiteLabel(_ suite: UnsafeMutableRawPointer?, _ label: Int16) -> Int16 {
    suites.with { records in
        guard records[address(suite)] != nil else { return parameterError }
        do {
            try records[address(suite)]!.suite.setLabel(label)
            return noError
        } catch {
            return status(error)
        }
    }
}

/// GetLabel: a label's color and name. paramErr past 7, with the color and name as they were.
@c(GetLabel)
public func getLabel(_ number: Int16, _ color: UnsafeMutablePointer<UInt16>?, _ name: UnsafeMutablePointer<UInt8>?) -> Int16 {
    do {
        let label = try IconLabel.label(number)
        if let color {
            color[0] = label.color.red
            color[1] = label.color.green
            color[2] = label.color.blue
        }
        if let name {
            let text = Array(label.name.utf8.prefix(255))
            name[0] = UInt8(text.count)
            for (index, byte) in text.enumerated() { name[index + 1] = byte }
        }
        return noError
    } catch {
        return status(error)
    }
}

/// GetIconSuite: a suite of the resources of an ID, of each type the selector takes, which may be none.
@c(GetIconSuite)
public func getIconSuite(_ suite: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ id: Int16, _ selector: UInt32) -> Int16 {
    guard let suite else { return parameterError }
    var made: UnsafeMutableRawPointer?
    let result = newIconSuite(&made)
    guard result == noError, let made else { return result }
    let wanted = IconSelector(rawValue: selector)
    for (type, bit) in IconKind.suiteTypes where wanted.contains(bit) {
        if let resource = getResource(type.rawValue, id) { _ = addIconToSuite(resource, made, type.rawValue) }
    }
    suite.pointee = made
    return noError
}

/// GetIcon: the 'ICON' resource of an ID, NULL if there is none.
@c(GetIcon)
public func getIcon(_ id: Int16) -> UnsafeMutableRawPointer? {
    getResource(GraphiteCore.FourCharCode("ICON").rawValue, id)
}

// MARK: Icon caches

/// MakeIconCache: an empty suite whose getter gives the members it hasn't.
@c(MakeIconCache)
public func makeIconCache(_ cache: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ getter: UnsafeRawPointer?, _ data: UnsafeMutableRawPointer?) -> Int16 {
    guard let cache else { return parameterError }
    var made: UnsafeMutableRawPointer?
    let result = newIconSuite(&made)
    guard result == noError, let made else { return result }
    suites.with { $0[address(made)]?.cache = (address(getter), address(data)) }
    cache.pointee = made
    return noError
}

/// LoadIconCache: asks the getter for what a plot in the rectangle would, and keeps it.
@c(LoadIconCache)
public func loadIconCache(_ rect: IconRectangle?, _ alignment: Int16, _ transform: Int16, _ cache: UnsafeMutableRawPointer?) -> Int16 {
    guard let rect, let data = data(of: address(cache), keeping: true) else { return parameterError }
    let plot = IconDrawing.plot(in: rectangle(rect), alignment: IconAlignment(rawValue: alignment), transform: IconTransform(rawValue: transform),
                                data: data)
    return plot == nil ? noMaskFound : noError
}

/// paramErr for what isn't an icon cache: a plain suite isn't one.
private func withCache(_ cache: UnsafeMutableRawPointer?, _ body: (inout (getter: UInt, data: UInt)) -> Void) -> Int16 {
    suites.with { records in
        guard var value = records[address(cache)]?.cache else { return parameterError }
        body(&value)
        records[address(cache)]!.cache = value
        return noError
    }
}

/// GetIconCacheData: the data the cache's getter is given.
@c(GetIconCacheData)
public func getIconCacheData(_ cache: UnsafeMutableRawPointer?, _ data: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int16 {
    withCache(cache) { data?.pointee = handle($0.data) }
}

/// SetIconCacheData: other data for the cache's getter.
@c(SetIconCacheData)
public func setIconCacheData(_ cache: UnsafeMutableRawPointer?, _ data: UnsafeMutableRawPointer?) -> Int16 {
    withCache(cache) { $0.data = address(data) }
}

/// GetIconCacheProc: the cache's getter.
@c(GetIconCacheProc)
public func getIconCacheProc(_ cache: UnsafeMutableRawPointer?, _ procedure: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int16 {
    withCache(cache) { procedure?.pointee = UnsafeRawPointer(bitPattern: $0.getter) }
}

/// SetIconCacheProc: another getter for the cache.
@c(SetIconCacheProc)
public func setIconCacheProc(_ cache: UnsafeMutableRawPointer?, _ procedure: UnsafeRawPointer?) -> Int16 {
    withCache(cache) { $0.getter = address(procedure) }
}

// MARK: Universal procedure pointers, each of which is its procedure

@c(NewIconActionUPP)
public func newIconActionUPP(_ procedure: UnsafeRawPointer?) -> UnsafeRawPointer? { procedure }

@c(NewIconGetterUPP)
public func newIconGetterUPP(_ procedure: UnsafeRawPointer?) -> UnsafeRawPointer? { procedure }

@c(DisposeIconActionUPP)
public func disposeIconActionUPP(_ procedure: UnsafeRawPointer?) {}

@c(DisposeIconGetterUPP)
public func disposeIconGetterUPP(_ procedure: UnsafeRawPointer?) {}

@c(InvokeIconActionUPP)
public func invokeIconActionUPP(_ type: UInt32, _ icon: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ data: UnsafeMutableRawPointer?,
                                _ procedure: IconAction?) -> Int16 {
    procedure.map { $0(type, icon, data) } ?? parameterError
}

@c(InvokeIconGetterUPP)
public func invokeIconGetterUPP(_ type: UInt32, _ data: UnsafeMutableRawPointer?, _ procedure: IconGetter?) -> UnsafeMutableRawPointer? {
    procedure.flatMap { $0(type, data) }
}

// MARK: Plotting in the current port

/// noMaskFoundErr for an icon with nothing to plot; with no current port nothing is drawn.
private func draw(_ plot: IconPlot?) -> Int16 {
    guard let plot else { return noMaskFound }
    QuickDrawPorts.draw(plot)
    return noError
}

private func plot(_ rect: IconRectangle?, _ alignment: Int16, _ transform: Int16, label: Int16 = 0, _ data: IconDrawing.Data?) -> Int16 {
    guard let rect, let data else { return parameterError }
    return draw(IconDrawing.plot(in: rectangle(rect), alignment: IconAlignment(rawValue: alignment), transform: IconTransform(rawValue: transform),
                                 label: label, data: data))
}

/// A suite of the resources of an ID for the calls that take one, gone after; its members are still the Resource Manager's.
private func withResourceSuite<Result>(_ id: Int16, _ body: (IconDrawing.Data?) -> Result) -> Result {
    var suite: UnsafeMutableRawPointer?
    _ = getIconSuite(&suite, id, IconSelector.allAvailable.rawValue)
    defer { if let suite { _ = disposeIconSuite(suite, 0) } }
    return body(suite.flatMap { data(of: address($0)) })
}

/// PlotIconSuite: the member of the suite that suits the rectangle, aligned in it and transformed, with the suite's
/// label if the transform names none.
@c(PlotIconSuite)
public func plotIconSuite(_ rect: IconRectangle?, _ alignment: Int16, _ transform: Int16, _ suite: UnsafeMutableRawPointer?) -> Int16 {
    plot(rect, alignment, transform, label: getSuiteLabel(suite), data(of: address(suite)))
}

/// PlotIconMethod: as PlotIconSuite, of the data a getter gives.
@c(PlotIconMethod)
public func plotIconMethod(_ rect: IconRectangle?, _ alignment: Int16, _ transform: Int16, _ getter: UnsafeRawPointer?,
                           _ refCon: UnsafeMutableRawPointer?) -> Int16 {
    plot(rect, alignment, transform, data(getter: getter, refCon))
}

/// PlotIconID: as PlotIconSuite, of the resources of an ID.
@c(PlotIconID)
public func plotIconID(_ rect: IconRectangle?, _ alignment: Int16, _ transform: Int16, _ id: Int16) -> Int16 {
    withResourceSuite(id) { plot(rect, alignment, transform, $0) }
}

/// PlotIconHandle: an 'ICN#' with its mask, or an 'ICON' masked by all it encloses.
// QUIRK: a handle too short for either plots nothing and is noErr, as on Mac
// OS X 10.5.8: observed there through PlotIconHandle by the reference
// implementation this is ported from; pinned by Load32.c.
@c(PlotIconHandle)
public func plotIconHandle(_ rect: IconRectangle?, _ alignment: Int16, _ transform: Int16, _ icon: UnsafeMutableRawPointer?) -> Int16 {
    guard let rect, let icon else { return parameterError }
    let data = bytes(icon)
    if data.count >= 256 { return plot(rect, alignment, transform) { $0 == "ICN#" ? data : nil } }
    guard data.count >= 128 else { return noError }
    return draw(IconDrawing.plot(icon: data, in: rectangle(rect), alignment: IconAlignment(rawValue: alignment),
                                 transform: IconTransform(rawValue: transform)))
}

/// PlotSICNHandle: nothing is drawn.
// QUIRK: Mac OS X 10.5.8 drew nothing for a small icon list: observed there
// through PlotSICNHandle by the reference implementation this is ported from;
// pinned by Load32.c.
@c(PlotSICNHandle)
public func plotSICNHandle(_ rect: IconRectangle?, _ alignment: Int16, _ transform: Int16, _ icon: UnsafeMutableRawPointer?) -> Int16 {
    rect == nil || icon == nil ? parameterError : noError
}

/// PlotIcon: an 'ICON', all of it, stretched to the rectangle.
@c(PlotIcon)
public func plotIcon(_ rect: IconRectangle?, _ icon: UnsafeMutableRawPointer?) {
    guard let rect, let icon else { return }
    _ = draw(IconDrawing.plot(icon: bytes(icon), in: rectangle(rect), isOpaque: true))
}

// MARK: Color icons

/// What Graphite read of a color icon, and the handles of its color table and its pixels.
private struct ColorIconRecord {
    var icon: ColorIcon
    var table: UInt
    var pixels: UInt
}

/// The color icons GetCIcon made, by their handles' addresses.
private final class ColorIconTable: @unchecked Sendable {
    private var records: [UInt: ColorIconRecord] = [:]
    private let lock = NSLock()

    func with<Result>(_ body: (inout [UInt: ColorIconRecord]) -> Result) -> Result {
        lock.lock()
        defer { lock.unlock() }
        return body(&records)
    }
}

private let colorIcons = ColorIconTable()

private func word(_ pointer: UnsafeMutableRawPointer?) -> UInt32 { UInt32(truncatingIfNeeded: address(pointer)) }

/// GetCIcon: a new color icon record of a 'cicn' resource, NULL if there is none or it can't be read. The record is a
/// handle whose pixel map has a handle of its color table, with a handle of the pixels after its two bitmaps, whose
/// bits follow the record.
@c(GetCIcon)
public func getCIcon(_ id: Int16) -> UnsafeMutableRawPointer? {
    guard let resource = getResource(GraphiteCore.FourCharCode("cicn").rawValue, id) else { return nil }
    let data = bytes(resource)
    guard let icon = try? ColorIcon(cicn: data), let storage = try? ColorIconStorage(cicn: data) else { return nil }
    let record = makeHandle(storage.record), table = makeHandle(storage.colorTable), pixels = makeHandle(storage.pixels)
    guard let record, let table, let pixels, let block = record.load(as: UnsafeMutableRawPointer?.self) else {
        for made in [record, table, pixels] where made != nil { disposeHandle(made) }
        return nil
    }
    block.storeBytes(of: word(table), toByteOffset: ColorIconStorage.colorTableOffset, as: UInt32.self)
    block.storeBytes(of: word(block + ColorIconStorage.maskDataOffset), toByteOffset: ColorIconStorage.maskAddressOffset, as: UInt32.self)
    block.storeBytes(of: word(block + storage.bitmapDataOffset), toByteOffset: ColorIconStorage.bitmapAddressOffset, as: UInt32.self)
    block.storeBytes(of: word(pixels), toByteOffset: ColorIconStorage.pixelsOffset, as: UInt32.self)
    colorIcons.with { $0[address(record)] = ColorIconRecord(icon: icon, table: address(table), pixels: address(pixels)) }
    return record
}

/// DisposeCIcon: a color icon of GetCIcon's goes, with its color table and its pixels.
@c(DisposeCIcon)
public func disposeCIcon(_ icon: UnsafeMutableRawPointer?) {
    guard let icon, let record = colorIcons.with({ $0.removeValue(forKey: address(icon)) }) else { return }
    disposeHandle(handle(record.table))
    disposeHandle(handle(record.pixels))
    disposeHandle(icon)
}

/// PlotCIcon: a color icon of GetCIcon's where its mask is, stretched or shrunk to the rectangle.
@c(PlotCIcon)
public func plotCIcon(_ rect: IconRectangle?, _ icon: UnsafeMutableRawPointer?) {
    guard let rect, let found = colorIcons.with({ $0[address(icon)]?.icon }), let plot = found.plot(in: rectangle(rect)) else { return }
    QuickDrawPorts.draw(plot)
}

/// PlotCIconHandle: as PlotCIcon. unimpErr with an alignment or a transform, which aren't applied to a color icon here.
@c(PlotCIconHandle)
public func plotCIconHandle(_ rect: IconRectangle?, _ alignment: Int16, _ transform: Int16, _ icon: UnsafeMutableRawPointer?) -> Int16 {
    guard rect != nil, colorIcons.with({ $0[address(icon)] != nil }) else { return parameterError }
    guard alignment == 0, transform == 0 else { return -4 }
    plotCIcon(rect, icon)
    return noError
}

// MARK: Hit testing

private func contains(_ v: Int16, _ h: Int16, _ rect: IconRectangle?, _ alignment: Int16, _ data: IconDrawing.Data?) -> UInt8 {
    guard let rect, let data else { return 0 }
    return IconDrawing.contains(GraphiteCore.Point(v: v, h: h), iconRect: rectangle(rect), alignment: IconAlignment(rawValue: alignment),
                                data: data) ? 1 : 0
}

private func intersects(_ test: IconRectangle?, _ rect: IconRectangle?, _ alignment: Int16, _ data: IconDrawing.Data?) -> UInt8 {
    guard let test, let rect, let data else { return 0 }
    return IconDrawing.intersects(rectangle(test), iconRect: rectangle(rect), alignment: IconAlignment(rawValue: alignment), data: data) ? 1 : 0
}

private func region(_ region: UnsafeMutableRawPointer?, _ rect: IconRectangle?, _ alignment: Int16, _ data: IconDrawing.Data?) -> Int16 {
    guard let region, let rect, let data else { return parameterError }
    guard let mask = IconDrawing.region(iconRect: rectangle(rect), alignment: IconAlignment(rawValue: alignment), data: data) else {
        return noMaskFound
    }
    QuickDrawPorts.setRegion(region, to: mask)
    return noError
}

// PtInIconSuite, PtInIconMethod and PtInIconID take a Point by value, which
// Swift can't spell for C: Icons.c has them, and calls these.

/// PtInIconSuite, its point as two numbers: whether the point is in the mask of the member a plot in the rectangle shows.
@c(HIServicesPointInIconSuite)
public func pointInIconSuite(_ v: Int16, _ h: Int16, _ rect: IconRectangle?, _ alignment: Int16, _ suite: UnsafeMutableRawPointer?) -> UInt8 {
    contains(v, h, rect, alignment, data(of: address(suite)))
}

/// PtInIconMethod, its point as two numbers.
@c(HIServicesPointInIconMethod)
public func pointInIconMethod(_ v: Int16, _ h: Int16, _ rect: IconRectangle?, _ alignment: Int16, _ getter: UnsafeRawPointer?,
                              _ refCon: UnsafeMutableRawPointer?) -> UInt8 {
    contains(v, h, rect, alignment, data(getter: getter, refCon))
}

/// PtInIconID, its point as two numbers.
@c(HIServicesPointInIconID)
public func pointInIconID(_ v: Int16, _ h: Int16, _ rect: IconRectangle?, _ alignment: Int16, _ id: Int16) -> UInt8 {
    withResourceSuite(id) { contains(v, h, rect, alignment, $0) }
}

/// RectInIconSuite: whether a rectangle touches the mask of the member a plot in the icon's rectangle shows.
@c(RectInIconSuite)
public func rectInIconSuite(_ test: IconRectangle?, _ rect: IconRectangle?, _ alignment: Int16, _ suite: UnsafeMutableRawPointer?) -> UInt8 {
    intersects(test, rect, alignment, data(of: address(suite)))
}

/// RectInIconMethod: as RectInIconSuite, of the data a getter gives.
@c(RectInIconMethod)
public func rectInIconMethod(_ test: IconRectangle?, _ rect: IconRectangle?, _ alignment: Int16, _ getter: UnsafeRawPointer?,
                             _ refCon: UnsafeMutableRawPointer?) -> UInt8 {
    intersects(test, rect, alignment, data(getter: getter, refCon))
}

/// RectInIconID: as RectInIconSuite, of the resources of an ID.
@c(RectInIconID)
public func rectInIconID(_ test: IconRectangle?, _ rect: IconRectangle?, _ alignment: Int16, _ id: Int16) -> UInt8 {
    withResourceSuite(id) { intersects(test, rect, alignment, $0) }
}

/// IconSuiteToRgn: makes a region the mask of the member a plot in the rectangle shows. noMaskFoundErr, with the
/// region as it was, for a suite with none.
@c(IconSuiteToRgn)
public func iconSuiteToRgn(_ rgn: UnsafeMutableRawPointer?, _ rect: IconRectangle?, _ alignment: Int16, _ suite: UnsafeMutableRawPointer?) -> Int16 {
    region(rgn, rect, alignment, data(of: address(suite)))
}

/// IconMethodToRgn: as IconSuiteToRgn, of the data a getter gives.
@c(IconMethodToRgn)
public func iconMethodToRgn(_ rgn: UnsafeMutableRawPointer?, _ rect: IconRectangle?, _ alignment: Int16, _ getter: UnsafeRawPointer?,
                            _ refCon: UnsafeMutableRawPointer?) -> Int16 {
    region(rgn, rect, alignment, data(getter: getter, refCon))
}

/// IconIDToRgn: as IconSuiteToRgn, of the resources of an ID.
@c(IconIDToRgn)
public func iconIDToRgn(_ rgn: UnsafeMutableRawPointer?, _ rect: IconRectangle?, _ alignment: Int16, _ id: Int16) -> Int16 {
    withResourceSuite(id) { region(rgn, rect, alignment, $0) }
}

// MARK: Icon families

/// An icon family handle's family; nil if it isn't one.
private func family(in handle: UnsafeMutableRawPointer?) -> IconFamily? {
    handle.flatMap { try? IconFamily(icns: bytes($0)) }
}

/// IconSuiteToIconFamily: a new family of the suite's members that the selector takes.
@c(IconSuiteToIconFamily)
public func iconSuiteToIconFamily(_ suite: UnsafeMutableRawPointer?, _ selector: UInt32, _ output: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int16 {
    guard let output, let visits = suites.with({ $0[address(suite)]?.suite.visits(IconSelector(rawValue: selector)) }) else {
        return parameterError
    }
    var made = IconFamily()
    for visit in visits {
        if let member = visit.member.flatMap(handle) { made.setData(bytes(member), for: visit.type) }
    }
    guard let result = makeHandle(made.icnsBytes) else { return memoryFull }
    output.pointee = result
    return noError
}

/// IconFamilyToIconSuite: a new suite of new handles of the family's members that the selector takes.
@c(IconFamilyToIconSuite)
public func iconFamilyToIconSuite(_ handle: UnsafeMutableRawPointer?, _ selector: UInt32, _ suite: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int16 {
    guard let suite, let parsed = family(in: handle) else { return parameterError }
    var made: UnsafeMutableRawPointer?
    let result = newIconSuite(&made)
    guard result == noError, let made else { return result }
    let wanted = IconSelector(rawValue: selector)
    for (type, bit) in IconKind.suiteTypes where wanted.contains(bit) {
        if let data = try? parsed.data(for: type), let member = makeHandle(data) { _ = addIconToSuite(member, made, type.rawValue) }
    }
    suite.pointee = made
    return noError
}

/// GetIconFamilyData: a member's data in the caller's handle, 32-bit data unpacked. For a member the family hasn't,
/// paramErr and the handle emptied.
@c(GetIconFamilyData)
public func getIconFamilyData(_ handle: UnsafeMutableRawPointer?, _ type: UInt32, _ data: UnsafeMutableRawPointer?) -> Int16 {
    guard let data, let parsed = family(in: handle) else { return parameterError }
    do {
        return set(data, to: try parsed.data(for: GraphiteCore.FourCharCode(rawValue: type))) ? noError : memoryFull
    } catch {
        _ = set(data, to: [])
        return status(error)
    }
}

/// SetIconFamilyData: a member's data from a handle, 32-bit data packed and short data padded. A NULL or empty
/// handle takes the member out.
@c(SetIconFamilyData)
public func setIconFamilyData(_ handle: UnsafeMutableRawPointer?, _ type: UInt32, _ data: UnsafeMutableRawPointer?) -> Int16 {
    guard let handle, var parsed = family(in: handle) else { return parameterError }
    parsed.setData(data.map(bytes), for: GraphiteCore.FourCharCode(rawValue: type))
    return set(handle, to: parsed.icnsBytes) ? noError : memoryFull
}
#endif

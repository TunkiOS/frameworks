// Window proxies and DragGrayRgn in the 32-bit HIToolbox off Apple
// platforms: thin exports over HIToolboxPrivate's WindowProxy.swift and
// GraphiteWindows' region drag.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import GraphiteCore
import GraphiteEvents
import GraphiteMenus
import GraphiteWindows
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int32 = 0
private let parameterError: Int32 = -50
/// userCanceledErr.
private let userCanceled: Int32 = -128

private func with(_ window: OpaquePointer?, _ body: (WindowModel) -> Int32) -> Int32 {
    guard let found = windowModel(window) else { return WindowStatus.invalidWindow }
    return body(found)
}

private func status(_ body: () throws(ToolboxStatus) -> Void) -> Int32 {
    do { try body() } catch { return error.status }
    return noError
}

private func bytes<T>(of record: UnsafePointer<T>) -> [UInt8] {
    Array(UnsafeRawBufferPointer(start: record, count: MemoryLayout<T>.size))
}

private func copy<T>(_ bytes: [UInt8], into record: UnsafeMutablePointer<T>) {
    bytes.withUnsafeBytes { UnsafeMutableRawPointer(record).copyMemory(from: $0.baseAddress!, byteCount: min($0.count, MemoryLayout<T>.size)) }
}

// MARK: The proxy's file

@c(SetWindowProxyAlias)
public func setWindowProxyAlias(_ window: OpaquePointer?, _ alias: AliasHandle?) -> Int32 {
    with(window) { found in
        guard let alias else { return parameterError }
        found.proxy.setFile(alias: UInt(bitPattern: alias))
        return noError
    }
}

@c(GetWindowProxyAlias)
public func getWindowProxyAlias(_ window: OpaquePointer?, _ output: UnsafeMutablePointer<AliasHandle?>?) -> Int32 {
    with(window) { found in
        guard let output else { return parameterError }
        return status { () throws(ToolboxStatus) in output.pointee = AliasHandle(bitPattern: try found.proxy.requireAlias()) }
    }
}

@c(SetWindowProxyFSSpec)
public func setWindowProxyFSSpec(_ window: OpaquePointer?, _ file: UnsafePointer<FSSpec>?) -> Int32 {
    with(window) { found in
        guard let file else { return parameterError }
        found.proxy.setFile(spec: bytes(of: file))
        return noError
    }
}

@c(GetWindowProxyFSSpec)
public func getWindowProxyFSSpec(_ window: OpaquePointer?, _ output: UnsafeMutablePointer<FSSpec>?) -> Int32 {
    with(window) { found in
        guard let output else { return parameterError }
        guard let spec = found.proxy.fileSpec else { return WindowStatus.noProxy }
        copy(spec, into: output)
        return noError
    }
}

@c(HIWindowSetProxyFSRef)
public func hiWindowSetProxyFSRef(_ window: OpaquePointer?, _ file: UnsafePointer<FSRef>?) -> Int32 {
    with(window) { found in
        guard let file else { return parameterError }
        found.proxy.setFile(reference: bytes(of: file))
        return noError
    }
}

@c(HIWindowGetProxyFSRef)
public func hiWindowGetProxyFSRef(_ window: OpaquePointer?, _ output: UnsafeMutablePointer<FSRef>?) -> Int32 {
    with(window) { found in
        guard let output else { return parameterError }
        guard let reference = found.proxy.fileReference else { return WindowStatus.noProxy }
        copy(reference, into: output)
        return noError
    }
}

/// A proxy for a file not yet saved: the kind of file it will be.
@c(SetWindowProxyCreatorAndType)
public func setWindowProxyCreatorAndType(_ window: OpaquePointer?, _ creator: UInt32, _ type: UInt32, _ volume: Int16) -> Int32 {
    with(window) { found in
        found.proxy.setFile()
        found.proxy.creatorAndType = (creator, type, volume)
        return noError
    }
}

@c(SetWindowProxyIcon)
public func setWindowProxyIcon(_ window: OpaquePointer?, _ icon: IconRef?) -> Int32 {
    with(window) { found in
        found.proxy.icon = icon.map { UInt(bitPattern: $0) } ?? 0
        return noError
    }
}

@c(GetWindowProxyIcon)
public func getWindowProxyIcon(_ window: OpaquePointer?, _ output: UnsafeMutablePointer<IconRef?>?) -> Int32 {
    with(window) { found in
        guard let output else { return parameterError }
        return status { () throws(ToolboxStatus) in output.pointee = IconRef(bitPattern: try found.proxy.requireIcon()) }
    }
}

@c(RemoveWindowProxy)
public func removeWindowProxy(_ window: OpaquePointer?) -> Int32 {
    with(window) { found in
        found.proxy = WindowProxy()
        return noError
    }
}

// MARK: Clicks on the proxy

/// No Drag Manager carries the file, so the caller drags the window.
@c(TrackWindowProxyDrag)
public func trackWindowProxyDrag(_ window: OpaquePointer?, _ start: HIToolboxHeaders.Point) -> Int32 {
    with(window) { found in found.proxy.track() }
}

/// A Command-press in the title bar of a window with a proxy.
@c(IsWindowPathSelectClick)
public func isWindowPathSelectClick(_ window: OpaquePointer?, _ event: UnsafePointer<EventRecord>?) -> UInt8 {
    guard let found = windowModel(window), let event, event.pointee.what == 1 else { return 0 }
    let location = GraphiteCore.Point(v: event.pointee.where.v, h: event.pointee.where.h)
    return found.isPathSelect(at: location, modifiers: UInt32(event.pointee.modifiers)) ? 1 : 0
}

/// IsWindowPathSelectEvent: the same of any event with a mouse location and
/// modifier keys.
@c(IsWindowPathSelectEvent)
public func isWindowPathSelectEvent(_ window: OpaquePointer?, _ event: OpaquePointer?) -> UInt8 {
    guard let found = windowModel(window), let event = reference(event)?.event, let location = MouseFollowing.location(of: event),
          let bytes = event.parameter("kmod")?.bytes, bytes.count == 4 else { return 0 }
    let modifiers = bytes.withUnsafeBytes { $0.loadUnaligned(as: UInt32.self) }
    return found.isPathSelect(at: location, modifiers: modifiers) ? 1 : 0
}

/// WindowPathSelect: pops the program's menu up under the title. The
/// window's own menu, of the folders its file is in, isn't made: asked for,
/// it is as if the user chose nothing.
@c(WindowPathSelect)
public func windowPathSelect(_ window: OpaquePointer?, _ menu: OpaquePointer?, _ output: UnsafeMutablePointer<Int32>?) -> Int32 {
    with(window) { found in
        output?.pointee = 0
        if menu == nil, !found.proxy.exists { return WindowStatus.noProxy }
        guard let menu = menuModel(menu) else { return menu == nil ? userCanceled : MenuStatus.menuInvalid }
        let title = found.window.region(.titleBar).bounds
        let choice = popUp(menu.menu, at: GraphiteCore.Point(v: title.bottom, h: title.left), item: 1)
        guard choice.itemIndex != 0 else { return userCanceled }
        output?.pointee = MenuList.packed(choice)
        return noError
    }
}

// MARK: Dragging a region

/// DragGrayRgn: follows the mouse from a point in the current port, and
/// answers how far the region would move. No outline is drawn over the
/// windows here; the action procedure is called as the mouse moves.
@c(DragGrayRgn)
public func dragGrayRgn(_ region: RgnHandle?, _ start: HIToolboxHeaders.Point, _ limit: UnsafePointer<HIToolboxHeaders.Rect>?,
                        _ slop: UnsafePointer<HIToolboxHeaders.Rect>?, _ axis: Int16,
                        _ action: (@convention(c) () -> Void)?) -> Int {
    var global = start
    LocalToGlobal(&global)
    let shift = GraphiteCore.Point(v: global.v &- start.v, h: global.h &- start.h)
    let drag = RegionDrag(start: GraphiteCore.Point(v: start.v, h: start.h),
                          limit: limit.map { GraphiteCore.Rect(top: $0.pointee.top, left: $0.pointee.left, bottom: $0.pointee.bottom, right: $0.pointee.right) },
                          slop: slop.map { GraphiteCore.Rect(top: $0.pointee.top, left: $0.pointee.left, bottom: $0.pointee.bottom, right: $0.pointee.right) },
                          axis: DragAxis(rawValue: axis) ?? .none)
    let end = followMouse(from: GraphiteCore.Point(v: global.v, h: global.h)) { _ in action?() }
    return Int(drag.result(at: end - shift))
}

/// DragTheRgn: DragGrayRgn, with the outline drawn in the port's pattern.
@c(DragTheRgn)
public func dragTheRgn(_ region: RgnHandle?, _ start: HIToolboxHeaders.Point, _ limit: UnsafePointer<HIToolboxHeaders.Rect>?,
                       _ slop: UnsafePointer<HIToolboxHeaders.Rect>?, _ axis: Int16,
                       _ action: (@convention(c) () -> Void)?) -> Int {
    dragGrayRgn(region, start, limit, slop, axis, action)
}
#endif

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

/// Adds the window's file to a drag that hasn't got it: an HFS flavor of
/// the proxy's FSSpec, over the proxy's outline. The file's own type and
/// creator aren't looked up. A proxy kept as an alias, an FSRef or a kind of
/// file adds nothing.
private func addFile(of model: WindowModel, to drag: DragRef?) -> Int32 {
    guard let spec = model.proxy.fileSpec else { return noError }
    let item = DragItemRef(bitPattern: 1)
    var flags: UInt32 = 0
    if getFlavorFlags(drag, item, UInt32(kDragFlavorTypeHFS), &flags) == 0 { return noError }
    var flavor = HFSFlavor()
    copy(spec, into: &flavor.fileSpec)
    let added = addDragItemFlavor(drag, item, UInt32(kDragFlavorTypeHFS), &flavor, MemoryLayout<HFSFlavor>.size, 0)
    guard added == 0 else { return Int32(added) }
    let outline = model.proxyOutline.bounds
    var bounds = HIToolboxHeaders.Rect(top: outline.top, left: outline.left, bottom: outline.bottom, right: outline.right)
    return Int32(setDragItemBounds(drag, item, &bounds))
}

/// Follows a drag of the proxy from a global point. A press that lets go
/// where it began asks for the window to be dragged instead.
private func track(_ model: WindowModel, from start: HIToolboxHeaders.Point, modifiers: UInt32, _ drag: DragRef?,
                   _ outline: RgnHandle?) -> Int32 {
    let added = addFile(of: model, to: drag)
    guard added == noError else { return added }
    guard mouseLeaves(GraphiteCore.Point(v: start.v, h: start.h)) else { return WindowStatus.userWantsToDragWindow }
    var event = EventRecord()
    event.what = 1
    event.where = start
    event.modifiers = EventModifiers(truncatingIfNeeded: modifiers)
    return Int32(trackDrag(drag, &event, outline))
}

/// The same with a drag of its own, gone when it ends.
private func track(_ model: WindowModel, from start: HIToolboxHeaders.Point, modifiers: UInt32) -> Int32 {
    var drag: DragRef?
    let made = newDrag(&drag)
    guard made == 0 else { return Int32(made) }
    defer { _ = disposeDrag(drag) }
    return track(model, from: start, modifiers: modifiers, drag, nil)
}

/// Runs a drag of a window's proxy, or answers why it can't be dragged.
private func dragging(_ window: OpaquePointer?, _ body: (WindowModel) -> Int32) -> Int32 {
    with(window) { found in
        let status = found.proxy.dragStatus(isModified: found.isModified)
        return status == noError ? body(found) : status
    }
}

/// BeginWindowProxyDrag: a drag with the window's file in it, and its outline.
@c(BeginWindowProxyDrag)
public func beginWindowProxyDrag(_ window: OpaquePointer?, _ output: UnsafeMutablePointer<DragRef?>?, _ outline: RgnHandle?) -> Int32 {
    with(window) { found in
        guard let output else { return parameterError }
        guard found.proxy.exists else { return WindowStatus.noProxy }
        var drag: DragRef?
        let made = newDrag(&drag)
        guard made == 0 else { return Int32(made) }
        let added = addFile(of: found, to: drag)
        guard added == noError else {
            _ = disposeDrag(drag)
            return added
        }
        if let outline { copyRegion(found.proxyOutline, into: outline) }
        output.pointee = drag
        return noError
    }
}

/// EndWindowProxyDrag: the drag is gone.
@c(EndWindowProxyDrag)
public func endWindowProxyDrag(_ window: OpaquePointer?, _ drag: DragRef?) -> Int32 {
    with(window) { _ in Int32(disposeDrag(drag)) }
}

/// TrackWindowProxyDrag: drags the window's file from a global point.
@c(TrackWindowProxyDrag)
public func trackWindowProxyDrag(_ window: OpaquePointer?, _ start: HIToolboxHeaders.Point) -> Int32 {
    dragging(window) { found in track(found, from: start, modifiers: Hardware.modifiers) }
}

/// TrackWindowProxyFromExistingDrag: the same with the caller's drag, whose
/// own flavors it keeps.
@c(TrackWindowProxyFromExistingDrag)
public func trackWindowProxyFromExistingDrag(_ window: OpaquePointer?, _ start: HIToolboxHeaders.Point, _ drag: DragRef?,
                                             _ outline: RgnHandle?) -> Int32 {
    dragging(window) { found in track(found, from: start, modifiers: Hardware.modifiers, drag, outline) }
}

/// HIWindowTrackProxyDrag: the same from an event's mouse location and
/// modifier keys, with the caller's drag or, without one, one of its own.
@c(HIWindowTrackProxyDrag)
public func hiWindowTrackProxyDrag(_ window: OpaquePointer?, _ event: OpaquePointer?, _ drag: DragRef?) -> Int32 {
    dragging(window) { found in
        guard let event = reference(event)?.event, let location = MouseFollowing.location(of: event) else { return parameterError }
        let start = HIToolboxHeaders.Point(v: location.v, h: location.h)
        let bytes = event.parameter("kmod")?.bytes ?? []
        let modifiers = bytes.count == 4 ? bytes.withUnsafeBytes { $0.loadUnaligned(as: UInt32.self) } : Hardware.modifiers
        return drag == nil ? track(found, from: start, modifiers: modifiers)
            : track(found, from: start, modifiers: modifiers, drag, nil)
    }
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

/// DragControl: follows the mouse from where it went down, in global
/// coordinates, and moves the control as far as the mouse went, within the
/// limits and along the axis as DragGrayRgn has them, in the coordinates of
/// the control's window. No outline is drawn. A mouse let go outside the
/// slop rectangle leaves the control where it was.
@c(DragControl)
public func dragControl(_ control: OpaquePointer?, _ start: HIToolboxHeaders.Point, _ limit: UnsafePointer<HIToolboxHeaders.Rect>?,
                        _ slop: UnsafePointer<HIToolboxHeaders.Rect>?, _ axis: Int16) {
    guard let found = controlModel(control), let owner = windowModel(OpaquePointer(bitPattern: found.window)),
          let port = windowPort(owner) else { return }
    var previous: GrafPtr?
    GetPort(&previous)
    SetPort(port)
    defer { if let previous { SetPort(previous) } }
    var local = start
    GlobalToLocal(&local)
    let moved = dragGrayRgn(nil, local, limit, slop, axis, nil)
    let vertical = Int16(truncatingIfNeeded: moved >> 16), horizontal = Int16(truncatingIfNeeded: moved)
    // 0x8000 each way is DragGrayRgn's answer for a mouse let go outside the slop rectangle.
    guard vertical != Int16.min || horizontal != Int16.min, vertical != 0 || horizontal != 0 else { return }
    let bounds = found.control.bounds
    moveControl(control, bounds.left &+ horizontal, bounds.top &+ vertical)
}

/// DragTheRgn: DragGrayRgn, with the outline drawn in the port's pattern.
@c(DragTheRgn)
public func dragTheRgn(_ region: RgnHandle?, _ start: HIToolboxHeaders.Point, _ limit: UnsafePointer<HIToolboxHeaders.Rect>?,
                       _ slop: UnsafePointer<HIToolboxHeaders.Rect>?, _ axis: Int16,
                       _ action: (@convention(c) () -> Void)?) -> Int {
    dragGrayRgn(region, start, limit, slop, axis, action)
}
#endif

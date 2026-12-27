// Modality, sheets, drawers, the user focus, floating windows, keeping
// windows on the screen, the ideal zoom and the update calls with regions,
// in the 32-bit HIToolbox off Apple platforms: thin exports over
// HIToolboxPrivate's WindowRelations.swift and GraphiteWindows' placement.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import Foundation
import CoreFoundation
import GraphiteCore
import Graphite2D
import GraphiteWindows
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int32 = 0
private let parameterError: Int32 = -50
/// unimpErr.
private let unimplementedError: Int32 = -4

private var list: WindowList { WindowList.shared }

private func with(_ window: OpaquePointer?, _ body: (WindowModel) -> Int32) -> Int32 {
    guard let found = windowModel(window) else { return WindowStatus.invalidWindow }
    return body(found)
}

private func status(_ body: () throws(ToolboxStatus) -> Void) -> Int32 {
    do { try body() } catch { return error.status }
    return noError
}

private func rect(_ rect: HIToolboxHeaders.Rect) -> GraphiteCore.Rect {
    GraphiteCore.Rect(top: rect.top, left: rect.left, bottom: rect.bottom, right: rect.right)
}

private func rect(_ rect: GraphiteCore.Rect) -> HIToolboxHeaders.Rect {
    HIToolboxHeaders.Rect(top: rect.top, left: rect.left, bottom: rect.bottom, right: rect.right)
}

/// A Graphite region of a QD region's rectangles.
func region(of handle: RgnHandle) -> Region {
    final class Collected { var region = Region() }
    let collected = Collected()
    let parse: RegionToRectsUPP = { message, _, rectangle, data in
        guard message == 2, let rectangle, let data else { return 0 }
        let box = Unmanaged<Collected>.fromOpaque(data).takeUnretainedValue()
        let r = rectangle.pointee
        box.region = box.region.union(Region(rect: GraphiteCore.Rect(top: r.top, left: r.left, bottom: r.bottom, right: r.right)))
        return 0
    }
    // kQDParseRegionFromTopLeft.
    _ = QDRegionToRects(handle, 5, parse, Unmanaged.passUnretained(collected).toOpaque())
    return collected.region
}

// MARK: Modality and sheets

@c(SetWindowModality)
public func setWindowModality(_ window: OpaquePointer?, _ kind: UInt32, _ unavailable: OpaquePointer?) -> Int32 {
    with(window) { found in
        guard let modality = WindowModalityKind(rawValue: kind) else { return parameterError }
        found.relations.modality = modality
        found.relations.modalTarget = modality == .window ? windowModel(unavailable)?.address ?? 0 : 0
        return noError
    }
}

@c(GetWindowModality)
public func getWindowModality(_ window: OpaquePointer?, _ kind: UnsafeMutablePointer<UInt32>?,
                              _ unavailable: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    with(window) { found in
        kind?.pointee = found.relations.modality.rawValue
        unavailable?.pointee = windowPointer(list.model(at: found.relations.modalTarget))
        return noError
    }
}

@c(HIWindowIsDocumentModalTarget)
public func hiWindowIsDocumentModalTarget(_ window: OpaquePointer?, _ owner: UnsafeMutablePointer<OpaquePointer?>?) -> UInt8 {
    owner?.pointee = nil
    guard let found = windowModel(window), let modal = list.documentModalOwner(of: found) else { return 0 }
    owner?.pointee = windowPointer(modal)
    return 1
}

@c(ShowSheetWindow)
public func showSheetWindow(_ sheet: OpaquePointer?, _ parent: OpaquePointer?) -> Int32 {
    with(sheet) { found in
        guard let over = windowModel(parent) else { return WindowStatus.invalidWindow }
        return status { () throws(ToolboxStatus) in try list.showSheet(found, over: over) }
    }
}

@c(HideSheetWindow)
public func hideSheetWindow(_ sheet: OpaquePointer?) -> Int32 {
    with(sheet) { found in
        list.hideSheet(found)
        return noError
    }
}

@c(DetachSheetWindow)
public func detachSheetWindow(_ sheet: OpaquePointer?) -> Int32 {
    with(sheet) { found in status { () throws(ToolboxStatus) in try list.detachSheet(found) } }
}

@c(GetSheetWindowParent)
public func getSheetWindowParent(_ sheet: OpaquePointer?, _ parent: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    with(sheet) { found in
        guard let parent else { return parameterError }
        parent.pointee = windowPointer(list.model(at: found.relations.sheetParent))
        return noError
    }
}

// MARK: Drawers

/// Whether a window is a drawer; windowWrongStateErr is the answer for one
/// that isn't.
private func drawer(_ window: OpaquePointer?, _ body: (WindowModel) -> Int32) -> Int32 {
    with(window) { found in found.window.windowClass == .drawer ? body(found) : windowWrongState }
}

@c(SetDrawerParent)
public func setDrawerParent(_ window: OpaquePointer?, _ parent: OpaquePointer?) -> Int32 {
    drawer(window) { found in
        if parent != nil, windowModel(parent) == nil { return WindowStatus.invalidWindow }
        found.relations.drawerParent = windowModel(parent)?.address ?? 0
        return noError
    }
}

@c(GetDrawerParent)
public func getDrawerParent(_ window: OpaquePointer?) -> OpaquePointer? {
    windowModel(window).flatMap { windowPointer(list.model(at: $0.relations.drawerParent)) }
}

@c(SetDrawerPreferredEdge)
public func setDrawerPreferredEdge(_ window: OpaquePointer?, _ edge: UInt32) -> Int32 {
    drawer(window) { found in
        guard edge & ~0xF == 0 else { return parameterError }
        found.relations.drawerPreferredEdge = WindowEdges(rawValue: edge)
        return noError
    }
}

@c(GetDrawerPreferredEdge)
public func getDrawerPreferredEdge(_ window: OpaquePointer?) -> UInt32 {
    windowModel(window)?.relations.drawerPreferredEdge.rawValue ?? 0
}

@c(GetDrawerCurrentEdge)
public func getDrawerCurrentEdge(_ window: OpaquePointer?) -> UInt32 {
    windowModel(window)?.relations.drawerCurrentEdge.rawValue ?? 0
}

@c(GetDrawerState)
public func getDrawerState(_ window: OpaquePointer?) -> UInt32 {
    windowModel(window)?.relations.drawerState.rawValue ?? DrawerState.closed.rawValue
}

@c(SetDrawerOffsets)
public func setDrawerOffsets(_ window: OpaquePointer?, _ leading: ThemeFloat, _ trailing: ThemeFloat) -> Int32 {
    drawer(window) { found in
        found.relations.drawerLeading = Double(leading)
        found.relations.drawerTrailing = Double(trailing)
        return noError
    }
}

@c(GetDrawerOffsets)
public func getDrawerOffsets(_ window: OpaquePointer?, _ leading: UnsafeMutablePointer<ThemeFloat>?,
                             _ trailing: UnsafeMutablePointer<ThemeFloat>?) -> Int32 {
    drawer(window) { found in
        leading?.pointee = ThemeFloat(found.relations.drawerLeading)
        trailing?.pointee = ThemeFloat(found.relations.drawerTrailing)
        return noError
    }
}

/// OpenDrawer and CloseDrawer: at once, whether asked to be asynchronous
/// or not.
@c(OpenDrawer)
public func openDrawer(_ window: OpaquePointer?, _ edge: UInt32, _ async: UInt8) -> Int32 {
    drawer(window) { found in
        status { () throws(ToolboxStatus) in try list.openDrawer(found, edge: WindowEdges(rawValue: edge & 0xF)) }
    }
}

@c(CloseDrawer)
public func closeDrawer(_ window: OpaquePointer?, _ async: UInt8) -> Int32 {
    drawer(window) { found in
        list.closeDrawer(found)
        return noError
    }
}

@c(ToggleDrawer)
public func toggleDrawer(_ window: OpaquePointer?) -> Int32 {
    drawer(window) { found in
        if found.relations.drawerState == .open {
            list.closeDrawer(found)
            return noError
        }
        return status { () throws(ToolboxStatus) in try list.openDrawer(found, edge: []) }
    }
}

/// HIWindowCopyDrawers: a new array of the drawers a window is the parent
/// of, which the caller releases.
@c(HIWindowCopyDrawers)
public func hiWindowCopyDrawers(_ window: OpaquePointer?, _ output: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    with(window) { found in
        guard let output else { return parameterError }
        var values: [UnsafeRawPointer?] = list.drawers(of: found).map { UnsafeRawPointer(bitPattern: $0.address) }
        var callbacks = kCFTypeArrayCallBacks
        let array = values.withUnsafeMutableBufferPointer {
            CFArrayCreate(nil, $0.baseAddress, $0.count, &callbacks)
        }
        output.pointee = array.map { UnsafeRawPointer(Unmanaged.passRetained($0).toOpaque()) }
        return noError
    }
}

// MARK: Focus, activation and floating windows

/// SetUserFocusWindow: a window, or kUserFocusAuto (-1) to let the focus
/// follow the active window again.
@c(SetUserFocusWindow)
public func setUserFocusWindow(_ window: OpaquePointer?) -> Int32 {
    if UInt(bitPattern: window.map { UnsafeRawPointer($0) }) == UInt.max {
        list.userFocus = 0
        return noError
    }
    return with(window) { found in
        list.userFocus = found.address
        return noError
    }
}

@c(GetUserFocusWindow)
public func getUserFocusWindow() -> OpaquePointer? { windowPointer(list.userFocusWindow) }

@c(HIWindowShowsFocus)
public func hiWindowShowsFocus(_ window: OpaquePointer?) -> UInt8 {
    guard let found = windowModel(window), found.window.isVisible else { return 0 }
    return list.userFocusWindow === found ? 1 : 0
}

@c(SetWindowActivationScope)
public func setWindowActivationScope(_ window: OpaquePointer?, _ scope: UInt32) -> Int32 {
    with(window) { found in
        guard scope <= 2 else { return parameterError }
        found.relations.activationScope = scope
        return noError
    }
}

@c(HideFloatingWindows)
public func hideFloatingWindows() -> Int32 {
    list.hideFloatingWindows()
    return noError
}

@c(ShowFloatingWindows)
public func showFloatingWindows() -> Int32 {
    list.showFloatingWindows()
    return noError
}

@c(AreFloatingWindowsVisible)
public func areFloatingWindowsVisible() -> UInt8 { list.floatingWindowsHidden ? 0 : 1 }

// MARK: Keeping windows on the screen

private func constraintRegion(_ code: UInt16) -> WindowRegion? {
    guard let region = WindowRegion(rawValue: code), region != .update, region != .opaque else { return nil }
    return region
}

@c(ConstrainWindowToScreen)
public func constrainWindowToScreen(_ window: OpaquePointer?, _ code: UInt16, _ options: UInt32,
                                    _ screen: UnsafePointer<HIToolboxHeaders.Rect>?,
                                    _ output: UnsafeMutablePointer<HIToolboxHeaders.Rect>?) -> Int32 {
    with(window) { found in
        guard let region = constraintRegion(code) else { return WindowStatus.regionCodeInvalid }
        let within = screen.map { rect($0.pointee) } ?? list.manager.desktopBounds(of: found.window)
        let structure = found.window.constrain(region, within: within, options: WindowConstraintOptions(rawValue: options))
        output?.pointee = rect(structure)
        return noError
    }
}

/// HIWindowConstrain: as ConstrainWindowToScreen, in a coordinate space,
/// with the least to show for kWindowConstrainMoveMinimum, and the bounds
/// to start from for kWindowConstrainUseSpecifiedBounds; the region's new
/// bounds come back through them.
@c(HIWindowConstrain)
public func hiWindowConstrain(_ window: OpaquePointer?, _ code: UInt16, _ options: UInt32, _ space: UInt32,
                              _ screen: UnsafePointer<HIRect>?, _ minimum: UnsafePointer<HISize>?,
                              _ bounds: UnsafeMutablePointer<HIRect>?) -> Int32 {
    with(window) { found in
        guard let region = constraintRegion(code) else { return WindowStatus.regionCodeInvalid }
        guard let origin = coordinateOrigin(of: found, space: space) else { return parameterError }
        let within = screen.map { quickDrawRect($0.pointee, from: (0, 0)) } ?? list.manager.desktopBounds(of: found.window)
        let visible = minimum.map { GraphiteCore.Point(v: Int16(clamping: Int(Double($0.pointee.height))),
                                          h: Int16(clamping: Int(Double($0.pointee.width)))) } ?? GraphiteCore.Point(v: 1, h: 1)
        let flags = WindowConstraintOptions(rawValue: options)
        let specified = flags.contains(.useSpecifiedBounds) ? bounds.map { quickDrawRect($0.pointee, from: origin) } : nil
        let before = found.window.structureBounds
        let structure = found.window.constrain(region, within: within, options: flags, minimumVisible: visible,
                                               specified: specified)
        if let bounds {
            let current = (try? found.bounds(of: code)) ?? found.window.region(region).bounds
            let moved = flags.contains(.calculateOnly)
                ? GraphiteCore.Rect(top: current.top &+ (structure.top &- before.top), left: current.left &+ (structure.left &- before.left),
                                    bottom: current.bottom &+ (structure.bottom &- before.bottom),
                                    right: current.right &+ (structure.right &- before.right))
                : current
            bounds.pointee = hiRect(moved, from: origin)
        }
        return noError
    }
}

/// GetAvailableWindowPositioningBounds: the screen below the menu bar.
/// There is one screen, whatever device is named.
@c(GetAvailableWindowPositioningBounds)
public func getAvailableWindowPositioningBounds(_ device: GDHandle?, _ output: UnsafeMutablePointer<HIToolboxHeaders.Rect>?) -> Int32 {
    guard let output else { return parameterError }
    output.pointee = rect(list.availableBounds)
    return noError
}

@c(GetAvailableWindowPositioningRegion)
public func getAvailableWindowPositioningRegion(_ device: GDHandle?, _ output: RgnHandle?) -> Int32 {
    guard let output else { return parameterError }
    copyRegion(Region(rect: list.availableBounds), into: output)
    return noError
}

@c(HIWindowGetAvailablePositioningBounds)
public func hiWindowGetAvailablePositioningBounds(_ display: UInt32, _ space: UInt32, _ output: UnsafeMutablePointer<HIRect>?) -> Int32 {
    guard let output, space == 1 || space == 2 else { return parameterError }
    output.pointee = hiRect(list.availableBounds, from: (0, 0))
    return noError
}

/// HIWindowGetGreatestAreaDisplay: there is one display, so a window is most
/// on that. The rectangle leaves the menu bar out. The display's ID is
/// kCGNullDirectDisplay, which the calls here take for the main display.
@c(HIWindowGetGreatestAreaDisplay)
public func hiWindowGetGreatestAreaDisplay(_ window: OpaquePointer?, _ region: UInt16, _ space: UInt32,
                                           _ display: UnsafeMutablePointer<UInt32>?, _ output: UnsafeMutablePointer<HIRect>?) -> Int32 {
    guard windowModel(window) != nil else { return WindowStatus.invalidWindow }
    guard space == 1 || space == 2 else { return parameterError }
    display?.pointee = 0
    guard let output else { return noError }
    var bounds = GetMainDevice()?.pointee?.pointee.gdRect ?? HIToolboxHeaders.Rect()
    bounds.top = max(bounds.top, getMBarHeight())
    output.pointee = hiRect(GraphiteCore.Rect(top: bounds.top, left: bounds.left, bottom: bounds.bottom, right: bounds.right), from: (0, 0))
    return noError
}

// MARK: Windows in collections and resources

// A window's description in a collection, and the 'wind' resource that is one
// flattened, isn't documented, so none is written or read.

@c(StoreWindowIntoCollection)
public func storeWindow(_ window: OpaquePointer?, _ collection: OpaquePointer?) -> Int32 {
    guard windowModel(window) != nil else { return WindowStatus.invalidWindow }
    return collection == nil ? parameterError : unimplementedError
}

@c(CreateWindowFromCollection)
public func createWindow(fromCollection collection: OpaquePointer?, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    output?.pointee = nil
    return collection == nil || output == nil ? parameterError : unimplementedError
}

@c(CreateWindowFromResource)
public func createWindow(fromResource id: Int16, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let output else { return parameterError }
    output.pointee = nil
    return HIToolboxHeaders.GetResource(0x7769_6E64, id) == nil ? -192 : unimplementedError // 'wind', resNotFound
}

// MARK: Finding windows

@c(FindWindowOfClass)
public func findWindowOfClass(_ where_: UnsafePointer<HIToolboxHeaders.Point>?, _ windowClass: UInt32,
                              _ window: UnsafeMutablePointer<OpaquePointer?>?, _ part: UnsafeMutablePointer<Int16>?) -> Int32 {
    guard let where_ else { return parameterError }
    window?.pointee = nil
    part?.pointee = 0
    guard let found = list.findWindow(ofClass: windowClass, at: GraphiteCore.Point(v: where_.pointee.v, h: where_.pointee.h)) else {
        return WindowStatus.windowNotFound
    }
    window?.pointee = windowPointer(found.model)
    part?.pointee = found.part.rawValue
    return noError
}

/// HIWindowFindAtLocation: the location is global (the window space is
/// not a place to search from); the window's own location comes back in
/// its structure's coordinates.
@c(HIWindowFindAtLocation)
public func hiWindowFindAtLocation(_ location: UnsafePointer<HIPoint>?, _ space: UInt32, _ start: OpaquePointer?, _ options: UInt32,
                                   _ window: UnsafeMutablePointer<OpaquePointer?>?, _ part: UnsafeMutablePointer<Int16>?,
                                   _ windowLocation: UnsafeMutablePointer<HIPoint>?) -> Int32 {
    guard let location, space == 1 || space == 2 else { return parameterError }
    window?.pointee = nil
    part?.pointee = 0
    let point = GraphiteCore.Point(v: Int16(clamping: Int(Double(location.pointee.y).rounded(.down))),
                      h: Int16(clamping: Int(Double(location.pointee.x).rounded(.down))))
    guard let found = list.findWindow(at: point, from: windowModel(start)) else { return WindowStatus.windowNotFound }
    window?.pointee = windowPointer(found.model)
    part?.pointee = found.part.rawValue
    if let windowLocation {
        let structure = found.model.window.structureBounds
        windowLocation.pointee = HIPoint(x: location.pointee.x - ThemeFloat(structure.left),
                                         y: location.pointee.y - ThemeFloat(structure.top))
    }
    return noError
}

@c(GetWindowStructureWidths)
public func getWindowStructureWidths(_ window: OpaquePointer?, _ output: UnsafeMutablePointer<HIToolboxHeaders.Rect>?) -> Int32 {
    with(window) { found in
        guard let output else { return parameterError }
        output.pointee = rect(found.structureWidths)
        return noError
    }
}

// MARK: The ideal zoom

@c(ZoomWindowIdeal)
public func zoomWindowIdeal(_ window: OpaquePointer?, _ part: Int16, _ ideal: UnsafeMutablePointer<HIToolboxHeaders.Point>?) -> Int32 {
    with(window) { found in
        let size = ideal.map { GraphiteCore.Point(v: $0.pointee.v, h: $0.pointee.h) } ?? GraphiteCore.Point(v: 32767, h: 32767)
        return status { () throws(ToolboxStatus) in try found.zoomIdeal(part: part, idealSize: size) }
    }
}

@c(GetWindowIdealUserState)
public func getWindowIdealUserState(_ window: OpaquePointer?, _ output: UnsafeMutablePointer<HIToolboxHeaders.Rect>?) -> Int32 {
    with(window) { found in
        guard let output else { return parameterError }
        output.pointee = rect(found.relations.idealUserState ?? .zero)
        return noError
    }
}

@c(SetWindowIdealUserState)
public func setWindowIdealUserState(_ window: OpaquePointer?, _ state: UnsafePointer<HIToolboxHeaders.Rect>?) -> Int32 {
    with(window) { found in
        guard let state else { return parameterError }
        found.relations.idealUserState = rect(state.pointee)
        return noError
    }
}

@c(HIWindowGetIdealUserState)
public func hiWindowGetIdealUserState(_ window: OpaquePointer?, _ space: UInt32, _ output: UnsafeMutablePointer<HIRect>?) -> Int32 {
    with(window) { found in
        guard let output, let origin = coordinateOrigin(of: found, space: space) else { return parameterError }
        output.pointee = hiRect(found.relations.idealUserState ?? .zero, from: origin)
        return noError
    }
}

@c(HIWindowSetIdealUserState)
public func hiWindowSetIdealUserState(_ window: OpaquePointer?, _ space: UInt32, _ state: UnsafePointer<HIRect>?) -> Int32 {
    with(window) { found in
        guard let state, let origin = coordinateOrigin(of: found, space: space) else { return parameterError }
        found.relations.idealUserState = quickDrawRect(state.pointee, from: origin)
        return noError
    }
}

// MARK: Updates with regions, scrolling and screen updates

/// InvalWindowRgn and ValidWindowRgn: the region is in the port's
/// coordinates.
@c(InvalWindowRgn)
public func invalWindowRgn(_ window: OpaquePointer?, _ handle: RgnHandle?) -> Int32 {
    with(window) { found in
        guard let handle else { return parameterError }
        let origin = found.window.uncollapsedContentBounds
        for piece in region(of: handle).rectangles { found.window.invalidate(piece.offsetBy(dh: origin.left, dv: origin.top)) }
        return noError
    }
}

@c(ValidWindowRgn)
public func validWindowRgn(_ window: OpaquePointer?, _ handle: RgnHandle?) -> Int32 {
    with(window) { found in
        guard let handle else { return parameterError }
        let origin = found.window.uncollapsedContentBounds
        for piece in region(of: handle).rectangles { found.window.validate(piece.offsetBy(dh: origin.left, dv: origin.top)) }
        return noError
    }
}

/// DisableScreenUpdates and EnableScreenUpdates: counted, so that they
/// nest; the windows' pixels are shown as they are drawn either way.
@c(DisableScreenUpdates)
public func disableScreenUpdates() -> Int32 {
    list.screenUpdatesDisabled += 1
    return noError
}

@c(EnableScreenUpdates)
public func enableScreenUpdates() -> Int32 {
    list.screenUpdatesDisabled = max(0, list.screenUpdatesDisabled - 1)
    return noError
}

// MARK: The rest

/// GetWindowOwnerCount: the older name of the number of references.
@c(GetWindowOwnerCount)
public func getWindowOwnerCount(_ window: OpaquePointer?, _ output: UnsafeMutablePointer<UInt>?) -> Int32 {
    with(window) { _ in
        guard let output else { return parameterError }
        output.pointee = getWindowRetainCount(window)
        return noError
    }
}

@c(SetWindowContentColor)
public func setWindowContentColor(_ window: OpaquePointer?, _ color: UnsafePointer<HIToolboxHeaders.RGBColor>?) -> Int32 {
    with(window) { found in
        guard let color else { return parameterError }
        found.relations.contentColor = (color.pointee.red, color.pointee.green, color.pointee.blue)
        return noError
    }
}

@c(GetWindowContentColor)
public func getWindowContentColor(_ window: OpaquePointer?, _ color: UnsafeMutablePointer<HIToolboxHeaders.RGBColor>?) -> Int32 {
    with(window) { found in
        guard let color else { return parameterError }
        let stored = found.relations.contentColor
        color.pointee = HIToolboxHeaders.RGBColor(red: stored.red, green: stored.green, blue: stored.blue)
        return noError
    }
}

/// The transitions aren't animated: each ends at once where it would:
/// shown (1), hidden (2), or moved (3) or resized (4) to a structure.
private func transition(_ found: WindowModel, _ action: UInt32, _ bounds: GraphiteCore.Rect?) -> Int32 {
    switch action {
    case 1: found.window.show()
    case 2: found.window.hide()
    case 3, 4:
        guard let bounds else { return parameterError }
        try? found.window.setBounds(bounds, region: .structure)
    default: return parameterError
    }
    return noError
}

@c(TransitionWindow)
public func transitionWindow(_ window: OpaquePointer?, _ effect: UInt32, _ action: UInt32,
                             _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?) -> Int32 {
    with(window) { found in transition(found, action, bounds.map { rect($0.pointee) }) }
}

@c(TransitionWindowAndParent)
public func transitionWindowAndParent(_ window: OpaquePointer?, _ parent: OpaquePointer?, _ effect: UInt32, _ action: UInt32,
                                      _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?) -> Int32 {
    with(window) { found in transition(found, action, bounds.map { rect($0.pointee) }) }
}

/// TransitionWindowWithOptions: the bounds are global; the options, among
/// them the sheet's parent, change nothing done at once.
@c(TransitionWindowWithOptions)
public func transitionWindowWithOptions(_ window: OpaquePointer?, _ effect: UInt32, _ action: UInt32,
                                        _ bounds: UnsafePointer<HIRect>?, _ async: UInt8, _ options: UnsafeRawPointer?) -> Int32 {
    with(window) { found in transition(found, action, bounds.map { quickDrawRect($0.pointee, from: (0, 0)) }) }
}

#endif

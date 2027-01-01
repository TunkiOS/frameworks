// The Window Manager of the 32-bit HIToolbox, off Apple platforms. Each
// WindowRef is an HIObject whose model, kept by its address, is
// HIToolboxPrivate's WindowModel over GraphiteWindows' window; the list of
// windows is WindowList's. A window's port is a QD graphics world over the
// window's own buffer, so that what QD draws there is the window's content.
// These functions convert arguments and keep what only C has: ports, Core
// Foundation strings, controls.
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
private let memoryFullError: Int32 = -108

// MARK: Windows and their objects

enum Windows {
    /// Tells QD where a window's port is on the screen, for LocalToGlobal
    /// and GlobalToLocal; installed with the first port.
    static let placePorts: Void = {
        PortOrigins.provider = { port in
            WindowList.shared.model(withPort: port).map { $0.window.uncollapsedContentBounds.topLeft }
        }
    }()

    /// The windows' object finalizer, installed with the first window.
    static let setUp: Void = addToolboxObjectFinalizer { address in
        guard let model = WindowList.shared.forget(address) else { return }
        cleanUpCustomDefinition(of: model)
        forgetDialog(ofWindow: address)
        disposeControls(ofWindow: address)
        WindowGroupList.shared.forgetWindow(address)
        forgetDockTile(ofWindow: address)
        disposeContentPattern(of: model)
        ToolbarRegistry.shared.forget(window: address)
        for reference in [model.alternateTitle, model.toolbar, model.toolbarView, model.settings.dockTileMenu] where reference != 0 { release(reference) }
    }

    /// A new window with its object, in front of the others of its layer.
    static func make(windowClass: GraphiteWindows.WindowClass, attributes: GraphiteWindows.WindowAttributes, content: GraphiteCore.Rect,
                     title: PascalString = PascalString(), procID: Int16? = nil,
                     definition: (any WindowDefinition)? = nil) -> Result<WindowModel, ToolboxStatus> {
        _ = setUp
        let window: Window
        do throws(MacError) {
            window = try WindowList.shared.manager.newWindow(
                windowClass: windowClass, attributes: attributes, bounds: content, title: title,
                definition: definition ?? procID.flatMap(ClassicWindowDefinition.init(procID:)))
        } catch {
            return .failure(ToolboxStatus(error.code))
        }
        _ = StandardRouting.setUp
        guard let object = makeToolboxObject(classIdentifier: "com.apple.HIWindow") else {
            window.dispose()
            return .failure(ToolboxStatus(memoryFullError))
        }
        let model = WindowModel(address: object.address, window: window, procID: procID)
        WindowList.shared.add(model)
        makeViews(ofWindow: model)
        return .success(model)
    }
}

private func model(_ window: OpaquePointer?) -> WindowModel? {
    window.flatMap { WindowList.shared.model(at: UInt(bitPattern: UnsafeRawPointer($0))) }
}

/// The window a WindowRef names, for the other Window Manager files.
func windowModel(_ window: OpaquePointer?) -> WindowModel? { model(window) }

/// The WindowRef of a window, for the other Window Manager files.
func windowPointer(_ model: WindowModel?) -> OpaquePointer? { pointer(model) }

/// A window's port, made when first asked for, for the other Window Manager files.
func windowPort(_ model: WindowModel) -> CGrafPtr? { port(of: model) }

private func pointer(_ model: WindowModel?) -> OpaquePointer? {
    model.flatMap { OpaquePointer(bitPattern: $0.address) }
}

/// Runs a call on a window, answering errInvalidWindowPtr for anything that
/// isn't one.
private func with(_ window: OpaquePointer?, _ body: (WindowModel) -> Int32) -> Int32 {
    guard let found = model(window) else { return WindowStatus.invalidWindow }
    return body(found)
}

private func status(_ body: () throws(ToolboxStatus) -> Void) -> Int32 {
    do { try body() } catch { return error.status }
    return noError
}

// MARK: Geometry

private func rect(_ rect: HIToolboxHeaders.Rect) -> GraphiteCore.Rect {
    GraphiteCore.Rect(top: rect.top, left: rect.left, bottom: rect.bottom, right: rect.right)
}

private func rect(_ rect: GraphiteCore.Rect) -> HIToolboxHeaders.Rect {
    HIToolboxHeaders.Rect(top: rect.top, left: rect.left, bottom: rect.bottom, right: rect.right)
}

private func point(_ point: HIToolboxHeaders.Point) -> GraphiteCore.Point {
    GraphiteCore.Point(v: point.v, h: point.h)
}

// MARK: Strings

private func pascal(_ string: UnsafePointer<UInt8>?) -> PascalString {
    guard let string else { return PascalString() }
    return PascalString(bytes: UnsafeBufferPointer(start: string + 1, count: Int(string[0])))
}

private func write(_ string: PascalString, to output: UnsafeMutablePointer<UInt8>?) {
    guard let output else { return }
    let bytes = string.bytes
    output[0] = UInt8(bytes.count)
    for index in bytes.indices { output[index + 1] = bytes[index] }
}

// MARK: Ports

/// The window's port, made over its buffer the first time it is asked for
/// and again when the content was resized: a graphics world, 32 bits deep,
/// its rectangle the content's in local coordinates.
private func port(of model: WindowModel) -> CGrafPtr? {
    let pixels = model.window.pixels
    if model.port != 0, model.portPixels === pixels { return CGrafPtr(bitPattern: model.port) }
    var bounds = rect(model.portBounds)
    var world: GWorldPtr?
    let made = NewGWorldFromPtr(&world, 32, &bounds, nil, nil, 0,
                                pixels.baseAddress.assumingMemoryBound(to: CChar.self), Int32(pixels.rowBytes))
    guard made == 0, let world else { return model.port == 0 ? nil : CGrafPtr(bitPattern: model.port) }
    if let old = model.portPixels { model.retiredPixels.append(old) }
    model.port = UInt(bitPattern: UnsafeRawPointer(world))
    _ = Windows.placePorts
    model.portPixels = pixels
    return world
}

// MARK: Making and keeping windows

@c(CreateNewWindow)
public func createNewWindow(_ windowClass: UInt32, _ attributes: UInt32, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?,
                            _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let bounds, let output else { return parameterError }
    guard let kind = GraphiteWindows.WindowClass(rawValue: windowClass) else { return WindowStatus.parameter }
    switch Windows.make(windowClass: kind, attributes: GraphiteWindows.WindowAttributes(rawValue: attributes), content: rect(bounds.pointee)) {
    case .success(let model):
        output.pointee = pointer(model)
        return noError
    case .failure(let failure):
        output.pointee = nil
        return failure.status
    }
}

/// NewCWindow and NewWindow: a window of a classic definition, or of one
/// the program registered for the procID, its storage the Window Manager's
/// whatever the program gave.
func newClassicWindow(_ bounds: UnsafePointer<HIToolboxHeaders.Rect>?, _ title: UnsafePointer<UInt8>?,
                              _ visible: UInt8, _ procID: Int16, _ behind: OpaquePointer?,
                              _ goAway: UInt8, _ referenceConstant: UInt) -> OpaquePointer? {
    guard let bounds else { return nil }
    let content = rect(bounds.pointee)
    let made: WindowModel
    if let definition = ClassicWindowDefinition(procID: procID) {
        let kind = definition.kind(goAway: goAway != 0)
        guard case .success(let model) = Windows.make(windowClass: kind.windowClass, attributes: kind.attributes,
                                                      content: content, title: pascal(title), procID: procID) else { return nil }
        made = model
    } else {
        guard let model = makeRegisteredWindow(procID: procID, content: content, title: pascal(title), goAway: goAway != 0) else { return nil }
        made = model
    }
    made.window.referenceConstant = referenceConstant
    // behind: -1 (in front of all), NULL (behind all), or a window.
    if UInt(bitPattern: behind) != UInt.max {
        let others = WindowList.shared.ordered.filter { $0 !== made }
        if let other = behind == nil ? others.last : model(behind) {
            made.window.sendBehind(other.window)
        }
    }
    if visible != 0 { made.window.show() }
    return pointer(made)
}

@c(NewCWindow)
public func newCWindow(_ storage: UnsafeMutableRawPointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?,
                       _ title: UnsafePointer<UInt8>?, _ visible: UInt8, _ procID: Int16, _ behind: OpaquePointer?,
                       _ goAway: UInt8, _ referenceConstant: UInt) -> OpaquePointer? {
    newClassicWindow(bounds, title, visible, procID, behind, goAway, referenceConstant)
}

@c(NewWindow)
public func newWindow(_ storage: UnsafeMutableRawPointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?,
                      _ title: UnsafePointer<UInt8>?, _ visible: UInt8, _ procID: Int16, _ behind: OpaquePointer?,
                      _ goAway: UInt8, _ referenceConstant: UInt) -> OpaquePointer? {
    newClassicWindow(bounds, title, visible, procID, behind, goAway, referenceConstant)
}

/// GetNewCWindow and GetNewWindow: a classic window from the 'WIND'
/// resource of an ID, read through CarbonCore's Resource Manager. NULL if
/// no open file has it, or it is too short. The resource stays loaded.
private func newWindow(fromResource id: Int16, _ behind: OpaquePointer?) -> OpaquePointer? {
    guard let handle = HIToolboxHeaders.GetResource(0x5749_4E44, id), let block = handle.pointee else { return nil }
    let size = Int(HIToolboxHeaders.GetHandleSize(handle))
    let bytes = UnsafeRawBufferPointer(start: UnsafeRawPointer(block), count: max(size, 0))
    guard let template = WindowTemplate(bytes: bytes) else { return nil }
    var bounds = rect(template.bounds)
    let characters = template.title.bytes.prefix(255)
    let title = [UInt8(characters.count)] + characters
    return title.withUnsafeBufferPointer { title in
        newClassicWindow(&bounds, title.baseAddress, template.isVisible ? 1 : 0, template.procID, behind,
                         template.hasGoAway ? 1 : 0, UInt(template.referenceConstant))
    }
}

@c(GetNewCWindow)
public func getNewCWindow(_ id: Int16, _ storage: UnsafeMutableRawPointer?, _ behind: OpaquePointer?) -> OpaquePointer? {
    newWindow(fromResource: id, behind)
}

@c(GetNewWindow)
public func getNewWindow(_ id: Int16, _ storage: UnsafeMutableRawPointer?, _ behind: OpaquePointer?) -> OpaquePointer? {
    newWindow(fromResource: id, behind)
}

/// The window goes from the screen and the list at once; its object, and
/// what it holds, when the last reference is released.
@c(DisposeWindow)
public func disposeWindow(_ window: OpaquePointer?) {
    guard let found = model(window) else { return }
    found.window.hide()
    release(found.address)
}

@c(RetainWindow)
public func retainWindow(_ window: OpaquePointer?) -> Int32 {
    with(window) { found in
        retain(found.address)
        return noError
    }
}

@c(ReleaseWindow)
public func releaseWindow(_ window: OpaquePointer?) -> Int32 {
    with(window) { found in
        release(found.address)
        return noError
    }
}

/// The object's references, which Core Foundation counts; read through the
/// Swift runtime, as the portable Core Foundation's objects are Swift's.
@c(GetWindowRetainCount)
public func getWindowRetainCount(_ window: OpaquePointer?) -> UInt {
    guard let found = model(window), let reference = UnsafeRawPointer(bitPattern: found.address) else { return 0 }
    return UInt(_getRetainCount(Unmanaged<AnyObject>.fromOpaque(reference).takeUnretainedValue()))
}

@c(IsValidWindowPtr)
public func isValidWindowPtr(_ window: OpaquePointer?) -> UInt8 {
    model(window) == nil ? 0 : 1
}

@c(IsValidWindowClass)
public func isValidWindowClass(_ windowClass: UInt32) -> UInt8 {
    GraphiteWindows.WindowClass(rawValue: windowClass) == nil ? 0 : 1
}

// MARK: The list

@c(FrontWindow)
public func frontWindow() -> OpaquePointer? { pointer(WindowList.shared.frontWindow) }

@c(FrontNonFloatingWindow)
public func frontNonFloatingWindow() -> OpaquePointer? { pointer(WindowList.shared.frontNonFloatingWindow) }

@c(ActiveNonFloatingWindow)
public func activeNonFloatingWindow() -> OpaquePointer? { pointer(WindowList.shared.activeNonFloatingWindow) }

@c(GetWindowList)
public func getWindowList() -> OpaquePointer? { pointer(WindowList.shared.ordered.first) }

@c(GetNextWindow)
public func getNextWindow(_ window: OpaquePointer?) -> OpaquePointer? {
    model(window).flatMap { pointer(WindowList.shared.next(after: $0)) }
}

@c(GetPreviousWindow)
public func getPreviousWindow(_ window: OpaquePointer?) -> OpaquePointer? {
    model(window).flatMap { pointer(WindowList.shared.previous(before: $0)) }
}

@c(GetFrontWindowOfClass)
public func getFrontWindowOfClass(_ windowClass: UInt32, _ mustBeVisible: UInt8) -> OpaquePointer? {
    pointer(WindowList.shared.windows(ofClass: windowClass, visibleOnly: mustBeVisible != 0).first)
}

@c(GetNextWindowOfClass)
public func getNextWindowOfClass(_ window: OpaquePointer?, _ windowClass: UInt32, _ mustBeVisible: UInt8) -> OpaquePointer? {
    guard let found = model(window) else { return nil }
    let list = WindowList.shared.ordered
    guard let index = list.firstIndex(where: { $0 === found }) else { return nil }
    return pointer(list[(index + 1)...].first {
        (windowClass == 0xFFFF_FFFF || $0.window.windowClass.rawValue == windowClass)
            && (mustBeVisible == 0 || $0.window.isVisible)
    })
}

@c(FindWindow)
public func findWindow(_ where_: HIToolboxHeaders.Point, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int16 {
    let found = WindowList.shared.manager.findWindow(at: point(where_))
    output?.pointee = found.window.flatMap { pointer(WindowList.shared.model(of: $0)) }
    return Int16(found.part.rawValue)
}

// MARK: Order and activation

@c(SelectWindow)
public func selectWindow(_ window: OpaquePointer?) { model(window)?.window.select() }

@c(BringToFront)
public func bringToFront(_ window: OpaquePointer?) { model(window)?.window.bringToFront() }

@c(SendBehind)
public func sendBehind(_ window: OpaquePointer?, _ behind: OpaquePointer?) {
    guard let found = model(window) else { return }
    // NULL sends it behind every window.
    let others = WindowList.shared.ordered.filter { $0 !== found }
    guard let other = behind == nil ? others.last : model(behind) else { return }
    found.window.sendBehind(other.window)
}

@c(ActivateWindow)
public func activateWindow(_ window: OpaquePointer?, _ activate: UInt8) -> Int32 {
    with(window) { found in
        found.window.activate(activate != 0)
        return noError
    }
}

@c(IsWindowActive)
public func isWindowActive(_ window: OpaquePointer?) -> UInt8 { model(window)?.window.isActive == true ? 1 : 0 }

@c(HiliteWindow)
public func hiliteWindow(_ window: OpaquePointer?, _ hilite: UInt8) { model(window)?.isHilited = hilite != 0 }

@c(IsWindowHilited)
public func isWindowHilited(_ window: OpaquePointer?) -> UInt8 { model(window)?.isHighlighted == true ? 1 : 0 }

@c(GetWindowActivationScope)
public func getWindowActivationScope(_ window: OpaquePointer?, _ output: UnsafeMutablePointer<UInt32>?) -> Int32 {
    with(window) { found in
        guard let output else { return parameterError }
        output.pointee = found.activationScope
        return noError
    }
}

// MARK: Showing

@c(ShowWindow)
public func showWindow(_ window: OpaquePointer?) { model(window)?.window.show() }

@c(HideWindow)
public func hideWindow(_ window: OpaquePointer?) { model(window)?.window.hide() }

@c(ShowHide)
public func showHide(_ window: OpaquePointer?, _ show: UInt8) { model(window)?.window.showHide(show != 0) }

@c(IsWindowVisible)
public func isWindowVisible(_ window: OpaquePointer?) -> UInt8 { model(window)?.window.isVisible == true ? 1 : 0 }

/// Whether the window would be shown were nothing hiding it; nothing here
/// hides a window that the program shows, so it is whether it is shown.
@c(IsWindowLatentVisible)
public func isWindowLatentVisible(_ window: OpaquePointer?, _ reasons: UnsafeMutablePointer<UInt32>?) -> UInt8 {
    reasons?.pointee = 0
    return isWindowVisible(window)
}

// MARK: Bounds

@c(GetWindowBounds)
public func getWindowBounds(_ window: OpaquePointer?, _ code: UInt16, _ output: UnsafeMutablePointer<HIToolboxHeaders.Rect>?) -> Int32 {
    with(window) { found in
        guard let output else { return parameterError }
        return status { () throws(ToolboxStatus) in output.pointee = rect(try found.bounds(of: code)) }
    }
}

@c(SetWindowBounds)
public func setWindowBounds(_ window: OpaquePointer?, _ code: UInt16, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?) -> Int32 {
    with(window) { found in
        guard let bounds else { return parameterError }
        return status { () throws(ToolboxStatus) in try found.setBounds(rect(bounds.pointee), of: code) }
    }
}

@c(MoveWindow)
public func moveWindow(_ window: OpaquePointer?, _ h: Int16, _ v: Int16, _ front: UInt8) {
    model(window)?.window.move(h: h, v: v, front: front != 0)
}

@c(MoveWindowStructure)
public func moveWindowStructure(_ window: OpaquePointer?, _ h: Int16, _ v: Int16) -> Int32 {
    with(window) { found in
        found.window.moveStructure(h: h, v: v)
        return noError
    }
}

@c(SizeWindow)
public func sizeWindow(_ window: OpaquePointer?, _ width: Int16, _ height: Int16, _ update: UInt8) {
    model(window)?.size(width: width, height: height, update: update != 0)
}

@c(GetWindowPortBounds)
public func getWindowPortBounds(_ window: OpaquePointer?, _ output: UnsafeMutablePointer<HIToolboxHeaders.Rect>?)
    -> UnsafeMutablePointer<HIToolboxHeaders.Rect>? {
    guard let output else { return nil }
    if let found = model(window) { output.pointee = rect(found.portBounds) }
    return output
}

@c(RepositionWindow)
public func repositionWindow(_ window: OpaquePointer?, _ parent: OpaquePointer?, _ method: UInt32) -> Int32 {
    with(window) { found in
        guard let how = GraphiteWindows.WindowPositionMethod(rawValue: method) else { return parameterError }
        return status { () throws(ToolboxStatus) in
            do throws(MacError) { try WindowList.shared.manager.reposition(found.window, method: how, relativeTo: model(parent)?.window) }
            catch { throw ToolboxStatus(error.code) }
        }
    }
}

// MARK: Zooming and collapsing

@c(ZoomWindow)
public func zoomWindow(_ window: OpaquePointer?, _ part: Int16, _ front: UInt8) {
    model(window)?.zoom(part: part, front: front != 0)
}

@c(IsWindowInStandardState)
public func isWindowInStandardState(_ window: OpaquePointer?, _ idealSize: UnsafePointer<HIToolboxHeaders.Point>?,
                                    _ output: UnsafeMutablePointer<HIToolboxHeaders.Rect>?) -> UInt8 {
    guard let found = model(window) else { return 0 }
    output?.pointee = rect(found.window.standardState)
    return found.window.isInStandardState ? 1 : 0
}

@c(GetWindowStandardState)
public func getWindowStandardState(_ window: OpaquePointer?, _ output: UnsafeMutablePointer<HIToolboxHeaders.Rect>?)
    -> UnsafeMutablePointer<HIToolboxHeaders.Rect>? {
    guard let output else { return nil }
    if let found = model(window) { output.pointee = rect(found.window.standardState) }
    return output
}

@c(SetWindowStandardState)
public func setWindowStandardState(_ window: OpaquePointer?, _ state: UnsafePointer<HIToolboxHeaders.Rect>?) {
    guard let state else { return }
    model(window)?.window.setStandardState(rect(state.pointee))
}

@c(GetWindowUserState)
public func getWindowUserState(_ window: OpaquePointer?, _ output: UnsafeMutablePointer<HIToolboxHeaders.Rect>?)
    -> UnsafeMutablePointer<HIToolboxHeaders.Rect>? {
    guard let output else { return nil }
    if let found = model(window) { output.pointee = rect(found.window.userState) }
    return output
}

@c(SetWindowUserState)
public func setWindowUserState(_ window: OpaquePointer?, _ state: UnsafePointer<HIToolboxHeaders.Rect>?) {
    guard let state else { return }
    model(window)?.window.setUserState(rect(state.pointee))
}

@c(CollapseWindow)
public func collapseWindow(_ window: OpaquePointer?, _ collapse: UInt8) -> Int32 {
    with(window) { found in
        if collapse != 0 { found.window.collapse() } else { found.window.expand() }
        return noError
    }
}

@c(CollapseAllWindows)
public func collapseAllWindows(_ collapse: UInt8) -> Int32 {
    for found in WindowList.shared.ordered where found.isCollapsable && found.window.isVisible {
        if collapse != 0 { found.window.collapse() } else { found.window.expand() }
    }
    return noError
}

@c(IsWindowCollapsed)
public func isWindowCollapsed(_ window: OpaquePointer?) -> UInt8 { model(window)?.isCollapsed == true ? 1 : 0 }

@c(IsWindowCollapsable)
public func isWindowCollapsable(_ window: OpaquePointer?) -> UInt8 { model(window)?.isCollapsable == true ? 1 : 0 }

// MARK: Class, attributes and kind

@c(GetWindowClass)
public func getWindowClass(_ window: OpaquePointer?, _ output: UnsafeMutablePointer<UInt32>?) -> Int32 {
    with(window) { found in
        guard let output else { return parameterError }
        output.pointee = found.window.windowClass.rawValue
        return noError
    }
}

@c(GetWindowAttributes)
public func getWindowAttributes(_ window: OpaquePointer?, _ output: UnsafeMutablePointer<UInt32>?) -> Int32 {
    with(window) { found in
        guard let output else { return parameterError }
        output.pointee = found.window.attributes.rawValue
        return noError
    }
}

@c(ChangeWindowAttributes)
public func changeWindowAttributes(_ window: OpaquePointer?, _ set: UInt32, _ clear: UInt32) -> Int32 {
    with(window) { found in
        found.window.changeAttributes(add: GraphiteWindows.WindowAttributes(rawValue: set), remove: GraphiteWindows.WindowAttributes(rawValue: clear))
        return noError
    }
}

/// The attributes as numbers (kHIWindowBit...), each its bit's index plus
/// one, in a list that ends with 0.
private func attributes(_ list: UnsafePointer<Int32>?) -> GraphiteWindows.WindowAttributes {
    guard var entry = list else { return [] }
    var result: GraphiteWindows.WindowAttributes = []
    while entry.pointee != 0 {
        if (1...32).contains(entry.pointee) { result.insert(GraphiteWindows.WindowAttributes(rawValue: 1 << UInt32(entry.pointee - 1))) }
        entry += 1
    }
    return result
}

/// HIWindowCreate: CreateNewWindow, or with a definition
/// CreateCustomWindow, by attribute numbers. Those past 32 aren't kept.
@c(HIWindowCreate)
public func hiWindowCreate(_ windowClass: UInt32, _ list: UnsafePointer<Int32>?, _ definition: UnsafePointer<WindowDefSpec>?,
                           _ space: UInt32, _ bounds: UnsafePointer<HIRect>?,
                           _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let bounds, space == 1 || space == 2 else { return parameterError }
    let content = quickDrawRect(bounds.pointee, from: (0, 0)), bits = attributes(list).rawValue
    var box = HIToolboxHeaders.Rect(top: content.top, left: content.left, bottom: content.bottom, right: content.right)
    guard let definition else { return createNewWindow(windowClass, bits, &box, output) }
    return createCustomWindow(definition, windowClass, bits, &box, output)
}

@c(HIWindowChangeAttributes)
public func hiWindowChangeAttributes(_ window: OpaquePointer?, _ set: UnsafePointer<Int32>?, _ clear: UnsafePointer<Int32>?) -> Int32 {
    with(window) { found in
        found.window.changeAttributes(add: attributes(set), remove: attributes(clear))
        return noError
    }
}

@c(HIWindowTestAttribute)
public func hiWindowTestAttribute(_ window: OpaquePointer?, _ attribute: Int32) -> UInt8 {
    guard let found = model(window), (1...32).contains(attribute) else { return 0 }
    return found.window.attributes.rawValue & 1 << UInt32(attribute - 1) == 0 ? 0 : 1
}

@c(GetWindowFeatures)
public func getWindowFeatures(_ window: OpaquePointer?, _ output: UnsafeMutablePointer<UInt32>?) -> Int32 {
    with(window) { found in
        guard let output else { return parameterError }
        output.pointee = found.window.features.rawValue
        return noError
    }
}

@c(GetWindowKind)
public func getWindowKind(_ window: OpaquePointer?) -> Int16 { model(window)?.window.kindCode ?? 0 }

@c(SetWindowKind)
public func setWindowKind(_ window: OpaquePointer?, _ kind: Int16) { model(window)?.window.kindCode = kind }

@c(GetWRefCon)
public func getWRefCon(_ window: OpaquePointer?) -> UInt { model(window)?.window.referenceConstant ?? 0 }

@c(SetWRefCon)
public func setWRefCon(_ window: OpaquePointer?, _ data: UInt) { model(window)?.window.referenceConstant = data }

@c(GetWVariant)
public func getWVariant(_ window: OpaquePointer?) -> Int16 { model(window)?.variant ?? 0 }

// MARK: Titles

@c(SetWTitle)
public func setWTitle(_ window: OpaquePointer?, _ title: UnsafePointer<UInt8>?) { model(window)?.window.title = pascal(title) }

@c(GetWTitle)
public func getWTitle(_ window: OpaquePointer?, _ output: UnsafeMutablePointer<UInt8>?) {
    write(model(window)?.window.title ?? PascalString(), to: output)
}

/// The title is kept as Mac OS Roman, as GetWTitle answers it; characters
/// that has none of become question marks.
@c(SetWindowTitleWithCFString)
public func setWindowTitleWithCFString(_ window: OpaquePointer?, _ title: UnsafeRawPointer?) -> Int32 {
    with(window) { found in
        guard let value = string(title) else { return parameterError }
        let bytes = value.map { MacRoman.encode(String($0)) ?? [UInt8(ascii: "?")] }.joined()
        found.window.title = PascalString(bytes: bytes.prefix(PascalString.maximumLength))
        return noError
    }
}

@c(CopyWindowTitleAsCFString)
public func copyWindowTitleAsCFString(_ window: OpaquePointer?, _ output: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    with(window) { found in
        guard let output else { return parameterError }
        output.pointee = createString(MacRoman.decode(found.window.title.bytes))
        return noError
    }
}

@c(SetWindowAlternateTitle)
public func setWindowAlternateTitle(_ window: OpaquePointer?, _ title: UnsafeRawPointer?) -> Int32 {
    with(window) { found in
        let address = UInt(bitPattern: title)
        if address != 0 { retain(address) }
        if found.alternateTitle != 0 { release(found.alternateTitle) }
        found.alternateTitle = address
        return noError
    }
}

@c(CopyWindowAlternateTitle)
public func copyWindowAlternateTitle(_ window: OpaquePointer?, _ output: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    with(window) { found in
        guard let output else { return parameterError }
        if found.alternateTitle != 0 { retain(found.alternateTitle) }
        output.pointee = UnsafeMutableRawPointer(bitPattern: found.alternateTitle)
        return noError
    }
}

@c(SetWindowModified)
public func setWindowModified(_ window: OpaquePointer?, _ modified: UInt8) -> Int32 {
    with(window) { found in
        found.isModified = modified != 0
        return noError
    }
}

@c(IsWindowModified)
public func isWindowModified(_ window: OpaquePointer?) -> UInt8 { model(window)?.isModified == true ? 1 : 0 }

// MARK: Properties

@c(SetWindowProperty)
public func setWindowProperty(_ window: OpaquePointer?, _ creator: UInt32, _ tag: UInt32, _ size: UInt,
                              _ buffer: UnsafeRawPointer?) -> Int32 {
    with(window) { found in
        guard size == 0 || buffer != nil else { return parameterError }
        let bytes = buffer.map { Array(UnsafeRawBufferPointer(start: $0, count: Int(size))) } ?? []
        return status { () throws(ToolboxStatus) in try found.properties.set(bytes, creator: creator, tag: tag) }
    }
}

@c(GetWindowProperty)
public func getWindowProperty(_ window: OpaquePointer?, _ creator: UInt32, _ tag: UInt32, _ size: UInt,
                              _ actualSize: UnsafeMutablePointer<UInt>?, _ buffer: UnsafeMutableRawPointer?) -> Int32 {
    with(window) { found in
        status { () throws(ToolboxStatus) in
            let bytes = try found.properties.value(creator: creator, tag: tag)
            let count = min(bytes.count, Int(size))
            if let buffer, count > 0 { bytes.withUnsafeBytes { buffer.copyMemory(from: $0.baseAddress!, byteCount: count) } }
            actualSize?.pointee = UInt(count)
        }
    }
}

@c(GetWindowPropertySize)
public func getWindowPropertySize(_ window: OpaquePointer?, _ creator: UInt32, _ tag: UInt32,
                                  _ output: UnsafeMutablePointer<UInt>?) -> Int32 {
    with(window) { found in
        status { () throws(ToolboxStatus) in
            output?.pointee = UInt(try found.properties.value(creator: creator, tag: tag).count)
        }
    }
}

@c(RemoveWindowProperty)
public func removeWindowProperty(_ window: OpaquePointer?, _ creator: UInt32, _ tag: UInt32) -> Int32 {
    with(window) { found in
        status { () throws(ToolboxStatus) in try found.properties.remove(creator: creator, tag: tag) }
    }
}

@c(GetWindowPropertyAttributes)
public func getWindowPropertyAttributes(_ window: OpaquePointer?, _ creator: UInt32, _ tag: UInt32,
                                        _ output: UnsafeMutablePointer<UInt32>?) -> Int32 {
    with(window) { found in
        status { () throws(ToolboxStatus) in
            output?.pointee = try found.properties.attributes(creator: creator, tag: tag)
        }
    }
}

@c(ChangeWindowPropertyAttributes)
public func changeWindowPropertyAttributes(_ window: OpaquePointer?, _ creator: UInt32, _ tag: UInt32,
                                           _ set: UInt32, _ clear: UInt32) -> Int32 {
    with(window) { found in
        status { () throws(ToolboxStatus) in
            try found.properties.changeAttributes(creator: creator, tag: tag, set: set, clear: clear)
        }
    }
}

// MARK: Ports and updates

@c(GetWindowPort)
public func getWindowPort(_ window: OpaquePointer?) -> CGrafPtr? { model(window).flatMap(port(of:)) }

/// GetWindowStructurePort: the port a window's frame is drawn in. Graphite
/// draws the frame itself and a window has one port, its content's, which
/// is the answer here.
@c(GetWindowStructurePort)
public func getWindowStructurePort(_ window: OpaquePointer?) -> CGrafPtr? { getWindowPort(window) }

@c(GetWindowFromPort)
public func getWindowFromPort(_ port: CGrafPtr?) -> OpaquePointer? {
    pointer(WindowList.shared.model(withPort: UInt(bitPattern: port.map { UnsafeRawPointer($0) })))
}

@c(SetPortWindowPort)
public func setPortWindowPort(_ window: OpaquePointer?) {
    guard let found = model(window), let windowPort = port(of: found) else { return }
    SetPort(windowPort)
}

@c(InvalWindowRect)
public func invalWindowRect(_ window: OpaquePointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?) -> Int32 {
    with(window) { found in
        guard let bounds else { return parameterError }
        let origin = found.window.uncollapsedContentBounds
        found.window.invalidate(rect(bounds.pointee).offsetBy(dh: origin.left, dv: origin.top))
        return noError
    }
}

@c(ValidWindowRect)
public func validWindowRect(_ window: OpaquePointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?) -> Int32 {
    with(window) { found in
        guard let bounds else { return parameterError }
        let origin = found.window.uncollapsedContentBounds
        found.window.validate(rect(bounds.pointee).offsetBy(dh: origin.left, dv: origin.top))
        return noError
    }
}

/// BeginUpdate limits drawing to what needs it, and takes it as drawn: the
/// port's visible region becomes the update region's bounds, in the port's
/// coordinates, until EndUpdate gives the whole content back.
@c(BeginUpdate)
public func beginUpdate(_ window: OpaquePointer?) {
    guard let found = model(window), let windowPort = port(of: found) else { return }
    let origin = found.window.uncollapsedContentBounds
    var update = rect(found.window.updateRegion.bounds.offsetBy(dh: -origin.left, dv: -origin.top))
    found.window.beginUpdate()
    guard let region = NewRgn() else { return }
    RectRgn(region, &update)
    SetPortVisibleRegion(windowPort, region)
    DisposeRgn(region)
}

@c(EndUpdate)
public func endUpdate(_ window: OpaquePointer?) {
    guard let found = model(window), let windowPort = port(of: found) else { return }
    found.window.endUpdate()
    var whole = rect(found.portBounds)
    guard let region = NewRgn() else { return }
    RectRgn(region, &whole)
    SetPortVisibleRegion(windowPort, region)
    DisposeRgn(region)
}

@c(IsWindowUpdatePending)
public func isWindowUpdatePending(_ window: OpaquePointer?) -> UInt8 { model(window)?.window.needsUpdate == true ? 1 : 0 }

@c(HIWindowFlush)
public func hiWindowFlush(_ window: OpaquePointer?) -> Int32 {
    with(window) { found in
        found.window.flush()
        return noError
    }
}

// MARK: Default and cancel buttons

@c(SetWindowDefaultButton)
public func setWindowDefaultButton(_ window: OpaquePointer?, _ control: OpaquePointer?) -> Int32 {
    with(window) { found in
        found.defaultButton = UInt(bitPattern: control.map { UnsafeRawPointer($0) })
        return noError
    }
}

@c(GetWindowDefaultButton)
public func getWindowDefaultButton(_ window: OpaquePointer?, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    with(window) { found in
        guard let output else { return parameterError }
        output.pointee = OpaquePointer(bitPattern: found.defaultButton)
        return noError
    }
}

@c(SetWindowCancelButton)
public func setWindowCancelButton(_ window: OpaquePointer?, _ control: OpaquePointer?) -> Int32 {
    with(window) { found in
        found.cancelButton = UInt(bitPattern: control.map { UnsafeRawPointer($0) })
        return noError
    }
}

@c(GetWindowCancelButton)
public func getWindowCancelButton(_ window: OpaquePointer?, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    with(window) { found in
        guard let output else { return parameterError }
        output.pointee = OpaquePointer(bitPattern: found.cancelButton)
        return noError
    }
}

#endif

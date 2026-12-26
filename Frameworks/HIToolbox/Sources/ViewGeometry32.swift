// The HIView calls of the 32-bit HIToolbox, off Apple platforms, that place
// views, convert between their coordinates, find the one at a point and move
// them about the hierarchy. HIToolboxPrivate's ViewGeometry does the work.
//
// Views draw at once when they change, in a compositing window too, and the
// window is asked to draw what they leave.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import GraphiteCore
import Graphite2D
import GraphiteControls
import GraphiteViews
import GraphiteWindows
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int32 = 0
private let parameterError: Int32 = -50

private var registry: ControlRegistry { .shared }

private func pointer(_ model: ControlModel?) -> OpaquePointer? { model.flatMap { OpaquePointer(bitPattern: $0.address) } }

/// Fits a window's own views to it as it is now.
func placeViews(ofWindow address: UInt) {
    guard let owner = windowModel(OpaquePointer(bitPattern: address)) else { return }
    let content = owner.window.uncollapsedContentBounds
    registry.placeWindowViews(of: address, structure: owner.window.structureBounds.offsetBy(dh: 0 &- content.left, dv: 0 &- content.top),
                              content: owner.portBounds)
}

/// Gives a new window its root and content views.
func makeViews(ofWindow owner: WindowModel) {
    _ = Controls.setUp
    guard let frame = makeToolboxObject(classIdentifier: "com.apple.HIView") else { return }
    guard let content = makeToolboxObject(classIdentifier: "com.apple.HIView") else { return release(frame.address) }
    do throws(ToolboxStatus) {
        try registry.makeWindowViews(window: owner.address, frameAddress: frame.address, contentAddress: content.address,
                                     isCompositing: owner.window.attributes.contains(.compositing))
        placeViews(ofWindow: owner.address)
        if owner.window.attributes.contains(.compositing) { HIToolboxPrivate.EventLoop.main.beforeWaiting = renderCompositingWindows }
        // Its buffer is new then and will be drawn whole.
        let address = owner.address
        owner.window.contentResized = { _ in
            placeViews(ofWindow: address)
            for each in registry.drawingOrder(of: address) { syncListBox(each) }
        }
    } catch {
        release(frame.address)
        release(content.address)
    }
}

private func with(_ view: OpaquePointer?, _ body: (ControlModel) -> Int32) -> Int32 {
    guard let found = controlModel(view) else { return ViewStatus.noView }
    placeViews(ofWindow: found.window)
    return body(found)
}

private func viewRect(_ rect: HIRect) -> ViewRect {
    ViewRect(x: Double(rect.origin.x), y: Double(rect.origin.y), width: Double(rect.size.width), height: Double(rect.size.height))
}

private func hiRect(_ rect: ViewRect) -> HIRect {
    var out = HIRect()
    out.origin.x = .init(rect.origin.x)
    out.origin.y = .init(rect.origin.y)
    out.size.width = .init(rect.size.width)
    out.size.height = .init(rect.size.height)
    return out
}

// MARK: Frames

@c(HIViewGetFrame)
public func viewFrame(_ view: OpaquePointer?, _ output: UnsafeMutablePointer<HIRect>?) -> Int32 {
    with(view) { found in
        guard let output else { return parameterError }
        output.pointee = hiRect(registry.frame(of: found))
        return noError
    }
}

@c(HIViewGetBounds)
public func viewBounds(_ view: OpaquePointer?, _ output: UnsafeMutablePointer<HIRect>?) -> Int32 {
    with(view) { found in
        guard let output else { return parameterError }
        output.pointee = hiRect(registry.localBounds(of: found))
        return noError
    }
}

/// Gives a view a frame, drawing it there and erasing where it was, and the
/// same for those beside it that are laid out by it.
func setFrame(_ frame: ViewRect, of view: ControlModel) {
    guard frame != registry.frame(of: view) else { return }
    let others = registry.siblingsLaidOut(by: view).filter { $0.control.isVisibleInHierarchy }
    for each in others { eraseControl(each) }
    reshape(view) { registry.setFrame(frame, of: view) }
    for each in others {
        for inside in registry.drawingOrder(from: each) { syncListBox(inside) }
        redrawControl(each)
    }
}

@c(HIViewSetFrame)
public func setViewFrame(_ view: OpaquePointer?, _ frame: UnsafePointer<HIRect>?) -> Int32 {
    with(view) { found in
        guard let frame else { return parameterError }
        setFrame(viewRect(frame.pointee), of: found)
        return noError
    }
}

@c(HIViewMoveBy)
public func moveView(_ view: OpaquePointer?, _ dx: ThemeFloat, _ dy: ThemeFloat) -> Int32 {
    with(view) { found in
        setFrame(registry.frame(of: found).offsetBy(ViewPoint(x: Double(dx), y: Double(dy))), of: found)
        return noError
    }
}

@c(HIViewPlaceInSuperviewAt)
public func placeView(_ view: OpaquePointer?, _ x: ThemeFloat, _ y: ThemeFloat) -> Int32 {
    with(view) { found in
        setFrame(ViewRect(origin: ViewPoint(x: Double(x), y: Double(y)), size: registry.frame(of: found).size), of: found)
        return noError
    }
}

/// HIViewSetBoundsOrigin: nothing is drawn, as the reference says, so a
/// program can scroll what is there.
@c(HIViewSetBoundsOrigin)
public func setViewBoundsOrigin(_ view: OpaquePointer?, _ x: ThemeFloat, _ y: ThemeFloat) -> Int32 {
    with(view) { found in
        registry.setBoundsOrigin(ViewPoint(x: Double(x), y: Double(y)), of: found)
        for each in registry.drawingOrder(from: found) { syncListBox(each) }
        return noError
    }
}

// MARK: Converting

/// How far to move something of one view's coordinates for another's; NULL
/// is the window's structure.
private func offset(_ source: OpaquePointer?, _ destination: OpaquePointer?, _ body: (ViewPoint) -> Void) -> Int32 {
    let from = controlModel(source), to = controlModel(destination)
    guard (source == nil || from != nil) && (destination == nil || to != nil) else { return ViewStatus.noView }
    for each in [from, to] { if let each { placeViews(ofWindow: each.window) } }
    guard let delta = registry.offset(from: from, to: to) else { return parameterError }
    body(delta)
    return noError
}

@c(HIViewConvertPoint)
public func convertViewPoint(_ point: UnsafeMutablePointer<HIPoint>?, _ source: OpaquePointer?, _ destination: OpaquePointer?) -> Int32 {
    guard let point else { return parameterError }
    return offset(source, destination) { delta in
        point.pointee.x += .init(delta.x)
        point.pointee.y += .init(delta.y)
    }
}

@c(HIViewConvertRect)
public func convertViewRect(_ rect: UnsafeMutablePointer<HIRect>?, _ source: OpaquePointer?, _ destination: OpaquePointer?) -> Int32 {
    guard let rect else { return parameterError }
    return offset(source, destination) { delta in
        rect.pointee.origin.x += .init(delta.x)
        rect.pointee.origin.y += .init(delta.y)
    }
}

@c(HIViewConvertRegion)
public func convertViewRegion(_ handle: RgnHandle?, _ source: OpaquePointer?, _ destination: OpaquePointer?) -> Int32 {
    guard let handle else { return parameterError }
    return offset(source, destination) { delta in
        let moved = ViewRect(origin: delta, size: .zero).pixels.topLeft
        OffsetRgn(handle, moved.h, moved.v)
    }
}

// MARK: Hits

@c(HIViewGetPartHit)
public func viewPartHit(_ view: OpaquePointer?, _ point: UnsafePointer<HIPoint>?, _ output: UnsafeMutablePointer<Int16>?) -> Int32 {
    with(view) { found in
        guard let point, let output else { return parameterError }
        let place = registry.contentPoint(ViewPoint(x: Double(point.pointee.x), y: Double(point.pointee.y)), of: found)
        output.pointee = registry.partHit(found, at: place)
        return noError
    }
}

@c(HIViewGetSubviewHit)
public func viewSubviewHit(_ view: OpaquePointer?, _ point: UnsafePointer<HIPoint>?, _ deep: UInt8,
                           _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    with(view) { found in
        guard let point, let output else { return parameterError }
        let place = registry.contentPoint(ViewPoint(x: Double(point.pointee.x), y: Double(point.pointee.y)), of: found)
        output.pointee = pointer(registry.subviewHit(found, at: place, deep: deep != 0))
        return noError
    }
}

// MARK: The hierarchy

@c(HIViewGetRoot)
public func windowRootView(_ window: OpaquePointer?) -> OpaquePointer? {
    windowModel(window).flatMap { pointer(registry.rootView(of: $0.address)) }
}

@c(HIViewIsCompositingEnabled)
public func viewIsCompositing(_ view: OpaquePointer?) -> UInt8 {
    controlModel(view).map { registry.isCompositing($0.window) } == true ? 1 : 0
}

@c(HIViewAddSubview)
public func addSubview(_ parent: OpaquePointer?, _ child: OpaquePointer?) -> Int32 {
    guard let container = controlModel(parent), let view = controlModel(child) else { return ViewStatus.noView }
    placeViews(ofWindow: view.window)
    placeViews(ofWindow: container.window)
    container.updateDefinitionFeatures()
    let moves = view.control.superControl !== container.control
    let wasShown = view.window != 0 && view.control.isVisibleInHierarchy
    if moves, wasShown { eraseControl(view) }
    if moves { tellEmbedder(of: view, added: false) }
    var status = noError
    do throws(ToolboxStatus) { try registry.addSubview(view, to: container) } catch { status = error.status }
    if moves, view.control.superControl != nil { tellEmbedder(of: view, added: true) }
    for each in registry.drawingOrder(from: view) { syncListBox(each) }
    if moves { redrawControl(view) }
    return status
}

/// HIViewRemoveFromSuperview: the view stays, in no window, and is the
/// program's to release.
@c(HIViewRemoveFromSuperview)
public func removeFromSuperview(_ view: OpaquePointer?) -> Int32 {
    with(view) { found in
        guard found.control.superControl != nil, found.windowPart == nil else { return noError }
        if found.control.isVisibleInHierarchy { eraseControl(found) }
        tellEmbedder(of: found, added: false)
        registry.removeFromSuperview(found)
        return noError
    }
}

@c(HIViewSetZOrder)
public func setViewOrder(_ view: OpaquePointer?, _ operation: UInt32, _ other: OpaquePointer?) -> Int32 {
    with(view) { found in
        guard let order = ControlList.Order(rawValue: operation), other == nil || controlModel(other) != nil else { return parameterError }
        do throws(MacError) { try found.control.order(order, controlModel(other)?.control) } catch { return error.code }
        redrawControl(found.control.superControl.flatMap(registry.model(of:)) ?? found)
        return noError
    }
}
#endif

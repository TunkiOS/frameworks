// Drawing and tracking controls in the 32-bit HIToolbox, off Apple
// platforms. GraphiteControls draws a control in its window's port, the
// GraphiteWindows port over the same buffer as the window's QuickDraw port;
// HIToolboxPrivate's ControlTrack does TrackControl's work as the window
// tracking calls' mouse moves. These functions find the window, convert
// points and call the program's action procedures.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import Foundation
import GraphiteCore
import Graphite2D
import GraphiteControls
import GraphiteWindows
import GraphiteMenus
import HIToolboxPrivate
import HIToolboxHeaders

private typealias ActionProcedure = @convention(c) (OpaquePointer?, Int16) -> Void

private func model(_ control: OpaquePointer?) -> ControlModel? {
    control.flatMap { ControlRegistry.shared.model(at: UInt(bitPattern: UnsafeRawPointer($0))) }
}

private func window(of model: ControlModel) -> WindowModel? {
    windowModel(OpaquePointer(bitPattern: model.window))
}

private typealias PaneDrawProcedure = @convention(c) (OpaquePointer?, Int16) -> Void

/// Draws a control in a port. In a compositing window nothing is drawn
/// outside the views it is in, and a pane's procedure, or a view's handler, can't
/// draw outside its own.
private func draw(_ model: ControlModel, in port: Graphite2D.Port) {
    let visible = ControlRegistry.shared.visibleBounds(of: model)
    guard visible != model.control.bounds || ((model.control.kind == .userPane || model.isCustomView) && ControlRegistry.shared.isCompositing(model.window)) else {
        return drawWhole(model, in: port)
    }
    guard !visible.isEmpty, let owner = window(of: model), let quickDraw = windowPort(owner), let clip = NewRgn() else { return }
    defer { DisposeRgn(clip) }
    let whole = port.clipRegion, area = whole.intersection(Region(rect: visible))
    copyRegion(area, into: clip)
    port.clipRegion = area
    defer { port.clipRegion = whole }
    inPort(quickDraw, clippedTo: clip) { drawWhole(model, in: port) }
}

/// Draws a control in a port: GraphiteControls' look for the standard
/// kinds, and a user pane's own drawing procedure, called with its
/// window's QuickDraw port current. A program's own definition draws its
/// control the same way.
private func drawWhole(_ model: ControlModel, in port: Graphite2D.Port) {
    guard ControlRegistry.shared.isDrawingEnabled(model) else { return }
    // A pop-up button shows its menu's chosen item as the menu is now.
    if model.isPopupButton { model.syncPopup(with: popupMenu(of: model)) }
    if let custom = model.custom {
        // The whole control, and only while it is shown.
        if model.control.isVisibleInHierarchy { custom.tell(ControlDefinitionMessage.draw) }
        return
    }
    guard model.control.kind == .userPane else {
        takeWindowFont(for: model)
        let title = model.control.title, observer = model.control.changeHandler
        if !model.displaysTitle {
            // The title it has isn't changed.
            model.control.changeHandler = nil
            model.control.title = PascalString()
        }
        model.control.draw(in: port)
        if !model.displaysTitle {
            model.control.title = title
            model.control.changeHandler = observer
        }
        if model.control.isListBox, model.control.isVisibleInHierarchy { drawListBox(model) }
        if model.dataBrowser != nil, model.control.isVisibleInHierarchy { drawDataBrowser(model, in: port) }
        if model.isTextView, model.control.isVisibleInHierarchy { drawTextView(model) }
        return
    }
    guard model.control.isVisibleInHierarchy, let address = model.pane.callback(for: 0x6472_6177), address != 0, // 'draw'
          let owner = window(of: model), let quickDraw = windowPort(owner) else { return }
    var previous: GrafPtr?
    GetPort(&previous)
    SetPort(quickDraw)
    unsafeBitCast(UnsafeRawPointer(bitPattern: address)!, to: PaneDrawProcedure.self)(OpaquePointer(bitPattern: model.address), 0)
    if let previous { SetPort(previous) }
}

/// Draws a control again in its window, if it is shown, as the calls that
/// change one do.
func redrawControl(_ model: ControlModel) {
    guard model.control.isVisibleInHierarchy, let owner = window(of: model) else { return }
    for each in ControlRegistry.shared.drawingOrder(from: model) { draw(each, in: owner.window.port) }
}

/// Erases a control and draws it again, for one whose text changed: some
/// draw their text on what is behind them.
func redrawControlText(_ model: ControlModel) {
    guard model.control.isVisibleInHierarchy, ControlRegistry.shared.isDrawingEnabled(model), let owner = window(of: model) else { return }
    owner.window.port.perform(.erase, rect: ControlRegistry.shared.visibleBounds(of: model))
    redrawControl(model)
}

/// Erases a control that was hidden and asks its window to draw the place
/// again.
func eraseControl(_ model: ControlModel) {
    guard let owner = window(of: model) else { return }
    let visible = ControlRegistry.shared.visibleBounds(of: model)
    owner.window.port.perform(.erase, rect: visible)
    owner.invalidateContent(visible)
}

/// Draws a compositing window's views where part of it needs it, and there
/// only. A view's own procedure may dispose of others, or of the window.
func drawViews(in area: Region, of owner: WindowModel) {
    guard let port = windowPort(owner), let clip = NewRgn() else { return }
    defer { DisposeRgn(clip) }
    copyRegion(area, into: clip)
    let window = OpaquePointer(bitPattern: owner.address), whole = owner.window.port.clipRegion
    owner.window.port.clipRegion = whole.intersection(area)
    defer { owner.window.port.clipRegion = whole }
    for each in ControlRegistry.shared.views(in: area, of: owner.address) {
        guard windowModel(window) === owner else { return }
        guard controlModel(OpaquePointer(bitPattern: each.address)) === each else { continue }
        inPort(port, clippedTo: clip) { draw(each, in: owner.window.port) }
    }
}

@c(DrawControls)
public func drawControls(_ window: OpaquePointer?) {
    guard let owner = windowModel(window) else { return }
    for each in ControlRegistry.shared.drawingOrder(of: owner.address) { draw(each, in: owner.window.port) }
}

@c(Draw1Control)
public func draw1Control(_ control: OpaquePointer?) {
    guard let found = model(control) else { return }
    redrawControl(found)
}

/// UpdateControls: the controls that touch the region, or all of them for
/// none.
@c(UpdateControls)
public func updateControls(_ window: OpaquePointer?, _ region: RgnHandle?) {
    guard let owner = windowModel(window) else { return }
    var limit: GraphiteCore.Rect?
    if let region {
        var bounds = HIToolboxHeaders.Rect()
        _ = GetRegionBounds(region, &bounds)
        limit = GraphiteCore.Rect(top: bounds.top, left: bounds.left, bottom: bounds.bottom, right: bounds.right)
    }
    for each in ControlRegistry.shared.drawingOrder(of: owner.address)
    where limit.map({ each.control.bounds.intersects($0) }) ?? true {
        draw(each, in: owner.window.port)
    }
}

/// DrawControlInCurrentPort: in the current port when it is a window's,
/// else in the control's own window.
@c(DrawControlInCurrentPort)
public func drawControlInCurrentPort(_ control: OpaquePointer?) {
    guard let found = model(control) else { return }
    var current: GrafPtr?
    GetPort(&current)
    let target = WindowList.shared.model(withPort: UInt(bitPattern: current.map { UnsafeRawPointer($0) })) ?? window(of: found)
    guard let target, found.control.isVisibleInHierarchy else { return }
    for each in ControlRegistry.shared.drawingOrder(from: found) { draw(each, in: target.window.port) }
}

// MARK: Tracking

/// The menu a pop-up button was given, if it is still a menu.
func popupMenu(of model: ControlModel) -> GraphiteMenus.Menu? {
    menuModel(OpaquePointer(bitPattern: model.popupMenu))?.menu
}

/// The action procedure TrackControl calls: none for NULL, the control's
/// own for -1, else the one given.
private func actionProcedure(_ action: UnsafeRawPointer?, of model: ControlModel) -> ActionProcedure? {
    let address = UInt(bitPattern: action)
    let chosen = address == UInt.max ? model.action : address
    // A control's own action of -1 is its definition's to take.
    guard chosen != UInt.max else { return nil }
    return UnsafeRawPointer(bitPattern: chosen).map { unsafeBitCast($0, to: ActionProcedure.self) }
}

private func track(_ control: OpaquePointer?, _ start: HIToolboxHeaders.Point, modifiers: UInt16,
                   _ action: UnsafeRawPointer?) -> Int16 {
    guard let found = model(control), let owner = window(of: found) else { return 0 }
    if let part = trackPane(found, from: start, action) { return part }
    if let part = trackDefined(found, from: start, modifiers: modifiers, action) { return part }
    let origin = owner.window.uncollapsedContentBounds
    func local(_ point: GraphiteCore.Point) -> GraphiteCore.Point {
        GraphiteCore.Point(v: point.v &- origin.top, h: point.h &- origin.left)
    }
    let tracking = ControlTrack(model: found, start: GraphiteCore.Point(v: start.v, h: start.h))
    guard tracking.part != 0 else { return 0 }
    if found.isTextView { return tracking.part < 254 ? trackTextView(found, from: start, modifiers: modifiers) : 0 }
    if found.control.isListBox { return tracking.part < 254 ? trackListBox(found, from: start, modifiers: modifiers) : 0 }
    if found.dataBrowser != nil {
        if let bar = dataBrowserBar(of: found, at: start) {
            return track(OpaquePointer(bitPattern: bar.address), start, modifiers: modifiers, nil) == 0 ? 0 : tracking.part
        }
        return trackDataBrowser(found, from: start, modifiers: modifiers)
    }
    if found.isPopupButton {
        // The menu opens with the chosen item over the button; a choice
        // is the new value, and the part hit is the answer.
        guard tracking.part < 254, let menu = popupMenu(of: found) else { return 0 }
        found.syncPopup(with: menu)
        let corner = found.popupCorner(origin: GraphiteCore.Point(v: origin.top, h: origin.left))
        guard found.choosePopupItem(popUp(menu, at: corner, item: Int(found.control.value)), from: menu) else { return 0 }
        redrawControl(found)
        return tracking.part
    }
    if tracking.part == ControlPart.comboBoxDisclosure.rawValue, found.isComboBox {
        showComboBoxList(of: found, origin: GraphiteCore.Point(v: origin.top, h: origin.left))
        return tracking.part
    }
    let iconEvent = found.isSearchField ? TextFieldEvent.clicked(part: tracking.part) : nil
    if iconEvent == TextFieldEvent.searchClicked, found.searchMenu != 0 {
        showSearchMenu(of: found, origin: GraphiteCore.Point(v: origin.top, h: origin.left))
        return tracking.part
    }
    if found.control.isEditText, iconEvent == nil {
        // The text the mouse is dragged over is selected.
        let anchor = GraphiteCore.Point(v: start.v, h: start.h)
        func select(_ point: GraphiteCore.Point) {
            let before = found.control.selection
            found.selectText(from: anchor, to: point, in: owner.window.port)
            if found.control.selection != before { redrawControl(found) }
        }
        select(anchor)
        let global = GraphiteCore.Point(v: start.v &+ origin.top, h: start.h &+ origin.left)
        select(local(followMouse(from: global) { select(local($0)) }))
        return tracking.part
    }
    let procedure = actionProcedure(action, of: found)
    let definitionActs = UInt(bitPattern: action) == UInt.max && found.action == UInt.max
    func update(_ due: Int16?) {
        if tracking.needsDrawing {
            redrawControl(found)
            tracking.drew()
        }
        if let scroll = ControlRegistry.shared.scrollView(withBar: found) { scrollWithBar(found, part: due ?? ControlTrack.indicatorPart, in: scroll) }
        if let browser = ControlRegistry.shared.dataBrowser(withBar: found) { scrollDataBrowser(browser, withBar: found, part: due ?? ControlTrack.indicatorPart) }
        if let due, let procedure { procedure(control, due) }
        if let due, definitionActs { found.custom?.tell(ControlDefinitionMessage.autoTrack, Int(due)) }
    }
    update(tracking.start())
    let global = GraphiteCore.Point(v: start.v &+ origin.top, h: start.h &+ origin.left)
    let end = followMouse(from: global) { point in update(tracking.move(to: local(point))) }
    let part = tracking.end(at: local(end))
    update(nil)
    if tracking.clockChanged { tellClockChanged(found) }
    if part != 0, let iconEvent { _ = tellField(found, iconEvent) }
    // A radio group's other buttons went off.
    if let group = tracking.changedGroup.flatMap({ ControlRegistry.shared.model(of: $0) }) { redrawControl(group) }
    return part
}

@c(TrackControl)
public func trackControl(_ control: OpaquePointer?, _ start: HIToolboxHeaders.Point, _ action: UnsafeRawPointer?) -> Int16 {
    let part = track(control, start, modifiers: UInt16(truncatingIfNeeded: Hardware.modifiers), action)
    controlWasHit(control, part: part, modifiers: Hardware.modifiers)
    return part
}

/// HandleControlClick: TrackControl's work; the modifiers say what a click
/// in a list box selects, and go on in the hit event.
@c(HandleControlClick)
public func handleControlClick(_ control: OpaquePointer?, _ start: HIToolboxHeaders.Point, _ modifiers: UInt16,
                               _ action: UnsafeRawPointer?) -> Int16 {
    let part = track(control, start, modifiers: modifiers, action)
    controlWasHit(control, part: part, modifiers: UInt32(modifiers))
    return part
}
#endif

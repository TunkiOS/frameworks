// A program's own views in the 32-bit HIToolbox, off Apple platforms: objects
// of classes over kHIViewClassID. A view is a control whose messages go to its
// handlers as events of the control class; HIToolboxPrivate's ControlEvents
// says which of its changes it is told of. Its handlers get no Core Graphics
// context to draw in, as there is none here: they draw in the current port,
// whose coordinates are the view's own in a compositing window.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import GraphiteCore
import GraphiteControls
import GraphiteEvents
import HIToolboxPrivate
import HIToolboxHeaders

private typealias Kind = ControlEventKind
private typealias Message = ControlDefinitionMessage

private let noError: Int32 = 0
/// dragNotAcceptedErr.
private let dragNotAccepted: Int32 = -1857
/// errInvalidPartCode.
private let invalidPart: Int32 = -30588
/// kActivateAndIgnoreClick.
private let activateAndIgnore: UInt32 = 2

private var registry: ControlRegistry { ControlRegistry.shared }

private func target(of view: ControlModel) -> EventDispatchTarget? { HIObjectInstance.at(view.address)?.target }

/// Sends a view an event that asks it something: its handlers' answer, and
/// the event with what they said.
private func ask(_ view: ControlModel, _ event: CarbonEvent) -> (result: EventHandlingResult, event: CarbonEvent) {
    var event = event
    event.time = currentEventTime()
    let sent = EventReference(event)
    let result = target(of: view)?.send(sent) ?? .notHandled
    return (result, sent.event)
}

private func isHandled(_ result: EventHandlingResult) -> Bool {
    if case .handled = result { return true }
    return false
}

/// The status of an answer, with the one for an event no handler took.
private func status(_ result: EventHandlingResult, unhandled: Int32) -> Int32 {
    switch result {
    case .handled: return noError
    case .notHandled: return unhandled
    case .error(let status): return status
    }
}

/// An event with a point of the window's content, as the view has it.
private func mouseEvent(_ kind: UInt32, _ view: ControlModel, at point: HIToolboxHeaders.Point, modifiers: UInt16) -> CarbonEvent {
    var event = CarbonEvent(control: kind, for: view)
    event.set("mloc", registry.handlerPoint(GraphiteCore.Point(v: point.v, h: point.h), of: view))
    event.set("kmod", "magn", UInt32(modifiers))
    return event
}

// MARK: Telling a view of changes

/// Has every control's handlers told of its changes. The events are only made
/// for one with a handler that takes them.
func sendControlChanges() {
    registry.sendEvent = { view, event in
        guard let target = target(of: view), target.isWatched(event.type) else { return }
        _ = ask(view, event)
    }
}

/// Tells each class of a new view's to initialize it, from the base down, and
/// takes the features they leave. A status other than 0 makes no view.
func initializeView(_ object: HIObjectInstance) -> Int32 {
    guard let view = controlModel(at: object.address), view.isCustomView else { return noError }
    let collection = ControlInTheMaking.current?.collection
    ControlInTheMaking.current = nil
    if let collection { view.takeInitialValues { collectionItem(collection, $0) } }
    var features = CustomViewFeatures.initial
    let status = object.sendToClasses(Kind.type(Kind.initialize)) {
        var event = CarbonEvent(control: Kind.initialize, for: view)
        event.time = currentEventTime()
        event.set("cftr", "magn", features)
        if let collection { event.set("icol", "cltn", UInt(bitPattern: collection)) }
        return EventReference(event)
    } then: { answered in
        features = answered.event.value("cftr", as: UInt32.self) ?? features
    }
    if status == noError { view.takeInitialViewFeatures(features) }
    return status
}

/// Tells a view's handlers, all of them, that it goes, once.
func tellViewDisposed(at address: UInt) {
    guard let view = controlModel(at: address), view.isCustomView else { return }
    view.custom?.dispose()
}

// MARK: Messages

/// Makes a control a view of the program's class. A view may take the focus;
/// its handlers say whether it does.
func makeCustomView(_ view: ControlModel) {
    view.setDefinition(CustomControl(viewFeatures: CustomViewFeatures.initial) { [unowned view] _, message, parameter in
        send(view, message, parameter)
    })
    view.control.takesFocus = true
}

private func record<Record>(_ parameter: Int, as type: Record.Type) -> UnsafeMutablePointer<Record>? {
    UnsafeMutablePointer(bitPattern: parameter)
}

/// Does what a definition function would with a message, by asking the view's
/// handlers. 0 for one there is no event for.
private func send(_ view: ControlModel, _ message: Int16, _ parameter: Int) -> Int {
    switch message {
    case Message.draw:
        drawView(view)
    case Message.test:
        return Int(withPort(of: view) { partHit(view, parameter) })
    case Message.focus:
        // Only a view that takes text, or all that can, isn't known here.
        var event = CarbonEvent(control: Kind.setFocusPart, for: view)
        event.set("cprt", "cprt", Int16(truncatingIfNeeded: parameter))
        event.set("cfev", "bool", UInt8(0))
        let (result, answer) = ask(view, event)
        return isHandled(result) ? Int(answer.value("cprt", as: Int16.self) ?? 0) : 0
    case Message.setData, Message.getData:
        guard let access = record(parameter, as: ControlDataAccessRec.self) else { return Int(ControlDataTag.notSupported) }
        return Int(accessData(of: view, setting: message == Message.setData, &access.pointee))
    case Message.getRegion:
        guard let asked = record(parameter, as: ControlGetRegionRec.self), let region = asked.pointee.region else { return Int(invalidPart) }
        return Int(getRegion(of: view, part: asked.pointee.part, region))
    case Message.setCursor:
        guard let asked = record(parameter, as: ControlSetCursorRec.self) else { return 0 }
        let event = mouseEvent(Kind.setCursor, view, at: asked.pointee.localPoint, modifiers: asked.pointee.modifiers)
        asked.pointee.cursorWasSet = isHandled(ask(view, event).result)
    case Message.contextualMenuClick:
        guard let asked = record(parameter, as: ControlContextualMenuClickRec.self) else { return 0 }
        let modifiers = UInt16(truncatingIfNeeded: Hardware.modifiers)
        let event = mouseEvent(Kind.contextualMenuClick, view, at: asked.pointee.localPoint, modifiers: modifiers)
        asked.pointee.menuDisplayed = isHandled(ask(view, event).result)
    case Message.clickActivation:
        guard let asked = record(parameter, as: ControlClickActivationRec.self) else { return 0 }
        var event = mouseEvent(Kind.clickActivation, view, at: asked.pointee.localPoint, modifiers: asked.pointee.modifiers)
        event.set("wind", "wind", view.window)
        let (result, answer) = ask(view, event)
        asked.pointee.result = isHandled(result) ? answer.value("clac", as: UInt32.self) ?? activateAndIgnore : activateAndIgnore
    case Message.dragEnter, Message.dragWithin, Message.dragLeave, Message.dragReceive:
        return drag(over: view, message, UInt(bitPattern: parameter))
    case Message.setUpBackground:
        guard let asked = record(parameter, as: ControlBackgroundRec.self) else { return 0 }
        var event = CarbonEvent(control: 5, for: view) // kEventControlApplyBackground
        event.set("cddp", "shor", asked.pointee.depth)
        event.set("cdic", "bool", UInt8(asked.pointee.colorDevice ? 1 : 0))
        return Int(status(ask(view, event).result, unhandled: noError))
    case Message.applyTextColor:
        guard let asked = record(parameter, as: ControlApplyTextColorRec.self) else { return 0 }
        var event = CarbonEvent(control: 6, for: view) // kEventControlApplyTextColor
        event.set("cddp", "shor", asked.pointee.depth)
        event.set("cdic", "bool", UInt8(asked.pointee.colorDevice ? 1 : 0))
        return Int(status(ask(view, event).result, unhandled: noError))
    case Message.dispose:
        _ = target(of: view)?.send(EventReference(CarbonEvent(control: Kind.dispose, for: view)), toAllHandlers: true)
    default:
        break
    }
    return 0
}

/// The part a view's handlers say is at a point. A view that doesn't say has
/// none there, so a click in it isn't tracked.
private func partHit(_ view: ControlModel, _ parameter: Int) -> Int16 {
    let packed = UInt32(truncatingIfNeeded: parameter)
    let point = GraphiteCore.Point(v: Int16(truncatingIfNeeded: packed >> 16), h: Int16(truncatingIfNeeded: packed))
    var event = CarbonEvent(control: Kind.hitTest, for: view)
    event.set("mloc", registry.handlerPoint(point, of: view))
    let (result, answer) = ask(view, event)
    return isHandled(result) ? answer.value("cprt", as: Int16.self) ?? 0 : 0
}

private func accessData(of view: ControlModel, setting: Bool, _ access: inout ControlDataAccessRec) -> Int32 {
    var event = CarbonEvent(control: setting ? Kind.setData : Kind.getData, for: view)
    event.set("cprt", "cprt", Int16(truncatingIfNeeded: Int32(bitPattern: access.part)))
    event.set("cdtg", "enum", access.tag)
    event.set("cdbf", "ptr ", UInt(bitPattern: access.dataPtr))
    event.set("cdbs", "magn", UInt32(truncatingIfNeeded: access.size))
    let (result, answer) = ask(view, event)
    if isHandled(result), !setting { access.size = Int(answer.value("cdbs", as: UInt32.self) ?? 0) }
    return status(result, unhandled: ControlDataTag.notSupported)
}

// QUIRK: Mac OS X 10.5.8 (PowerPC) answered for a view that left the event: its
// whole rectangle for the structure (-1) and clickable (-4) parts, nothing for
// the opaque one (-3) and errInvalidPartCode for any other. Observed through
// HIViewCopyPartShape (HIView-macos-10.5.8-ppc.txt in Graphite's
// ReferenceTests); pinned by Load32.c.
private func getRegion(of view: ControlModel, part: Int16, _ region: RgnHandle) -> Int32 {
    var event = CarbonEvent(control: Kind.partRegion, for: view)
    event.set("cprt", "cprt", part)
    event.set("cpsh", "bool", UInt8(0))
    event.set("crgn", "rgnh", UInt(bitPattern: region))
    let result = ask(view, event).result
    guard case .notHandled = result else { return status(result, unhandled: noError) }
    SetEmptyRgn(region)
    guard controlModel(at: view.address) === view else { return noError }
    switch part {
    case -1, -4:
        let bounds = view.control.bounds, corner = registry.handlerPoint(bounds.topLeft, of: view)
        var place = HIToolboxHeaders.Rect(top: corner.v, left: corner.h, bottom: corner.v &+ (bounds.bottom &- bounds.top),
                                          right: corner.h &+ (bounds.right &- bounds.left))
        RectRgn(region, &place)
        return noError
    case -3: return noError
    default: return invalidPart
    }
}

/// A drag over a view: whether it would take it, or, as it is dropped, the
/// status. A view that would is told where it goes.
private func drag(over view: ControlModel, _ message: Int16, _ drag: UInt) -> Int {
    let kinds = [Message.dragEnter: Kind.dragEnter, Message.dragWithin: Kind.dragWithin, Message.dragLeave: Kind.dragLeave]
    var event = CarbonEvent(control: kinds[message] ?? Kind.dragReceive, for: view)
    event.set("drag", "drag", drag)
    let (result, answer) = ask(view, event)
    switch message {
    case Message.dragEnter: return isHandled(result) && (answer.value("cldg", as: UInt8.self) ?? 0) != 0 ? 1 : 0
    case Message.dragReceive: return Int(status(result, unhandled: dragNotAccepted))
    default: return 1
    }
}

// MARK: Drawing

// Sources/Images32.c's, and HIServices' and Core Foundation's.
@_silgen_name("HIToolboxBeginDrawingInPort")
private func beginDrawing(in port: CGrafPtr, _ part: UnsafePointer<HIToolboxHeaders.Rect>) -> OpaquePointer?
@_silgen_name("HIToolboxContextOfDrawing")
private func context(of drawing: OpaquePointer) -> UnsafeRawPointer?
@_silgen_name("HIToolboxEndDrawingInPort")
private func endDrawing(_ drawing: OpaquePointer, in port: CGrafPtr?)
@_silgen_name("HIShapeCreateWithQDRgn")
private func makeShape(_ region: RgnHandle) -> UnsafeRawPointer?
@_silgen_name("CFRelease")
private func release(_ object: UnsafeRawPointer)

/// Has a view's handlers draw it. In a compositing window the port's origin is
/// moved so its coordinates are the view's, and the event has the part to
/// draw, which the port is clipped to, as a region and as a shape, the port,
/// and a Core Graphics context whose coordinates are the view's too. What the
/// context drew is put in the port when the handlers are done.
private func drawView(_ view: ControlModel) {
    guard let owner = windowModel(OpaquePointer(bitPattern: view.window)), let port = windowPort(owner) else { return }
    guard registry.isCompositing(view.window) else {
        inPort(port, clippedTo: nil) { _ = ask(view, CarbonEvent(control: Kind.draw, for: view)) }
        return
    }
    guard let area = NewRgn() else { return }
    defer { DisposeRgn(area) }
    let corner = registry.contentPoint(.zero, of: view)
    copyRegion(owner.window.port.clipRegion, into: area)
    inPort(port, clippedTo: nil) {
        SetOrigin(0 &- corner.h, 0 &- corner.v)
        OffsetRgn(area, 0 &- corner.h, 0 &- corner.v)
        SetClip(area)
        var event = CarbonEvent(control: Kind.draw, for: view)
        event.set("rgnh", "rgnh", UInt(bitPattern: area))
        event.set("graf", "graf", UInt(bitPattern: port))
        let bounds = view.control.bounds
        var whole = HIToolboxHeaders.Rect(top: 0, left: 0, bottom: bounds.bottom &- bounds.top, right: bounds.right &- bounds.left)
        let drawing = beginDrawing(in: port, &whole)
        if let drawing { event.set("cntx", "cntx", UInt(bitPattern: context(of: drawing))) }
        let shape = makeShape(area)
        if let shape { event.set("shap", "shap", UInt(bitPattern: shape)) }
        defer { if let shape { release(shape) } }
        _ = ask(view, event)
        // The program may have disposed of the window, and its port.
        guard windowModel(OpaquePointer(bitPattern: owner.address)) === owner else {
            if let drawing { endDrawing(drawing, in: nil) }
            return
        }
        SetPort(port)
        if let drawing { endDrawing(drawing, in: port) }
        SetOrigin(0, 0)
    }
}

// MARK: Tracking

/// Has a view's handlers track the mouse from a point a part is at: the part
/// they answer, or nil to follow the mouse as in a standard control.
func trackView(_ view: ControlModel, from start: HIToolboxHeaders.Point, modifiers: UInt16, _ action: UnsafeRawPointer?) -> Int16? {
    guard view.part(at: GraphiteCore.Point(v: start.v, h: start.h)) != 0, controlModel(at: view.address) === view else { return 0 }
    let given = UInt(bitPattern: action)
    var event = mouseEvent(Kind.track, view, at: start, modifiers: modifiers)
    event.set("caup", "caup", given == UInt.max ? view.action : given)
    let (result, answer) = ask(view, event)
    switch result {
    case .notHandled: return controlModel(at: view.address) === view ? nil : 0
    case .handled: return answer.value("cprt", as: Int16.self) ?? 0
    case .error: return 0
    }
}
#endif

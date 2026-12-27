// The standard window handler for 32-bit programs, and where events go:
// the dispatcher sends a mouse event to the window under it and a
// keyboard event to the user focus; what a control's handlers leave goes
// to its window, and what a window's leave to the application. The
// standard handler answers last at a window: a mouse down becomes the
// event of the part it is in, and each of those does the part's work.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import Foundation
import GraphiteCore
import GraphiteControls
import GraphiteEvents
import GraphiteWindows
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int32 = 0
private let parameterError: Int32 = -50

private func bytes(of address: UInt) -> [UInt8] { withUnsafeBytes(of: address) { Array($0) } }

private func eventTarget(at address: UInt) -> EventDispatchTarget? { HIObjectInstance.at(address)?.target }

private func address(in event: CarbonEvent, _ name: GraphiteCore.FourCharCode) -> UInt? {
    guard let bytes = event.parameter(name)?.bytes, bytes.count == MemoryLayout<UInt>.size else { return nil }
    return bytes.withUnsafeBytes { $0.loadUnaligned(as: UInt.self) }
}

private func modifiers(of event: CarbonEvent) -> UInt32 {
    guard let bytes = event.parameter("kmod")?.bytes, bytes.count == 4 else { return Hardware.modifiers }
    return bytes.withUnsafeBytes { $0.loadUnaligned(as: UInt32.self) }
}

private func quickDrawPoint(_ point: GraphiteCore.Point) -> HIToolboxHeaders.Point {
    HIToolboxHeaders.Point(v: point.v, h: point.h)
}

/// The routing of events between targets, set up with the first window.
enum StandardRouting {
    static let setUp: Void = {
        EventDispatchTarget.successor = { target in
            if target === EventDispatchTarget.userFocus {
                guard let window = WindowList.shared.userFocusWindow else { return .application }
                // The control with the keyboard focus, then its window.
                if let focus = ControlRegistry.shared.focus(of: window.address), let target = eventTarget(at: focus.address) {
                    return target
                }
                return eventTarget(at: window.address) ?? .application
            }
            guard let address = target.object?.address else { return nil }
            if let control = controlModel(at: address) { return eventTarget(at: control.window) ?? .application }
            return WindowList.shared.model(at: address) == nil ? nil : .application
        }
        EventDispatchTarget.defaultResponse = { target, reference in
            guard let address = target.object?.address else { return .notHandled }
            if let control = controlModel(at: address) { return typeInto(control, reference.event) }
            guard let model = WindowList.shared.model(at: address) else { return .notHandled }
            return respond(model, target, reference)
        }
        EventDispatchTarget.route = { reference in
            traceDispatched(reference)
            let event = reference.event
            switch event.type.eventClass {
            case "keyb":
                return .userFocus
            case "mous":
                MouseTrackingRegionDispatch.mouseMoved(event)
                ViewTrackingDispatch.mouseMoved(event)
                guard let location = MouseFollowing.location(of: event),
                      let hit = WindowList.shared.manager.findWindow(at: location).window,
                      let model = WindowList.shared.model(of: hit) else { return nil }
                // With a window modal, those behind it take no clicks.
                if event.type == WindowClick.mouseDown || event.type == WindowClick.mouseUp,
                   !ApplicationRun.shared.takesClicks(model.address, order: WindowList.shared.ordered.map(\.address)) {
                    return .nowhere
                }
                if event.parameter("wind") == nil {
                    reference.event.setParameter("wind", type: "wind", bytes: bytes(of: model.address))
                }
                return eventTarget(at: model.address)
            default:
                return nil
            }
        }
        addToolboxObjectFinalizer { StandardHandlers.shared.remove(from: $0) }
    }()
}

private func hasStandardHandler(_ model: WindowModel) -> Bool {
    StandardHandlers.shared.isInstalled(for: model.address) || model.window.attributes.contains(.standardHandler)
}

private func windowEvent(_ type: GraphiteEvents.EventType, _ model: WindowModel) -> EventReference {
    var event = CarbonEvent(type: type, time: currentEventTime())
    event.setParameter("----", type: "wind", bytes: bytes(of: model.address))
    return EventReference(event)
}

/// What a control does with an event its handlers leave: one with the
/// keyboard focus takes the keys typed, in a window with the standard
/// handler. Keys held with Command are the menus'.
private func typeInto(_ control: ControlModel, _ event: CarbonEvent) -> EventHandlingResult {
    guard event.type.eventClass == "keyb", event.type.kind == 1 || event.type.kind == 2,
          control.control.focusedPart != .none, let model = WindowList.shared.model(at: control.window), hasStandardHandler(model),
          modifiers(of: event) & KeyboardInput.commandKey == 0, let character = event.parameter("kchr")?.bytes.first
    else { return .notHandled }
    let code = event.parameter("kcod")?.bytes ?? []
    let keyCode = code.count == 4 ? code.withUnsafeBytes { $0.loadUnaligned(as: UInt32.self) } : 0
    let part = handleControlKey(OpaquePointer(bitPattern: control.address), Int16(truncatingIfNeeded: keyCode), Int16(character),
                                UInt16(truncatingIfNeeded: modifiers(of: event)))
    return part == 0 ? .notHandled : .handled
}

/// What a window does with an event its handlers leave. Closing, zooming,
/// collapsing and expanding happen for every window; the rest is the
/// standard handler's, for a window that has it.
private func respond(_ model: WindowModel, _ target: EventDispatchTarget, _ reference: EventReference) -> EventHandlingResult {
    let event = reference.event
    let window = windowPointer(model)
    if case .handled = respondAsSheet(window, event, modifiers: modifiers(of: event)) { return .handled }
    switch event.type {
    case WindowClick.close:
        disposeWindow(window)
        return .handled
    case WindowClick.zoom:
        // To the standard state, or back from it.
        if zoomWindowIdeal(window, model.window.isInStandardState ? 7 : 8, nil) == noError {
            _ = target.sendThroughChain(windowEvent(WindowClick.zoomed, model))
        }
        return .handled
    case WindowClick.collapse, WindowClick.expand:
        if collapseWindow(window, event.type == WindowClick.collapse ? 1 : 0) == noError {
            _ = target.sendThroughChain(windowEvent(event.type == WindowClick.collapse ? WindowClick.collapsed : WindowClick.expanded, model))
        }
        return .handled
    case WindowClick.getDockTileMenu:
        guard model.settings.dockTileMenu != 0 else { return .notHandled }
        // kEventParamMenuRef and typeMenuRef.
        reference.event.setParameter("menu", type: "menu", bytes: bytes(of: model.settings.dockTileMenu))
        return .handled
    case WindowClick.toolbarSwitch:
        return perform(ToolbarCommand(clickWithModifiers: modifiers(of: event)), on: model) ? .handled : .notHandled
    case CommandEvent.process:
        guard hasStandardHandler(model), let command = CommandEvent.commandID(of: event).flatMap(ToolbarCommand.init(rawValue:)) else { return .notHandled }
        return perform(command, on: model) ? .handled : .notHandled
    default:
        break
    }
    guard hasStandardHandler(model), let location = MouseFollowing.location(of: event) else { return .notHandled }
    let start = quickDrawPoint(location)
    let found = WindowList.shared.manager.findWindow(at: location)
    switch event.type {
    case WindowClick.mouseDown:
        guard let hit = found.window, WindowList.shared.model(of: hit) === model else { return .notHandled }
        // A click in a window behind brings it forward and goes no further.
        guard model.window.isActive else {
            model.window.select()
            return .handled
        }
        guard let type = WindowClick.event(forPart: Int(found.part.rawValue)) else { return .notHandled }
        let click = WindowClick.event(type, from: event, window: bytes(of: model.address))
        return target.sendThroughChain(EventReference(click))
    case WindowClick.drag:
        dragWindow(window, start, nil)
    case WindowClick.resize:
        _ = resizeWindow(window, start, nil, nil)
    case WindowClick.closeBox:
        if trackGoAway(window, start) != 0 { _ = target.sendThroughChain(windowEvent(WindowClick.close, model)) }
    case WindowClick.zoomBox:
        if trackBox(window, start, model.window.isInStandardState ? 7 : 8) != 0 {
            _ = target.sendThroughChain(windowEvent(WindowClick.zoom, model))
        }
    case WindowClick.collapseBox:
        if trackBox(window, start, 11) != 0 {
            _ = target.sendThroughChain(windowEvent(model.isCollapsed ? WindowClick.expand : WindowClick.collapse, model))
        }
    case WindowClick.toolbarButton:
        if trackBox(window, start, 13) != 0 {
            _ = target.sendThroughChain(EventReference(WindowClick.event(WindowClick.toolbarSwitch, from: event, window: bytes(of: model.address))))
        }
    case WindowClick.content:
        let origin = model.window.uncollapsedContentBounds
        let local = GraphiteCore.Point(v: location.v &- origin.top, h: location.h &- origin.left)
        guard let under = ControlRegistry.shared.underMouse(at: local, in: model.address), under.part != 0,
              let controlTarget = eventTarget(at: under.model.address) else {
            // Not on a control: the program's to take, and nothing if it doesn't.
            let click = WindowClick.event(WindowClick.handleContent, from: event, window: bytes(of: model.address))
            return target.sendThroughChain(EventReference(click))
        }
        var click = WindowClick.event(WindowClick.controlClick, from: event, window: bytes(of: model.address))
        click.setParameter("----", type: "ctrl", bytes: bytes(of: under.model.address))
        _ = controlTarget.sendThroughChain(EventReference(click))
    case WindowClick.controlClick:
        guard let control = address(in: event, "----").flatMap(controlModel(at:)), control.window == model.address else { return .notHandled }
        let origin = model.window.uncollapsedContentBounds
        let local = HIToolboxHeaders.Point(v: location.v &- origin.top, h: location.h &- origin.left)
        if control.getsFocusOnClick {
            // The part clicked takes the focus.
            focusControl(control, part: control.part(at: GraphiteCore.Point(v: local.v, h: local.h)))
            // A pane's procedure may have disposed of it.
            guard controlModel(at: control.address) === control else { return .handled }
        }
        trackClick(in: control, at: GraphiteCore.Point(v: local.v, h: local.h), event)
    default:
        return .notHandled
    }
    return .handled
}

/// Follows the mouse from a click in a control, at a point of its window's
/// content, with the control's own action; a double click in edit text
/// selects a word.
func trackClick(in control: ControlModel, at point: GraphiteCore.Point, _ event: CarbonEvent) {
    if control.control.isEditText, control.part(at: point) == ControlPart.editText.rawValue,
       let owner = windowModel(OpaquePointer(bitPattern: control.window)) {
        let count = event.parameter("ccnt")?.bytes ?? []
        if count.count == 4, count.withUnsafeBytes({ $0.loadUnaligned(as: UInt32.self) }) == 2 {
            control.selectWord(at: point, in: owner.window.port)
            redrawControl(control)
            return
        }
    }
    _ = handleControlClick(OpaquePointer(bitPattern: control.address), quickDrawPoint(point),
                           UInt16(truncatingIfNeeded: modifiers(of: event)), UnsafeRawPointer(bitPattern: UInt.max))
}

/// What TrackControl and HandleControlClick do once a part was hit: the
/// control is sent kEventControlHit, and if nothing takes that and the
/// control has a command, a command process event for it.
func controlWasHit(_ control: OpaquePointer?, part: Int16, modifiers: UInt32) {
    guard part != 0, let model = controlModel(control), let target = eventTarget(at: model.address) else { return }
    var hit = CarbonEvent(type: WindowClick.controlHit, time: currentEventTime())
    hit.setParameter("----", type: "ctrl", bytes: bytes(of: model.address))
    hit.setParameter("cprt", type: "cprt", bytes: withUnsafeBytes(of: part) { Array($0) })
    hit.setParameter("kmod", type: "magn", bytes: withUnsafeBytes(of: modifiers) { Array($0) })
    guard case .notHandled = target.sendThroughChain(EventReference(hit)) else { return }
    // A handler may have disposed of the control.
    guard controlModel(at: model.address) === model else { return }
    // A segment's command comes before the whole view's.
    let segment = model.segmentCommand(part: part)
    let command = segment?.command ?? model.control.commandID.rawValue
    guard command != 0 else { return }
    var record = HICommand()
    record.attributes = 2 // kHICommandFromControl
    record.commandID = command
    var recordBytes = withUnsafeBytes(of: record) { Array($0) }
    // The control is the command's source, where the menu would be.
    recordBytes.replaceSubrange(8 ..< 8 + MemoryLayout<UInt>.size, with: bytes(of: model.address))
    let receiver = segment?.toUserFocus == true ? EventDispatchTarget.userFocus : target
    _ = receiver.sendThroughChain(EventReference(CommandEvent.make(command: recordBytes, time: currentEventTime())))
}

// MARK: Installing

private func dispatchTarget(_ pointer: OpaquePointer?) -> EventDispatchTarget? {
    pointer.map { Unmanaged<EventDispatchTarget>.fromOpaque(UnsafeRawPointer($0)).takeUnretainedValue() }
}

/// InstallStandardEventHandler: a window's target gets the standard
/// window handler; the application's gets the standard application
/// handler, the one RunApplicationEventLoop installs.
@c(InstallStandardEventHandler)
public func installStandardEventHandler(_ targetRef: OpaquePointer?) -> Int32 {
    guard let target = dispatchTarget(targetRef) else { return parameterError }
    if target === EventDispatchTarget.application {
        _ = StandardApplicationHandler.install
        return noError
    }
    guard let address = target.object?.address, WindowList.shared.model(at: address) != nil else { return parameterError }
    _ = StandardRouting.setUp
    StandardHandlers.shared.install(for: address)
    return noError
}

/// RemoveStandardEventHandler: takes the standard window handler from a
/// window's target.
@c(RemoveStandardEventHandler)
public func removeStandardEventHandler(_ targetRef: OpaquePointer?) -> Int32 {
    guard let target = dispatchTarget(targetRef) else { return parameterError }
    if target === EventDispatchTarget.application { return noError }
    guard let address = target.object?.address, WindowList.shared.model(at: address) != nil else { return parameterError }
    StandardHandlers.shared.remove(from: address)
    return noError
}
#endif

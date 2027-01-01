// The HIView calls of the 32-bit HIToolbox, off Apple platforms, about the
// mouse: which view an event is for, clicks, and tracking areas.
// HIToolboxPrivate's ViewMouse has what doesn't take events.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import Foundation
import GraphiteCore
import GraphiteControls
import GraphiteEvents
import GraphiteViews
import GraphiteWindows
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int32 = 0
private let parameterError: Int32 = -50

private var registry: ControlRegistry { .shared }

private func with(_ view: OpaquePointer?, _ body: (ControlModel) -> Int32) -> Int32 {
    guard let found = controlModel(view) else { return ViewStatus.noView }
    placeViews(ofWindow: found.window)
    return body(found)
}

private func bytes<Value>(of value: Value) -> [UInt8] { withUnsafeBytes(of: value) { Array($0) } }

/// Where a point of the screen is in the content of a view's window.
private func contentPlace(_ location: GraphiteCore.Point, in view: ControlModel) -> GraphiteCore.Point? {
    guard let owner = windowModel(OpaquePointer(bitPattern: view.window)) else { return nil }
    let origin = owner.window.uncollapsedContentBounds
    return GraphiteCore.Point(v: location.v &- origin.top, h: location.h &- origin.left)
}

/// An event of the control class for a view.
private func controlEvent(_ kind: UInt32, _ view: ControlModel) -> CarbonEvent {
    var event = CarbonEvent(type: GraphiteEvents.EventType(eventClass: "cntl", kind: kind), time: currentEventTime())
    event.setParameter("----", type: "ctrl", bytes: bytes(of: view.address))
    return event
}

private func target(of view: ControlModel) -> EventDispatchTarget? { HIObjectInstance.at(view.address)?.target }

// MARK: Clicks

/// HIViewGetViewForMouseEvent. Each view on the way with others in it is
/// sent kEventControlInterceptSubviewClick, and keeps the event if it
/// handles that.
@c(HIViewGetViewForMouseEvent)
public func viewForMouseEvent(_ view: OpaquePointer?, _ event: OpaquePointer?, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    with(view) { found in
        guard let output, let mouse = reference(event), let location = MouseFollowing.location(of: mouse.event),
              let place = contentPlace(location, in: found) else { return parameterError }
        let answer = registry.viewForMouse(from: found, at: place) { each in
            var asked = controlEvent(16, each) // kEventControlInterceptSubviewClick
            asked.setParameter("evnt", type: "evnt", bytes: bytes(of: UInt(bitPattern: UnsafeRawPointer(borrowed(mouse)))))
            guard case .handled? = target(of: each)?.send(EventReference(asked)) else { return false }
            return true
        }
        output.pointee = OpaquePointer(bitPattern: answer.address)
        return noError
    }
}

/// HIViewClick: tracks the mouse in a view and sends its hit. A handler of
/// kEventControlClick may call it for the tracking, so it sends no such event.
@c(HIViewClick)
public func clickView(_ view: OpaquePointer?, _ event: OpaquePointer?) -> Int32 {
    with(view) { found in
        guard let mouse = reference(event)?.event, let location = MouseFollowing.location(of: mouse),
              let place = contentPlace(location, in: found) else { return parameterError }
        if found.control.isActiveInHierarchy, found.control.isEnabledInHierarchy { trackClick(in: found, at: place, mouse) }
        return noError
    }
}

/// HIViewSimulateClick: the part is shown pressed, unless a handler of
/// kEventControlSimulateHit does that, then its hit and command are sent.
// QUIRK: Mac OS X 10.5.8 (PowerPC) did nothing, without an error, for a view
// in a window without compositing, and the part clicked was 0. Observed through
// HIViewSimulateClick (HIViewControls-macos-10.5.8-ppc.txt in Graphite's
// ReferenceTests); pinned by Load32.c.
@c(HIViewSimulateClick)
public func simulateViewClick(_ view: OpaquePointer?, _ part: Int16, _ modifiers: UInt32, _ output: UnsafeMutablePointer<Int16>?) -> Int32 {
    with(view) { found in
        output?.pointee = 0
        guard registry.isCompositing(found.window), found.control.isActiveInHierarchy, found.control.isEnabledInHierarchy else { return noError }
        var asked = controlEvent(2, found) // kEventControlSimulateHit
        asked.setParameter("kmod", type: "magn", bytes: bytes(of: modifiers))
        asked.setParameter("cprt", type: "cprt", bytes: bytes(of: part))
        let sent = EventReference(asked)
        var clicked = part
        if case .handled? = target(of: found)?.send(sent) {
            if let answer = sent.event.parameter("cprt")?.bytes, answer.count == 2 {
                clicked = answer.withUnsafeBytes { $0.loadUnaligned(as: Int16.self) }
            }
        } else if controlModel(view) === found {
            found.setViewHilite(part)
            redrawControl(found)
            if let window = OpaquePointer(bitPattern: found.window) { _ = hiWindowFlush(window) }
            // Drawing may have disposed of it.
            guard controlModel(view) === found else { return noError }
            found.setViewHilite(0)
            redrawControl(found)
        }
        output?.pointee = clicked
        guard controlModel(view) === found else { return noError }
        controlWasHit(view, part: clicked, modifiers: modifiers)
        return noError
    }
}

// MARK: Tracking areas

enum ViewTrackingDispatch {
    static let setUp: Void = addToolboxObjectFinalizer { ViewTrackingAreas.shared.removeAll(of: $0) }

    /// The dispatcher got a mouse event: each view with an area the mouse
    /// went out of or came into is told, and no other.
    static func mouseMoved(_ event: CarbonEvent) {
        guard let location = MouseFollowing.location(of: event) else { return }
        let over = WindowList.shared.manager.findWindow(at: location).window.flatMap { WindowList.shared.model(of: $0)?.address }
        let crossings = ViewTrackingAreas.shared.mouseMoved { area in
            guard let view = controlModel(at: area.view), view.window == over, let place = contentPlace(location, in: view) else { return false }
            let corner = registry.contentPoint(.zero, of: view)
            return registry.isSeen(view, at: place) && area.contains(GraphiteCore.Point(v: place.v &- corner.v, h: place.h &- corner.h))
        }
        for crossing in crossings {
            // One told before may have disposed of it.
            guard ViewTrackingAreas.shared.area(at: crossing.area.reference) != nil, let view = controlModel(at: crossing.area.view),
                  let place = contentPlace(location, in: view) else { continue }
            var told = controlEvent(crossing.entered ? 23 : 24, view)
            told.setParameter("ctra", type: "ctra", bytes: bytes(of: crossing.area.reference))
            if let keys = event.parameter("kmod") { told.setParameter("kmod", type: keys.type, bytes: keys.bytes) }
            let corner = registry.contentPoint(.zero, of: view)
            var point = HIPoint()
            point.x = .init(Int(place.h) - Int(corner.h))
            point.y = .init(Int(place.v) - Int(corner.v))
            told.setParameter("mloc", type: "hipt", bytes: bytes(of: point))
            _ = target(of: view)?.send(EventReference(told))
        }
    }
}

private func area(_ reference: OpaquePointer?) -> ViewTrackingArea? {
    reference.flatMap { ViewTrackingAreas.shared.area(at: UInt(bitPattern: UnsafeRawPointer($0))) }
}

/// HIViewNewTrackingArea: an area that is a shape in its view's coordinates,
/// or all of its view for NULL.
@c(HIViewNewTrackingArea)
public func newViewTrackingArea(_ view: OpaquePointer?, _ shape: UnsafeRawPointer?, _ identifier: UInt64,
                                _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    with(view) { found in
        let part = region(ofShape: shape)
        guard shape == nil || part != nil else { return parameterError }
        _ = ViewTrackingDispatch.setUp
        let made = ViewTrackingAreas.shared.add(view: found.address, identifier: identifier, region: part)
        output?.pointee = OpaquePointer(bitPattern: made.reference)
        return noError
    }
}

@c(HIViewChangeTrackingArea)
public func changeViewTrackingArea(_ reference: OpaquePointer?, _ shape: UnsafeRawPointer?) -> Int32 {
    guard let found = area(reference) else { return parameterError }
    let part = region(ofShape: shape)
    guard shape == nil || part != nil else { return parameterError }
    found.region = part
    return noError
}

@c(HIViewGetTrackingAreaID)
public func viewTrackingAreaID(_ reference: OpaquePointer?, _ output: UnsafeMutablePointer<UInt64>?) -> Int32 {
    guard let found = area(reference), let output else { return parameterError }
    output.pointee = found.identifier
    return noError
}

@c(HIViewDisposeTrackingArea)
public func disposeViewTrackingArea(_ reference: OpaquePointer?) -> Int32 {
    guard let found = area(reference), ViewTrackingAreas.shared.remove(found.reference) else { return parameterError }
    return noError
}
#endif

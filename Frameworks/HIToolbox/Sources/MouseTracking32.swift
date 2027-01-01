// TrackMouseLocation and its kin for 32-bit programs: waits for the mouse
// that end at a mouse event from the main queue, with the place it
// happened in a port's coordinates.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import Foundation
import GraphiteCore
import GraphiteEvents
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int32 = 0
private let parameterError: Int32 = -50
/// eventLoopQuitErr: the event loop was told to quit while waiting.
private let eventLoopQuit: Int32 = -9876

/// A global point in a port's coordinates: a window's content's for a
/// window's port, global for any other. NULL is the current port.
private func local(_ point: GraphiteCore.Point, in port: UnsafeMutableRawPointer?) -> GraphiteCore.Point {
    var address = UInt(bitPattern: port)
    if port == nil {
        var current: GrafPtr?
        GetPort(&current)
        address = UInt(bitPattern: current.map { UnsafeRawPointer($0) })
    }
    guard let window = WindowList.shared.model(withPort: address) else { return point }
    let origin = window.window.uncollapsedContentBounds
    return GraphiteCore.Point(v: point.v &- origin.top, h: point.h &- origin.left)
}

private var mouseNow: GraphiteCore.Point {
    let mouse = Hardware.mouse
    return GraphiteCore.Point(v: Int16(clamping: Int(mouse.y.rounded(.down))), h: Int16(clamping: Int(mouse.x.rounded(.down))))
}

private struct Tracked {
    var result: UInt16
    var point: GraphiteCore.Point
    var modifiers: UInt32
    var type: GraphiteEvents.EventType?
    var event: EventReference?
}

/// Waits for one of the mouse tracking events, or of others asked for. A
/// mouse-up stays in the queue when asked; nil when the event loop quits.
private func track(timeout: Double, leaveMouseUp: Bool, others: Set<GraphiteEvents.EventType> = [],
                   includingWheel: Bool = false) -> Tracked? {
    let loop = HIToolboxPrivate.EventLoop.main
    let types = MouseWaiting.eventTypes.union(others).union(includingWheel ? MouseWaiting.wheelTypes : [])
    switch loop.receive(matching: types, timeout: timeout, pull: false) {
    case .event(let reference):
        let event = reference.event
        if !(leaveMouseUp && event.type == MouseWaiting.mouseUp) {
            _ = loop.receive(matching: [event.type], timeout: 0, pull: true)
        }
        return Tracked(result: MouseWaiting.result(of: event.type, includingWheel: includingWheel),
                       point: MouseFollowing.location(of: event) ?? mouseNow,
                       modifiers: MouseWaiting.modifiers(of: event) ?? Hardware.modifiers, type: event.type, event: reference)
    case .timedOut:
        return Tracked(result: MouseWaiting.timedOut, point: mouseNow, modifiers: Hardware.modifiers, type: nil)
    case .quit:
        return nil
    }
}

/// TrackMouseLocationWithOptions: waits, up to a time, for the mouse to
/// move or its button or the modifier keys to change, and answers what
/// happened and where, in the port's coordinates. Option bit 0 leaves a
/// mouse-up in the queue.
@c(TrackMouseLocationWithOptions)
public func trackMouseLocationWithOptions(_ port: UnsafeMutableRawPointer?, _ options: UInt32, _ timeout: Double,
                                          _ output: UnsafeMutablePointer<HIToolboxHeaders.Point>?,
                                          _ modifiers: UnsafeMutablePointer<UInt32>?,
                                          _ result: UnsafeMutablePointer<UInt16>?) -> Int32 {
    guard let tracked = track(timeout: timeout, leaveMouseUp: options & 1 != 0) else { return eventLoopQuit }
    let place = local(tracked.point, in: port)
    output?.pointee = HIToolboxHeaders.Point(v: place.v, h: place.h)
    modifiers?.pointee = tracked.modifiers
    result?.pointee = tracked.result
    return noError
}

/// TrackMouseLocation: TrackMouseLocationWithOptions with no options and
/// no end to the wait.
@c(TrackMouseLocation)
public func trackMouseLocation(_ port: UnsafeMutableRawPointer?, _ output: UnsafeMutablePointer<HIToolboxHeaders.Point>?,
                               _ result: UnsafeMutablePointer<UInt16>?) -> Int32 {
    trackMouseLocationWithOptions(port, 0, -1, output, nil, result)
}

/// TrackMouseRegion: waits until the mouse crosses the edge of a region
/// in the port's coordinates, or a button or the modifier keys change.
/// The flag says which side the mouse was on, and is brought up to date.
@c(TrackMouseRegion)
public func trackMouseRegion(_ port: UnsafeMutableRawPointer?, _ region: RgnHandle?, _ wasInside: UnsafeMutablePointer<UInt8>?,
                             _ result: UnsafeMutablePointer<UInt16>?) -> Int32 {
    guard let region, let wasInside else { return parameterError }
    while true {
        guard let tracked = track(timeout: -1, leaveMouseUp: false) else { return eventLoopQuit }
        if let type = tracked.type, MouseWaiting.isMotion(type) {
            let place = local(tracked.point, in: port)
            let isInside = PtInRgn(HIToolboxHeaders.Point(v: place.v, h: place.h), region)
            guard let crossed = MouseWaiting.crossing(wasInside: wasInside.pointee != 0, isInside: isInside) else { continue }
            wasInside.pointee = isInside ? 1 : 0
            result?.pointee = crossed
        } else {
            result?.pointee = tracked.result
        }
        return noError
    }
}

/// The events of a program's list.
private func eventTypes(_ list: UnsafeMutablePointer<EventTypeSpec>?, _ count: UInt) -> Set<GraphiteEvents.EventType> {
    Set(UnsafeBufferPointer(start: list, count: list == nil ? 0 : Int(count)).map {
        GraphiteEvents.EventType(eventClass: GraphiteCore.FourCharCode(rawValue: $0.eventClass), kind: $0.eventKind)
    })
}

/// A global point in a view's own coordinates; global still for a view in no window.
private func local(_ point: GraphiteCore.Point, in view: ControlModel) -> GraphiteCore.Point {
    guard let owner = windowModel(OpaquePointer(bitPattern: view.window)) else { return point }
    let origin = owner.window.uncollapsedContentBounds
    let corner = ControlRegistry.shared.contentPoint(.zero, of: view)
    return GraphiteCore.Point(v: point.v &- origin.top &- corner.v, h: point.h &- origin.left &- corner.h)
}

/// HIViewTrackMouseLocation: TrackMouseLocationWithOptions for a view, whose
/// own coordinates the place is in. Option bit 3 ends the wait at the scroll
/// wheel too, as any event the program lists does.
@c(HIViewTrackMouseLocation)
public func trackMouseInView(_ view: OpaquePointer?, _ options: UInt32, _ timeout: Double, _ count: UInt,
                             _ list: UnsafeMutablePointer<EventTypeSpec>?, _ output: UnsafeMutablePointer<HIPoint>?,
                             _ modifiers: UnsafeMutablePointer<UInt32>?, _ event: UnsafeMutablePointer<OpaquePointer?>?,
                             _ result: UnsafeMutablePointer<UInt16>?) -> Int32 {
    guard let found = controlModel(view) else { return ViewStatus.noView }
    guard let result, count == 0 || list != nil, !timeout.isNaN else { return parameterError }
    event?.pointee = nil
    guard let tracked = track(timeout: timeout, leaveMouseUp: options & 1 != 0, others: eventTypes(list, count),
                              includingWheel: options & 1 << 3 != 0) else { return eventLoopQuit }
    placeViews(ofWindow: found.window)
    let place = local(tracked.point, in: found)
    output?.pointee.x = .init(Int(place.h))
    output?.pointee.y = .init(Int(place.v))
    modifiers?.pointee = tracked.modifiers
    if let ending = tracked.event { event?.pointee = owned(ending) }
    result.pointee = tracked.result
    return noError
}

/// HIViewTrackMouseShape: TrackMouseRegion for a view, whose own coordinates
/// the shape is in, with HIViewTrackMouseLocation's options, time and events.
/// The mouse moving ends the wait only as it crosses the shape's edge, unless
/// the program lists that event.
@c(HIViewTrackMouseShape)
public func trackMouseInView(_ view: OpaquePointer?, _ shape: UnsafeRawPointer?, _ wasInside: UnsafeMutablePointer<UInt8>?, _ options: UInt32,
                             _ timeout: Double, _ count: UInt, _ list: UnsafeMutablePointer<EventTypeSpec>?,
                             _ modifiers: UnsafeMutablePointer<UInt32>?, _ event: UnsafeMutablePointer<OpaquePointer?>?,
                             _ result: UnsafeMutablePointer<UInt16>?) -> Int32 {
    guard controlModel(view) != nil else { return ViewStatus.noView }
    guard let wasInside, let result, let area = region(ofShape: shape), count == 0 || list != nil, !timeout.isNaN else { return parameterError }
    event?.pointee = nil
    let others = eventTypes(list, count), end = currentEventTime() + timeout
    while true {
        guard let tracked = track(timeout: timeout < 0 ? timeout : max(end - currentEventTime(), 0), leaveMouseUp: options & 1 != 0, others: others,
                                  includingWheel: options & 1 << 3 != 0) else { return eventLoopQuit }
        // A timer may have disposed of the view meanwhile.
        guard let found = controlModel(view) else { return ViewStatus.noView }
        var ending = tracked.result
        if let type = tracked.type, MouseWaiting.isMotion(type), !others.contains(type) {
            placeViews(ofWindow: found.window)
            let isInside = area.contains(local(tracked.point, in: found))
            guard let crossed = MouseWaiting.crossing(wasInside: wasInside.pointee != 0, isInside: isInside) else { continue }
            wasInside.pointee = isInside ? 1 : 0
            ending = crossed
        }
        modifiers?.pointee = tracked.modifiers
        if let last = tracked.event { event?.pointee = owned(last) }
        result.pointee = ending
        return noError
    }
}
#endif

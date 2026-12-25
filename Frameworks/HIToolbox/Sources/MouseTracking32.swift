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
}

/// Waits for one of the mouse tracking events. A mouse-up stays in the
/// queue when asked; nil when the event loop quits.
private func track(timeout: Double, leaveMouseUp: Bool) -> Tracked? {
    let loop = HIToolboxPrivate.EventLoop.main
    switch loop.receive(matching: MouseWaiting.eventTypes, timeout: timeout, pull: false) {
    case .event(let reference):
        let event = reference.event
        if !(leaveMouseUp && event.type == MouseWaiting.mouseUp) {
            _ = loop.receive(matching: [event.type], timeout: 0, pull: true)
        }
        return Tracked(result: MouseWaiting.result(of: event.type) ?? MouseWaiting.timedOut,
                       point: MouseFollowing.location(of: event) ?? mouseNow,
                       modifiers: MouseWaiting.modifiers(of: event) ?? Hardware.modifiers, type: event.type)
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
#endif

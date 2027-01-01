// The original Event Manager of the 32-bit HIToolbox, off Apple platforms:
// the records GetNextEvent and WaitNextEvent give are HIToolboxPrivate's
// conversions of the main queue's Carbon events, after the events
// PostEvent posted; a window that needs drawing gives update events until
// BeginUpdate and EndUpdate clear it. Carbon events that make no record go
// to their handlers as the classic calls take them.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import Foundation
import GraphiteCore
import GraphiteEvents
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int16 = 0
/// evtNotEnb: PostEvent's answer for a kind the system mask leaves out.
private let eventNotEnabled: Int16 = 1

private var source: ClassicEventSource { .shared }

private var globalMouse: GraphiteCore.Point {
    let mouse = Hardware.mouse
    return GraphiteCore.Point(v: Int16(clamping: Int(mouse.y)), h: Int16(clamping: Int(mouse.x)))
}

private var buttonDown: Bool { Hardware.buttons & 1 != 0 }

/// A null event's record: the state now, and no message.
private func nullRecord() -> ClassicEvent {
    ClassicEvent(what: ClassicEventKind.null, when: ClassicEventSource.ticks, location: globalMouse,
                 modifiers: ClassicEventConversion.modifiers(Hardware.modifiers, buttonDown: buttonDown))
}

private func record(of event: CarbonEvent) -> ClassicEvent? {
    ClassicEventConversion.record(event, ticks: ClassicEventSource.ticks, mouse: globalMouse, buttonDown: buttonDown,
                                  modifiers: Hardware.modifiers)
}

private func store(_ event: ClassicEvent, in output: UnsafeMutablePointer<EventRecord>?) {
    guard let output else { return }
    output.pointee.what = event.what
    output.pointee.message = UInt(event.message)
    output.pointee.when = event.when
    output.pointee.`where` = HIToolboxHeaders.Point(v: event.where_.v, h: event.where_.h)
    output.pointee.modifiers = event.modifiers
}

/// The front-most shown window that needs drawing, as an update event. The
/// toolbox draws compositing windows itself.
private func pendingUpdate() -> ClassicEvent? {
    renderCompositingWindows()
    guard let window = WindowList.shared.ordered.first(where: {
        $0.window.isVisible && $0.window.needsUpdate && !$0.window.attributes.contains(.compositing)
    }) else {
        return nil
    }
    var update = nullRecord()
    update.what = ClassicEventKind.update
    update.message = UInt32(truncatingIfNeeded: window.address)
    return update
}

/// The next event of a mask, taken or left: a posted event, else a record
/// of the main queue's, else an update. With `dispatching`, the queued
/// Carbon events that make no record go to their handlers on the way.
private func next(_ mask: UInt16, remove: Bool, dispatching: Bool) -> ClassicEvent? {
    if let posted = source.posted.next(mask: mask, remove: remove) { return posted }
    let loop = HIToolboxPrivate.EventLoop.main
    for reference in loop.events {
        guard let made = record(of: reference.event) else {
            if dispatching, loop.remove(reference) { _ = EventDispatchTarget.dispatch(reference) }
            continue
        }
        guard ClassicEventConversion.mask(mask, selects: made.what) else { continue }
        if remove { _ = loop.remove(reference) }
        return made
    }
    if ClassicEventConversion.mask(mask, selects: ClassicEventKind.update) { return pendingUpdate() }
    return nil
}

/// WaitNextEvent: the next event of a mask, waiting up to `sleep` ticks;
/// a mouse-moved event when the mouse is outside the region given; a null
/// event, and false, when the time is up.
@c(WaitNextEvent)
public func waitNextEvent(_ mask: UInt16, _ output: UnsafeMutablePointer<EventRecord>?, _ sleep: UInt32,
                          _ mouseRegion: RgnHandle?) -> UInt8 {
    let deadline = ProcessInfo.processInfo.systemUptime + Double(sleep) / 60
    while true {
        if let found = next(mask, remove: true, dispatching: true) {
            store(found, in: output)
            return 1
        }
        if let mouseRegion, ClassicEventConversion.mask(mask, selects: ClassicEventKind.os) {
            let mouse = globalMouse
            if !PtInRgn(HIToolboxHeaders.Point(v: mouse.v, h: mouse.h), mouseRegion) {
                var moved = nullRecord()
                moved.what = ClassicEventKind.os
                moved.message = ClassicEventConversion.mouseMovedMessage
                store(moved, in: output)
                return 1
            }
        }
        // The Apple event the program launches with comes after every other event: a high-level event of the
        // core class, with the event's ID where the mouse's place would be.
        if ClassicEventConversion.mask(mask, selects: ClassicEventKind.highLevel), ApplicationRun.shared.takeLaunchRecord() {
            var launch = nullRecord()
            launch.what = ClassicEventKind.highLevel
            launch.message = 0x6165_7674  // kCoreEventClass
            store(launch, in: output)
            if let output {
                withUnsafeMutableBytes(of: &output.pointee.`where`) { $0.storeBytes(of: launchAppleEventID, as: UInt32.self) }
            }
            return 1
        }
        let left = deadline - ProcessInfo.processInfo.systemUptime
        guard left > 0 else { break }
        // Timers fire while the loop waits; new events are looked for
        // every tick.
        _ = HIToolboxPrivate.EventLoop.main.run(timeout: min(left, 1.0 / 60))
    }
    store(nullRecord(), in: output)
    return 0
}

/// GetNextEvent: WaitNextEvent without waiting.
@c(GetNextEvent)
public func getNextEvent(_ mask: UInt16, _ output: UnsafeMutablePointer<EventRecord>?) -> UInt8 {
    waitNextEvent(mask, output, 0, nil)
}

/// EventAvail: the next event of a mask, left where it is.
@c(EventAvail)
public func eventAvail(_ mask: UInt16, _ output: UnsafeMutablePointer<EventRecord>?) -> UInt8 {
    let found = next(mask, remove: false, dispatching: false)
    store(found ?? nullRecord(), in: output)
    return found == nil ? 0 : 1
}

/// PostEvent: an event of a kind and message, with the time, the mouse and
/// the modifiers now; evtNotEnb for a kind the system mask leaves out.
@c(PostEvent)
public func postEvent(_ what: UInt16, _ message: UInt32) -> Int16 {
    var event = nullRecord()
    event.what = what
    event.message = message
    return source.post(event) ? noError : eventNotEnabled
}

/// What FlushEvents does to the events PostEvent queued: removes those a mask selects, up to the first the stop
/// mask selects.
func flushPostedEvents(_ mask: UInt16, _ stopMask: UInt16) {
    source.posted.flush(mask: mask, stopMask: stopMask)
}

@c(SetEventMask)
public func setEventMask(_ mask: UInt16) {
    source.systemMask = mask
}

/// CheckUpdate: an update event for the front-most window that needs one.
@c(CheckUpdate)
public func checkUpdate(_ output: UnsafeMutablePointer<EventRecord>?) -> UInt8 {
    guard let update = pendingUpdate() else { return 0 }
    store(update, in: output)
    return 1
}

/// ConvertEventRefToEventRecord: the record a Carbon event makes, or a
/// null event and false.
@c(ConvertEventRefToEventRecord)
public func convertEventRefToEventRecord(_ event: OpaquePointer?, _ output: UnsafeMutablePointer<EventRecord>?) -> UInt8 {
    guard let event = reference(event), let made = record(of: event.event) else {
        store(nullRecord(), in: output)
        return 0
    }
    store(made, in: output)
    return 1
}

/// IsEventInMask: whether the record a Carbon event makes is of a mask.
@c(IsEventInMask)
public func isEventInMask(_ event: OpaquePointer?, _ mask: UInt16) -> UInt8 {
    guard let event = reference(event), let what = ClassicEventConversion.kind(of: event.event.type) else { return 0 }
    return ClassicEventConversion.mask(mask, selects: what) ? 1 : 0
}

// MARK: The mouse

@c(GetGlobalMouse)
public func getGlobalMouse(_ output: UnsafeMutablePointer<HIToolboxHeaders.Point>?) {
    let mouse = globalMouse
    output?.pointee = HIToolboxHeaders.Point(v: mouse.v, h: mouse.h)
}

/// GetMouse: the mouse in the current port's coordinates, a window's
/// content's when the port is a window's.
@c(GetMouse)
public func getMouse(_ output: UnsafeMutablePointer<HIToolboxHeaders.Point>?) {
    let mouse = globalMouse
    var place = HIToolboxHeaders.Point(v: mouse.v, h: mouse.h)
    var current: GrafPtr?
    GetPort(&current)
    if current != nil { GlobalToLocal(&place) }
    output?.pointee = place
}

private let mouseEvents = UInt16(1 << ClassicEventKind.mouseDown | 1 << ClassicEventKind.mouseUp)

/// StillDown: false when a mouse event waits, else whether the button is
/// down. The reference has it true when no mouse event waits; the button's
/// state is asked too, since here the button can be read.
@c(StillDown)
public func stillDown() -> UInt8 {
    if next(mouseEvents, remove: false, dispatching: false) != nil { return 0 }
    return buttonDown ? 1 : 0
}

/// WaitMouseUp: a waiting mouse-up is taken, and false; else whether the
/// button is down.
@c(WaitMouseUp)
public func waitMouseUp() -> UInt8 {
    let up = UInt16(1 << ClassicEventKind.mouseUp)
    if next(up, remove: true, dispatching: false) != nil { return 0 }
    return buttonDown ? 1 : 0
}

/// GetDblTime: half a second, in ticks; there is no setting to read here.
@c(GetDblTime)
public func getDoubleClickTime() -> UInt32 { 30 }

/// GetCaretTime: half a second, in ticks, as for double clicks.
@c(GetCaretTime)
public func getCaretTime() -> UInt32 { 30 }
#endif

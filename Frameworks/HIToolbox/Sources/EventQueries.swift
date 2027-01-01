// HIToolbox is a macOS framework; the C interface also builds where there is no SDK.
#if os(macOS) || !canImport(Darwin)
import Foundation
import CoreFoundation
import HIToolboxPrivate
#if canImport(HIToolboxHeaders)
import HIToolboxHeaders
#endif

private typealias Comparator = @convention(c) (OpaquePointer?, UnsafeMutableRawPointer?) -> UInt8
private let parameterError: Int32 = -50
private let eventNotHandled: Int32 = -9874

/// AcquireFirstMatchingEventInQueue: the first queued event of the types,
/// left in the queue and retained for the caller. Options must be none.
@c(AcquireFirstMatchingEventInQueue)
public func acquireFirstMatchingEvent(_ queue: OpaquePointer?, _ count: UInt, _ list: UnsafePointer<EventTypeSpec>?,
                                      _ options: UInt32) -> OpaquePointer? {
    guard options == 0, let loop = loop(queue), let matching = types(count, list),
          let event = loop.first(matching: matching) else { return nil }
    return retainEvent(borrowed(event))
}

/// FindSpecificEventInQueue: the first queued event the comparator accepts, not retained.
@c(FindSpecificEventInQueue)
public func findSpecificEvent(_ queue: OpaquePointer?, _ comparator: UnsafeRawPointer?,
                              _ data: UnsafeMutableRawPointer?) -> OpaquePointer? {
    guard let loop = loop(queue), let comparator else { return nil }
    let compare = unsafeBitCast(comparator, to: Comparator.self)
    return loop.events.first { compare(borrowed($0), data) != 0 }.map(borrowed)
}

/// FlushSpecificEventsFromQueue: removes the queued events the comparator accepts.
@c(FlushSpecificEventsFromQueue)
public func flushSpecificEvents(_ queue: OpaquePointer?, _ comparator: UnsafeRawPointer?,
                                _ data: UnsafeMutableRawPointer?) -> Int32 {
    guard let loop = loop(queue), let comparator else { return parameterError }
    let compare = unsafeBitCast(comparator, to: Comparator.self)
    loop.remove { compare(borrowed($0), data) != 0 }
    return 0
}

/// FlushEvents: removes the main queue's keyboard events a classic mask
/// selects, stopping at the first the stop mask selects; and, in the 32-bit
/// library, the events PostEvent queued, the same way.
@c(FlushEvents)
public func flushEvents(_ mask: UInt16, _ stopMask: UInt16) {
    HIToolboxPrivate.EventLoop.main.flushClassic(mask: mask, stopMask: stopMask)
    #if !canImport(Darwin) && !_pointerBitWidth(_64)
    flushPostedEvents(mask, stopMask)
    #endif
}

/// CheckEventQueueForUserCancel: whether the main queue held a request to
/// cancel, which is removed with the input events ahead of it.
@c(CheckEventQueueForUserCancel)
public func checkEventQueueForUserCancel() -> UInt8 {
    HIToolboxPrivate.EventLoop.main.takeUserCancel() ? 1 : 0
}

/// IsUserCancelEventRef: whether an event is escape, or command-period, pressed.
@c(IsUserCancelEventRef)
public func isUserCancelEvent(_ event: OpaquePointer?) -> UInt8 {
    guard let event = reference(event) else { return 0 }
    return KeyboardInput.isUserCancel(event.event) ? 1 : 0
}

/// IsCmdChar: whether the key of a key event record types a character.
@c(IsCmdChar)
public func isCommandCharacter(_ record: UnsafePointer<EventRecord>?, _ test: Int16) -> UInt8 {
    guard let record else { return 0 }
    return KeyboardInput.isCommandCharacter(message: UInt32(truncatingIfNeeded: record.pointee.message),
                                            modifiers: record.pointee.modifiers, test: test) ? 1 : 0
}

/// GetCurrentEvent: the user event being handled, not retained.
@c(GetCurrentEvent)
public func currentEvent() -> OpaquePointer? { UserInputRecord.shared.currentEvent.map(borrowed) }

/// GetCurrentEventButtonState: the buttons of the latest dispatched user input.
@c(GetCurrentEventButtonState)
public func currentEventButtonState() -> UInt32 { UserInputRecord.shared.recordedButtons ?? Hardware.buttons }

/// GetCurrentEventKeyModifiers: the modifiers of the latest dispatched user input.
@c(GetCurrentEventKeyModifiers)
public func currentEventKeyModifiers() -> UInt32 { UserInputRecord.shared.recordedModifiers ?? Hardware.modifiers }

/// GetCurrentButtonState: the mouse buttons held now, bit 0 the primary.
@c(GetCurrentButtonState)
public func currentButtonState() -> UInt32 { Hardware.buttons }

/// Button: whether the primary mouse button is held now.
@c(Button)
public func button() -> UInt8 { Hardware.buttons & 1 != 0 ? 1 : 0 }

/// GetCurrentKeyModifiers: the modifier keys held now.
@c(GetCurrentKeyModifiers)
public func currentKeyModifiers() -> UInt32 { Hardware.modifiers }

/// GetKeys: the keys held now, key n as bit n % 8 of byte n / 8.
@c(GetKeys)
public func getKeys(_ keys: UnsafeMutableRawPointer?) {
    guard let keys else { return }
    let map = Hardware.keyMap
    map.withUnsafeBytes { keys.copyMemory(from: $0.baseAddress!, byteCount: min(16, map.count)) }
}

/// HIGetMousePosition: the mouse location in a coordinate space, written
/// to and returned through the caller's point.
@c(HIGetMousePosition)
public func mousePosition(_ space: UInt32, _ object: UnsafeMutableRawPointer?,
                          _ point: UnsafeMutablePointer<HIPoint>?) -> UnsafeMutablePointer<HIPoint>? {
    guard let point else { return nil }
    let location = MousePosition.location(space: space, global: Hardware.mouse)
    point.pointee = HIPoint(x: ThemeFloat(location.x), y: ThemeFloat(location.y))
    return point
}

/// HIMouseTrackingGetParameters: how long and how far a tracking loop may wait or wander.
@c(HIMouseTrackingGetParameters)
public func mouseTrackingParameters(_ selector: UInt32, _ time: UnsafeMutablePointer<Double>?,
                                    _ distance: UnsafeMutablePointer<HISize>?) -> Int32 {
    guard let values = MouseTracking.parameters(FourCharCode(selector)) else { return parameterError }
    time?.pointee = values.time
    distance?.pointee = HISize(width: ThemeFloat(values.width), height: ThemeFloat(values.height))
    return 0
}

/// LMGetKbdType: the type of the keyboard last used.
@c(LMGetKbdType)
public func keyboardType() -> UInt8 { KeyboardInput.settings.keyboardType ?? Hardware.keyboardType }

/// LMGetKbdLast: the type of the keyboard last used.
@c(LMGetKbdLast)
public func lastKeyboardType() -> UInt8 { KeyboardInput.settings.lastKeyboardType ?? Hardware.keyboardType }

/// LMGetKeyThresh: the ticks a key is held before it repeats.
@c(LMGetKeyThresh)
public func keyThreshold() -> Int16 { KeyboardInput.settings.keyThreshold }

/// LMGetKeyRepThresh: the ticks between repeats of a held key.
@c(LMGetKeyRepThresh)
public func keyRepeatThreshold() -> Int16 { KeyboardInput.settings.keyRepeatThreshold }

/// KBGetLayoutType: the physical layout (ANSI, ISO or JIS) of a keyboard type.
@c(KBGetLayoutType)
public func keyboardLayoutType(_ keyboardType: Int16) -> UInt32 {
    KeyboardInput.layoutType(keyboardType: keyboardType).rawValue
}

/// GetSystemUIMode: the presentation mode and its options.
@c(GetSystemUIMode)
public func systemUIMode(_ mode: UnsafeMutablePointer<UInt32>?, _ options: UnsafeMutablePointer<UInt32>?) {
    let current = SystemUIPresentation.shared.current
    mode?.pointee = current.mode
    options?.pointee = current.options
}

/// SetSystemUIMode: records the presentation mode; nothing is hidden here.
@c(SetSystemUIMode)
public func setSystemUIMode(_ mode: UInt32, _ options: UInt32) -> Int32 {
    SystemUIPresentation.shared.set(mode: mode, options: options) ? 0 : parameterError
}

/// ProcessHICommand: sends a command process event for the command to the
/// user focus, which is the application here.
@c(ProcessHICommand)
public func processHICommand(_ command: UnsafePointer<HICommand>?) -> Int32 {
    guard let command, CommandEvent.isDispatched(attributes: command.pointee.attributes) else { return eventNotHandled }
    let bytes = Array(UnsafeRawBufferPointer(start: UnsafeRawPointer(command), count: MemoryLayout<HICommand>.size))
    let event = EventReference(CommandEvent.make(command: bytes, time: currentEventTime()))
    return sendEvent(borrowed(event), applicationEventTarget())
}

/// DebugPrintEvent: describes an event on standard error.
@c(DebugPrintEvent)
public func debugPrintEvent(_ event: OpaquePointer?) {
    guard let event = reference(event) else {
        FileHandle.standardError.write(Data("No event\n".utf8))
        return
    }
    FileHandle.standardError.write(Data(EventDescription.text(event.event, retainCount: event.retainCount).utf8))
}

/// DebugPrintMainEventQueue: describes the main queue's events on standard error.
@c(DebugPrintMainEventQueue)
public func debugPrintMainEventQueue() {
    FileHandle.standardError.write(Data(EventDescription.text(queue: HIToolboxPrivate.EventLoop.main.events).utf8))
}
#endif

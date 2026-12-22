// HIToolbox is a macOS framework; the C interface also builds where there is no SDK.
#if os(macOS) || !canImport(Darwin)
import CoreFoundation
import HIToolboxPrivate
#if os(macOS)
import CoreGraphics
#endif

private let parameterError: Int32 = -50

#if os(macOS)
private func fields(of event: CGEvent) -> InputEventFields {
    var length = 0
    var characters = [UniChar](repeating: 0, count: 16)
    event.keyboardGetUnicodeString(maxStringLength: characters.count, actualStringLength: &length, unicodeString: &characters)
    let field = { (name: CGEventField) in event.getIntegerValueField(name) }
    let double = { (name: CGEventField) in event.getDoubleValueField(name) }
    return InputEventFields(
        type: event.type.rawValue, timestamp: event.timestamp, flags: event.flags.rawValue,
        location: (Double(event.location.x), Double(event.location.y)),
        keyCode: UInt32(truncatingIfNeeded: field(.keyboardEventKeycode)),
        autorepeat: field(.keyboardEventAutorepeat) != 0,
        keyboardType: UInt32(truncatingIfNeeded: field(.keyboardEventKeyboardType)),
        characters: Array(characters.prefix(length)),
        buttonNumber: UInt32(truncatingIfNeeded: field(.mouseEventButtonNumber)),
        clickCount: UInt32(truncatingIfNeeded: field(.mouseEventClickState)),
        delta: (double(.mouseEventDeltaX), double(.mouseEventDeltaY)),
        scroll: (Int32(truncatingIfNeeded: field(.scrollWheelEventDeltaAxis1)),
                 Int32(truncatingIfNeeded: field(.scrollWheelEventDeltaAxis2))),
        continuousScroll: field(.scrollWheelEventIsContinuous) != 0)
}

/// CreateEventWithCGEvent: a Carbon event of a Core Graphics event, which it keeps.
@c(CreateEventWithCGEvent)
public func createEventWithCGEvent(_ allocator: UnsafeRawPointer?, _ cgEventRef: UnsafeRawPointer?, _ attributes: UInt32,
                                   _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let cgEventRef, let output else { return parameterError }
    let cgEvent = Unmanaged<CGEvent>.fromOpaque(cgEventRef).takeUnretainedValue()
    let event = EventReference(InputEventConversion.event(fields(of: cgEvent), attributes: attributes))
    InputEventAttachments.shared.attach(cgEvent, to: event)
    output.pointee = owned(event)
    return 0
}

/// CopyEventCGEvent: the Core Graphics event a Carbon event was made from, retained, or NULL.
@c(CopyEventCGEvent)
public func copyEventCGEvent(_ event: OpaquePointer?) -> UnsafeMutableRawPointer? {
    guard let event = reference(event), let object = InputEventAttachments.shared.object(of: event) else { return nil }
    return Unmanaged.passRetained(object).toOpaque()
}
#else
/// CreateEventWithCGEvent: there is no Core Graphics event to read here.
@c(CreateEventWithCGEvent)
public func createEventWithCGEvent(_ allocator: UnsafeRawPointer?, _ cgEvent: OpaquePointer?, _ attributes: UInt32,
                                   _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    parameterError
}

/// CopyEventCGEvent: no Carbon event is made from a Core Graphics event here.
@c(CopyEventCGEvent)
public func copyEventCGEvent(_ event: OpaquePointer?) -> OpaquePointer? { nil }
#endif
#endif

#pragma once
#include <CoreGraphics/CGBase.h>
#include <CoreGraphics/CGEventTypes.h>
#include <CoreGraphics/CGGeometry.h>
#include <CoreGraphics/CGRemoteOperation.h>
#include <CoreFoundation/CFData.h>

CF_IMPLICIT_BRIDGING_ENABLED

/// The Core Foundation type identity of an event.
CG_EXTERN CFTypeID CGEventGetTypeID(void) CF_SWIFT_NAME(getter:CGEvent.typeID()) API_AVAILABLE(macos(10.4));

/// Makes an event with no type yet.
CG_EXTERN CGEventRef _Nullable CGEventCreate(CGEventSourceRef _Nullable origin)
    CF_SWIFT_NAME(CGEvent.init(source:)) API_AVAILABLE(macos(10.4));
/// Makes a mouse event. The button counts only for the types of other buttons.
CG_EXTERN CGEventRef _Nullable CGEventCreateMouseEvent(CGEventSourceRef _Nullable origin, CGEventType type, CGPoint place, CGMouseButton button)
    CF_SWIFT_NAME(CGEvent.init(mouseEventSource:mouseType:mouseCursorPosition:mouseButton:)) API_AVAILABLE(macos(10.4));
/// Makes the event of a key going down or up.
CG_EXTERN CGEventRef _Nullable CGEventCreateKeyboardEvent(CGEventSourceRef _Nullable origin, CGKeyCode key, bool isDown)
    CF_SWIFT_NAME(CGEvent.init(keyboardEventSource:virtualKey:keyDown:)) API_AVAILABLE(macos(10.4));
/// Makes a copy of an event.
CG_EXTERN CGEventRef _Nullable CGEventCreateCopy(CGEventRef _Nullable event)
    CF_SWIFT_NAME(CGEvent.copy(self:)) API_AVAILABLE(macos(10.4));

/// An event as bytes that can be sent elsewhere.
CG_EXTERN CFDataRef _Nullable CGEventCreateData(CFAllocatorRef _Nullable allocator, CGEventRef _Nullable event)
    CF_SWIFT_NAME(CGEvent.__data(allocator:self:)) API_AVAILABLE(macos(10.4));

/// What happened.
CG_EXTERN CGEventType CGEventGetType(CGEventRef _Nullable event)
    CF_SWIFT_NAME(getter:CGEvent.type(self:)) API_AVAILABLE(macos(10.4));
CG_EXTERN void CGEventSetType(CGEventRef _Nullable event, CGEventType type)
    CF_SWIFT_NAME(setter:CGEvent.type(self:newValue:)) API_AVAILABLE(macos(10.4));
/// When it happened.
CG_EXTERN CGEventTimestamp CGEventGetTimestamp(CGEventRef _Nullable event)
    CF_SWIFT_NAME(getter:CGEvent.timestamp(self:)) API_AVAILABLE(macos(10.4));
CG_EXTERN void CGEventSetTimestamp(CGEventRef _Nullable event, CGEventTimestamp when)
    CF_SWIFT_NAME(setter:CGEvent.timestamp(self:newValue:)) API_AVAILABLE(macos(10.4));
/// Where the mouse was, from the top left of the main display.
CG_EXTERN CGPoint CGEventGetLocation(CGEventRef _Nullable event)
    CF_SWIFT_NAME(getter:CGEvent.location(self:)) API_AVAILABLE(macos(10.4));
CG_EXTERN void CGEventSetLocation(CGEventRef _Nullable event, CGPoint place)
    CF_SWIFT_NAME(setter:CGEvent.location(self:newValue:)) API_AVAILABLE(macos(10.4));
/// The modifier keys that were down.
CG_EXTERN CGEventFlags CGEventGetFlags(CGEventRef _Nullable event)
    CF_SWIFT_NAME(getter:CGEvent.flags(self:)) API_AVAILABLE(macos(10.4));
CG_EXTERN void CGEventSetFlags(CGEventRef _Nullable event, CGEventFlags flags)
    CF_SWIFT_NAME(setter:CGEvent.flags(self:newValue:)) API_AVAILABLE(macos(10.4));

/// The characters that a key event types: as many as fit, and how many there are.
CG_EXTERN void CGEventKeyboardGetUnicodeString(CGEventRef _Nullable event, UniCharCount capacity, UniCharCount * _Nullable count, UniChar * _Nullable characters)
    CF_SWIFT_NAME(CGEvent.keyboardGetUnicodeString(self:maxStringLength:actualStringLength:unicodeString:)) API_AVAILABLE(macos(10.4));

/// The value of a field, as an integer or a floating-point number.
CG_EXTERN int64_t CGEventGetIntegerValueField(CGEventRef _Nullable event, CGEventField field)
    CF_SWIFT_NAME(CGEvent.getIntegerValueField(self:_:)) API_AVAILABLE(macos(10.4));
CG_EXTERN double CGEventGetDoubleValueField(CGEventRef _Nullable event, CGEventField field)
    CF_SWIFT_NAME(CGEvent.getDoubleValueField(self:_:)) API_AVAILABLE(macos(10.4));

/// Sends an event on from a place in its way.
CG_EXTERN void CGEventPost(CGEventTapLocation place, CGEventRef _Nullable event)
    CF_SWIFT_NAME(CGEvent.post(tap:self:)) API_AVAILABLE(macos(10.4));

CF_IMPLICIT_BRIDGING_DISABLED

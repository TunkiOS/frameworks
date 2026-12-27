#pragma once
#include <CoreGraphics/CGBase.h>
#include <CoreGraphics/CGRemoteOperation.h>

/// A low-level input event: a key press, a mouse movement or a scroll, say.
typedef struct CF_BRIDGED_TYPE(id) __CGEvent *CGEventRef;
/// What events are made on behalf of: a state of the keys and buttons, and settings.
typedef struct CF_BRIDGED_TYPE(id) __CGEventSource *CGEventSourceRef;

/// A mouse's button; the numbers after these are its other ones.
typedef CF_ENUM(uint32_t, CGMouseButton) {
    kCGMouseButtonLeft = 0,
    kCGMouseButtonRight = 1,
    kCGMouseButtonCenter = 2
};

/// What a scroll is counted in.
typedef CF_ENUM(uint32_t, CGScrollEventUnit) {
    kCGScrollEventUnitPixel = 0,
    kCGScrollEventUnitLine = 1
};

/// Where a scroll is that goes on after the fingers left.
typedef CF_ENUM(uint32_t, CGMomentumScrollPhase) {
    kCGMomentumScrollPhaseNone = 0,
    kCGMomentumScrollPhaseBegin = 1,
    kCGMomentumScrollPhaseContinue CF_SWIFT_NAME(continuous) = 2,
    kCGMomentumScrollPhaseEnd = 3
};

/// Where a scroll by the fingers is.
typedef CF_ENUM(uint32_t, CGScrollPhase) {
    kCGScrollPhaseBegan = 1,
    kCGScrollPhaseChanged = 2,
    kCGScrollPhaseEnded = 4,
    kCGScrollPhaseCancelled = 8,
    kCGScrollPhaseMayBegin = 128
};

/// Where a gesture is.
typedef CF_ENUM(uint32_t, CGGesturePhase) {
    kCGGesturePhaseNone = 0,
    kCGGesturePhaseBegan = 1,
    kCGGesturePhaseChanged = 2,
    kCGGesturePhaseEnded = 4,
    kCGGesturePhaseCancelled = 8,
    kCGGesturePhaseMayBegin = 128
};

/// The modifier keys that are down, and other marks of an event.
typedef CF_OPTIONS(uint64_t, CGEventFlags) {
    kCGEventFlagMaskNonCoalesced = 0x100,
    kCGEventFlagMaskAlphaShift = 0x10000,
    kCGEventFlagMaskShift = 0x20000,
    kCGEventFlagMaskControl = 0x40000,
    kCGEventFlagMaskAlternate = 0x80000,
    kCGEventFlagMaskCommand = 0x100000,
    kCGEventFlagMaskNumericPad = 0x200000,
    kCGEventFlagMaskHelp = 0x400000,
    kCGEventFlagMaskSecondaryFn = 0x800000
};

/// What happened. The last two tell a tap that it was switched off.
typedef CF_ENUM(uint32_t, CGEventType) {
    kCGEventNull = 0,
    kCGEventLeftMouseDown = 1,
    kCGEventLeftMouseUp = 2,
    kCGEventRightMouseDown = 3,
    kCGEventRightMouseUp = 4,
    kCGEventMouseMoved = 5,
    kCGEventLeftMouseDragged = 6,
    kCGEventRightMouseDragged = 7,
    kCGEventKeyDown = 10,
    kCGEventKeyUp = 11,
    kCGEventFlagsChanged = 12,
    kCGEventScrollWheel = 22,
    kCGEventTabletPointer = 23,
    kCGEventTabletProximity = 24,
    kCGEventOtherMouseDown = 25,
    kCGEventOtherMouseUp = 26,
    kCGEventOtherMouseDragged = 27,
    kCGEventTapDisabledByTimeout = 0xFFFFFFFE,
    kCGEventTapDisabledByUserInput = 0xFFFFFFFF
};

/// When an event happened, in nanoseconds since the machine started.
typedef uint64_t CGEventTimestamp;

/// The values that an event carries besides its type, place, time and flags.
typedef CF_ENUM(uint32_t, CGEventField) {
    // Mouse.
    kCGMouseEventNumber = 0,
    kCGMouseEventClickState = 1,
    kCGMouseEventPressure = 2,
    kCGMouseEventButtonNumber = 3,
    kCGMouseEventDeltaX = 4,
    kCGMouseEventDeltaY = 5,
    kCGMouseEventInstantMouser = 6,
    kCGMouseEventSubtype = 7,
    kCGMouseEventWindowUnderMousePointer = 91,
    kCGMouseEventWindowUnderMousePointerThatCanHandleThisEvent = 92,
    kCGEventUnacceleratedPointerMovementX = 170,
    kCGEventUnacceleratedPointerMovementY = 171,
    // Keyboard.
    kCGKeyboardEventAutorepeat = 8,
    kCGKeyboardEventKeycode = 9,
    kCGKeyboardEventKeyboardType = 10,
    // Scroll wheel: lines, 16.16 lines and points, of the vertical, the horizontal and an unused axis.
    kCGScrollWheelEventDeltaAxis1 = 11,
    kCGScrollWheelEventDeltaAxis2 = 12,
    kCGScrollWheelEventDeltaAxis3 = 13,
    kCGScrollWheelEventInstantMouser = 14,
    kCGScrollWheelEventIsContinuous = 88,
    kCGScrollWheelEventFixedPtDeltaAxis1 = 93,
    kCGScrollWheelEventFixedPtDeltaAxis2 = 94,
    kCGScrollWheelEventFixedPtDeltaAxis3 = 95,
    kCGScrollWheelEventPointDeltaAxis1 = 96,
    kCGScrollWheelEventPointDeltaAxis2 = 97,
    kCGScrollWheelEventPointDeltaAxis3 = 98,
    kCGScrollWheelEventScrollPhase = 99,
    kCGScrollWheelEventScrollCount = 100,
    kCGScrollWheelEventMomentumPhase = 123,
    kCGScrollWheelEventMomentumOptionPhase = 173,
    kCGScrollWheelEventAcceleratedDeltaAxis2 = 175,
    kCGScrollWheelEventAcceleratedDeltaAxis1 = 176,
    kCGScrollWheelEventRawDeltaAxis2 = 177,
    kCGScrollWheelEventRawDeltaAxis1 = 178,
    // A tablet's pen, at a point.
    kCGTabletEventPointX = 15,
    kCGTabletEventPointY = 16,
    kCGTabletEventPointZ = 17,
    kCGTabletEventPointButtons = 18,
    kCGTabletEventPointPressure = 19,
    kCGTabletEventTiltX = 20,
    kCGTabletEventTiltY = 21,
    kCGTabletEventRotation = 22,
    kCGTabletEventTangentialPressure = 23,
    kCGTabletEventDeviceID = 24,
    kCGTabletEventVendor1 = 25,
    kCGTabletEventVendor2 = 26,
    kCGTabletEventVendor3 = 27,
    // A tablet's pen, coming near or leaving.
    kCGTabletProximityEventVendorID = 28,
    kCGTabletProximityEventTabletID = 29,
    kCGTabletProximityEventPointerID = 30,
    kCGTabletProximityEventDeviceID = 31,
    kCGTabletProximityEventSystemTabletID = 32,
    kCGTabletProximityEventVendorPointerType = 33,
    kCGTabletProximityEventVendorPointerSerialNumber = 34,
    kCGTabletProximityEventVendorUniqueID = 35,
    kCGTabletProximityEventCapabilityMask = 36,
    kCGTabletProximityEventPointerType = 37,
    kCGTabletProximityEventEnterProximity = 38,
    // Which process an event is for, and who made it.
    kCGEventTargetProcessSerialNumber = 39,
    kCGEventTargetUnixProcessID = 40,
    kCGEventSourceUnixProcessID = 41,
    kCGEventSourceUserData = 42,
    kCGEventSourceUserID = 43,
    kCGEventSourceGroupID = 44,
    kCGEventSourceStateID = 45
};

/// What a mouse event says of a tablet.
typedef CF_ENUM(uint32_t, CGEventMouseSubtype) {
    kCGEventMouseSubtypeDefault CF_SWIFT_NAME(defaultType) = 0,
    kCGEventMouseSubtypeTabletPoint = 1,
    kCGEventMouseSubtypeTabletProximity = 2
};

/// Where events pass: into the window server, into a session, or on to a program.
typedef CF_ENUM(uint32_t, CGEventTapLocation) {
    kCGHIDEventTap = 0,
    kCGSessionEventTap = 1,
    kCGAnnotatedSessionEventTap = 2
};

/// A tap's place among those already there.
typedef CF_ENUM(uint32_t, CGEventTapPlacement) {
    kCGHeadInsertEventTap = 0,
    kCGTailAppendEventTap = 1
};

/// Whether a tap can change events or only sees them.
typedef CF_ENUM(uint32_t, CGEventTapOptions) {
    kCGEventTapOptionDefault CF_SWIFT_NAME(defaultTap) = 0,
    kCGEventTapOptionListenOnly = 1
};

/// A set of event types, a bit for each.
typedef uint64_t CGEventMask;
#define CGEventMaskBit(type) ((CGEventMask)1 << (type))
#define kCGEventMaskForAllEvents (~(CGEventMask)0)

/// Where a tap's function can post events of its own.
typedef struct __CGEventTapProxy *CGEventTapProxy;
/// Sees an event, and returns it, another, or null to drop it.
typedef CGEventRef _Nullable (*CGEventTapCallBack)(CGEventTapProxy _Nonnull proxy, CGEventType type, CGEventRef _Nonnull event, void * _Nullable context);

/// The state of keys and buttons that a source has: its own, the session's or the devices'.
typedef CF_ENUM(int32_t, CGEventSourceStateID) {
    kCGEventSourceStatePrivate CF_SWIFT_NAME(privateState) = -1,
    kCGEventSourceStateCombinedSessionState = 0,
    kCGEventSourceStateHIDSystemState = 1
};

/// A keyboard's kind, as Gestalt numbers them.
typedef uint32_t CGEventSourceKeyboardType;

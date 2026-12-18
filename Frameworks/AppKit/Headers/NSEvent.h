#import <Foundation/Foundation.h>

@class NSTrackingArea;
@class NSWindow;

NS_ASSUME_NONNULL_BEGIN

/// The kinds of event an application receives. The values are fixed by the
/// platform, so they leave gaps where kinds were retired.
typedef NS_ENUM(NSUInteger, NSEventType) {
    NSEventTypeLeftMouseDown = 1,
    NSEventTypeLeftMouseUp = 2,
    NSEventTypeRightMouseDown = 3,
    NSEventTypeRightMouseUp = 4,
    NSEventTypeMouseMoved = 5,
    NSEventTypeLeftMouseDragged = 6,
    NSEventTypeRightMouseDragged = 7,
    NSEventTypeMouseEntered = 8,
    NSEventTypeMouseExited = 9,
    NSEventTypeKeyDown = 10,
    NSEventTypeKeyUp = 11,
    NSEventTypeFlagsChanged = 12,
    NSEventTypeAppKitDefined = 13,
    NSEventTypeSystemDefined = 14,
    NSEventTypeApplicationDefined = 15,
    NSEventTypePeriodic = 16,
    NSEventTypeCursorUpdate = 17,
    NSEventTypeScrollWheel = 22,
    NSEventTypeTabletPoint = 23,
    NSEventTypeTabletProximity = 24,
    NSEventTypeOtherMouseDown = 25,
    NSEventTypeOtherMouseUp = 26,
    NSEventTypeOtherMouseDragged = 27,
    NSEventTypeGesture = 29,
    NSEventTypeMagnify = 30,
    NSEventTypeSwipe = 31,
    NSEventTypeRotate = 18,
    NSEventTypeBeginGesture = 19,
    NSEventTypeEndGesture = 20,
    NSEventTypeSmartMagnify = 32,
    NSEventTypeQuickLook = 33,
    NSEventTypePressure = 34,
    NSEventTypeDirectTouch = 37,
    NSEventTypeChangeMode = 38,
    NSEventTypeMouseCancelled = 40,
} NS_SWIFT_NAME(NSEvent.EventType);

/// A set of event kinds: the bit at each kind's value, or all of them.
typedef NS_OPTIONS(unsigned long long, NSEventMask) {
    NSEventMaskLeftMouseDown = 1ULL << NSEventTypeLeftMouseDown,
    NSEventMaskLeftMouseUp = 1ULL << NSEventTypeLeftMouseUp,
    NSEventMaskRightMouseDown = 1ULL << NSEventTypeRightMouseDown,
    NSEventMaskRightMouseUp = 1ULL << NSEventTypeRightMouseUp,
    NSEventMaskMouseMoved = 1ULL << NSEventTypeMouseMoved,
    NSEventMaskLeftMouseDragged = 1ULL << NSEventTypeLeftMouseDragged,
    NSEventMaskRightMouseDragged = 1ULL << NSEventTypeRightMouseDragged,
    NSEventMaskMouseEntered = 1ULL << NSEventTypeMouseEntered,
    NSEventMaskMouseExited = 1ULL << NSEventTypeMouseExited,
    NSEventMaskKeyDown = 1ULL << NSEventTypeKeyDown,
    NSEventMaskKeyUp = 1ULL << NSEventTypeKeyUp,
    NSEventMaskFlagsChanged = 1ULL << NSEventTypeFlagsChanged,
    NSEventMaskAppKitDefined = 1ULL << NSEventTypeAppKitDefined,
    NSEventMaskSystemDefined = 1ULL << NSEventTypeSystemDefined,
    NSEventMaskApplicationDefined = 1ULL << NSEventTypeApplicationDefined,
    NSEventMaskPeriodic = 1ULL << NSEventTypePeriodic,
    NSEventMaskCursorUpdate = 1ULL << NSEventTypeCursorUpdate,
    NSEventMaskScrollWheel = 1ULL << NSEventTypeScrollWheel,
    NSEventMaskTabletPoint = 1ULL << NSEventTypeTabletPoint,
    NSEventMaskTabletProximity = 1ULL << NSEventTypeTabletProximity,
    NSEventMaskOtherMouseDown = 1ULL << NSEventTypeOtherMouseDown,
    NSEventMaskOtherMouseUp = 1ULL << NSEventTypeOtherMouseUp,
    NSEventMaskOtherMouseDragged = 1ULL << NSEventTypeOtherMouseDragged,
    NSEventMaskGesture = 1ULL << NSEventTypeGesture,
    NSEventMaskMagnify = 1ULL << NSEventTypeMagnify,
    NSEventMaskSwipe = 1ULL << NSEventTypeSwipe,
    NSEventMaskRotate = 1ULL << NSEventTypeRotate,
    NSEventMaskBeginGesture = 1ULL << NSEventTypeBeginGesture,
    NSEventMaskEndGesture = 1ULL << NSEventTypeEndGesture,
    NSEventMaskSmartMagnify = 1ULL << NSEventTypeSmartMagnify,
    NSEventMaskPressure = 1ULL << NSEventTypePressure,
    NSEventMaskDirectTouch = 1ULL << NSEventTypeDirectTouch,
    NSEventMaskChangeMode = 1ULL << NSEventTypeChangeMode,
    NSEventMaskMouseCancelled = 1ULL << NSEventTypeMouseCancelled,
    NSEventMaskAny = NSUIntegerMax,
} NS_SWIFT_NAME(NSEvent.EventTypeMask);

/// The modifier keys held down, in the high half of the word; the low half
/// is not part of the public value.
typedef NS_OPTIONS(NSUInteger, NSEventModifierFlags) {
    NSEventModifierFlagCapsLock = 1 << 16,
    NSEventModifierFlagShift = 1 << 17,
    NSEventModifierFlagControl = 1 << 18,
    NSEventModifierFlagOption = 1 << 19,
    NSEventModifierFlagCommand = 1 << 20,
    NSEventModifierFlagNumericPad = 1 << 21,
    NSEventModifierFlagHelp = 1 << 22,
    NSEventModifierFlagFunction = 1 << 23,
    NSEventModifierFlagDeviceIndependentFlagsMask = 0xffff0000UL,
} NS_SWIFT_NAME(NSEvent.ModifierFlags);

/// Where a gesture or scroll is in its life: the bits combine, and none
/// means the event is not part of a phased sequence.
typedef NS_OPTIONS(NSUInteger, NSEventPhase) {
    NSEventPhaseNone = 0,
    NSEventPhaseBegan = 0x1 << 0,
    NSEventPhaseStationary = 0x1 << 1,
    NSEventPhaseChanged = 0x1 << 2,
    NSEventPhaseEnded = 0x1 << 3,
    NSEventPhaseCancelled = 0x1 << 4,
    NSEventPhaseMayBegin = 0x1 << 5,
} NS_SWIFT_NAME(NSEvent.Phase);

/// An input event delivered to the application: what kind it is, when it
/// happened, the modifier keys held, and the details of a key, mouse button,
/// scroll or gesture, each meaningful only for the kinds that carry it.
/// The properties are read-only; a subclass reports its own values.
NS_SWIFT_UI_ACTOR
@interface NSEvent : NSObject

- (instancetype)init NS_DESIGNATED_INITIALIZER;

/// The kind of event.
@property (readonly) NSEventType type;
/// The modifier keys held when it happened.
@property (readonly) NSEventModifierFlags modifierFlags;
/// Seconds since the system started, as `NSProcessInfo.systemUptime` counts.
@property (readonly) NSTimeInterval timestamp;
/// The number of the window the event is for; zero if none.
@property (readonly) NSInteger windowNumber;
/// The window the event is for: the one with its number, or nil.
@property (nullable, readonly, strong) NSWindow *window;

/// For mouse events, the number of clicks in the sequence.
@property (readonly) NSInteger clickCount;
/// For mouse events, which button: zero is the primary one.
@property (readonly) NSInteger buttonNumber;
/// A counter that increases with each mouse event.
@property (readonly) NSInteger eventNumber;
/// The pressure of a mouse or pen, from zero to one.
@property (readonly) float pressure;
/// Where the pointer was, in the base coordinates of the event's window.
@property (readonly) NSPoint locationInWindow;

/// How far the mouse or scroll wheel moved, per axis.
@property (readonly) CGFloat deltaX;
@property (readonly) CGFloat deltaY;
@property (readonly) CGFloat deltaZ;
/// Whether the scrolling deltas are in pixels, as a trackpad gives them, and not in lines.
@property (readonly) BOOL hasPreciseScrollingDeltas;
@property (readonly) CGFloat scrollingDeltaX;
@property (readonly) CGFloat scrollingDeltaY;
/// The phase of the momentum that follows a scroll gesture.
@property (readonly) NSEventPhase momentumPhase;
/// Whether the user turned the scroll direction around in the system settings.
@property (readonly, getter=isDirectionInvertedFromDevice) BOOL directionInvertedFromDevice NS_SWIFT_NAME(isDirectionInvertedFromDevice);
/// The phase of a gesture or scroll.
@property (readonly) NSEventPhase phase;

/// For key events, the text the key produced, modifiers applied.
@property (nullable, readonly, copy) NSString *characters;
/// For key events, the text the key produces with no modifier but shift.
@property (nullable, readonly, copy) NSString *charactersIgnoringModifiers;
/// Whether the key event is an automatic repeat.
@property (readonly, getter=isARepeat) BOOL ARepeat NS_SWIFT_NAME(isARepeat);
/// The hardware key, as the keyboard numbers it, not the character.
@property (readonly) unsigned short keyCode;

/// For application and system events, the two words of data they carry.
@property (readonly) NSInteger data1;
@property (readonly) NSInteger data2;

/// For mouse entered and exited events, the tracking area that reported it.
@property (nullable, readonly, strong) NSTrackingArea *trackingArea;

/// For magnify and smart-magnify gestures, the change in scale.
@property (readonly) CGFloat magnification;
/// For rotate gestures, the change in angle, in degrees.
@property (readonly) float rotation;

@end

NS_ASSUME_NONNULL_END

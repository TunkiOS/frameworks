#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSGraphicsContext;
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

/// A refinement of an event's kind: what an application-kit-defined or
/// system-defined event is about, or what produced a mouse event. The
/// numbers are the platform's, so several kinds share a value.
typedef NS_ENUM(short, NSEventSubtype) {
    /// An application-kit event: a window was exposed.
    NSEventSubtypeWindowExposed = 0,
    /// An application-kit event: the application was activated.
    NSEventSubtypeApplicationActivated = 1,
    /// An application-kit event: the application was deactivated.
    NSEventSubtypeApplicationDeactivated = 2,
    /// An application-kit event: a window moved.
    NSEventSubtypeWindowMoved = 4,
    /// An application-kit event: a window changed screens.
    NSEventSubtypeScreenChanged = 8,
    /// A system event: the power button was pressed.
    NSEventSubtypePowerOff = 1,
    /// A mouse event from an ordinary mouse.
    NSEventSubtypeMouseEvent = 0,
    /// A mouse event from a tablet pen's movement.
    NSEventSubtypeTabletPoint = 1,
    /// A mouse event from a pen coming into or leaving range.
    NSEventSubtypeTabletProximity = 2,
    /// A mouse event made from a touch.
    NSEventSubtypeTouch = 3,
} NS_SWIFT_NAME(NSEvent.EventSubtype);

/// An input event delivered to the application: what kind it is, when it
/// happened, the modifier keys held, and the details of a key, mouse button,
/// scroll or gesture, each meaningful only for the kinds that carry it.
/// The properties are read-only; a subclass reports its own values.
NS_SWIFT_UI_ACTOR
@interface NSEvent : NSObject

- (instancetype)init NS_DESIGNATED_INITIALIZER;

/// The kind of event.
@property (readonly) NSEventType type;
/// The refinement of the kind, for application-kit, system, application-defined and mouse events.
@property (readonly) NSEventSubtype subtype;
/// The modifier keys held when it happened.
@property (readonly) NSEventModifierFlags modifierFlags;
/// Seconds since the system started, as `NSProcessInfo.systemUptime` counts.
@property (readonly) NSTimeInterval timestamp;
/// The number of the window the event is for; zero if none.
@property (readonly) NSInteger windowNumber;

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

// MARK: Making events

/// A mouse event of the kind: a button pressed, released or dragged, or the pointer moved. The details are kept as given, and the button number is 0 whatever the kind. A kind that is not one of these gives nil, where a Mac raises an exception.
+ (nullable NSEvent *)mouseEventWithType:(NSEventType)type location:(NSPoint)location modifierFlags:(NSEventModifierFlags)flags timestamp:(NSTimeInterval)time windowNumber:(NSInteger)wNum context:(nullable NSGraphicsContext *)unusedPassNil eventNumber:(NSInteger)eNum clickCount:(NSInteger)cNum pressure:(float)pressure NS_SWIFT_NAME(mouseEvent(with:location:modifierFlags:timestamp:windowNumber:context:eventNumber:clickCount:pressure:));
/// A key event: a key pressed or released, or the modifier keys changed. The strings are kept as given, and the flags without being masked. A kind that is not one of these gives nil, where a Mac raises an exception.
+ (nullable NSEvent *)keyEventWithType:(NSEventType)type location:(NSPoint)location modifierFlags:(NSEventModifierFlags)flags timestamp:(NSTimeInterval)time windowNumber:(NSInteger)wNum context:(nullable NSGraphicsContext *)unusedPassNil characters:(NSString *)keys charactersIgnoringModifiers:(NSString *)ukeys isARepeat:(BOOL)flag keyCode:(unsigned short)code NS_SWIFT_NAME(keyEvent(with:location:modifierFlags:timestamp:windowNumber:context:characters:charactersIgnoringModifiers:isARepeat:keyCode:));
/// An application-kit-defined, system-defined, application-defined or periodic event, with a subtype and two words of data. Another kind gives nil, where a Mac raises an exception.
+ (nullable NSEvent *)otherEventWithType:(NSEventType)type location:(NSPoint)location modifierFlags:(NSEventModifierFlags)flags timestamp:(NSTimeInterval)time windowNumber:(NSInteger)wNum context:(nullable NSGraphicsContext *)unusedPassNil subtype:(short)subtype data1:(NSInteger)d1 data2:(NSInteger)d2 NS_SWIFT_NAME(otherEvent(with:location:modifierFlags:timestamp:windowNumber:context:subtype:data1:data2:));

@end

/// References the system declares as not retained (assign, unsafe_unretained or weak). Here each
/// reads nil once its object is gone, where an assign reference of the system would dangle.
@interface NSEvent (UnretainedReferences)

/// The window the event is for: the one with its number, or nil.
@property (readonly, nullable, weak) NSWindow *window;

@end

@class NSTouch;

@interface NSEvent (NSEventMore)
/// The graphics context of the event; always nil.
@property (nullable, readonly, strong) NSGraphicsContext *context API_DEPRECATED("This method always returns nil. If you need access to the current drawing context, use [NSGraphicsContext currentContext] inside of a draw operation.", macos(10.0,10.12));
/// What the key of a key event types with the modifiers given in place of those held, by the U.S. layout; nil for other events.
- (nullable NSString *)charactersByApplyingModifiers:(NSEventModifierFlags)modifiers API_AVAILABLE(macos(10.15));
/// The number of the tracking rectangle of an enter or exit event; 0 here.
@property (readonly) NSInteger trackingNumber;
/// The data given with the tracking rectangle of an enter or exit event; none here.
@property (nullable, readonly) void *userData NS_RETURNS_INNER_POINTER;
/// The Core Graphics event the event came from; none here.
@property (nullable, readonly) CGEventRef CGEvent API_AVAILABLE(macos(10.5));
/// Whether mouse moves are merged before they are delivered; yes.
@property (class, getter=isMouseCoalescingEnabled) BOOL mouseCoalescingEnabled API_AVAILABLE(macos(10.5));
/// The device of a tablet event; 0.
@property (readonly) NSUInteger deviceID;
/// The touches of a gesture event; none here.
- (NSSet <NSTouch *> *)allTouches API_AVAILABLE(macos(10.12));
/// Whether scrolling may track swipes; yes.
@property (class, readonly, getter=isSwipeTrackingFromScrollEventsEnabled) BOOL swipeTrackingFromScrollEventsEnabled API_AVAILABLE(macos(10.7));
/// Starts posting periodic events to the application after the delay, one each period.
+ (void)startPeriodicEventsAfterDelay:(NSTimeInterval)delay withPeriod:(NSTimeInterval)period;
/// Stops the periodic events.
+ (void)stopPeriodicEvents;
/// Where the pointer was at the last mouse event the application sent, in screen coordinates.
@property (class, readonly) NSPoint mouseLocation;
/// The modifier keys held at the last event the application sent.
@property (class, readonly) NSEventModifierFlags modifierFlags API_AVAILABLE(macos(10.6));
/// The mouse buttons down, bit 0 for the primary one, by the events the application sent.
@property (class, readonly) NSUInteger pressedMouseButtons API_AVAILABLE(macos(10.6));
/// The longest time between the clicks of a double click: half a second.
@property (class, readonly) NSTimeInterval doubleClickInterval API_AVAILABLE(macos(10.6));
/// The time a key is held before it repeats: half a second.
@property (class, readonly) NSTimeInterval keyRepeatDelay API_AVAILABLE(macos(10.6));
/// The time between repeats of a held key: a twelfth of a second.
@property (class, readonly) NSTimeInterval keyRepeatInterval API_AVAILABLE(macos(10.6));
/// Calls the block with events in the mask sent to other applications; there are none here, so it is never called.
+ (nullable id)addGlobalMonitorForEventsMatchingMask:(NSEventMask)mask handler:(void (^)(NSEvent *event))block API_AVAILABLE(macos(10.6));
/// Calls the block with each event in the mask before the application sends it; the block's answer is sent instead, and nil drops it.
+ (nullable id)addLocalMonitorForEventsMatchingMask:(NSEventMask)mask handler:(NSEvent* _Nullable (^)(NSEvent *event))block API_AVAILABLE(macos(10.6));
/// Stops a monitor.
+ (void)removeMonitor:(id)eventMonitor API_AVAILABLE(macos(10.6));
@end

/// The event made from a Core Graphics event, which Swift imports as an initializer; written in Objective-C.
@interface NSEvent (NSEventCGEvent)
/// An event for a Core Graphics event, with no window: its kind, flags, place in screen coordinates from the bottom left, and for a key its code and text.
+ (nullable NSEvent *)eventWithCGEvent:(CGEventRef)cgEvent API_AVAILABLE(macos(10.5));
@end

/// Tablet, touch, pressure and swipe details of an event, and its archiving. An event made here
/// has no tablet or pressure details, so they read as zero.
@interface NSEvent (NSEventDetails)
/// The Carbon event the event came from; none here.
@property (nullable, readonly) const void * eventRef NS_RETURNS_INNER_POINTER API_AVAILABLE(macos(10.5));
/// The pen's place on the tablet along the first axis; 0.
@property (readonly) NSInteger absoluteX;
/// The pen's place on the tablet along the second axis; 0.
@property (readonly) NSInteger absoluteY;
/// The pen's place on the tablet along the third axis; 0.
@property (readonly) NSInteger absoluteZ;
/// The pen buttons held; none.
@property (readonly) NSEventButtonMask buttonMask;
/// The pen's tilt; none.
@property (readonly) NSPoint tilt;
/// The pressure on the pen's barrel; 0.
@property (readonly) float tangentialPressure;
/// Three values the tablet's maker defines; all 0.
@property (readonly, strong) id vendorDefined;
/// The tablet maker's number; 0.
@property (readonly) NSUInteger vendorID;
/// The tablet's number; 0.
@property (readonly) NSUInteger tabletID;
/// The pointing device's number on the tablet; 0.
@property (readonly) NSUInteger pointingDeviceID;
/// The tablet's number in the system; 0.
@property (readonly) NSUInteger systemTabletID;
/// The maker's kind of pointing device; 0.
@property (readonly) NSUInteger vendorPointingDeviceType;
/// The pointing device's serial number; 0.
@property (readonly) NSUInteger pointingDeviceSerialNumber;
/// The pointing device's unique number; 0.
@property (readonly) unsigned long long uniqueID;
/// What the tablet can report; nothing.
@property (readonly) NSUInteger capabilityMask;
/// The kind of pointing device; unknown.
@property (readonly) NSPointingDeviceType pointingDeviceType;
/// Whether a pen is coming near the tablet rather than leaving it; no.
@property (getter=isEnteringProximity, readonly) BOOL enteringProximity;
/// The event's touches in the phase given that are in the view, or anywhere for nil.
- (NSSet<NSTouch *> *)touchesMatchingPhase:(NSTouchPhase)phase inView:(nullable NSView *)view API_AVAILABLE(macos(10.6));
/// The event's direct touches in the view, and the indirect ones.
- (NSSet <NSTouch *> *)touchesForView:(NSView *)view API_AVAILABLE(macos(10.12));
/// The touches merged into the touch since the last event: the touch itself.
- (NSArray <NSTouch *> *)coalescedTouchesForTouch:(NSTouch *)touch API_AVAILABLE(macos(10.12.2));
/// The click stage of a pressure event; 0 for an event made here.
@property (readonly) NSInteger stage API_AVAILABLE(macos(10.10.3));
/// How far a pressure event is toward the next stage; 0.
@property (readonly) CGFloat stageTransition API_AVAILABLE(macos(10.10.3));
/// The kinds of gesture event that come with a pressure event; none.
@property (readonly) NSEventMask associatedEventsMask API_AVAILABLE(macos(10.10.3));
/// How the trackpad responded to pressure; unknown.
@property (readonly) NSPressureBehavior pressureBehavior API_AVAILABLE(macos(10.11));
/// Whether swiping on a touch screen may go back and forward; no.
@property (class, readonly, getter=isTouchSwipeNavigationEnabled) BOOL touchSwipeNavigationEnabled API_AVAILABLE(macos(27));
/// Follows the scroll gesture that began with this event as a swipe, calling the handler with
/// its amount, from the scroll events that follow, until it ends.
- (void)trackSwipeEventWithOptions:(NSEventSwipeTrackingOptions)options dampenAmountThresholdMin:(CGFloat)minDampenThreshold max:(CGFloat)maxDampenThreshold usingHandler:(void (^)(CGFloat gestureAmount, NSEventPhase phase, BOOL isComplete, BOOL *stop))trackingHandler API_AVAILABLE(macos(10.7));
/// An event for entering or leaving a tracking rectangle, with its number and data.
+ (nullable NSEvent *)enterExitEventWithType:(NSEventType)type location:(NSPoint)location modifierFlags:(NSEventModifierFlags)flags timestamp:(NSTimeInterval)time windowNumber:(NSInteger)wNum context:(nullable NSGraphicsContext* __unused)unusedPassNil eventNumber:(NSInteger)eNum trackingNumber:(NSInteger)tNum userData:(nullable void *)data;
@end

/// Archiving and copying, and the factory for Carbon events, which Swift sees as an initializer;
/// written in Objective-C, as decoding gives back an event made by a factory.
/// Archiving an event writes its kind, time, window, flags and the details of its kind; reading
/// one back, or copying one, makes a new event with the same details.
@interface NSEvent (NSEventCoding) <NSCopying, NSCoding>
/// An event for a Carbon event; none, as Carbon events are not read here.
+ (nullable NSEvent *)eventWithEventRef:(const void * )eventRef API_AVAILABLE(macos(10.5));
@end

NS_ASSUME_NONNULL_END

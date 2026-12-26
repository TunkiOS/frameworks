#import <Foundation/Foundation.h>
#import <UIKit/UITouch.h>
#import <UIKit/UICommand.h>

@class UIView, UIWindow, UIGestureRecognizer;

NS_ASSUME_NONNULL_BEGIN

/// The broad kind of an event. Only touch events are made here so far.
typedef NS_ENUM(NSInteger, UIEventType) {
    /// Fingers or a pencil on the screen.
    UIEventTypeTouches,
    /// Movement of the device, such as a shake.
    UIEventTypeMotion,
    /// A media command from headphones or another accessory.
    UIEventTypeRemoteControl,
    /// Physical buttons or keys going down and up.
    UIEventTypePresses API_AVAILABLE(ios(9.0), macCatalyst(13.1)),
    /// Scrolling from a trackpad or mouse wheel.
    UIEventTypeScroll API_AVAILABLE(ios(13.4), macCatalyst(13.4)) = 10,
    /// A pointer moving over a view without pressing.
    UIEventTypeHover API_AVAILABLE(ios(13.4), macCatalyst(13.4)) = 11,
    /// A trackpad pinch or rotation.
    UIEventTypeTransform API_AVAILABLE(ios(13.4), macCatalyst(13.4)) = 14,
} NS_SWIFT_NAME(UIEvent.EventType);

/// The finer kind of a motion or remote-control event.
typedef NS_ENUM(NSInteger, UIEventSubtype) {
    /// No finer kind; the value for touch events.
    UIEventSubtypeNone = 0,
    /// The device was shaken.
    UIEventSubtypeMotionShake = 1,
    /// Start playing.
    UIEventSubtypeRemoteControlPlay = 100,
    /// Pause playback.
    UIEventSubtypeRemoteControlPause = 101,
    /// Stop playback.
    UIEventSubtypeRemoteControlStop = 102,
    /// Play if paused, pause if playing.
    UIEventSubtypeRemoteControlTogglePlayPause = 103,
    /// Skip to the next item.
    UIEventSubtypeRemoteControlNextTrack = 104,
    /// Go back to the previous item.
    UIEventSubtypeRemoteControlPreviousTrack = 105,
    /// Start rewinding.
    UIEventSubtypeRemoteControlBeginSeekingBackward = 106,
    /// Stop rewinding.
    UIEventSubtypeRemoteControlEndSeekingBackward = 107,
    /// Start fast-forwarding.
    UIEventSubtypeRemoteControlBeginSeekingForward = 108,
    /// Stop fast-forwarding.
    UIEventSubtypeRemoteControlEndSeekingForward = 109,
} NS_SWIFT_NAME(UIEvent.EventSubtype);

/// The buttons of a mouse or trackpad that are down.
typedef NS_OPTIONS(NSInteger, UIEventButtonMask) {
    /// The main button.
    UIEventButtonMaskPrimary = 1 << 0,
    /// The other button, as for a secondary click.
    UIEventButtonMaskSecondary = 1 << 1,
} NS_SWIFT_NAME(UIEvent.ButtonMask) API_AVAILABLE(ios(13.4)) API_UNAVAILABLE(tvos, watchos);

/// The mask of a button by its number, counting the primary button as 1
/// (and 0 as the primary button too); 0 for a negative number or one past
/// 62.
FOUNDATION_EXPORT UIEventButtonMask UIEventButtonMaskForButtonNumber(NSInteger buttonNumber) NS_SWIFT_NAME(UIEventButtonMask.button(_:)) API_AVAILABLE(ios(13.4)) API_UNAVAILABLE(tvos, watchos);

/// An input event delivered to the app: what kind it is and when it happened.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(2.0), macCatalyst(13.1))
@interface UIEvent : NSObject

/// Makes an empty touch event at time zero.
- (instancetype)init NS_DESIGNATED_INITIALIZER;

/// The kind of event.
@property (nonatomic, readonly) UIEventType type API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// Which motion or remote control button the event is; none for the other kinds.
@property (nonatomic, readonly) UIEventSubtype subtype API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// Seconds since the system started, as `NSProcessInfo.systemUptime` counts.
@property (nonatomic, readonly) NSTimeInterval timestamp API_AVAILABLE(ios(2.0), macCatalyst(13.1));

/// Every touch that takes part in the event; nil for events that carry none.
@property (nonatomic, readonly, nullable) NSSet<UITouch *> *allTouches API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// The touches whose window is the given one.
- (nullable NSSet<UITouch *> *)touchesForWindow:(UIWindow *)window API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// The touches whose hit view is the given one.
- (nullable NSSet<UITouch *> *)touchesForView:(UIView *)view API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// The samples of a touch since its last report, the touch itself last; nil
/// for a touch that is not the event's.
- (nullable NSArray<UITouch *> *)coalescedTouchesForTouch:(UITouch *)touch API_AVAILABLE(ios(9.0), macCatalyst(13.1));
/// The samples expected to follow a touch, empty when none are; nil for a
/// touch that is not the event's.
- (nullable NSArray<UITouch *> *)predictedTouchesForTouch:(UITouch *)touch API_AVAILABLE(ios(9.0), macCatalyst(13.1));

/// The modifier keys held when the event happened.
@property (nonatomic, readonly) UIKeyModifierFlags modifierFlags API_AVAILABLE(ios(13.4), tvos(13.4)) API_UNAVAILABLE(watchos);
/// The pointer buttons down during the event: the primary button while a
/// pointer touch is down, none for touches of a finger or pen.
@property (nonatomic, readonly) UIEventButtonMask buttonMask API_AVAILABLE(ios(13.4)) API_UNAVAILABLE(tvos, watchos);
/// The touches being delivered to a recognizer; nil if none are.
- (nullable NSSet<UITouch *> *)touchesForGestureRecognizer:(UIGestureRecognizer *)gesture API_AVAILABLE(ios(3.2));

/// Makes a touch event of the given time carrying the given touches: every one that is down, unchanged ones too, since
/// a view that takes one touch at a time, or an exclusive one, goes by the others in the event.
+ (UIEvent *)_compatEventWithTouches:(NSSet<UITouch *> *)touches timestamp:(NSTimeInterval)timestamp;
/// Makes a hover event: a pointer, or a pen held above the screen, came over
/// the window (`UITouchPhaseRegionEntered`), moved over it
/// (`UITouchPhaseRegionMoved`) or left it (`UITouchPhaseRegionExited`), as the
/// touch says. The distance is a pen's height above the screen, from 0 at the
/// screen to 1.
+ (UIEvent *)_compatHoverEventWithTouch:(UITouch *)touch distance:(CGFloat)distance;
/// Makes a scroll event at a window location. The delta is how far the
/// content is to move, in points, right and down being positive. A wheel
/// scrolls in steps, which have no end of their own, so their phase does not
/// matter; a trackpad's scroll begins, moves, and ends or is cancelled.
+ (UIEvent *)_compatScrollEventWithWindowLocation:(CGPoint)location
                                            delta:(CGPoint)delta
                                         discrete:(BOOL)discrete
                                            phase:(UITouchPhase)phase
                                        timestamp:(NSTimeInterval)timestamp;
/// Makes a step of a trackpad's pinch and turn at a window location. The scale
/// is the factor the size changes by in this step, and the rotation the angle
/// turned in it, in radians, clockwise being positive.
+ (UIEvent *)_compatTransformEventWithWindowLocation:(CGPoint)location
                                               scale:(CGFloat)scale
                                            rotation:(CGFloat)rotation
                                               phase:(UITouchPhase)phase
                                           timestamp:(NSTimeInterval)timestamp;
/// Makes an event of a motion, a shake, that began, ended or was cancelled, as
/// the phase says.
+ (UIEvent *)_compatMotionEventWithSubtype:(UIEventSubtype)subtype phase:(UITouchPhase)phase timestamp:(NSTimeInterval)timestamp;
/// Makes an event of a button of a remote control or a headset.
+ (UIEvent *)_compatRemoteControlEventWithSubtype:(UIEventSubtype)subtype timestamp:(NSTimeInterval)timestamp;
/// Makes an event that corrects estimated properties of touches sent before.
+ (UIEvent *)_compatEstimationUpdateEventWithTouches:(NSSet<UITouch *> *)touches timestamp:(NSTimeInterval)timestamp;
/// Sets the modifier keys and pointer buttons held.
- (void)_compatSetModifierFlags:(UIKeyModifierFlags)modifierFlags buttonMask:(UIEventButtonMask)buttonMask;
/// Gives a touch of the event the finer samples since the last event, the
/// touch as it is now being the last of them, and the samples expected next.
- (void)_compatSetCoalescedTouches:(NSArray<UITouch *> *)coalescedTouches
                  predictedTouches:(NSArray<UITouch *> *)predictedTouches
                          forTouch:(UITouch *)touch;

@end

NS_ASSUME_NONNULL_END

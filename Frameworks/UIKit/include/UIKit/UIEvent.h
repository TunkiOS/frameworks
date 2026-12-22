#import <Foundation/Foundation.h>
#import <UIKit/UITouch.h>

@class UIView, UIWindow;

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
    UIEventTypePresses,
    /// Scrolling from a trackpad or mouse wheel.
    UIEventTypeScroll = 10,
    /// A pointer moving over a view without pressing.
    UIEventTypeHover = 11,
    /// A trackpad pinch or rotation.
    UIEventTypeTransform = 14,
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

/// An input event delivered to the app: what kind it is and when it happened.
NS_SWIFT_UI_ACTOR
@interface UIEvent : NSObject

/// Makes an empty touch event at time zero.
- (instancetype)init NS_DESIGNATED_INITIALIZER;

/// The kind of event; always touches here for now.
@property (nonatomic, readonly) UIEventType type;
/// The finer kind; always none here for now.
@property (nonatomic, readonly) UIEventSubtype subtype;
/// Seconds since the system started, as `NSProcessInfo.systemUptime` counts.
@property (nonatomic, readonly) NSTimeInterval timestamp;

/// Every touch that takes part in the event; nil for events that carry none.
@property (nonatomic, readonly, nullable) NSSet<UITouch *> *allTouches;
/// The touches whose window is the given one.
- (nullable NSSet<UITouch *> *)touchesForWindow:(UIWindow *)window;
/// The touches whose hit view is the given one.
- (nullable NSSet<UITouch *> *)touchesForView:(UIView *)view;
/// The finer-grained samples between two reports of a touch; the touch alone.
- (nullable NSArray<UITouch *> *)coalescedTouchesForTouch:(UITouch *)touch;
/// The touches expected to follow a touch; none are predicted.
- (nullable NSArray<UITouch *> *)predictedTouchesForTouch:(UITouch *)touch;

/// Makes a touch event of the given time carrying the given touches.
+ (UIEvent *)_compatEventWithTouches:(NSSet<UITouch *> *)touches timestamp:(NSTimeInterval)timestamp;

@end

NS_ASSUME_NONNULL_END

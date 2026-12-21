#import <Foundation/Foundation.h>
#import <UIKit/UITouch.h>

@class UIView, UIWindow;

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, UIEventType) {
    UIEventTypeTouches,
    UIEventTypeMotion,
    UIEventTypeRemoteControl,
    UIEventTypePresses,
    UIEventTypeScroll = 10,
    UIEventTypeHover = 11,
    UIEventTypeTransform = 14,
} NS_SWIFT_NAME(UIEvent.EventType);

typedef NS_ENUM(NSInteger, UIEventSubtype) {
    UIEventSubtypeNone = 0,
    UIEventSubtypeMotionShake = 1,
    UIEventSubtypeRemoteControlPlay = 100,
    UIEventSubtypeRemoteControlPause = 101,
    UIEventSubtypeRemoteControlStop = 102,
    UIEventSubtypeRemoteControlTogglePlayPause = 103,
    UIEventSubtypeRemoteControlNextTrack = 104,
    UIEventSubtypeRemoteControlPreviousTrack = 105,
    UIEventSubtypeRemoteControlBeginSeekingBackward = 106,
    UIEventSubtypeRemoteControlEndSeekingBackward = 107,
    UIEventSubtypeRemoteControlBeginSeekingForward = 108,
    UIEventSubtypeRemoteControlEndSeekingForward = 109,
} NS_SWIFT_NAME(UIEvent.EventSubtype);

/// An input event delivered to the app: what kind it is and when it happened.
NS_SWIFT_UI_ACTOR
@interface UIEvent : NSObject

- (instancetype)init NS_DESIGNATED_INITIALIZER;

@property (nonatomic, readonly) UIEventType type;
@property (nonatomic, readonly) UIEventSubtype subtype;
/// Seconds since the system started, as `NSProcessInfo.systemUptime` counts.
@property (nonatomic, readonly) NSTimeInterval timestamp;

/// Every touch that takes part in the event; nil for events that carry none.
@property (nonatomic, readonly, nullable) NSSet<UITouch *> *allTouches;
/// The touches that began in a window, or in a view.
- (nullable NSSet<UITouch *> *)touchesForWindow:(UIWindow *)window;
- (nullable NSSet<UITouch *> *)touchesForView:(UIView *)view;
/// The finer-grained samples between two reports of a touch; the touch alone.
- (nullable NSArray<UITouch *> *)coalescedTouchesForTouch:(UITouch *)touch;
/// The touches expected to follow a touch; none are predicted.
- (nullable NSArray<UITouch *> *)predictedTouchesForTouch:(UITouch *)touch;

/// Makes a touch event of the given time carrying the given touches.
+ (UIEvent *)_compatEventWithTouches:(NSSet<UITouch *> *)touches timestamp:(NSTimeInterval)timestamp;

@end

NS_ASSUME_NONNULL_END

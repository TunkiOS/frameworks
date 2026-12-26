#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIKey.h>

NS_ASSUME_NONNULL_BEGIN

@class UIGestureRecognizer, UIResponder, UIWindow;

/// Where a press is in its life.
typedef NS_ENUM(NSInteger, UIPressPhase) {
    /// The button went down.
    UIPressPhaseBegan,
    /// The force of the press changed.
    UIPressPhaseChanged,
    /// The button is held without change.
    UIPressPhaseStationary,
    /// The button came up.
    UIPressPhaseEnded,
    /// The press was cut short.
    UIPressPhaseCancelled,
} API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(watchos);

/// The buttons of a remote or game controller a press can come from.
typedef NS_ENUM(NSInteger, UIPressType) {
    /// The up arrow.
    UIPressTypeUpArrow,
    /// The down arrow.
    UIPressTypeDownArrow,
    /// The left arrow.
    UIPressTypeLeftArrow,
    /// The right arrow.
    UIPressTypeRightArrow,
    /// The select button.
    UIPressTypeSelect,
    /// The menu button.
    UIPressTypeMenu,
    /// The play and pause button.
    UIPressTypePlayPause,
    /// The page up button; tvOS only.
    UIPressTypePageUp API_AVAILABLE(tvos(14.3)) API_UNAVAILABLE(ios, watchos) = 30,
    /// The page down button; tvOS only.
    UIPressTypePageDown API_AVAILABLE(tvos(14.3)) API_UNAVAILABLE(ios, watchos) = 31,
    /// The 123 button of a TV remote; tvOS only.
    UIPressTypeTVRemoteOneTwoThree API_AVAILABLE(tvos(18.1)) API_UNAVAILABLE(ios, watchos, visionos) = 32,
    /// The four colour buttons of a TV remote; tvOS only.
    UIPressTypeTVRemoteFourColors API_AVAILABLE(tvos(18.1)) API_UNAVAILABLE(ios, watchos, visionos) = 33,
} API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(watchos);

/// One button or key held down: what it is, where it is in its life, and
/// who it is sent to.
API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(watchos)
@interface UIPress : NSObject
/// When the press last changed, in seconds since startup.
@property (nonatomic, readonly) NSTimeInterval timestamp;
/// Where the press is in its life.
@property (nonatomic, readonly) UIPressPhase phase;
/// The button pressed.
@property (nonatomic, readonly) UIPressType type;
/// The window the press is sent to.
@property (nullable, nonatomic, readonly, strong) UIWindow *window;
/// The responder the press is sent to.
@property (nullable, nonatomic, readonly, strong) UIResponder *responder;
/// The recognizers that receive the press.
@property (nullable, nonatomic, readonly, copy) NSArray<UIGestureRecognizer *> *gestureRecognizers;
/// How hard the button is pressed, from 0 to 1; 0 or 1 for buttons that
/// cannot tell.
@property (nonatomic, readonly) CGFloat force;
/// The keyboard key pressed; nil for other buttons.
@property (nonatomic, nullable, readonly) UIKey *key API_AVAILABLE(tvos(13.4)) API_UNAVAILABLE(watchos) API_AVAILABLE(ios(9.0), macCatalyst(13.1));

/// A press of the key, as a platform layer makes one from a key event.
- (instancetype)initWithCompatKey:(nullable UIKey *)key type:(UIPressType)type phase:(UIPressPhase)phase timestamp:(NSTimeInterval)timestamp responder:(nullable UIResponder *)responder window:(nullable UIWindow *)window;
/// A key going down, which the window it is sent to gives a responder.
+ (UIPress *)_compatPressWithKey:(UIKey *)key timestamp:(NSTimeInterval)timestamp;
/// Moves the press to the phase at the time.
- (void)_compatSetPhase:(UIPressPhase)phase timestamp:(NSTimeInterval)timestamp;
/// Sets the recognizers that receive the press.
- (void)_compatSetGestureRecognizers:(nullable NSArray<UIGestureRecognizer *> *)gestureRecognizers;
@end

NS_ASSUME_NONNULL_END

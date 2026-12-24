#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIEvent.h>
#import <UIKit/UITouch.h>
#import <UIKit/UICommand.h>

@class UIView;
@class UIGestureRecognizer;
@class UIPress, UIPressesEvent;

NS_ASSUME_NONNULL_BEGIN

/// Where a recognizer is in recognizing its gesture. A discrete gesture goes
/// from possible straight to ended; a continuous one to began, changed any
/// number of times, then ended or cancelled. A gesture that did not happen
/// fails.
typedef NS_ENUM(NSInteger, UIGestureRecognizerState) {
    /// Watching touches, nothing decided yet; where every recognizer starts.
    UIGestureRecognizerStatePossible,
    /// A continuous gesture has started.
    UIGestureRecognizerStateBegan,
    /// A continuous gesture has moved on.
    UIGestureRecognizerStateChanged,
    /// The gesture is complete.
    UIGestureRecognizerStateEnded,
    /// A continuous gesture was stopped before it was complete.
    UIGestureRecognizerStateCancelled,
    /// The touches did not make the gesture.
    UIGestureRecognizerStateFailed,
    /// A discrete gesture was recognized; the same value as ended.
    UIGestureRecognizerStateRecognized = UIGestureRecognizerStateEnded,
} NS_SWIFT_NAME(UIGestureRecognizer.State);

/// Lets another object take part in a recognizer's decisions. Every method is
/// optional.
@protocol UIGestureRecognizerDelegate <NSObject>
@optional
/// Whether the recognizer may leave the possible state.
- (BOOL)gestureRecognizerShouldBegin:(UIGestureRecognizer *)gestureRecognizer;
/// Whether the recognizer may go on at the same time as another one.
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer;
/// Whether the recognizer must wait for another one to fail.
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldRequireFailureOfGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer API_AVAILABLE(ios(7.0), macCatalyst(13.1));
/// Whether another recognizer must wait for this one to fail.
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldBeRequiredToFailByGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer API_AVAILABLE(ios(7.0), macCatalyst(13.1));
/// Whether the recognizer is to see a touch at all.
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldReceiveTouch:(UITouch *)touch;
@optional
/// Whether the recognizer is to see an event's new touches at all; asked
/// before `gestureRecognizer:shouldReceiveTouch:`.
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldReceiveEvent:(UIEvent *)event API_AVAILABLE(ios(13.4), tvos(13.4)) API_UNAVAILABLE(watchos);
/// Whether the recognizer is to see a key or button press; not asked here,
/// where presses do not reach recognizers.
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldReceivePress:(UIPress *)press;
@end

/// Watches the touches of a view and its subviews for a pattern, and sends
/// an action to its targets as the pattern is recognized. The window feeds it
/// touches before the views see them.
API_AVAILABLE(ios(3.2)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIGestureRecognizer : NSObject

/// Makes a recognizer with no target.
- (instancetype)init NS_DESIGNATED_INITIALIZER API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// Makes a recognizer that sends `action` to `target` as the gesture
/// progresses; the action takes the recognizer, or nothing.
- (instancetype)initWithTarget:(nullable id)target action:(nullable SEL)action NS_DESIGNATED_INITIALIZER API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// Adds a target and action; the target is not retained, and adding the
/// same pair twice does nothing.
- (void)addTarget:(id)target action:(SEL)action API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// Removes a target and action; a nil target matches every target, and a
/// nil action every action of the target.
- (void)removeTarget:(nullable id)target action:(nullable SEL)action API_AVAILABLE(ios(3.2), macCatalyst(13.1));

/// Makes a recognizer from an archive: whether it is enabled, how it treats
/// the view's touches, and the touch and press types it takes.
- (nullable instancetype)initWithCoder:(NSCoder *)coder API_AVAILABLE(ios(3.2), macCatalyst(13.1));

/// The recognizer's state; subclasses set it through the declaration in
/// the `UIGestureRecognizerProtected` category. A recognizer goes back to
/// possible once its touches are over.
@property (nonatomic, readonly) UIGestureRecognizerState state API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// The object asked about the recognizer's decisions; not retained.
@property (nullable, nonatomic, weak) id<UIGestureRecognizerDelegate> delegate API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// Whether the recognizer takes part; disabling one in progress cancels it,
/// and one not yet begun fails.
@property (nonatomic, getter=isEnabled) BOOL enabled API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// The view the recognizer is attached to.
@property (nullable, nonatomic, readonly) UIView *view API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// A label of the app's choosing.
@property (nullable, nonatomic, copy) NSString *name API_AVAILABLE(ios(11.0), macCatalyst(13.1));
/// Whether the view's touches are cancelled when the gesture is recognized;
/// YES by default.
@property (nonatomic) BOOL cancelsTouchesInView API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// Whether the view is kept from seeing a touch's start until the
/// recognizer has failed; NO by default.
@property (nonatomic) BOOL delaysTouchesBegan API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// Whether the view is kept from seeing a touch's end while the recognizer
/// may still recognize; YES by default.
@property (nonatomic) BOOL delaysTouchesEnded API_AVAILABLE(ios(3.2), macCatalyst(13.1));

/// The kinds of touch the recognizer takes, as `UITouchType` numbers; all
/// four by default. A touch of another kind does not reach it.
@property (nonatomic, copy) NSArray<NSNumber *> *allowedTouchTypes API_AVAILABLE(ios(9.0));
/// The kinds of press the recognizer takes, as `UIPressType` numbers; none
/// by default. Kept: presses do not reach recognizers here.
@property (nonatomic, copy) NSArray<NSNumber *> *allowedPressTypes API_AVAILABLE(ios(9.0));
/// Whether, once it has a touch, the recognizer takes only touches of that
/// kind; YES by default.
@property (nonatomic) BOOL requiresExclusiveTouchType API_AVAILABLE(ios(9.2)) API_UNAVAILABLE(watchos);
/// The modifier keys of the event the recognizer last saw.
@property (nonatomic, readonly) UIKeyModifierFlags modifierFlags API_AVAILABLE(ios(13.4));
/// The pointer buttons of the event the recognizer last saw.
@property (nonatomic, readonly) UIEventButtonMask buttonMask API_AVAILABLE(ios(13.4));

/// The number of touches being tracked.
@property (nonatomic, readonly) NSUInteger numberOfTouches API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// The middle of the tracked touches in a view's coordinates (the window's
/// if nil); once none are left, the middle they last had.
- (CGPoint)locationInView:(nullable UIView *)view API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// One tracked touch's location in a view's coordinates (the window's if
/// nil); the origin for an index past the last touch.
- (CGPoint)locationOfTouch:(NSUInteger)touchIndex inView:(nullable UIView *)view API_AVAILABLE(ios(3.2), macCatalyst(13.1));

/// Makes this recognizer wait until the other one fails before it may
/// recognize anything; if the other one is recognized, this one fails.
- (void)requireGestureRecognizerToFail:(UIGestureRecognizer *)otherGestureRecognizer NS_SWIFT_NAME(require(toFail:)) API_AVAILABLE(ios(3.2), macCatalyst(13.1));

// MARK: For subclasses

/// Whether this recognizer must wait for another to fail, the delegate's
/// question for a subclass to answer; NO by default.
- (BOOL)shouldRequireFailureOfGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer API_AVAILABLE(ios(7.0), macCatalyst(13.1));
/// Whether another recognizer must wait for this one to fail, for a
/// subclass to answer; NO by default.
- (BOOL)shouldBeRequiredToFailByGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer API_AVAILABLE(ios(7.0), macCatalyst(13.1));
/// Whether the recognizer is to see an event's new touches; YES by
/// default. Asked before the delegate is.
- (BOOL)shouldReceiveEvent:(UIEvent *)event API_AVAILABLE(ios(13.4), tvos(13.4)) API_UNAVAILABLE(watchos);
/// Drops a press from this recognizer for good.
- (void)ignorePress:(UIPress *)button forEvent:(UIPressesEvent *)event API_AVAILABLE(ios(9.0));
/// The press messages; subclasses override them, and here they do nothing.
/// Presses came down.
- (void)pressesBegan:(NSSet<UIPress *> *)presses withEvent:(UIPressesEvent *)event API_AVAILABLE(ios(9.0));
/// Presses changed.
- (void)pressesChanged:(NSSet<UIPress *> *)presses withEvent:(UIPressesEvent *)event API_AVAILABLE(ios(9.0));
/// Presses went up.
- (void)pressesEnded:(NSSet<UIPress *> *)presses withEvent:(UIPressesEvent *)event API_AVAILABLE(ios(9.0));
/// Presses were taken away.
- (void)pressesCancelled:(NSSet<UIPress *> *)presses withEvent:(UIPressesEvent *)event API_AVAILABLE(ios(9.0));
/// Later values of estimated touch properties arrived; nothing is
/// estimated here, so it is not called.
- (void)touchesEstimatedPropertiesUpdated:(NSSet<UITouch *> *)touches API_AVAILABLE(ios(9.1));

// MARK: Code that drives time, and the tests

/// Tells the recognizer that time reached a moment, for waits and holds.
- (void)_compatTimeAdvancedTo:(NSTimeInterval)time;

@end

/// What subclasses of a recognizer may change.
@interface UIGestureRecognizer (UIGestureRecognizerProtected)
/// The state, which a subclass sets as it decides; an impossible step is
/// ignored.
@property (nonatomic, readwrite) UIGestureRecognizerState state;
/// Back to the start: called when the gesture is over and the touches are
/// up. Does nothing here; a subclass clears what it keeps.
- (void)reset;
/// Whether this recognizer's recognition may make another one fail; YES
/// by default.
- (BOOL)canPreventGestureRecognizer:(UIGestureRecognizer *)preventedGestureRecognizer;
/// Whether another recognizer's recognition may make this one fail; YES
/// by default.
- (BOOL)canBePreventedByGestureRecognizer:(UIGestureRecognizer *)preventingGestureRecognizer;
/// Drops a touch from this recognizer for good.
- (void)ignoreTouch:(UITouch *)touch forEvent:(UIEvent *)event NS_SWIFT_NAME(ignore(_:for:));
/// The touch messages, as a window sends them; subclasses override them to
/// follow the gesture, and here they do nothing. Touches came down.
- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event;
/// Touches moved.
- (void)touchesMoved:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event;
/// Touches lifted.
- (void)touchesEnded:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event;
/// Touches were taken away.
- (void)touchesCancelled:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event;
@end

NS_ASSUME_NONNULL_END

#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIEvent.h>
#import <UIKit/UITouch.h>

@class UIView;
@class UIGestureRecognizer;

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
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldRequireFailureOfGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer;
/// Whether another recognizer must wait for this one to fail.
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldBeRequiredToFailByGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer;
/// Whether the recognizer is to see a touch at all.
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldReceiveTouch:(UITouch *)touch;
@optional
/// Whether the recognizer is to see an event; not asked yet.
- (BOOL)gestureRecognizer:(id)a0 shouldReceiveEvent:(id)a1;
/// Whether the recognizer is to see a key or button press; not asked yet,
/// since presses are not delivered.
- (BOOL)gestureRecognizer:(id)a0 shouldReceivePress:(id)a1;
@end

/// Watches the touches of a view and its subviews for a pattern, and sends
/// an action to its targets as the pattern is recognized. The window feeds it
/// touches before the views see them.
NS_SWIFT_UI_ACTOR
@interface UIGestureRecognizer : NSObject

/// Makes a recognizer with no target.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a recognizer that sends `action` to `target` as the gesture
/// progresses; the action takes the recognizer, or nothing.
- (instancetype)initWithTarget:(nullable id)target action:(nullable SEL)action NS_DESIGNATED_INITIALIZER;
/// Adds a target and action; the target is not retained, and adding the
/// same pair twice does nothing.
- (void)addTarget:(id)target action:(SEL)action;
/// Removes a target and action; a nil target matches every target, and a
/// nil action every action of the target.
- (void)removeTarget:(nullable id)target action:(nullable SEL)action;

/// The recognizer's state. Subclasses set it as they decide; an impossible
/// step is ignored. A recognizer goes back to possible once its touches are
/// over.
@property (nonatomic) UIGestureRecognizerState state;
/// The object asked about the recognizer's decisions; not retained.
@property (nullable, nonatomic, weak) id<UIGestureRecognizerDelegate> delegate;
/// Whether the recognizer takes part; disabling one in progress cancels it,
/// and one not yet begun fails.
@property (nonatomic, getter=isEnabled) BOOL enabled;
/// The view the recognizer is attached to.
@property (nullable, nonatomic, readonly) UIView *view;
/// A label of the app's choosing.
@property (nullable, nonatomic, copy) NSString *name;
/// Whether the view's touches are cancelled when the gesture is recognized;
/// YES by default.
@property (nonatomic) BOOL cancelsTouchesInView;
/// Whether the view is kept from seeing a touch's start until the
/// recognizer has failed; NO by default.
@property (nonatomic) BOOL delaysTouchesBegan;
/// Whether the view is kept from seeing a touch's end while the recognizer
/// may still recognize; YES by default.
@property (nonatomic) BOOL delaysTouchesEnded;

/// The number of touches being tracked.
@property (nonatomic, readonly) NSUInteger numberOfTouches;
/// The middle of the tracked touches in a view's coordinates (the window's
/// if nil); once none are left, the middle they last had.
- (CGPoint)locationInView:(nullable UIView *)view;
/// One tracked touch's location in a view's coordinates (the window's if
/// nil); the origin for an index past the last touch.
- (CGPoint)locationOfTouch:(NSUInteger)touchIndex inView:(nullable UIView *)view;

/// Makes this recognizer wait until the other one fails before it may
/// recognize anything; if the other one is recognized, this one fails.
- (void)requireGestureRecognizerToFail:(UIGestureRecognizer *)otherGestureRecognizer NS_SWIFT_NAME(require(toFail:));

// MARK: For subclasses

/// Back to the start: called when the gesture is over and the touches are
/// up. Does nothing here; a subclass clears what it keeps.
- (void)reset;
/// Whether this recognizer's recognition may make another one fail; YES
/// by default.
- (BOOL)canPreventGestureRecognizer:(UIGestureRecognizer *)preventedGestureRecognizer;
/// Whether another recognizer's recognition may make this one fail; YES
/// by default.
- (BOOL)canBePreventedByGestureRecognizer:(UIGestureRecognizer *)preventingGestureRecognizer;
/// Whether this recognizer must wait for another to fail, the delegate's
/// question for a subclass to answer; NO by default.
- (BOOL)shouldRequireFailureOfGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer;
/// Whether another recognizer must wait for this one to fail, for a
/// subclass to answer; NO by default.
- (BOOL)shouldBeRequiredToFailByGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer;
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

// MARK: Code that drives time, and the tests

/// Tells the recognizer that time reached a moment, for waits and holds.
- (void)_compatTimeAdvancedTo:(NSTimeInterval)time;

@end

NS_ASSUME_NONNULL_END

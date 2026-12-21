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
    UIGestureRecognizerStatePossible,
    UIGestureRecognizerStateBegan,
    UIGestureRecognizerStateChanged,
    UIGestureRecognizerStateEnded,
    UIGestureRecognizerStateCancelled,
    UIGestureRecognizerStateFailed,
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
/// Whether the recognizer must wait for another one to fail, or the other way round.
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldRequireFailureOfGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer;
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldBeRequiredToFailByGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer;
/// Whether the recognizer is to see a touch at all.
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldReceiveTouch:(UITouch *)touch;
@optional
- (BOOL)gestureRecognizer:(id)a0 shouldReceiveEvent:(id)a1;
- (BOOL)gestureRecognizer:(id)a0 shouldReceivePress:(id)a1;
@end

/// Watches the touches of a view and its subviews for a pattern, and sends
/// an action to its targets as the pattern is recognized. The window feeds it
/// touches before the views see them.
NS_SWIFT_UI_ACTOR
@interface UIGestureRecognizer : NSObject

- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a recognizer that sends `action` to `target` as the gesture
/// progresses; the action takes the recognizer, or nothing.
- (instancetype)initWithTarget:(nullable id)target action:(nullable SEL)action NS_DESIGNATED_INITIALIZER;
/// Adds or removes a target and action; removing with nil takes out all of
/// that target's actions, or everything. Targets are not retained.
- (void)addTarget:(id)target action:(SEL)action;
- (void)removeTarget:(nullable id)target action:(nullable SEL)action;

/// The recognizer's state. Subclasses set it as they decide; an impossible
/// step is ignored. A recognizer goes back to possible once its touches are
/// over.
@property (nonatomic) UIGestureRecognizerState state;
@property (nullable, nonatomic, weak) id<UIGestureRecognizerDelegate> delegate;
/// Whether the recognizer takes part; disabling one in progress cancels it.
@property (nonatomic, getter=isEnabled) BOOL enabled;
/// The view the recognizer is attached to.
@property (nullable, nonatomic, readonly) UIView *view;
/// A label of the app's choosing.
@property (nullable, nonatomic, copy) NSString *name;
/// Whether the view's touches are cancelled when the gesture is recognized; yes.
@property (nonatomic) BOOL cancelsTouchesInView;
/// Whether the view is kept from seeing a touch's start, or its end, until the
/// recognizer has decided; no for the start, yes for the end.
@property (nonatomic) BOOL delaysTouchesBegan;
@property (nonatomic) BOOL delaysTouchesEnded;

/// The number of touches being tracked, and where they are: the middle of
/// them, or one of them, in a view's coordinates (the window's if nil).
@property (nonatomic, readonly) NSUInteger numberOfTouches;
- (CGPoint)locationInView:(nullable UIView *)view;
- (CGPoint)locationOfTouch:(NSUInteger)touchIndex inView:(nullable UIView *)view;

/// Makes this recognizer wait until the other one fails before it may
/// recognize anything; if the other one is recognized, this one fails.
- (void)requireGestureRecognizerToFail:(UIGestureRecognizer *)otherGestureRecognizer NS_SWIFT_NAME(require(toFail:));

// MARK: For subclasses

/// Back to the start: called when the gesture is over and the touches are up.
- (void)reset;
/// Whether this recognizer's recognition makes another one fail, or the other way round.
- (BOOL)canPreventGestureRecognizer:(UIGestureRecognizer *)preventedGestureRecognizer;
- (BOOL)canBePreventedByGestureRecognizer:(UIGestureRecognizer *)preventingGestureRecognizer;
/// The same two questions as the delegate's, for subclasses to answer.
- (BOOL)shouldRequireFailureOfGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer;
- (BOOL)shouldBeRequiredToFailByGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer;
/// Drops a touch from this recognizer for good.
- (void)ignoreTouch:(UITouch *)touch forEvent:(UIEvent *)event NS_SWIFT_NAME(ignore(_:for:));
/// The touch messages, as a window sends them; subclasses override them to
/// follow the gesture.
- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event;
- (void)touchesMoved:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event;
- (void)touchesEnded:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event;
- (void)touchesCancelled:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event;

// MARK: Code that drives time, and the tests

/// Tells the recognizer that time reached a moment, for waits and holds.
- (void)_compatTimeAdvancedTo:(NSTimeInterval)time;

@end

NS_ASSUME_NONNULL_END

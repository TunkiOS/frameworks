#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIView.h>
#import <UIKit/UIViewController.h>
#import <UIKit/UIViewPropertyAnimator.h>

@class UIPresentationController;

NS_ASSUME_NONNULL_BEGIN

/// A key that names one of the controllers in a transition.
typedef NSString *UITransitionContextViewControllerKey NS_TYPED_ENUM;
/// A key that names one of the views in a transition.
typedef NSString *UITransitionContextViewKey NS_TYPED_ENUM;

/// The controller a transition starts from.
extern UITransitionContextViewControllerKey const UITransitionContextFromViewControllerKey NS_SWIFT_NAME(from) API_UNAVAILABLE(watchos) API_AVAILABLE(ios(7.0));
/// The controller a transition ends at.
extern UITransitionContextViewControllerKey const UITransitionContextToViewControllerKey NS_SWIFT_NAME(to) API_UNAVAILABLE(watchos) API_AVAILABLE(ios(7.0));
/// The view a transition starts from.
extern UITransitionContextViewKey const UITransitionContextFromViewKey NS_SWIFT_NAME(from) API_UNAVAILABLE(watchos) API_AVAILABLE(ios(8.0));
/// The view a transition ends at.
extern UITransitionContextViewKey const UITransitionContextToViewKey NS_SWIFT_NAME(to) API_UNAVAILABLE(watchos) API_AVAILABLE(ios(8.0));

/// What an animator of a transition between controllers is given: the views and controllers taking part, the
/// container to put the views in, and the way to say the transition ended.
NS_SWIFT_UI_ACTOR
API_UNAVAILABLE(watchos)
@protocol UIViewControllerContextTransitioning <NSObject>
/// The view the transition's views are put in.
@property (nonatomic, readonly) UIView *containerView API_UNAVAILABLE(watchos);
/// Whether the transition is animated.
@property (nonatomic, readonly, getter=isAnimated) BOOL animated API_UNAVAILABLE(watchos);
/// Whether the transition is driven interactively right now.
@property (nonatomic, readonly, getter=isInteractive) BOOL interactive API_UNAVAILABLE(watchos);
/// Whether the transition was cancelled.
@property (nonatomic, readonly) BOOL transitionWasCancelled API_UNAVAILABLE(watchos);
/// The presentation style of the transition.
@property (nonatomic, readonly) UIModalPresentationStyle presentationStyle API_UNAVAILABLE(watchos);
/// Tells the context how far an interactive transition has got.
- (void)updateInteractiveTransition:(CGFloat)percentComplete;
/// Tells the context an interactive transition will finish.
- (void)finishInteractiveTransition;
/// Tells the context an interactive transition will be cancelled.
- (void)cancelInteractiveTransition;
/// Tells the context an interactive transition is paused.
- (void)pauseInteractiveTransition API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos);
/// Ends the transition; the animator must call it when its animations end.
- (void)completeTransition:(BOOL)didComplete;
/// One of the controllers taking part.
- (nullable __kindof UIViewController *)viewControllerForKey:(UITransitionContextViewControllerKey)key;
/// One of the views taking part, nil when the animator should not move it.
- (nullable __kindof UIView *)viewForKey:(UITransitionContextViewKey)key API_AVAILABLE(ios(8.0));
/// The rotation the transition applies, the identity here.
@property (nonatomic, readonly) CGAffineTransform targetTransform API_AVAILABLE(ios(8.0));
/// Where a controller's view starts, or a zero rectangle if it is free.
- (CGRect)initialFrameForViewController:(UIViewController *)vc;
/// Where a controller's view ends, or a zero rectangle if it is free.
- (CGRect)finalFrameForViewController:(UIViewController *)vc;
@end

/// An object that animates a transition between controllers.
NS_SWIFT_UI_ACTOR
API_UNAVAILABLE(watchos)
@protocol UIViewControllerAnimatedTransitioning <NSObject>
/// How long the transition takes.
- (NSTimeInterval)transitionDuration:(nullable id <UIViewControllerContextTransitioning>)transitionContext NS_SWIFT_NAME(transitionDuration(using:));
/// Runs the transition's animations, calling `completeTransition:` on the context at the end.
- (void)animateTransition:(id <UIViewControllerContextTransitioning>)transitionContext NS_SWIFT_NAME(animateTransition(using:));
@optional
/// An animator that runs the transition and can be interrupted.
- (id <UIViewImplicitlyAnimating>)interruptibleAnimatorForTransition:(id <UIViewControllerContextTransitioning>)transitionContext NS_SWIFT_NAME(interruptibleAnimator(using:)) API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos);
/// Called when the transition ended.
- (void)animationEnded:(BOOL)transitionCompleted;
@end

/// An object that drives a transition between controllers by hand.
NS_SWIFT_UI_ACTOR
API_UNAVAILABLE(watchos)
@protocol UIViewControllerInteractiveTransitioning <NSObject>
/// Starts driving the transition.
- (void)startInteractiveTransition:(id <UIViewControllerContextTransitioning>)transitionContext;
@optional
/// How fast the rest of the transition runs once released.
@property (nonatomic, readonly) CGFloat completionSpeed API_UNAVAILABLE(watchos);
/// The curve the rest of the transition runs with once released.
@property (nonatomic, readonly) UIViewAnimationCurve completionCurve API_UNAVAILABLE(watchos);
/// Whether the transition starts interactively.
@property (nonatomic, readonly) BOOL wantsInteractiveStart API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos);
@end

/// An object that supplies the objects that present and dismiss a controller in a custom way.
NS_SWIFT_UI_ACTOR
API_UNAVAILABLE(watchos)
@protocol UIViewControllerTransitioningDelegate <NSObject>
@optional
/// The animator that presents a controller.
- (nullable id <UIViewControllerAnimatedTransitioning>)animationControllerForPresentedController:(UIViewController *)presented presentingController:(UIViewController *)presenting sourceController:(UIViewController *)source NS_SWIFT_NAME(animationController(forPresented:presenting:source:));
/// The animator that dismisses a controller.
- (nullable id <UIViewControllerAnimatedTransitioning>)animationControllerForDismissedController:(UIViewController *)dismissed NS_SWIFT_NAME(animationController(forDismissed:));
/// The object that drives a presentation by hand.
- (nullable id <UIViewControllerInteractiveTransitioning>)interactionControllerForPresentation:(id <UIViewControllerAnimatedTransitioning>)animator NS_SWIFT_NAME(interactionControllerForPresentation(using:));
/// The object that drives a dismissal by hand.
- (nullable id <UIViewControllerInteractiveTransitioning>)interactionControllerForDismissal:(id <UIViewControllerAnimatedTransitioning>)animator NS_SWIFT_NAME(interactionControllerForDismissal(using:));
/// The presentation controller of a custom presentation.
- (nullable UIPresentationController *)presentationControllerForPresentedViewController:(UIViewController *)presented presentingViewController:(nullable UIViewController *)presenting sourceViewController:(UIViewController *)source NS_SWIFT_NAME(presentationController(forPresented:presenting:source:)) API_AVAILABLE(ios(8.0));
@end

NS_ASSUME_NONNULL_END

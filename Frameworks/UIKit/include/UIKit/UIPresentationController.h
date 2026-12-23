#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIView.h>
#import <UIKit/UIViewController.h>
#import <UIKit/UIEdgeInsets.h>
#import <UIKit/UIViewControllerTransitioning.h>

@class UITraitCollection, UIPresentationController;
@protocol UIViewControllerTransitionCoordinator;

NS_ASSUME_NONNULL_BEGIN

/// The animation a controller is presented with, when the system animates it.
typedef NS_ENUM(NSInteger, UIModalTransitionStyle) {
    /// Slides up from the bottom.
    UIModalTransitionStyleCoverVertical = 0,
    /// Flips about the vertical axis.
    UIModalTransitionStyleFlipHorizontal API_UNAVAILABLE(tvos),
    /// Fades in.
    UIModalTransitionStyleCrossDissolve,
    /// Curls the presenter's view up like a page.
    UIModalTransitionStylePartialCurl API_AVAILABLE(ios(3.2)) API_UNAVAILABLE(tvos),
} API_UNAVAILABLE(watchos);

/// An object whose content has a preferred size and that hears about size changes: a controller or a
/// presentation controller.
NS_SWIFT_UI_ACTOR
API_UNAVAILABLE(watchos)
@protocol UIContentContainer <NSObject>
/// The size the container's content prefers.
@property (nonatomic, readonly) CGSize preferredContentSize API_AVAILABLE(ios(8.0));
/// Called when a child's preferred content size changes.
- (void)preferredContentSizeDidChangeForChildContentContainer:(id <UIContentContainer>)container API_AVAILABLE(ios(8.0));
/// Called when a child's view's fitting size changes.
- (void)systemLayoutFittingSizeDidChangeForChildContentContainer:(id <UIContentContainer>)container API_AVAILABLE(ios(8.0));
/// The size to give a child in a parent of a size.
- (CGSize)sizeForChildContentContainer:(id <UIContentContainer>)container withParentContainerSize:(CGSize)parentSize API_AVAILABLE(ios(8.0));
/// Called before the container's size changes.
- (void)viewWillTransitionToSize:(CGSize)size withTransitionCoordinator:(id <UIViewControllerTransitionCoordinator>)coordinator API_AVAILABLE(ios(8.0));
/// Called before the container's traits change.
- (void)willTransitionToTraitCollection:(UITraitCollection *)newCollection withTransitionCoordinator:(id <UIViewControllerTransitionCoordinator>)coordinator API_AVAILABLE(ios(8.0));
@end

/// An object told how a presentation adapts to the environment and when it is dismissed by the user.
NS_SWIFT_UI_ACTOR
API_UNAVAILABLE(watchos)
@protocol UIAdaptivePresentationControllerDelegate <NSObject>
@optional
/// The style to adapt the presentation to in a compact environment.
- (UIModalPresentationStyle)adaptivePresentationStyleForPresentationController:(UIPresentationController *)controller;
/// The style to adapt the presentation to in an environment.
- (UIModalPresentationStyle)adaptivePresentationStyleForPresentationController:(UIPresentationController *)controller traitCollection:(UITraitCollection *)traitCollection API_AVAILABLE(ios(8.3));
/// Called before the presentation adapts, with the controller of the adapted presentation.
- (void)presentationController:(UIPresentationController *)presentationController prepareAdaptivePresentationController:(UIPresentationController *)adaptivePresentationController API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos);
/// A controller to show in place of the presented one in an adapted style.
- (nullable UIViewController *)presentationController:(UIPresentationController *)controller viewControllerForAdaptivePresentationStyle:(UIModalPresentationStyle)style;
/// Called before the presentation changes to an adapted style.
- (void)presentationController:(UIPresentationController *)presentationController willPresentWithAdaptiveStyle:(UIModalPresentationStyle)style transitionCoordinator:(nullable id <UIViewControllerTransitionCoordinator>)transitionCoordinator API_AVAILABLE(ios(8.3));
/// Whether the user may dismiss the presentation.
- (BOOL)presentationControllerShouldDismiss:(UIPresentationController *)presentationController API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// Called before a dismissal the user started.
- (void)presentationControllerWillDismiss:(UIPresentationController *)presentationController API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// Called after a dismissal the user started.
- (void)presentationControllerDidDismiss:(UIPresentationController *)presentationController API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// Called when the user tried to dismiss a presentation that may not be dismissed.
- (void)presentationControllerDidAttemptToDismiss:(UIPresentationController *)presentationController API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
@end

/// The object that manages how a presented controller's view is shown: the container it is put in, its frame,
/// and the views around it. A subclass customizes a presentation.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(watchos)
@interface UIPresentationController : NSObject
/// The controller that presents.
@property (nonatomic, strong, readonly) UIViewController *presentingViewController;
/// The controller that is presented.
@property (nonatomic, strong, readonly) UIViewController *presentedViewController;
/// The presentation's style.
@property (nonatomic, readonly) UIModalPresentationStyle presentationStyle;
/// The view the presentation happens in, while it is on screen.
@property (nullable, nonatomic, readonly, strong) UIView *containerView;
/// The object told about adaptation and dismissal by the user.
@property (nullable, nonatomic, weak) id <UIAdaptivePresentationControllerDelegate> delegate;
/// A presentation controller for a controller and the one that presents it.
- (instancetype)initWithPresentedViewController:(UIViewController *)presentedViewController presentingViewController:(nullable UIViewController *)presentingViewController NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;
/// The style the presentation adapts to in a compact environment; none by default.
@property (nonatomic, readonly) UIModalPresentationStyle adaptivePresentationStyle;
/// The style the presentation adapts to in an environment.
- (UIModalPresentationStyle)adaptivePresentationStyleForTraitCollection:(UITraitCollection *)traitCollection API_AVAILABLE(ios(8.3));
/// Called before the container view lays out its subviews.
- (void)containerViewWillLayoutSubviews;
/// Called after the container view laid out its subviews.
- (void)containerViewDidLayoutSubviews;
/// The view that is animated in: the presented controller's view by default.
@property (nonatomic, readonly, nullable) UIView *presentedView;
/// Where the presented view goes in the container: the whole container by default.
@property (nonatomic, readonly) CGRect frameOfPresentedViewInContainerView;
/// Whether the presentation covers the whole screen; YES by default.
@property (nonatomic, readonly) BOOL shouldPresentInFullscreen;
/// Whether the presenter's view is taken away once the presentation ends; NO by default.
@property (nonatomic, readonly) BOOL shouldRemovePresentersView;
/// Called before the presentation's animations start.
- (void)presentationTransitionWillBegin;
/// Called after the presentation's animations ended, with whether it completed.
- (void)presentationTransitionDidEnd:(BOOL)completed;
/// Called before the dismissal's animations start.
- (void)dismissalTransitionWillBegin;
/// Called after the dismissal's animations ended, with whether it completed.
- (void)dismissalTransitionDidEnd:(BOOL)completed;
/// Traits the presented controller sees in place of the presenter's.
@property (nullable, nonatomic, copy) UITraitCollection *overrideTraitCollection API_DEPRECATED("Use the traitOverrides property instead", ios(8.0, 17.0), visionos(1.0, 1.0)) API_UNAVAILABLE(watchos);
@end

/// A controller's presentation, safe area, size and constraint members.
@interface UIViewController (UIKitPresentationAndLayout)
/// The animation the system presents the controller with.
@property (nonatomic, assign) UIModalTransitionStyle modalTransitionStyle API_AVAILABLE(ios(3.0));
/// Whether a presentation in the current context, from this controller or below it, covers this controller's view.
@property (nonatomic, assign) BOOL definesPresentationContext API_AVAILABLE(ios(5.0));
/// Whether this context's controller picks the transition style of presentations in it.
@property (nonatomic, assign) BOOL providesPresentationContextTransitionStyle API_AVAILABLE(ios(5.0));
/// Whether the controller keeps the user from dismissing it.
@property (nonatomic, getter=isModalInPresentation) BOOL modalInPresentation API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The object that supplies the controller's custom presentation objects.
@property (nullable, nonatomic, weak) id <UIViewControllerTransitioningDelegate> transitioningDelegate API_AVAILABLE(ios(7.0));
/// The presentation controller that presents, or will present, the controller.
@property (nullable, nonatomic, readonly) UIPresentationController *presentationController API_AVAILABLE(ios(8.0));
/// The presentation controller of the controller's presentation while it is presented.
@property (nullable, nonatomic, readonly) UIPresentationController *activePresentationController API_AVAILABLE(ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
/// The size the controller's content prefers, for containers that lay it out; zero by default.
@property (nonatomic) CGSize preferredContentSize API_AVAILABLE(ios(7.0));
/// Insets added to the safe area the controller's view gets from its surroundings.
@property (nonatomic) UIEdgeInsets additionalSafeAreaInsets API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
/// The smallest margins the system gives the controller's root view; zero here.
@property (nonatomic, readonly) NSDirectionalEdgeInsets systemMinimumLayoutMargins API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
/// Whether the root view's margins are kept at least the system minimum; YES by default.
@property (nonatomic) BOOL viewRespectsSystemMinimumLayoutMargins API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
/// Called when the root view's layout margins change.
- (void)viewLayoutMarginsDidChange NS_REQUIRES_SUPER API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
/// Called when the root view's safe area insets change.
- (void)viewSafeAreaInsetsDidChange NS_REQUIRES_SUPER API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
/// An override point for updating the controller's constraints; calls the view's `updateConstraints`.
- (void)updateViewConstraints API_AVAILABLE(ios(6.0));
/// Starts an appearance or disappearance of a child, calling `viewWillAppear:` or `viewWillDisappear:`.
- (void)beginAppearanceTransition:(BOOL)isAppearing animated:(BOOL)animated API_AVAILABLE(ios(5.0), macCatalyst(13.1));
/// Ends the appearance transition last begun, calling `viewDidAppear:` or `viewDidDisappear:`.
- (void)endAppearanceTransition API_AVAILABLE(ios(5.0), macCatalyst(13.1));
/// Whether appearance callbacks reach the children by themselves; YES by default.
@property (nonatomic, readonly) BOOL shouldAutomaticallyForwardAppearanceMethods API_AVAILABLE(ios(6.0));
@end

/// A controller's answers to its children's size changes, written in Objective-C.
@interface UIViewController (UIKitContentContainer)
/// Called when a child's preferred content size changes; does nothing by default.
- (void)preferredContentSizeDidChangeForChildContentContainer:(id <UIContentContainer>)container;
/// Called when a child's view's fitting size changes; does nothing by default.
- (void)systemLayoutFittingSizeDidChangeForChildContentContainer:(id <UIContentContainer>)container;
/// The size to give a child in a parent of a size: the parent's size by default.
- (CGSize)sizeForChildContentContainer:(id <UIContentContainer>)container withParentContainerSize:(CGSize)parentSize;
@end

/// Showing a controller where its context wants it, written in Swift.
@interface UIViewController (UIKitShowing)
/// The controller, from this one up through parents and presenters, that handles an action: the first whose
/// class overrides the method the action names.
- (nullable UIViewController *)targetViewControllerForAction:(SEL)action sender:(nullable id)sender API_AVAILABLE(ios(8.0));
/// Shows a controller through the target for this action, or presents it when the target is this controller or none.
- (void)showViewController:(UIViewController *)vc sender:(nullable id)sender API_AVAILABLE(ios(8.0));
/// Shows a controller as detail through the target for this action, or presents it when there is none.
- (void)showDetailViewController:(UIViewController *)vc sender:(nullable id)sender API_AVAILABLE(ios(8.0));
@end

NS_ASSUME_NONNULL_END

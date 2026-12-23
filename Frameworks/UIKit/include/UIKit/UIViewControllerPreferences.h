#import <Foundation/Foundation.h>
#import <UIKit/UIViewController.h>
#import <UIKit/UIApplication.h>
#import <UIKit/UIGeometry.h>
#import <UIKit/UIViewAnimation.h>
#import <UIKit/UIStoryboardSegue.h>
#import <UIKit/UIBarButtonItem.h>

@class UIScrollView, UIPopoverPresentationController, UISheetPresentationController, UIViewControllerTransition;
@protocol UILayoutSupport, UIViewControllerTransitionCoordinator, UIViewControllerRestoration;

NS_ASSUME_NONNULL_BEGIN

/// Whether the system shows a vertical bar, such as a scroll indicator rail, for a controller.
typedef NS_ENUM(NSInteger, UIVerticalBarBehavior) {
    /// The system decides.
    UIVerticalBarBehaviorAutomatic,
    /// No vertical bar.
    UIVerticalBarBehaviorDisabled,
} API_AVAILABLE(ios(27.1), tvos(27.1), visionos(27.1)) API_UNAVAILABLE(watchos);

/// The orientations a controller supports and the old rotation callbacks. The interface never rotates here, so
/// the callbacks are never sent; a controller answers what it supports.
@interface UIViewController (UIViewControllerRotation)
/// Asks the system to rotate to the device's orientation if it can; does nothing here.
+ (void)attemptRotationToDeviceOrientation API_DEPRECATED("Please use instance method `setNeedsUpdateOfSupportedInterfaceOrientations`.", ios(5.0, 16.0), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(watchos);
/// Whether the controller lets the interface rotate; YES by default.
@property (nonatomic, readonly) BOOL shouldAutorotate API_DEPRECATED("Update supported interface orientations and call setNeedsUpdateOfSupportedInterfaceOrientations to indicate a change.", ios(6.0, 16.0), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(watchos);
/// The orientations the controller supports; every one by default, as on an iPad.
@property (nonatomic, readonly) UIInterfaceOrientationMask supportedInterfaceOrientations API_AVAILABLE(ios(6.0)) API_UNAVAILABLE(tvos);
/// The orientation the controller is best presented in; portrait by default.
@property (nonatomic, readonly) UIInterfaceOrientation preferredInterfaceOrientationForPresentation API_AVAILABLE(ios(6.0)) API_UNAVAILABLE(tvos);
/// Tells the system the supported orientations changed; nothing rotates here.
- (void)setNeedsUpdateOfSupportedInterfaceOrientations API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos);
/// A header view slid out during rotation; nil by default.
- (nullable UIView *)rotatingHeaderView API_DEPRECATED("Header views are animated along with the rest of the view hierarchy", ios(2.0, 8.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(visionos, watchos);
/// A footer view slid out during rotation; nil by default.
- (nullable UIView *)rotatingFooterView API_DEPRECATED("Footer views are animated along with the rest of the view hierarchy", ios(2.0, 8.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(watchos);
/// The orientation of the interface: always portrait here.
@property (nonatomic, readonly) UIInterfaceOrientation interfaceOrientation API_DEPRECATED("", ios(2.0, 8.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(visionos, watchos);
/// Called before the interface rotates; does nothing by default.
- (void)willRotateToInterfaceOrientation:(UIInterfaceOrientation)toInterfaceOrientation duration:(NSTimeInterval)duration API_DEPRECATED("Implement viewWillTransitionToSize:withTransitionCoordinator: instead", ios(2.0, 8.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(visionos, watchos);
/// Called after the interface rotated; does nothing by default.
- (void)didRotateFromInterfaceOrientation:(UIInterfaceOrientation)fromInterfaceOrientation API_DEPRECATED("", ios(2.0, 8.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(visionos, watchos);
/// Called inside the rotation's animation; does nothing by default.
- (void)willAnimateRotationToInterfaceOrientation:(UIInterfaceOrientation)toInterfaceOrientation duration:(NSTimeInterval)duration API_DEPRECATED("Implement viewWillTransitionToSize:withTransitionCoordinator: instead", ios(3.0, 8.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(visionos, watchos);
@end

/// Whether children get rotation and appearance callbacks by themselves.
@interface UIViewController (UIContainerViewControllerCallbacks)
/// Whether rotation callbacks reach the children by themselves; YES by default.
- (BOOL)shouldAutomaticallyForwardRotationMethods API_DEPRECATED("Manually forward viewWillTransitionToSize:withTransitionCoordinator: if necessary", ios(6.0, 8.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(visionos, watchos);
@end

/// What the controller prefers of the status bar, home indicator, screen edges, pointer and orientation lock, and
/// which child decides instead. There is no status bar or home indicator here, so the preferences are only kept
/// for whoever asks.
@interface UIViewController (UIKitSystemPreferences)
/// The status bar's style the controller prefers; the default style.
@property (nonatomic, readonly) UIStatusBarStyle preferredStatusBarStyle API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(tvos);
/// Whether the controller prefers the status bar hidden; NO by default.
@property (nonatomic, readonly) BOOL prefersStatusBarHidden API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(tvos);
/// How status bar changes are animated; a fade by default.
@property (nonatomic, readonly) UIStatusBarAnimation preferredStatusBarUpdateAnimation API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(tvos);
/// Tells the system the status bar preferences changed.
- (void)setNeedsStatusBarAppearanceUpdate API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(tvos, visionos);
/// Whether a controller presented not full screen takes over the status bar's appearance; NO by default.
@property (nonatomic, assign) BOOL modalPresentationCapturesStatusBarAppearance API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(tvos);
/// The child whose status bar style is used; nil, for this controller, by default.
@property (nonatomic, readonly, nullable) UIViewController *childViewControllerForStatusBarStyle NS_SWIFT_NAME(childForStatusBarStyle) API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(tvos);
/// The child whose status bar visibility is used; nil by default.
@property (nonatomic, readonly, nullable) UIViewController *childViewControllerForStatusBarHidden NS_SWIFT_NAME(childForStatusBarHidden) API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(tvos);
/// The child whose screen edge preference is used; nil by default.
@property (nonatomic, readonly, nullable) UIViewController *childViewControllerForScreenEdgesDeferringSystemGestures NS_SWIFT_NAME(childForScreenEdgesDeferringSystemGestures) API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(watchos);
/// The edges where the controller's gestures come before the system's; none by default.
@property (nonatomic, readonly) UIRectEdge preferredScreenEdgesDeferringSystemGestures API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(watchos);
/// Tells the system the screen edge preference changed.
- (void)setNeedsUpdateOfScreenEdgesDeferringSystemGestures API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(watchos);
/// The child whose home indicator preference is used; nil by default.
@property (nonatomic, readonly, nullable) UIViewController *childViewControllerForHomeIndicatorAutoHidden NS_SWIFT_NAME(childForHomeIndicatorAutoHidden) API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(watchos);
/// Whether the controller prefers the home indicator hidden; NO by default.
@property (nonatomic, readonly) BOOL prefersHomeIndicatorAutoHidden API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(watchos);
/// Tells the system the home indicator preference changed.
- (void)setNeedsUpdateOfHomeIndicatorAutoHidden API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(watchos);
/// The child whose pointer lock preference is used; nil by default.
@property (nonatomic, readonly, nullable) UIViewController *childViewControllerForPointerLock API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, tvos);
/// Whether the controller prefers the pointer locked; NO by default.
@property (nonatomic, readonly) BOOL prefersPointerLocked API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, tvos);
/// Tells the system the pointer lock preference changed.
- (void)setNeedsUpdateOfPrefersPointerLocked API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, tvos);
/// The child whose touch gesture preference is used; nil by default.
@property (nonatomic, readonly, nullable) UIViewController *childViewControllerForDirectTouchSystemGesturesDisabled API_AVAILABLE(macCatalyst(27.0));
/// Whether the controller prefers the system's direct touch gestures off; NO by default.
@property (nonatomic, readonly) BOOL prefersDirectTouchSystemGesturesDisabled API_AVAILABLE(macCatalyst(27.0));
/// Tells the system the direct touch gesture preference changed.
- (void)setNeedsUpdateOfDirectTouchSystemGesturesDisabled API_AVAILABLE(macCatalyst(27.0));
/// The child whose orientation lock preference is used; nil by default.
@property (nonatomic, readonly, nullable) UIViewController *childViewControllerForInterfaceOrientationLock API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(visionos) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_NAME(childForInterfaceOrientationLock);
/// Whether the controller prefers the orientation locked; NO by default.
@property (nonatomic, readonly) BOOL prefersInterfaceOrientationLocked API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(visionos) API_UNAVAILABLE(watchos, tvos);
/// Tells the system the orientation lock preference changed.
- (void)setNeedsUpdateOfPrefersInterfaceOrientationLocked API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(visionos) API_UNAVAILABLE(watchos, tvos);
/// Whether the controller wants a vertical bar; automatic by default.
@property (nonatomic, readonly) UIVerticalBarBehavior preferredVerticalBarBehavior API_AVAILABLE(ios(27.1), tvos(27.1), visionos(27.1)) API_UNAVAILABLE(watchos);
/// The child whose vertical bar preference is used; nil by default.
@property (nonatomic, readonly, nullable) UIViewController *childViewControllerForPreferredVerticalBarBehavior NS_SWIFT_NAME(childForPreferredVerticalBarBehavior) API_AVAILABLE(ios(27.1), tvos(27.1), visionos(27.1)) API_UNAVAILABLE(watchos);
/// Tells the system the vertical bar preference changed.
- (void)setNeedsUpdateOfVerticalBarConfiguration API_AVAILABLE(ios(27.1), tvos(27.1), visionos(27.1)) API_UNAVAILABLE(watchos);
@end

/// The controller's editing state and its Edit button.
@interface UIViewController (UIViewControllerEditing)
/// Whether the controller is editing; NO by default.
@property (nonatomic, getter=isEditing) BOOL editing;
/// Starts or ends editing, and turns the Edit button into Done or back.
- (void)setEditing:(BOOL)editing animated:(BOOL)animated;
/// A button that toggles editing, showing Edit or Done; the same button each time.
@property (nonatomic, readonly) UIBarButtonItem *editButtonItem;
@end

/// Presentation members of a controller that the other headers leave out.
@interface UIViewController (UIKitPresentationMembers)
/// The popover presentation controller, for a controller whose style is a popover; nil otherwise.
@property (nullable, nonatomic, readonly) UIPopoverPresentationController *popoverPresentationController API_AVAILABLE(ios(8.0));
/// The sheet presentation controller, for a controller presented as a sheet; nil otherwise.
@property (nullable, nonatomic, readonly) UISheetPresentationController *sheetPresentationController API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(tvos, watchos);
/// The coordinator of the transition under way; nil here, where transitions end at once.
@property (nullable, nonatomic, readonly) id <UIViewControllerTransitionCoordinator> transitionCoordinator;
/// The transition the system presents the controller with when it animates it.
@property (nonatomic, strong, nullable) UIViewControllerTransition *preferredTransition API_AVAILABLE(ios(18.0));
/// Whether the controller's popover may be dismissed by tapping outside it; NO by default.
@property (nonatomic, readwrite, getter=isModalInPopover) BOOL modalInPopover API_DEPRECATED_WITH_REPLACEMENT("modalInPresentation", ios(3.2, 13.0)) API_UNAVAILABLE(tvos);
/// Whether the keyboard stays up when the controller's first responder resigns: YES for a form sheet.
@property (nonatomic, readonly) BOOL disablesAutomaticKeyboardDismissal API_AVAILABLE(ios(4.3));
/// Whether the controller handles actions while it presents another; YES by default.
@property (nonatomic, readonly) BOOL performsActionsWhilePresentingModally API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos);
/// Called between `viewWillAppear:` and `viewDidAppear:`, once the view is in the window; does nothing by default.
- (void)viewIsAppearing:(BOOL)animated API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos);
/// Replaces a child's view with another child's, running the animations and then the completion.
- (void)transitionFromViewController:(UIViewController *)fromViewController toViewController:(UIViewController *)toViewController duration:(NSTimeInterval)duration options:(UIViewAnimationOptions)options animations:(void (^ __nullable)(void))animations completion:(void (^ __nullable)(BOOL finished))completion API_AVAILABLE(ios(5.0));
@end

/// The old layout members, and the scroll view bars follow.
@interface UIViewController (UIKitExtendedLayout)
/// The edges the view extends under bars on; all of them by default.
@property (nonatomic, assign) UIRectEdge edgesForExtendedLayout API_AVAILABLE(ios(7.0));
/// Whether the view extends under opaque bars too; NO by default.
@property (nonatomic, assign) BOOL extendedLayoutIncludesOpaqueBars API_AVAILABLE(ios(7.0));
/// Whether scroll views' insets follow the bars; YES by default.
@property (nonatomic, assign) BOOL automaticallyAdjustsScrollViewInsets API_DEPRECATED("Use UIScrollView's contentInsetAdjustmentBehavior instead", ios(7.0, 11.0), tvos(7.0, 11.0)) API_UNAVAILABLE(visionos, watchos);
/// The scroll view bars at an edge follow; nil, set by hand, by default.
- (nullable UIScrollView *)contentScrollViewForEdge:(NSDirectionalRectEdge)edge API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos);
/// Sets the scroll view bars at edges follow.
- (void)setContentScrollView:(nullable UIScrollView *)scrollView forEdge:(NSDirectionalRectEdge)edge API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos);
/// The guide at the bottom of the top bars; nil until the view is loaded.
@property (nonatomic, readonly, strong) id <UILayoutSupport> topLayoutGuide API_DEPRECATED("Use view.safeAreaLayoutGuide.topAnchor instead of topLayoutGuide.bottomAnchor", ios(7.0, 11.0), tvos(7.0, 11.0)) API_UNAVAILABLE(visionos, watchos);
/// The guide at the top of the bottom bars; nil until the view is loaded.
@property (nonatomic, readonly, strong) id <UILayoutSupport> bottomLayoutGuide API_DEPRECATED("Use view.safeAreaLayoutGuide.bottomAnchor instead of bottomLayoutGuide.topAnchor", ios(7.0, 11.0)) API_UNAVAILABLE(visionos, watchos);
@end

/// Unwind segues: finding the controller an unwind ends at, and the containers on the way.
@interface UIViewController (UIKitUnwindSegues)
/// Whether this controller is where an unwind ends: whether it answers the action, and is not the source.
- (BOOL)canPerformUnwindSegueAction:(SEL)action fromViewController:(UIViewController *)fromViewController sender:(nullable id)sender API_AVAILABLE(ios(13.0), tvos(13.0));
/// The old form of `canPerformUnwindSegueAction:fromViewController:sender:`.
- (BOOL)canPerformUnwindSegueAction:(SEL)action fromViewController:(UIViewController *)fromViewController withSender:(id)sender API_DEPRECATED_WITH_REPLACEMENT("canPerformUnwindSegueAction:fromViewController:sender:", ios(6.0, 13.0), tvos(9.0, 13.0));
/// The children to search for an unwind's end, in order: every child but the one the unwind starts in.
- (NSArray<UIViewController *> *)allowedChildViewControllersForUnwindingFromSource:(UIStoryboardUnwindSegueSource *)source NS_SWIFT_NAME(allowedChildrenForUnwinding(from:)) API_AVAILABLE(ios(9.0));
/// The child the unwind starts in, if any.
- (nullable UIViewController *)childViewControllerContainingSegueSource:(UIStoryboardUnwindSegueSource *)source NS_SWIFT_NAME(childContaining(_:)) API_AVAILABLE(ios(9.0));
/// The old search for an unwind's end: this controller, if it can perform the action.
- (nullable UIViewController *)viewControllerForUnwindSegueAction:(SEL)action fromViewController:(UIViewController *)fromViewController withSender:(nullable id)sender API_DEPRECATED("", ios(6.0, 9.0)) API_UNAVAILABLE(visionos, watchos);
/// Called on each container on an unwind's way, to bring the next controller forward; does nothing by default.
- (void)unwindForSegue:(UIStoryboardSegue *)unwindSegue towardsViewController:(UIViewController *)subsequentVC NS_SWIFT_NAME(unwind(for:towards:)) API_AVAILABLE(ios(9.0));
/// The old unwind segue: one from a controller to this one.
- (nullable UIStoryboardSegue *)segueForUnwindingToViewController:(UIViewController *)toViewController fromViewController:(UIViewController *)fromViewController identifier:(nullable NSString *)identifier API_DEPRECATED("", ios(6.0, 9.0)) API_UNAVAILABLE(visionos, watchos);
@end

/// Archiving a controller, its saved state, and its view's lifetime.
@interface UIViewController (UIKitArchivingAndState)
/// The identifier the controller's state is saved under.
@property (nullable, nonatomic, copy) NSString *restorationIdentifier API_AVAILABLE(ios(6.0));
/// The class that makes the controller again when its state is restored.
@property (nullable, nonatomic, readwrite, assign) Class<UIViewControllerRestoration> restorationClass API_AVAILABLE(ios(6.0));
/// Saves the controller's state; saves nothing by default.
- (void)encodeRestorableStateWithCoder:(NSCoder *)coder API_AVAILABLE(ios(6.0));
/// Reads back the controller's state; reads nothing by default.
- (void)decodeRestorableStateWithCoder:(NSCoder *)coder API_AVAILABLE(ios(6.0));
/// Called when memory runs low; does nothing by default.
- (void)didReceiveMemoryWarning;
@end

/// A controller's answers to the protocols it adopts, written in Objective-C.
@interface UIViewController (UIKitProtocolAnswers)
/// Called before the controller's view changes size: tells the children.
- (void)viewWillTransitionToSize:(CGSize)size withTransitionCoordinator:(id <UIViewControllerTransitionCoordinator>)coordinator API_AVAILABLE(ios(8.0));
/// Called before the controller's traits change: tells the children.
- (void)willTransitionToTraitCollection:(UITraitCollection *)newCollection withTransitionCoordinator:(id <UIViewControllerTransitionCoordinator>)coordinator API_AVAILABLE(ios(8.0));
/// Writes the controller's title, styles and restoration identifier.
- (void)encodeWithCoder:(NSCoder *)coder;
/// Called once every object's state is restored; does nothing by default.
- (void)applicationFinishedRestoringState API_AVAILABLE(ios(7.0));
@end

/// A controller's members from before iOS 7, which Mac Catalyst does not offer, written in Objective-C.
@interface UIViewController (UIKitLegacyMembers)
/// Whether the controller rotates to an orientation: only to portrait by default.
- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)toInterfaceOrientation API_DEPRECATED("", ios(2.0, 6.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(visionos, watchos);
/// Called as the first half of a two-step rotation animates; does nothing by default.
- (void)willAnimateFirstHalfOfRotationToInterfaceOrientation:(UIInterfaceOrientation)toInterfaceOrientation duration:(NSTimeInterval)duration API_DEPRECATED("", ios(2.0, 5.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(visionos, watchos);
/// Called after the first half of a two-step rotation; does nothing by default.
- (void)didAnimateFirstHalfOfRotationToInterfaceOrientation:(UIInterfaceOrientation)toInterfaceOrientation API_DEPRECATED("", ios(2.0, 5.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(visionos, watchos);
/// Called as the second half of a two-step rotation animates; does nothing by default.
- (void)willAnimateSecondHalfOfRotationFromInterfaceOrientation:(UIInterfaceOrientation)fromInterfaceOrientation duration:(NSTimeInterval)duration API_DEPRECATED("", ios(2.0, 5.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(visionos, watchos);
/// Whether appearance and rotation callbacks reach the children by themselves; YES by default.
- (BOOL)automaticallyForwardAppearanceAndRotationMethodsToChildViewControllers API_DEPRECATED("", ios(5.0, 6.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(visionos, watchos);
/// The size the controller wants in a popover; zero by default.
@property (nonatomic, readwrite) CGSize contentSizeForViewInPopover API_DEPRECATED_WITH_REPLACEMENT("preferredContentSize", ios(3.2, 7.0)) API_UNAVAILABLE(tvos);
/// The controller presented by this one, by the old name.
@property (nullable, nonatomic, readonly) UIViewController *modalViewController API_DEPRECATED("", ios(2.0, 6.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(visionos, watchos);
/// Presents a controller, by the old name.
- (void)presentModalViewController:(UIViewController *)modalViewController animated:(BOOL)animated API_DEPRECATED("", ios(2.0, 6.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(visionos, watchos);
/// Dismisses the presented controller, by the old name.
- (void)dismissModalViewControllerAnimated:(BOOL)animated API_DEPRECATED("", ios(2.0, 6.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(visionos, watchos);
/// Whether the view runs under bars by itself; NO.
@property (nonatomic, assign) BOOL wantsFullScreenLayout API_DEPRECATED("", ios(3.0, 7.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(visionos, watchos);
/// Called before the view was let go after a memory warning; never sent now.
- (void)viewWillUnload API_DEPRECATED("", ios(5.0, 6.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(visionos, watchos);
/// Called after the view was let go after a memory warning; never sent now.
- (void)viewDidUnload API_DEPRECATED("", ios(3.0, 6.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(visionos, watchos);
@end

@class UIKeyCommand, UIFocusUpdateContext, UIFocusAnimationCoordinator, UISearchDisplayController, UISceneAccessory, UISceneAccessoryRegistration;
@class UIContentUnavailableConfigurationState, NSExtensionContext;
@protocol UIFocusEnvironment, UIFocusItemContainer, UIPreviewActionItem, UIViewControllerPreviewing, UIViewControllerPreviewingDelegate, UIContentConfiguration;

/// A controller's focus, key commands, previews, content-unavailable view and property updates.
@interface UIViewController (UIKitControllerServices)
/// The view first, once it is loaded; nothing before.
@property (nonatomic, copy, readonly) NSArray<id<UIFocusEnvironment>> *preferredFocusEnvironments;
/// The view's superview, once the view is loaded.
@property (nonatomic, weak, readonly, nullable) id<UIFocusEnvironment> parentFocusEnvironment;
/// The view's container of focus items, once the view is loaded.
@property (nonatomic, readonly, nullable) id<UIFocusItemContainer> focusItemContainer;
/// The group focus moves within; none until set.
@property (nonatomic, readwrite, nullable, copy) NSString *focusGroupIdentifier API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(tvos, watchos);
/// Whether focus goes back where it was after a transition; no until set.
@property (nonatomic) BOOL restoresFocusAfterTransition API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos);
/// Asks for focus to be looked at again; with no focus engine here nothing moves.
- (void)setNeedsFocusUpdate;
/// Looks at focus now; with no focus engine here nothing moves.
- (void)updateFocusIfNeeded;
/// Whether focus may move as the context describes; yes by default.
- (BOOL)shouldUpdateFocusInContext:(UIFocusUpdateContext *)context;
/// Called after focus moved; does nothing by default.
- (void)didUpdateFocusInContext:(UIFocusUpdateContext *)context withAnimationCoordinator:(UIFocusAnimationCoordinator *)coordinator;

/// Adds a key command to those the controller offers; the same command may be added more than once.
- (void)addKeyCommand:(UIKeyCommand *)keyCommand API_AVAILABLE(ios(9.0));
/// Takes away one copy of a key command.
- (void)removeKeyCommand:(UIKeyCommand *)keyCommand API_AVAILABLE(ios(9.0));

/// The name under which the controller's interactions are measured; none until set.
@property (nonatomic, copy, nullable) NSString *interactionActivityTrackingBaseName API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos);
/// The extension's context when the controller belongs to an app extension; none here.
@property (nullable, nonatomic, readonly, strong) NSExtensionContext *extensionContext API_AVAILABLE(ios(8.0));
/// The old search display controller; there is never one, as it cannot be made.
@property (nullable, nonatomic, readonly, strong) UISearchDisplayController *searchDisplayController API_DEPRECATED("", ios(3.0, 8.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(visionos, watchos);

/// Registers for 3D Touch previews; gives a context that never previews, as there is no pressure here.
- (id<UIViewControllerPreviewing>)registerForPreviewingWithDelegate:(id<UIViewControllerPreviewingDelegate>)delegate sourceView:(UIView *)sourceView API_DEPRECATED("UIViewControllerPreviewing is deprecated. Please use UIContextMenuInteraction.", ios(9.0, 13.0)) API_UNAVAILABLE(visionos, watchos);
/// Ends a previewing registration.
- (void)unregisterForPreviewingWithContext:(id<UIViewControllerPreviewing>)previewing API_DEPRECATED("UIViewControllerPreviewing is deprecated. Please use UIContextMenuInteraction.", ios(9.0, 13.0)) API_UNAVAILABLE(visionos, watchos);
/// The actions under a preview; none by default.
@property (nonatomic, readonly) NSArray<id<UIPreviewActionItem>> *previewActionItems API_DEPRECATED("UIViewControllerPreviewing is deprecated. Please use UIContextMenuInteraction.", ios(9.0, 13.0)) API_UNAVAILABLE(visionos, watchos);

/// The configuration shown when there is no content; none until set.
@property (nonatomic, copy, nullable) id<UIContentConfiguration> contentUnavailableConfiguration API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
/// The state the configuration is updated for: the controller's traits.
@property (nonatomic, readonly) UIContentUnavailableConfigurationState *contentUnavailableConfigurationState API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
/// Asks for the configuration to be updated; the update runs at once.
- (void)setNeedsUpdateContentUnavailableConfiguration API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
/// Updates the configuration for a state; does nothing by default.
- (void)updateContentUnavailableConfigurationUsingState:(UIContentUnavailableConfigurationState *)state API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);

/// Asks for the controller's properties to be updated at the next chance.
- (void)setNeedsUpdateProperties API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
/// Updates the controller's properties; does nothing by default.
- (void)updateProperties NS_REQUIRES_SUPER API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
/// Updates the properties if they were asked for, or have never been updated.
- (void)updatePropertiesIfNeeded API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);

/// The child whose Touch Bar is shown; none by default.
@property (nonatomic, readonly, nullable) UIViewController *childViewControllerForTouchBar API_AVAILABLE(macCatalyst(13.0));
/// Asks for the Touch Bar to be looked at again; there is no Touch Bar here.
- (void)setNeedsTouchBarUpdate API_AVAILABLE(macCatalyst(13.0));

/// Registers content for a scene accessory; the registration is never available here.
- (UISceneAccessoryRegistration *)registerSceneAccessory:(UISceneAccessory *)accessory API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(macCatalyst, tvos, visionos, watchos) NS_SWIFT_NAME(registerSceneAccessory(_:));
/// Ends a scene accessory registration.
- (void)unregisterSceneAccessory:(UISceneAccessoryRegistration *)registration API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(macCatalyst, tvos, visionos, watchos) NS_SWIFT_NAME(unregisterSceneAccessory(_:));
@end

NS_ASSUME_NONNULL_END

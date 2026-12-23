#import <UIKit/UIViewController.h>
#import <UIKit/UIOrientation.h>
#import <UIKit/UIPresentationController.h>
#import <UIKit/UINavigationBar.h>
#import <UIKit/UIToolbar.h>
#import <UIKit/UIBarButtonItem.h>

@class UIGestureRecognizer, UIPanGestureRecognizer, UITapGestureRecognizer;

@class UINavigationController;

/// Which way a navigation controller's stack is changing when it asks for a transition's animator.
typedef NS_ENUM(NSInteger, UINavigationControllerOperation) {
    /// No change.
    UINavigationControllerOperationNone,
    /// A controller is pushed onto the stack.
    UINavigationControllerOperationPush,
    /// A controller is popped off the stack.
    UINavigationControllerOperationPop,
} NS_SWIFT_NAME(UINavigationController.Operation) API_UNAVAILABLE(watchos);
@protocol UIViewControllerAnimatedTransitioning, UIViewControllerInteractiveTransitioning;

NS_ASSUME_NONNULL_BEGIN

/// Lets another object watch a navigation controller change what it shows.
/// Every method is optional.
API_AVAILABLE(ios(2.0), macCatalyst(13.1))
@protocol UINavigationControllerDelegate <NSObject>
@optional
/// Called just before a controller's view is shown, as the stack changes.
- (void)navigationController:(UINavigationController *)navigationController willShowViewController:(UIViewController *)viewController animated:(BOOL)animated API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Called once the controller's view is shown.
- (void)navigationController:(UINavigationController *)navigationController didShowViewController:(UIViewController *)viewController animated:(BOOL)animated API_AVAILABLE(ios(2.0), macCatalyst(13.1));
@optional
/// The orientation to present the controller in; never asked here.
- (UIInterfaceOrientation)navigationControllerPreferredInterfaceOrientationForPresentation:(UINavigationController *)navigationController API_AVAILABLE(ios(7.0), macCatalyst(13.1));
/// The orientations the controller supports; never asked here.
- (UIInterfaceOrientationMask)navigationControllerSupportedInterfaceOrientations:(UINavigationController *)navigationController API_AVAILABLE(ios(7.0), macCatalyst(13.1));
/// An object that animates a push or pop; never asked here, since nothing
/// animates.
- (nullable id<UIViewControllerAnimatedTransitioning>)navigationController:(UINavigationController *)navigationController animationControllerForOperation:(UINavigationControllerOperation)operation fromViewController:(UIViewController *)fromVC toViewController:(UIViewController *)toVC API_AVAILABLE(ios(7.0), macCatalyst(13.1));
/// An object that drives such an animation interactively; never asked here.
- (nullable id<UIViewControllerInteractiveTransitioning>)navigationController:(UINavigationController *)navigationController interactionControllerForAnimationController:(id<UIViewControllerAnimatedTransitioning>)animationController API_AVAILABLE(ios(7.0), macCatalyst(13.1));
@end

/// Keeps a stack of controllers as its children and shows the top one's view
/// over its own. Only the state is here: no bar is drawn and nothing animates.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(2.0), macCatalyst(13.1))
@interface UINavigationController : UIViewController

/// Makes a controller with an empty stack whose bars are of the classes
/// given, the system's where nil.
- (instancetype)initWithNavigationBarClass:(nullable Class)navigationBarClass toolbarClass:(nullable Class)toolbarClass NS_DESIGNATED_INITIALIZER API_AVAILABLE(ios(5.0));
/// Makes a controller whose stack is the given controller alone.
- (instancetype)initWithRootViewController:(UIViewController *)rootViewController NS_DESIGNATED_INITIALIZER API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Makes a controller with an empty stack; the nib is not read.
- (instancetype)initWithNibName:(nullable NSString *)nibNameOrNil bundle:(nullable NSBundle *)nibBundleOrNil NS_DESIGNATED_INITIALIZER API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Makes a controller with an empty stack.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Reading a controller from an archive is not written yet; it stops the
/// program.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER API_AVAILABLE(ios(2.0), macCatalyst(13.1));

/// The object told as the stack changes; not retained.
@property (nullable, nonatomic, weak) id<UINavigationControllerDelegate> delegate API_AVAILABLE(ios(2.0), macCatalyst(13.1));

/// The stack, root first. Setting it replaces the stack: controllers that
/// are gone leave, new ones join as children, the last is shown.
@property (nonatomic, copy) NSArray<__kindof UIViewController *> *viewControllers API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Replaces the stack in the same way; a controller listed twice counts
/// once, and nothing animates.
- (void)setViewControllers:(NSArray<UIViewController *> *)viewControllers animated:(BOOL)animated API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// The last controller of the stack.
@property (nullable, nonatomic, readonly, strong) UIViewController *topViewController API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// The controller that is on screen: the one presented from the top
/// controller if there is one, else the top controller.
@property (nullable, nonatomic, readonly, strong) UIViewController *visibleViewController API_AVAILABLE(ios(2.0), macCatalyst(13.1));

/// Puts a controller on top of the stack. A controller already in the stack
/// is a programming error and raises an exception.
- (void)pushViewController:(UIViewController *)viewController animated:(BOOL)animated API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Takes the top controller off and returns it; the root is never popped,
/// and then the answer is nil.
- (nullable UIViewController *)popViewControllerAnimated:(BOOL)animated API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Takes off everything above a controller of the stack and returns what
/// was taken off; nil if the controller is not in the stack or already on
/// top.
- (nullable NSArray<__kindof UIViewController *> *)popToViewController:(UIViewController *)viewController animated:(BOOL)animated NS_SWIFT_NAME(popToViewController(_:animated:)) API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Takes off everything above the root and returns it; nil if the root is
/// already on top.
- (nullable NSArray<__kindof UIViewController *> *)popToRootViewControllerAnimated:(BOOL)animated NS_SWIFT_NAME(popToRootViewController(animated:)) API_AVAILABLE(ios(2.0), macCatalyst(13.1));

/// Whether the navigation bar is hidden; shown at first.
@property (nonatomic, getter=isNavigationBarHidden) BOOL navigationBarHidden API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Sets whether the navigation bar is hidden.
- (void)setNavigationBarHidden:(BOOL)hidden animated:(BOOL)animated API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Whether the toolbar is hidden; hidden at first.
@property (nonatomic, getter=isToolbarHidden) BOOL toolbarHidden API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// Sets whether the toolbar is hidden.
- (void)setToolbarHidden:(BOOL)hidden animated:(BOOL)animated API_AVAILABLE(ios(3.0), macCatalyst(13.1));

/// The bar along the top, whose items follow the stack's navigation items
/// and whose delegate is this controller.
@property (nonatomic, readonly) UINavigationBar *navigationBar API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// The bar along the bottom, showing the top controller's toolbar items.
@property (null_resettable, nonatomic, readonly) UIToolbar *toolbar API_AVAILABLE(ios(3.0)) API_UNAVAILABLE(tvos);
/// The edge pan that pops the top controller.
@property (nullable, nonatomic, readonly) UIGestureRecognizer *interactivePopGestureRecognizer API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(tvos);
/// The pan over the content that pops the top controller.
@property (nullable, nonatomic, readonly) UIGestureRecognizer *interactiveContentPopGestureRecognizer API_AVAILABLE(ios(26.0), macCatalyst(26.0), visionos(26.0)) API_UNAVAILABLE(tvos, watchos);
/// Pushes the controller.
- (void)showViewController:(UIViewController *)vc sender:(nullable id)sender API_AVAILABLE(ios(8.0));
/// Whether the bars hide when the keyboard shows.
@property (nonatomic, readwrite, assign) BOOL hidesBarsWhenKeyboardAppears API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(tvos);
/// Whether a swipe up hides the bars and a swipe down shows them.
@property (nonatomic, readwrite, assign) BOOL hidesBarsOnSwipe API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(tvos);
/// The pan behind the swipe; in the view only while the bars hide on swipe.
@property (nonatomic, readonly, strong) UIPanGestureRecognizer *barHideOnSwipeGestureRecognizer API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(tvos);
/// Whether the bars hide in a compact height.
@property (nonatomic, readwrite, assign) BOOL hidesBarsWhenVerticallyCompact API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(tvos);
/// Whether a tap toggles the bars.
@property (nonatomic, readwrite, assign) BOOL hidesBarsOnTap API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(tvos);
/// The tap behind the toggle; in the view only while the bars hide on tap.
@property (nonatomic, readonly, assign) UITapGestureRecognizer *barHideOnTapGestureRecognizer API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(tvos);

/// Code that stands in for the user finishing the interactive pop: pops the
/// top controller, unless the pop gesture is disabled or the root is on top.
/// Returns whether it popped.
- (BOOL)_compatInteractivePop;

@end

/// What a controller shows in a navigation controller's bars.
@interface UIViewController (UINavigationControllerItem)
/// The item the navigation bar shows for the controller, made on first use
/// with the controller's title, which it follows.
@property (nonatomic, readonly, strong) UINavigationItem *navigationItem;
/// Whether the bottom bars hide while the controller is pushed.
@property (nonatomic) BOOL hidesBottomBarWhenPushed API_UNAVAILABLE(tvos);
/// The nearest navigation controller among this controller and its
/// parents, itself included; nil if there is none.
@property (nullable, nonatomic, readonly, strong) UINavigationController *navigationController;
@end

/// The items a controller shows in its navigation controller's toolbar.
@interface UIViewController (UINavigationControllerContextualToolbarItems)
/// The toolbar items, nil at first.
@property (nullable, nonatomic, strong) NSArray<__kindof UIBarButtonItem *> *toolbarItems API_AVAILABLE(ios(3.0)) API_UNAVAILABLE(tvos);
/// Sets the toolbar items; nothing animates.
- (void)setToolbarItems:(nullable NSArray<UIBarButtonItem *> *)toolbarItems animated:(BOOL)animated API_AVAILABLE(ios(3.0)) API_UNAVAILABLE(tvos);
@end

NS_ASSUME_NONNULL_END

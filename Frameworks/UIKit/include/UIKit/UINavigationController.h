#import <UIKit/UIViewController.h>

@class UINavigationController;

NS_ASSUME_NONNULL_BEGIN

/// Lets another object watch a navigation controller change what it shows.
/// Every method is optional.
@protocol UINavigationControllerDelegate <NSObject>
@optional
/// Called just before a controller's view is shown, as the stack changes.
- (void)navigationController:(UINavigationController *)navigationController willShowViewController:(UIViewController *)viewController animated:(BOOL)animated;
/// Called once the controller's view is shown.
- (void)navigationController:(UINavigationController *)navigationController didShowViewController:(UIViewController *)viewController animated:(BOOL)animated;
@optional
/// The orientation to present the controller in; never asked here.
- (NSInteger)navigationControllerPreferredInterfaceOrientationForPresentation:(id)a0;
/// The orientations the controller supports; never asked here.
- (NSUInteger)navigationControllerSupportedInterfaceOrientations:(id)a0;
/// An object that animates a push or pop; never asked here, since nothing
/// animates.
- (id)navigationController:(id)a0 animationControllerForOperation:(NSInteger)a1 fromViewController:(id)a2 toViewController:(id)a3;
/// An object that drives such an animation interactively; never asked here.
- (id)navigationController:(id)a0 interactionControllerForAnimationController:(id)a1;
@end

/// Keeps a stack of controllers as its children and shows the top one's view
/// over its own. Only the state is here: no bar is drawn and nothing animates.
NS_SWIFT_UI_ACTOR
@interface UINavigationController : UIViewController

/// Makes a controller whose stack is the given controller alone.
- (instancetype)initWithRootViewController:(UIViewController *)rootViewController NS_DESIGNATED_INITIALIZER;
/// Makes a controller with an empty stack; the nib is not read.
- (instancetype)initWithNibName:(nullable NSString *)nibNameOrNil bundle:(nullable NSBundle *)nibBundleOrNil NS_DESIGNATED_INITIALIZER;
/// Makes a controller with an empty stack.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Reading a controller from an archive is not written yet; it stops the
/// program.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// The object told as the stack changes; not retained.
@property (nullable, nonatomic, weak) id<UINavigationControllerDelegate> delegate;

/// The stack, root first. Setting it replaces the stack: controllers that
/// are gone leave, new ones join as children, the last is shown.
@property (nonatomic, copy) NSArray<__kindof UIViewController *> *viewControllers;
/// Replaces the stack in the same way; a controller listed twice counts
/// once, and nothing animates.
- (void)setViewControllers:(NSArray<UIViewController *> *)viewControllers animated:(BOOL)animated;
/// The last controller of the stack.
@property (nullable, nonatomic, readonly, strong) UIViewController *topViewController;
/// The controller that is on screen: the one presented from the top
/// controller if there is one, else the top controller.
@property (nullable, nonatomic, readonly, strong) UIViewController *visibleViewController;

/// Puts a controller on top of the stack. A controller already in the stack
/// is a programming error and raises an exception.
- (void)pushViewController:(UIViewController *)viewController animated:(BOOL)animated;
/// Takes the top controller off and returns it; the root is never popped,
/// and then the answer is nil.
- (nullable UIViewController *)popViewControllerAnimated:(BOOL)animated;
/// Takes off everything above a controller of the stack and returns what
/// was taken off; nil if the controller is not in the stack or already on
/// top.
- (nullable NSArray<__kindof UIViewController *> *)popToViewController:(UIViewController *)viewController animated:(BOOL)animated NS_SWIFT_NAME(popToViewController(_:animated:));
/// Takes off everything above the root and returns it; nil if the root is
/// already on top.
- (nullable NSArray<__kindof UIViewController *> *)popToRootViewControllerAnimated:(BOOL)animated NS_SWIFT_NAME(popToRootViewController(animated:));

/// Whether the navigation bar is meant to be hidden; shown at first. No bar
/// is drawn yet, so only the value is kept.
@property (nonatomic, getter=isNavigationBarHidden) BOOL navigationBarHidden;
/// Sets whether the navigation bar is hidden; nothing animates.
- (void)setNavigationBarHidden:(BOOL)hidden animated:(BOOL)animated;
/// Whether the toolbar is meant to be hidden; hidden at first, and not
/// drawn either.
@property (nonatomic, getter=isToolbarHidden) BOOL toolbarHidden;
/// Sets whether the toolbar is hidden; nothing animates.
- (void)setToolbarHidden:(BOOL)hidden animated:(BOOL)animated;

@end

/// The navigation controller a controller is in, if any.
@interface UIViewController (UINavigationControllerItem)
/// The nearest navigation controller among this controller and its
/// parents, itself included; nil if there is none.
@property (nullable, nonatomic, readonly, strong) UINavigationController *navigationController;
@end

NS_ASSUME_NONNULL_END

#import <UIKit/UIViewController.h>

@class UINavigationController;

NS_ASSUME_NONNULL_BEGIN

/// Lets another object watch a navigation controller change what it shows.
/// Both methods are optional.
@protocol UINavigationControllerDelegate <NSObject>
@optional
/// Called just before a controller's view is shown, as the stack changes.
- (void)navigationController:(UINavigationController *)navigationController willShowViewController:(UIViewController *)viewController animated:(BOOL)animated;
/// Called once the controller's view is shown.
- (void)navigationController:(UINavigationController *)navigationController didShowViewController:(UIViewController *)viewController animated:(BOOL)animated;
@optional
- (NSInteger)navigationControllerPreferredInterfaceOrientationForPresentation:(id)a0;
- (NSUInteger)navigationControllerSupportedInterfaceOrientations:(id)a0;
- (id)navigationController:(id)a0 animationControllerForOperation:(NSInteger)a1 fromViewController:(id)a2 toViewController:(id)a3;
- (id)navigationController:(id)a0 interactionControllerForAnimationController:(id)a1;
@end

/// Keeps a stack of controllers as its children and shows the top one's view
/// over its own. Only the state is here: no bar is drawn and nothing animates.
NS_SWIFT_UI_ACTOR
@interface UINavigationController : UIViewController

/// Makes a controller whose stack is the one given.
- (instancetype)initWithRootViewController:(UIViewController *)rootViewController NS_DESIGNATED_INITIALIZER;
/// Makes a controller with an empty stack; the nib is not read.
- (instancetype)initWithNibName:(nullable NSString *)nibNameOrNil bundle:(nullable NSBundle *)nibBundleOrNil NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Reading a controller from an archive is not written yet.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

@property (nullable, nonatomic, weak) id<UINavigationControllerDelegate> delegate;

/// The stack, root first. Setting it replaces the stack: controllers that
/// are gone leave, new ones join as children, the last is shown.
@property (nonatomic, copy) NSArray<__kindof UIViewController *> *viewControllers;
- (void)setViewControllers:(NSArray<UIViewController *> *)viewControllers animated:(BOOL)animated;
/// The last controller of the stack, and the one that is on screen: the
/// controller presented from the last one if there is one, else the last.
@property (nullable, nonatomic, readonly, strong) UIViewController *topViewController;
@property (nullable, nonatomic, readonly, strong) UIViewController *visibleViewController;

/// Puts a controller on top of the stack. A controller already in the stack
/// is a programming error and raises an exception.
- (void)pushViewController:(UIViewController *)viewController animated:(BOOL)animated;
/// Takes the top controller off and returns it; the root is never popped,
/// and then the answer is nil.
- (nullable UIViewController *)popViewControllerAnimated:(BOOL)animated;
/// Takes off everything above a controller of the stack, or above the root,
/// and returns what was taken off, nil if the controller is not in the stack
/// or already on top.
- (nullable NSArray<__kindof UIViewController *> *)popToViewController:(UIViewController *)viewController animated:(BOOL)animated NS_SWIFT_NAME(popToViewController(_:animated:));
- (nullable NSArray<__kindof UIViewController *> *)popToRootViewControllerAnimated:(BOOL)animated NS_SWIFT_NAME(popToRootViewController(animated:));

/// Whether the (undrawn) bars are meant to be hidden; the bar is shown, the
/// toolbar hidden, at first.
@property (nonatomic, getter=isNavigationBarHidden) BOOL navigationBarHidden;
- (void)setNavigationBarHidden:(BOOL)hidden animated:(BOOL)animated;
@property (nonatomic, getter=isToolbarHidden) BOOL toolbarHidden;
- (void)setToolbarHidden:(BOOL)hidden animated:(BOOL)animated;

@end

/// The navigation controller a controller is in, if any.
@interface UIViewController (UINavigationControllerItem)
@property (nullable, nonatomic, readonly, strong) UINavigationController *navigationController;
@end

NS_ASSUME_NONNULL_END

#import <UIKit/UIViewController.h>

@class UITabBarController;

NS_ASSUME_NONNULL_BEGIN

/// Lets another object watch and veto a tab bar controller's selection.
/// Both methods are optional.
@protocol UITabBarControllerDelegate <NSObject>
@optional
/// Asked before a selection that came from the user; no refuses it.
- (BOOL)tabBarController:(UITabBarController *)tabBarController shouldSelectViewController:(UIViewController *)viewController;
/// Called after the selection changed.
- (void)tabBarController:(UITabBarController *)tabBarController didSelectViewController:(UIViewController *)viewController;
@optional
- (BOOL)tabBarController:(id)a0 shouldSelectTab:(id)a1;
- (NSInteger)tabBarControllerPreferredInterfaceOrientationForPresentation:(id)a0;
- (NSUInteger)tabBarController:(id)a0 tab:(id)a1 operationForAcceptingItemsFromDropSession:(id)a2;
- (NSUInteger)tabBarControllerSupportedInterfaceOrientations:(id)a0;
- (id)tabBarController:(id)a0 animationControllerForTransitionFromViewController:(id)a1 toViewController:(id)a2;
- (id)tabBarController:(id)a0 displayedViewControllersForTab:(id)a1 proposedViewControllers:(id)a2;
- (id)tabBarController:(id)a0 interactionControllerForAnimationController:(id)a1;
- (void)tabBarController:(id)a0 didEndCustomizingViewControllers:(id)a1 changed:(BOOL)a2;
- (void)tabBarController:(id)a0 didSelectTab:(id)a1 previousTab:(id)a2;
- (void)tabBarController:(id)a0 displayOrderDidChangeForGroup:(id)a1;
- (void)tabBarController:(id)a0 tab:(id)a1 acceptItemsFromDropSession:(id)a2;
- (void)tabBarController:(id)a0 visibilityDidChangeForTabs:(id)a1;
- (void)tabBarController:(id)a0 willBeginCustomizingViewControllers:(id)a1;
- (void)tabBarController:(id)a0 willEndCustomizingViewControllers:(id)a1 changed:(BOOL)a2;
- (void)tabBarControllerDidEndEditing:(id)a0;
- (void)tabBarControllerWillBeginEditing:(id)a0;
@end

/// Keeps a list of controllers as its children and shows the selected one's
/// view over its own. Only the state is here: no bar is drawn.
NS_SWIFT_UI_ACTOR
@interface UITabBarController : UIViewController
/// Reading a controller from an archive is not written yet.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithNibName:(nullable NSString *)nibNameOrNil bundle:(nullable NSBundle *)nibBundleOrNil NS_DESIGNATED_INITIALIZER;

@property (nullable, nonatomic, weak) id<UITabBarControllerDelegate> delegate;

/// The tabs, in order, nil for none. Setting them replaces the list;
/// the selected controller stays selected if it is still there, else the
/// first is selected.
@property (nullable, nonatomic, copy) NSArray<__kindof UIViewController *> *viewControllers;
- (void)setViewControllers:(nullable NSArray<UIViewController *> *)viewControllers animated:(BOOL)animated;

/// The selected tab's position, NSNotFound with no tabs; an index out of
/// range is ignored. Setting it does not ask the delegate.
@property (nonatomic) NSUInteger selectedIndex;
/// The selected controller. Setting one that is not a tab raises an exception.
@property (nullable, nonatomic, strong) __kindof UIViewController *selectedViewController;

/// Code that stands in for the user choosing a tab: asks the delegate, may
/// select, and tells the delegate afterwards. Returns whether it selected.
- (BOOL)_compatUserSelectIndex:(NSUInteger)index;

@end

/// The tab bar controller a controller is in, if any.
@interface UIViewController (UITabBarControllerItem)
@property (nullable, nonatomic, readonly, strong) UITabBarController *tabBarController;
@end

NS_ASSUME_NONNULL_END

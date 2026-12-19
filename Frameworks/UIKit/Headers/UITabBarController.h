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
@end

/// Keeps a list of controllers as its children and shows the selected one's
/// view over its own. Only the state is here: no bar is drawn.
NS_SWIFT_UI_ACTOR
@interface UITabBarController : UIViewController

@property (nullable, nonatomic) id<UITabBarControllerDelegate> delegate;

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

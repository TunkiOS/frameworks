#import <UIKit/UIViewController.h>

@class UITabBarController;

NS_ASSUME_NONNULL_BEGIN

/// Lets another object watch and veto a tab bar controller's selection.
/// Every method is optional; only the first two are asked here.
@protocol UITabBarControllerDelegate <NSObject>
@optional
/// Asked before a selection that came from the user; no refuses it.
- (BOOL)tabBarController:(UITabBarController *)tabBarController shouldSelectViewController:(UIViewController *)viewController;
/// Called after the selection changed.
- (void)tabBarController:(UITabBarController *)tabBarController didSelectViewController:(UIViewController *)viewController;
@optional
/// Whether a tab object may be selected; never asked, since tab objects
/// are not supported yet.
- (BOOL)tabBarController:(id)a0 shouldSelectTab:(id)a1;
/// The orientation to present the controller in; never asked here.
- (NSInteger)tabBarControllerPreferredInterfaceOrientationForPresentation:(id)a0;
/// What a drop onto a tab would do; never asked here.
- (NSUInteger)tabBarController:(id)a0 tab:(id)a1 operationForAcceptingItemsFromDropSession:(id)a2;
/// The orientations the controller supports; never asked here.
- (NSUInteger)tabBarControllerSupportedInterfaceOrientations:(id)a0;
/// An object that animates a change of tab; never asked here.
- (id)tabBarController:(id)a0 animationControllerForTransitionFromViewController:(id)a1 toViewController:(id)a2;
/// The controllers a tab shows; never asked here.
- (id)tabBarController:(id)a0 displayedViewControllersForTab:(id)a1 proposedViewControllers:(id)a2;
/// An object that drives a tab animation interactively; never asked here.
- (id)tabBarController:(id)a0 interactionControllerForAnimationController:(id)a1;
/// The user finished rearranging the tabs; never sent here.
- (void)tabBarController:(id)a0 didEndCustomizingViewControllers:(id)a1 changed:(BOOL)a2;
/// A tab object was selected; never sent here.
- (void)tabBarController:(id)a0 didSelectTab:(id)a1 previousTab:(id)a2;
/// The order of a tab group changed; never sent here.
- (void)tabBarController:(id)a0 displayOrderDidChangeForGroup:(id)a1;
/// Items were dropped onto a tab; never sent here.
- (void)tabBarController:(id)a0 tab:(id)a1 acceptItemsFromDropSession:(id)a2;
/// Tabs were shown or hidden; never sent here.
- (void)tabBarController:(id)a0 visibilityDidChangeForTabs:(id)a1;
/// The user is about to rearrange the tabs; never sent here.
- (void)tabBarController:(id)a0 willBeginCustomizingViewControllers:(id)a1;
/// The user is about to finish rearranging the tabs; never sent here.
- (void)tabBarController:(id)a0 willEndCustomizingViewControllers:(id)a1 changed:(BOOL)a2;
/// Editing of the sidebar ended; never sent here.
- (void)tabBarControllerDidEndEditing:(id)a0;
/// Editing of the sidebar is about to begin; never sent here.
- (void)tabBarControllerWillBeginEditing:(id)a0;
@end

/// Keeps a list of controllers as its children and shows the selected one's
/// view over its own. Only the state is here: no bar is drawn.
NS_SWIFT_UI_ACTOR
@interface UITabBarController : UIViewController
/// Reading a controller from an archive is not written yet; it stops the
/// program.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// Makes a controller with no tabs.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a controller with no tabs; the nib is not read.
- (instancetype)initWithNibName:(nullable NSString *)nibNameOrNil bundle:(nullable NSBundle *)nibBundleOrNil NS_DESIGNATED_INITIALIZER;

/// The object asked about and told of the user's selections; not retained.
@property (nullable, nonatomic, weak) id<UITabBarControllerDelegate> delegate;

/// The tabs, in order, nil for none. Setting them replaces the list;
/// the selected controller stays selected if it is still there, else the
/// first is selected.
@property (nullable, nonatomic, copy) NSArray<__kindof UIViewController *> *viewControllers;
/// Replaces the tabs in the same way; nothing animates.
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
/// The nearest tab bar controller among this controller and its parents,
/// itself included; nil if there is none.
@property (nullable, nonatomic, readonly, strong) UITabBarController *tabBarController;
@end

NS_ASSUME_NONNULL_END

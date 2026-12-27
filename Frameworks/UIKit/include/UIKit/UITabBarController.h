#import <UIKit/UIViewController.h>
#import <UIKit/UITabBar.h>
#import <UIKit/UINavigationController.h>
#import <UIKit/UITabGroup.h>
#import <UIKit/UIDropInteraction.h>
#import <UIKit/UIOrientation.h>

@class UITabBarController, UITabAccessory, UILayoutGuide;
@protocol UIDropSession, UIViewControllerAnimatedTransitioning, UIViewControllerInteractiveTransitioning;

NS_ASSUME_NONNULL_BEGIN

/// Whether a tab bar controller shows a tab bar or a sidebar.
typedef NS_ENUM(NSInteger, UITabBarControllerMode) {
    /// The system decides.
    UITabBarControllerModeAutomatic = 0,
    /// A tab bar.
    UITabBarControllerModeTabBar = 1,
    /// A tab bar that can turn into a sidebar.
    UITabBarControllerModeTabSidebar API_UNAVAILABLE(tvos) = 2,
} API_AVAILABLE(ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UITabBarController.Mode);

/// When a tab bar controller's bar shrinks to the selected tab while a finger scrolls the content, in a compact width.
typedef NS_ENUM(NSInteger, UITabBarMinimizeBehavior) {
    /// The system decides; here the bar stays as it is.
    UITabBarMinimizeBehaviorAutomatic = 0,
    /// The bar never shrinks.
    UITabBarMinimizeBehaviorNever API_UNAVAILABLE(tvos, visionos),
    /// The bar shrinks as the content scrolls down, and comes back as it scrolls up.
    UITabBarMinimizeBehaviorOnScrollDown API_UNAVAILABLE(tvos, visionos),
    /// The bar shrinks as the content scrolls up, and comes back as it scrolls down.
    UITabBarMinimizeBehaviorOnScrollUp API_UNAVAILABLE(tvos, visionos),
} API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UITabBarController.MinimizeBehavior);

/// Lets another object watch and veto a tab bar controller's selection.
/// Every method is optional; only the selection methods are asked here.
@protocol UITabBarControllerDelegate <NSObject>
@optional
/// Asked before a selection that came from the user; no refuses it.
- (BOOL)tabBarController:(UITabBarController *)tabBarController shouldSelectViewController:(UIViewController *)viewController API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// Called after the selection changed.
- (void)tabBarController:(UITabBarController *)tabBarController didSelectViewController:(UIViewController *)viewController;
@optional
/// Asked before the user selects a tab; no refuses it.
- (BOOL)tabBarController:(UITabBarController *)tabBarController shouldSelectTab:(UITab *)tab NS_SWIFT_NAME(tabBarController(_:shouldSelectTab:)) API_AVAILABLE(ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
/// Called after the selected tab changed.
- (void)tabBarController:(UITabBarController *)tabBarController didSelectTab:(UITab *)selectedTab previousTab:(nullable UITab *)previousTab NS_SWIFT_NAME(tabBarController(_:didSelectTab:previousTab:)) API_AVAILABLE(ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
/// The orientation to present the controller in; never asked here.
- (UIInterfaceOrientation)tabBarControllerPreferredInterfaceOrientationForPresentation:(UITabBarController *)tabBarController API_AVAILABLE(ios(7.0), macCatalyst(13.1));
/// What a drop onto a tab would do; never asked here.
- (UIDropOperation)tabBarController:(UITabBarController *)tabBarController tab:(UITab *)tab operationForAcceptingItemsFromDropSession:(id<UIDropSession>)session API_AVAILABLE(ios(18.0), macCatalyst(18.0));
/// The orientations the controller supports; never asked here.
- (UIInterfaceOrientationMask)tabBarControllerSupportedInterfaceOrientations:(UITabBarController *)tabBarController API_AVAILABLE(ios(7.0), macCatalyst(13.1));
/// An object that animates a change of tab; never asked here.
- (nullable id<UIViewControllerAnimatedTransitioning>)tabBarController:(UITabBarController *)tabBarController animationControllerForTransitionFromViewController:(UIViewController *)fromVC toViewController:(UIViewController *)toVC API_AVAILABLE(ios(7.0), macCatalyst(13.1));
/// The controllers a tab shows; never asked here.
- (NSArray<UIViewController *> *)tabBarController:(UITabBarController *)tabBarController displayedViewControllersForTab:(UITab *)tab proposedViewControllers:(NSArray<UIViewController *> *)proposedViewControllers API_AVAILABLE(ios(18.0), macCatalyst(18.0));
/// An object that drives a tab animation interactively; never asked here.
- (nullable id<UIViewControllerInteractiveTransitioning>)tabBarController:(UITabBarController *)tabBarController interactionControllerForAnimationController:(id<UIViewControllerAnimatedTransitioning>)animationController API_AVAILABLE(ios(7.0), macCatalyst(13.1));
/// The user finished rearranging the tabs; never sent here.
- (void)tabBarController:(UITabBarController *)tabBarController didEndCustomizingViewControllers:(NSArray<__kindof UIViewController *> *)viewControllers changed:(BOOL)changed;
/// The order of a tab group changed; never sent here.
- (void)tabBarController:(UITabBarController *)tabBarController displayOrderDidChangeForGroup:(UITabGroup *)group API_AVAILABLE(ios(18.0), macCatalyst(18.0));
/// Items were dropped onto a tab; never sent here.
- (void)tabBarController:(UITabBarController *)tabBarController tab:(UITab *)tab acceptItemsFromDropSession:(id<UIDropSession>)session API_AVAILABLE(ios(18.0), macCatalyst(18.0));
/// Tabs were shown or hidden; never sent here.
- (void)tabBarController:(UITabBarController *)tabBarController visibilityDidChangeForTabs:(NSArray<UITab *> *)tabs API_AVAILABLE(ios(18.0), macCatalyst(18.0));
/// The user is about to rearrange the tabs; never sent here.
- (void)tabBarController:(UITabBarController *)tabBarController willBeginCustomizingViewControllers:(NSArray<__kindof UIViewController *> *)viewControllers API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// The user is about to finish rearranging the tabs; never sent here.
- (void)tabBarController:(UITabBarController *)tabBarController willEndCustomizingViewControllers:(NSArray<__kindof UIViewController *> *)viewControllers changed:(BOOL)changed API_AVAILABLE(ios(3.0), macCatalyst(13.1));
/// Editing of the sidebar ended; never sent here.
- (void)tabBarControllerDidEndEditing:(UITabBarController *)tabBarController API_AVAILABLE(ios(18.0), macCatalyst(18.0));
/// Editing of the sidebar is about to begin; never sent here.
- (void)tabBarControllerWillBeginEditing:(UITabBarController *)tabBarController API_AVAILABLE(ios(18.0), macCatalyst(18.0));
@end

/// Keeps a list of controllers as its children and shows the selected one's
/// view over its own, above a tab bar of their tab bar items.
NS_SWIFT_UI_ACTOR API_AVAILABLE(ios(2.0)) API_UNAVAILABLE(watchos)
@interface UITabBarController : UIViewController <UITabBarDelegate>
/// Reading a controller from an archive is not written yet.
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
- (void)setViewControllers:(nullable NSArray<__kindof UIViewController *> *)viewControllers animated:(BOOL)animated;

/// The selected tab's position, NSNotFound with no tabs; an index out of
/// range is ignored. Setting it does not ask the delegate.
@property (nonatomic) NSUInteger selectedIndex;

/// Code that stands in for the user choosing a tab: asks the delegate, may
/// select, and tells the delegate afterwards. Returns whether it selected.
- (BOOL)_compatUserSelectIndex:(NSUInteger)index;

/// The bar along the bottom, whose items are the tabs' tab bar items and
/// whose delegate is this controller.
@property (nonatomic, readonly) UITabBar *tabBar API_AVAILABLE(ios(3.0));
/// The navigation controller that lists the tabs that do not fit in a
/// compact bar; it is never one of the tabs.
@property (nonatomic, readonly) UINavigationController *moreNavigationController API_UNAVAILABLE(tvos, visionos);
/// Selects the tab whose item the user tapped, as the user's choice.
- (void)tabBar:(UITabBar *)tabBar didSelectItem:(UITabBarItem *)item;
/// The tabs the user may rearrange: all of them once tabs are set.
@property (nullable, nonatomic, copy) NSArray<__kindof UIViewController *> *customizableViewControllers API_UNAVAILABLE(tvos, visionos);

/// Whether a tab bar or a sidebar shows.
@property (nonatomic, assign) UITabBarControllerMode mode API_AVAILABLE(ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
/// The identifiers of the tabs shown in a compact width, nil for the first ones.
@property (nonatomic, copy, nullable) NSArray<NSString *> *compactTabIdentifiers API_AVAILABLE(ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
/// The selected tab, when the controller was given tabs. Setting one that
/// is not a tab is ignored.
@property (nonatomic, strong, nullable) UITab *selectedTab API_AVAILABLE(ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
/// The tabs, empty when the controller was given a list of controllers.
@property (nonatomic, copy) NSArray<__kindof UITab *> *tabs API_AVAILABLE(ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
/// Replaces the tabs; the selected tab stays selected if it is still there.
- (void)setTabs:(NSArray<UITab *> *)tabs animated:(BOOL)animated API_AVAILABLE(ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
/// The tab with an identifier, looked for in groups as well.
- (nullable UITab *)tabForIdentifier:(NSString *)identifier API_AVAILABLE(ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
/// A tab bar controller showing tabs, with the first selected.
- (instancetype)initWithTabs:(NSArray<UITab *> *)tabs API_AVAILABLE(ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
/// Whether the tab bar is hidden.
@property (nonatomic, assign, getter=isTabBarHidden) BOOL tabBarHidden API_AVAILABLE(ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
/// Hides or shows the tab bar.
- (void)setTabBarHidden:(BOOL)hidden animated:(BOOL)animated API_AVAILABLE(ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);

/// A view shown over the tab bar, or beside it while it is shrunken; nil at first.
@property (nonatomic, strong, nullable) UITabAccessory *bottomAccessory API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(visionos) API_UNAVAILABLE(watchos, tvos);
/// The part of the controller's view that no tab bar, sidebar or accessory covers.
@property (nonatomic, strong, readonly) UILayoutGuide *contentLayoutGuide API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
/// A name for the user's arrangement of the tabs. It is kept, and nothing is saved under it.
@property (nonatomic, copy, nullable) NSString *customizationIdentifier API_AVAILABLE(ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
/// The identifier of the tab shown on its own at the end of a compact bar. With nil, it is a search tab that activates
/// its search by itself.
@property (nonatomic, copy, nullable) NSString *prominentTabIdentifier API_AVAILABLE(ios(27.0), visionos(27.0)) API_UNAVAILABLE(tvos, watchos);
/// When the tab bar shrinks as the content scrolls; automatic at first.
@property (nonatomic, assign) UITabBarMinimizeBehavior tabBarMinimizeBehavior API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);

@end

/// The selection, which the runtime reports as assign. Its accessors are
/// written in Objective-C (UnretainedReferences.m).
@interface UITabBarController (UnretainedReferences)
/// The selected controller. Setting one that is not a tab raises an exception.
@property (nullable, nonatomic, assign) __kindof UIViewController *selectedViewController API_AVAILABLE(ios(2.0), macCatalyst(13.1));
@end

/// What a controller shows in a tab bar controller's bar.
@interface UIViewController (UITabBarControllerItem)
/// The item the tab bar shows for the controller, made on first use with the
/// controller's title, which it follows; setting nil makes a new one later.
@property (null_resettable, nonatomic, strong) UITabBarItem *tabBarItem;
/// The nearest tab bar controller among this controller and its parents,
/// itself included; nil if there is none.
@property (nullable, nonatomic, readonly, strong) UITabBarController *tabBarController;
@end

NS_ASSUME_NONNULL_END

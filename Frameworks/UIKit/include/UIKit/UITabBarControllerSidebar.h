#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@protocol UITabBarControllerSidebarDelegate, UIContentConfiguration;
@class UITab, UIView, UIDeferredMenuElement, UITabBarController;

/// How a sidebar sits next to the content.
typedef NS_ENUM(NSInteger, UITabBarControllerSidebarLayout) {
    /// The system chooses.
    UITabBarControllerSidebarLayoutAutomatic = 0,
    /// Over the content.
    UITabBarControllerSidebarLayoutOverlap API_UNAVAILABLE(visionos) = 1,
    /// Beside the content, which is made narrower.
    UITabBarControllerSidebarLayoutTile = 2,
} NS_SWIFT_NAME(UITabBarControllerSidebar.Layout) API_AVAILABLE(ios(18.0), visionos(2.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(watchos);

/// Where a tab bar controller shows its tabs.
typedef NS_ENUM(NSInteger, UITabBarControllerSidebarPlacement) {
    /// The system chooses.
    UITabBarControllerSidebarPlacementAutomatic = 0,
    /// In the sidebar.
    UITabBarControllerSidebarPlacementSidebar = 1,
    /// In the tab bar.
    UITabBarControllerSidebarPlacementTabBar = 2,
} NS_SWIFT_NAME(UITabBarControllerSidebar.Placement) API_AVAILABLE(ios(27.0), visionos(27.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(watchos);

/// A place a sidebar scrolls to: its header, its footer or a tab's row.
NS_SWIFT_UI_ACTOR NS_REFINED_FOR_SWIFT
API_AVAILABLE(ios(18.0), visionos(2.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(watchos)
@interface UITabSidebarScrollTarget : NSObject
/// A new target for the header.
+ (instancetype)targetForHeader NS_SWIFT_NAME(targetForHeader());
/// A new target for the footer.
+ (instancetype)targetForFooter NS_SWIFT_NAME(targetForFooter());
/// A new target for the tab's row.
+ (instancetype)targetForTab:(UITab *)tab NS_SWIFT_NAME(targetForTab(_:));
/// The tab of a tab target; nil for the header and footer.
@property (nonatomic, readonly, nullable) UITab *_compatTab;
/// 0 for the header, 1 for the footer, 2 for a tab.
@property (nonatomic, readonly) NSInteger _compatKind;
@end

/// The sidebar of a tab bar controller: what it shows besides the tabs, and
/// whether it is shown. Nothing is drawn here; the values are kept.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(18.0), visionos(2.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(watchos)
NS_SWIFT_NAME(UITabBarController.Sidebar)
@interface UITabBarControllerSidebar : NSObject
/// The object told about the sidebar's items and changes.
@property (nonatomic, weak, nullable) id<UITabBarControllerSidebarDelegate> delegate;
/// Whether the sidebar can be shown; never here, where none is drawn.
@property (nonatomic, assign, readonly) BOOL isAvailable API_AVAILABLE(ios(27.0), visionos(27.0)) API_UNAVAILABLE(tvos);
/// Where the tabs should go.
@property (nonatomic, assign) UITabBarControllerSidebarPlacement preferredPlacement API_AVAILABLE(ios(27.0), visionos(27.0)) API_UNAVAILABLE(tvos);
/// Whether the sidebar is hidden.
@property (nonatomic, assign, getter=isHidden) BOOL hidden;
/// How the sidebar should sit next to the content.
@property (nonatomic, assign) UITabBarControllerSidebarLayout preferredLayout;
/// Items for the overflow menu of the navigation bar.
@property (nonatomic, strong, nullable) UIDeferredMenuElement *navigationOverflowItems API_AVAILABLE(ios(18.2), visionos(2.2));
/// The content above the tabs.
@property (nonatomic, copy, nullable) id<UIContentConfiguration> headerContentConfiguration NS_REFINED_FOR_SWIFT;
/// The content below the tabs.
@property (nonatomic, copy, nullable) id<UIContentConfiguration> footerContentConfiguration NS_REFINED_FOR_SWIFT;
/// A view at the bottom of the sidebar.
@property (nonatomic, strong, nullable) UIView *bottomBarView;
/// Scrolls to the target; the sidebar is not drawn here, so nothing moves.
- (void)scrollToTarget:(UITabSidebarScrollTarget *)target animated:(BOOL)animated NS_REFINED_FOR_SWIFT;
/// Asks for the tab's item again; the sidebar is not drawn here, so nothing is asked.
- (void)reconfigureItemForTab:(UITab *)tab;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
/// The sidebar of the tab bar controller, which makes it.
- (instancetype)initForCompatTabBarController:(UITabBarController *)tabBarController NS_DESIGNATED_INITIALIZER;
@end

NS_ASSUME_NONNULL_END

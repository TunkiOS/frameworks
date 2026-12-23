#import <Foundation/Foundation.h>
#import <UIKit/UIViewController.h>

@class UIImage, UITab, UITabGroup, UITabBarController;

NS_ASSUME_NONNULL_BEGIN

/// Where a tab may be placed in a tab bar and a sidebar.
typedef NS_ENUM(NSInteger, UITabPlacement) {
    /// The system decides from the tab's position.
    UITabPlacementAutomatic = 0,
    /// In the tab bar at first; the user may remove it.
    UITabPlacementDefault = 1,
    /// Not in the tab bar at first; the user may add it.
    UITabPlacementOptional = 2,
    /// In the tab bar, where the user may move it but not remove it.
    UITabPlacementMovable = 3,
    /// Pinned to the trailing end of the tab bar.
    UITabPlacementPinned = 4,
    /// In the tab bar where it is, always.
    UITabPlacementFixed = 5,
    /// Only in the sidebar.
    UITabPlacementSidebarOnly = 6,
} API_AVAILABLE(ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UITab.Placement);

/// One tab of a tab bar controller: a title, an image, an identifier, and the
/// controller it shows, made the first time it is needed.
NS_SWIFT_UI_ACTOR API_AVAILABLE(ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos)
@interface UITab : NSObject

/// The identifier given at creation, unique among a controller's tabs.
@property (nonatomic, strong, readonly) NSString *identifier;
/// Whether the user can select the tab.
@property (nonatomic, assign, getter=isEnabled) BOOL enabled API_AVAILABLE(ios(18.4), tvos(18.4), visionos(2.4)) API_UNAVAILABLE(watchos);
/// The title shown.
@property (nonatomic, copy) NSString *title;
/// The image shown.
@property (nonatomic, strong, nullable) UIImage *image;
/// The image shown while selected.
@property (nonatomic, strong, nullable) UIImage *selectedImage API_AVAILABLE(ios(26.1), tvos(26.1), visionos(26.1)) API_UNAVAILABLE(watchos);
/// A second line shown in the sidebar.
@property (nonatomic, copy, nullable) NSString *subtitle;
/// The text of the badge, nil for none.
@property (nonatomic, copy, nullable) NSString *badgeValue;
/// Where the tab may be placed.
@property (nonatomic, assign) UITabPlacement preferredPlacement;
/// Anything the program wants to keep with the tab.
@property (nonatomic, strong, nullable) id userInfo;
/// The group the tab is a child of, if any.
@property (nonatomic, weak, nullable, readonly) UITabGroup *parent;
/// The tab bar controller the tab is in, if any.
@property (nonatomic, strong, nullable, readonly) UITabBarController *tabBarController;
/// The tab's controller, made by the provider on first use.
@property (nonatomic, strong, nullable, readonly) UIViewController *viewController;
/// The nearest group above the tab that manages a navigation controller.
@property (nonatomic, strong, nullable, readonly) UITabGroup *managingTabGroup;
/// Whether the tab is hidden.
@property (nonatomic, assign, getter=isHidden) BOOL hidden;
/// Whether the tab starts out hidden.
@property (nonatomic, assign, getter=isHiddenByDefault) BOOL hiddenByDefault;
/// Whether the user may hide the tab.
@property (nonatomic, assign) BOOL allowsHiding;
/// Whether the tab shows in the tab bar or the sidebar.
@property (nonatomic, assign, readonly) BOOL hasVisiblePlacement;

/// A tab with a title, an image, an identifier, and a block that makes its controller.
- (instancetype)initWithTitle:(NSString *)title
                        image:(nullable UIImage *)image
                   identifier:(NSString *)identifier
       viewControllerProvider:(UIViewController * (^_Nullable)(__kindof UITab *))viewControllerProvider;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;

@end

/// A controller's tab.
@interface UIViewController (UITab)
/// The tab whose controller this is, if any.
@property (nonatomic, weak, nullable, readonly) UITab *tab API_AVAILABLE(ios(18.0), macCatalyst(18.0));
@end

NS_ASSUME_NONNULL_END

#import <Foundation/Foundation.h>
#import <UIKit/UITab.h>

@class UINavigationController, UIAction;

NS_ASSUME_NONNULL_BEGIN

/// How a group shows in the sidebar.
typedef NS_ENUM(NSUInteger, UITabGroupSidebarAppearance) {
    /// The system decides.
    UITabGroupSidebarAppearanceAutomatic = 0,
    /// The children show inline under the group.
    UITabGroupSidebarAppearanceInline = 1,
    /// The group is a section at the root of the sidebar.
    UITabGroupSidebarAppearanceRootSection = 2,
} API_AVAILABLE(ios(18.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_NAME(UITabGroup.SidebarAppearance);

/// A tab that holds other tabs, one of which may be selected.
NS_SWIFT_UI_ACTOR API_AVAILABLE(ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos)
@interface UITabGroup : UITab

/// The selected child, nil for none. A tab that is not a child is ignored.
@property (nonatomic, strong, nullable) UITab *selectedChild;
/// The identifier of the child selected when none has been.
@property (nonatomic, copy, nullable) NSString *defaultChildIdentifier;
/// The children; setting them makes this group their parent.
@property (nonatomic, copy) NSArray<UITab *> *children;
/// Whether the user may reorder the children.
@property (nonatomic, assign) BOOL allowsReordering;
/// The children's identifiers in the order the user chose, empty for the given order.
@property (nonatomic, copy) NSArray<NSString *> *displayOrderIdentifiers;
/// The children in display order.
@property (nonatomic, strong, readonly) NSArray<UITab *> *displayOrder;
/// The tab with an identifier among this group's descendants.
- (nullable UITab *)tabForIdentifier:(NSString *)identifier;
/// The navigation controller that shows the selected descendant, if one is set.
@property (nonatomic, strong, nullable) UINavigationController *managingNavigationController;
/// The actions shown with the group in the sidebar.
@property (nonatomic, copy) NSArray<UIAction *> *sidebarActions API_UNAVAILABLE(tvos, watchos);
/// How the group shows in the sidebar.
@property (nonatomic, assign) UITabGroupSidebarAppearance sidebarAppearance API_UNAVAILABLE(tvos, watchos);
/// Whether selecting the group in the sidebar shows its own controller.
@property (nonatomic, assign) BOOL isSidebarDestination API_AVAILABLE(ios(26.0), visionos(26.0)) API_UNAVAILABLE(tvos, watchos);
/// Whether the group starts out collapsed in the sidebar.
@property (nonatomic, assign, getter=isCollapsedByDefault) BOOL collapsedByDefault API_AVAILABLE(ios(26.1), visionos(26.1)) API_UNAVAILABLE(tvos, watchos);

/// A group with a title, an image, an identifier, children, and a block that makes its controller.
- (instancetype)initWithTitle:(NSString *)title
                        image:(nullable UIImage *)image
                   identifier:(NSString *)identifier
                     children:(NSArray<UITab *> *)children
       viewControllerProvider:(UIViewController * (^_Nullable)(__kindof UITab *))viewControllerProvider;

@end

NS_ASSUME_NONNULL_END

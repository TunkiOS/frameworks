#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class UITab, UIAction, UICellConfigurationState, UIBackgroundConfiguration, UICellAccessory, UIListContentConfiguration, UITabSidebarItemRequest;
@protocol UIContentConfiguration;

/// A row of a tab bar controller's sidebar: what it shows for a tab or an
/// action, and how.
API_AVAILABLE(ios(18.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR
@interface UITabSidebarItem : NSObject <NSCopying>
/// The tab the row shows, or nil for an action's row.
@property (nonatomic, strong, nullable, readonly) UITab *tab NS_REFINED_FOR_SWIFT;
/// The action the row shows, or nil for a tab's row.
@property (nonatomic, strong, nullable, readonly) UIAction *action NS_REFINED_FOR_SWIFT;
/// The row's state; here never selected, highlighted or focused, as no
/// sidebar is drawn.
@property (nonatomic, strong, readonly) UICellConfigurationState *configurationState NS_REFINED_FOR_SWIFT;
/// What the row shows; the default content filled in from the tab or action
/// to start with.
@property (nonatomic, copy) id<UIContentConfiguration> contentConfiguration NS_REFINED_FOR_SWIFT;
/// The row's background; the default background to start with.
@property (nonatomic, copy) UIBackgroundConfiguration *backgroundConfiguration NS_REFINED_FOR_SWIFT;
/// The accessories at the row's ends; none to start with.
@property (nonatomic, copy) NSArray<UICellAccessory *> *accessories NS_REFINED_FOR_SWIFT;
/// A new sidebar cell's list content, with nothing filled in.
- (UIListContentConfiguration *)defaultContentConfiguration NS_REFINED_FOR_SWIFT;
/// A new sidebar cell's background.
- (UIBackgroundConfiguration *)defaultBackgroundConfiguration NS_REFINED_FOR_SWIFT;
/// An item for a request, with the default content and background for what
/// it shows. Swift sees it under another name than the SDK's
/// `init(request:)`, as `@implementation` would make an initializer an
/// instance method; the selector is the same.
+ (instancetype)itemFromRequest:(UITabSidebarItemRequest *)request NS_SWIFT_NAME(_compatItem(from:));
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
@end

/// What a sidebar asks an item for: a tab or an action.
API_AVAILABLE(ios(18.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR
NS_SWIFT_NAME(UITabSidebarItem.Request)
@interface UITabSidebarItemRequest : NSObject
/// The tab asked about, or nil for an action.
@property (nonatomic, readonly, nullable) UITab *tab NS_REFINED_FOR_SWIFT;
/// The action asked about, or nil for a tab.
@property (nonatomic, readonly, nullable) UIAction *action NS_REFINED_FOR_SWIFT;
/// A request for a tab or an action, as the sidebar makes them.
- (instancetype)initForCompatTab:(nullable UITab *)tab action:(nullable UIAction *)action NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
@end

NS_ASSUME_NONNULL_END

#import <Foundation/Foundation.h>
#import <UIKit/UIMenu.h>

NS_ASSUME_NONNULL_BEGIN

/// The order a context menu puts its elements in.
typedef NS_ENUM(NSInteger, UIContextMenuConfigurationElementOrder) {
    /// The system decides.
    UIContextMenuConfigurationElementOrderAutomatic = 0,
    /// The first element is nearest to where the menu was asked for.
    UIContextMenuConfigurationElementOrderPriority,
    /// The elements keep the menu's order.
    UIContextMenuConfigurationElementOrderFixed,
} NS_SWIFT_NAME(UIContextMenuConfiguration.ElementOrder) API_AVAILABLE(ios(16.0), tvos(17.0)) API_UNAVAILABLE(watchos);

@class UIViewController;

/// Makes a context menu's menu, given the actions the system suggests.
typedef UIMenu * _Nullable (^UIContextMenuActionProvider)(NSArray<UIMenuElement *> *suggestedActions) API_UNAVAILABLE(watchos);
/// Makes the controller a context menu previews.
typedef UIViewController * _Nullable (^UIContextMenuContentPreviewProvider)(void) API_UNAVAILABLE(watchos);

/// What a context menu shows: its menu and preview, made when it is shown.
API_AVAILABLE(ios(13.0), tvos(17.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIContextMenuConfiguration : NSObject

/// The configuration's name: given, or a new UUID.
@property (nonatomic, readonly) id<NSCopying> identifier;
/// The other items the menu acts on.
@property (nonatomic, copy) NSSet<id<NSCopying>> *secondaryItemIdentifiers API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos);
/// The count shown on a badge over the preview; NSIntegerMax, no badge, at first.
@property (nonatomic) NSInteger badgeCount API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos);
/// The order of the menu's elements.
@property (nonatomic) UIContextMenuConfigurationElementOrder preferredMenuElementOrder API_AVAILABLE(ios(16.0), tvos(17.0));
/// Whether typing picks the element whose title starts with what was typed; on at first.
@property (nonatomic) BOOL allowsTypeSelect API_AVAILABLE(ios(27.0), visionos(27.0)) API_UNAVAILABLE(tvos);

/// Makes a configuration from its parts; the class factory calls it.
- (instancetype)initWithCompatIdentifier:(nullable id<NSCopying>)identifier
                          previewProvider:(nullable UIContextMenuContentPreviewProvider)previewProvider
                           actionProvider:(nullable UIContextMenuActionProvider)actionProvider NS_DESIGNATED_INITIALIZER NS_SWIFT_NAME(init(_compatIdentifier:previewProvider:actionProvider:));
/// A configuration with a new identifier and no providers.
- (instancetype)init;

@end

/// The class factory, which the overlay's initializer refines for Swift.
@interface UIContextMenuConfiguration (UIContextMenuConfigurationFactories)

/// A configuration with an identifier (a new UUID when nil) and the blocks
/// that make its preview and menu.
+ (instancetype)configurationWithIdentifier:(nullable id<NSCopying>)identifier
                            previewProvider:(nullable UIContextMenuContentPreviewProvider)previewProvider
                             actionProvider:(nullable UIContextMenuActionProvider)actionProvider NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(13.0), macCatalyst(13.1));

@end

NS_ASSUME_NONNULL_END

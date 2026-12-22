#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSWindow.h>

@class NSToolbarItem, NSView;
@protocol NSToolbarDelegate;

NS_ASSUME_NONNULL_BEGIN

/// The name toolbars that share a configuration have.
typedef NSString *NSToolbarIdentifier NS_SWIFT_BRIDGED_TYPEDEF NS_SWIFT_NAME(NSToolbar.Identifier);
/// The name of a kind of toolbar item.
typedef NSString *NSToolbarItemIdentifier NS_TYPED_EXTENSIBLE_ENUM NS_SWIFT_NAME(NSToolbarItem.Identifier);
/// A key of a toolbar notification's information.
typedef NSString *NSToolbarUserInfoKey NS_TYPED_ENUM;

/// How a toolbar shows its items.
typedef NS_ENUM(NSUInteger, NSToolbarDisplayMode) {
    /// The user's choice.
    NSToolbarDisplayModeDefault,
    /// Icons with labels under them.
    NSToolbarDisplayModeIconAndLabel,
    /// Icons alone.
    NSToolbarDisplayModeIconOnly,
    /// Labels alone.
    NSToolbarDisplayModeLabelOnly
} NS_SWIFT_NAME(NSToolbar.DisplayMode);

/// How big a toolbar's items are.
typedef NS_ENUM(NSUInteger, NSToolbarSizeMode) {
    /// The user's choice.
    NSToolbarSizeModeDefault,
    /// The regular size.
    NSToolbarSizeModeRegular,
    /// The small size.
    NSToolbarSizeModeSmall
} NS_SWIFT_NAME(NSToolbar.SizeMode) API_DEPRECATED("NSToolbarSizeMode is no longer recommended and will be ignored in the future", macos(10.0, API_TO_BE_DEPRECATED));

/// A window's toolbar: an ordered row of items made by the delegate from
/// identifiers. The toolbar loads its default items when it is first put
/// in a window.
@interface NSToolbar : NSObject

/// A toolbar with an identifier; toolbars of one identifier share a configuration.
- (instancetype)initWithIdentifier:(NSToolbarIdentifier)identifier NS_DESIGNATED_INITIALIZER;
/// A toolbar with an empty identifier.
- (instancetype)init;
/// Makes the item of an identifier and puts it at an index.
- (void)insertItemWithItemIdentifier:(NSToolbarItemIdentifier)itemIdentifier atIndex:(NSInteger)index;
/// Removes the item at an index.
- (void)removeItemAtIndex:(NSInteger)index;
/// Removes the first item of an identifier.
- (void)removeItemWithItemIdentifier:(NSToolbarItemIdentifier)itemIdentifier NS_SWIFT_NAME(removeItem(identifier:)) API_AVAILABLE(macos(15.0));
/// Makes the items and lists their identifiers.
@property (nullable, weak) id<NSToolbarDelegate> delegate;
/// Whether the toolbar is shown.
@property (getter=isVisible) BOOL visible;
/// Shows the customization sheet; there is none here.
- (void)runCustomizationPalette:(nullable id)sender;
/// Whether the customization sheet is shown.
@property (readonly) BOOL customizationPaletteIsRunning;
/// Whether items show icons, labels or both.
@property NSToolbarDisplayMode displayMode;
/// The identifier of the selected item.
@property (nullable, copy) NSToolbarItemIdentifier selectedItemIdentifier;
/// Whether the user may change the items.
@property BOOL allowsUserCustomization;
/// Whether the user may change the display mode.
@property BOOL allowsDisplayModeCustomization API_AVAILABLE(macos(15.0));
/// The identifier of the toolbar.
@property (readonly, copy) NSToolbarIdentifier identifier;
/// The items, in order.
@property (readonly, copy) NSArray<__kindof NSToolbarItem *> *items;
/// The items shown: all of them that are not hidden.
@property (nullable, readonly, copy) NSArray<__kindof NSToolbarItem *> *visibleItems;
/// The identifiers of the items; setting them replaces the items.
@property (copy) NSArray<NSToolbarItemIdentifier> *itemIdentifiers API_AVAILABLE(macos(15.0));
/// The identifiers of the items kept in the middle.
@property (copy) NSSet<NSToolbarItemIdentifier> *centeredItemIdentifiers API_AVAILABLE(macos(13.0));
/// Whether the configuration is saved in the user defaults.
@property BOOL autosavesConfiguration;
/// Validates the items shown.
- (void)validateVisibleItems;
/// Whether items from extensions may be added.
@property BOOL allowsExtensionItems;
/// The size of the items.
@property NSToolbarSizeMode sizeMode API_DEPRECATED("NSToolbarSizeMode is no longer recommended and will be ignored in the future", macos(10.0, API_TO_BE_DEPRECATED));

@end

@interface NSToolbar (NSDeprecated)
/// The identifier of the item kept in the middle.
@property (nullable, copy) NSToolbarItemIdentifier centeredItemIdentifier API_DEPRECATED("Use the centeredItemIdentifiers property instead", macos(10.14, API_TO_BE_DEPRECATED));
/// Whether a line is drawn under the toolbar.
@property BOOL showsBaselineSeparator API_DEPRECATED("No longer supported", macos(10.0, 15.0));
/// The display mode, size mode, visibility and items as a dictionary.
@property (readonly, copy) NSDictionary<NSString *, id> *configurationDictionary API_DEPRECATED("Use -itemIdentifiers and -displayMode instead.", macos(10.0, 15.0)) NS_SWIFT_NAME(configuration);
/// Takes the display mode, size mode, visibility and items from a dictionary.
- (void)setConfigurationFromDictionary:(NSDictionary<NSString *, id> *)configDict API_DEPRECATED("Use -setItemIdentifiers: and -setDisplayMode: instead.", macos(10.0, 15.0)) NS_SWIFT_NAME(setConfiguration(_:));
/// A view kept to show below the toolbar in full screen.
@property (nullable, strong) NSView *fullScreenAccessoryView API_DEPRECATED("Use NSTitlebarAccessoryViewController with NSWindow instead", macos(10.7, 10.13)) API_UNAVAILABLE(macCatalyst);
/// The least height of the full-screen view; always 0, as a height set is not kept.
@property CGFloat fullScreenAccessoryViewMinHeight API_DEPRECATED("Use NSTitlebarAccessoryViewController and its fullScreenMinHeight property with NSWindow instead.", macos(10.7, 10.13)) API_UNAVAILABLE(macCatalyst);
/// The greatest height of the full-screen view; always 0, as a height set is not kept.
@property CGFloat fullScreenAccessoryViewMaxHeight API_DEPRECATED("Use NSTitlebarAccessoryViewController with NSWindow instead. The max height of a titlebar accessory is implied by its view's height.", macos(10.7, 10.13)) API_UNAVAILABLE(macCatalyst);
@end

/// The key of the item in a toolbar notification.
extern NSToolbarUserInfoKey const NSToolbarItemKey API_AVAILABLE(macos(13.0)) NS_SWIFT_NAME(itemKey);
/// The key of the index an item is added at.
extern NSToolbarUserInfoKey const NSToolbarNewIndexKey API_AVAILABLE(macos(15.0)) NS_SWIFT_NAME(newIndexKey);
/// Posted before an item is added to a toolbar.
extern NSNotificationName NSToolbarWillAddItemNotification NS_SWIFT_NAME(NSToolbar.willAddItemNotification);
/// Posted after an item is removed from a toolbar.
extern NSNotificationName NSToolbarDidRemoveItemNotification NS_SWIFT_NAME(NSToolbar.didRemoveItemNotification);

/// What a toolbar asks its delegate for: its items and their identifiers, and what it tells it.
@protocol NSToolbarDelegate <NSObject>
@optional
/// A new item for the identifier, or nil for none.
- (nullable NSToolbarItem *)toolbar:(NSToolbar *)toolbar itemForItemIdentifier:(NSToolbarItemIdentifier)itemIdentifier willBeInsertedIntoToolbar:(BOOL)flag NS_SWIFT_UI_ACTOR;
/// The identifiers of the items the toolbar starts with, in order.
- (NSArray<NSToolbarItemIdentifier> *)toolbarDefaultItemIdentifiers:(NSToolbar *)toolbar NS_SWIFT_UI_ACTOR;
/// The identifiers of every item the toolbar may hold.
- (NSArray<NSToolbarItemIdentifier> *)toolbarAllowedItemIdentifiers:(NSToolbar *)toolbar NS_SWIFT_UI_ACTOR;
@optional
/// The identifiers of the items that show as selected when chosen.
- (NSArray<NSToolbarItemIdentifier> *)toolbarSelectableItemIdentifiers:(NSToolbar *)toolbar NS_SWIFT_UI_ACTOR;
/// The identifiers of the items the user may not move or remove.
- (NSSet<NSToolbarItemIdentifier> *)toolbarImmovableItemIdentifiers:(NSToolbar *)toolbar NS_SWIFT_UI_ACTOR API_AVAILABLE(macos(13.0), ios(16.0));
/// Whether the item may go at the index; NSNotFound asks about removing it.
- (BOOL)toolbar:(NSToolbar *)toolbar itemIdentifier:(NSToolbarItemIdentifier)itemIdentifier canBeInsertedAtIndex:(NSInteger)index NS_SWIFT_UI_ACTOR API_AVAILABLE(macos(13.0), ios(16.0));
/// An item is about to be added to the toolbar.
- (void)toolbarWillAddItem:(NSNotification *)notification NS_SWIFT_UI_ACTOR;
/// An item was removed from the toolbar.
- (void)toolbarDidRemoveItem:(NSNotification *)notification NS_SWIFT_UI_ACTOR;
@end

/// A window's toolbar.
@interface NSWindow (NSToolbarSupport)
/// The window's toolbar; setting one shows it and loads its items.
@property (nullable, strong) NSToolbar *toolbar;
/// Shows or hides the toolbar.
- (void)toggleToolbarShown:(nullable id)sender;
/// Shows the toolbar's customization sheet.
- (void)runToolbarCustomizationPalette:(nullable id)sender;
@end

NS_ASSUME_NONNULL_END

#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSToolbar.h>
#import <AppKit/NSUserInterfaceValidation.h>
#import <AppKit/NSMenu.h>

@class NSToolbar, NSImage, NSColor, NSView, NSMenuItem, NSItemBadge;
#if TARGET_OS_IPHONE
@class UIImage, UIColor;
#endif

NS_ASSUME_NONNULL_BEGIN

/// How an item is drawn.
typedef NS_ENUM(NSInteger, NSToolbarItemStyle) {
    /// Without emphasis.
    NSToolbarItemStylePlain,
    /// Emphasized, in the accent colour.
    NSToolbarItemStyleProminent,
} NS_SWIFT_NAME(NSToolbarItem.Style) API_AVAILABLE(macos(26.0));

/// Which items stay in a toolbar too narrow for all of them; higher stays longer.
typedef NSInteger NSToolbarItemVisibilityPriority NS_TYPED_EXTENSIBLE_ENUM NS_SWIFT_NAME(NSToolbarItem.VisibilityPriority);
/// The usual priority.
static const NSToolbarItemVisibilityPriority NSToolbarItemVisibilityPriorityStandard = 0;
/// Goes first.
static const NSToolbarItemVisibilityPriority NSToolbarItemVisibilityPriorityLow = -1000;
/// Goes after the standard ones.
static const NSToolbarItemVisibilityPriority NSToolbarItemVisibilityPriorityHigh = 1000;
/// The user's choice; goes last.
static const NSToolbarItemVisibilityPriority NSToolbarItemVisibilityPriorityUser = 2000;

/// One item of a toolbar: a button with an image, a title or a view, and
/// the action it sends.
@interface NSToolbarItem : NSObject <NSCopying>

/// An item of an identifier.
- (instancetype)initWithItemIdentifier:(NSToolbarItemIdentifier)itemIdentifier NS_DESIGNATED_INITIALIZER;
/// The item's identifier.
@property (readonly, copy) NSToolbarItemIdentifier itemIdentifier;
/// The toolbar the item is in.
@property (readonly, nullable, weak) NSToolbar *toolbar;
/// The text under the item; it is the palette label too until that is set.
@property (copy) NSString *label;
/// The text in the customization sheet.
@property (copy) NSString *paletteLabel;
/// The labels the item may show, for sizing.
@property (copy) NSSet<NSString *> *possibleLabels;
/// The help text.
@property (nullable, copy) NSString *toolTip;
/// A number the program gives the item.
@property NSInteger tag;
/// What the action is sent to.
@property (nullable, weak) id target;
/// The action sent.
@property (nullable) SEL action;
/// Whether the item can be used.
@property (getter=isEnabled) BOOL enabled;
/// The item's image.
#if !TARGET_OS_IPHONE
@property (nullable, strong) NSImage *image;
#else
@property (nullable, strong) UIImage *image;
#endif
/// The text in the item's button.
@property (copy) NSString *title;
/// Whether the item has a border.
@property (getter=isBordered) BOOL bordered;
/// The tint behind the item.
#if !TARGET_OS_IPHONE
@property (nullable, copy) NSColor *backgroundTintColor API_AVAILABLE(macos(26.0));
#else
@property (nullable, copy) UIColor *backgroundTintColor API_AVAILABLE(macos(26.0));
#endif
/// How the item is drawn.
@property NSToolbarItemStyle style API_AVAILABLE(macos(26.0));
/// Whether the item moves through content, as back and forward do.
@property (getter=isNavigational) BOOL navigational;
/// Whether the item is shown: in a shown toolbar and not hidden.
@property (readonly, getter=isVisible) BOOL visible;
/// Whether the item is hidden.
@property (getter=isHidden) BOOL hidden;
/// Which items stay when there is no room.
@property NSToolbarItemVisibilityPriority visibilityPriority;
/// Asks the target whether the item can be used.
- (void)validate;
/// Whether the item is validated when the window updates.
@property BOOL autovalidates;
/// The menu item shown when the item does not fit.
@property (nullable, strong) NSMenuItem *menuFormRepresentation;
/// The view shown in place of a button.
@property (nullable, strong) NSView *view;
/// The smallest size of the view.
@property NSSize minSize API_DEPRECATED("This property is no longer recommended. Instead, let the system automatically measure the size of the view using constraints.", macos(10.0, 12.0));
/// The largest size of the view.
@property NSSize maxSize API_DEPRECATED("This property is no longer recommended. Instead, let the system automatically measure the size of the view using constraints.", macos(10.0, 12.0));
/// Whether the item may be in a toolbar twice.
@property (readonly) BOOL allowsDuplicatesInToolbar API_DEPRECATED("Duplicates are no longer supported.", macos(10.0, 15.0));

@end

#if !TARGET_OS_IPHONE
@interface NSToolbarItem () <NSMenuItemValidation, NSValidatedUserInterfaceItem>
@end
#endif

/// A fixed space.
extern NSToolbarItemIdentifier NSToolbarSpaceItemIdentifier NS_SWIFT_NAME(NSToolbarItem.Identifier.space);
/// A space that takes the room left.
extern NSToolbarItemIdentifier NSToolbarFlexibleSpaceItemIdentifier NS_SWIFT_NAME(NSToolbarItem.Identifier.flexibleSpace);
/// The item that shows the colour panel.
extern NSToolbarItemIdentifier NSToolbarShowColorsItemIdentifier NS_SWIFT_NAME(NSToolbarItem.Identifier.showColors);
/// The item that shows the font panel.
extern NSToolbarItemIdentifier NSToolbarShowFontsItemIdentifier NS_SWIFT_NAME(NSToolbarItem.Identifier.showFonts);
/// The item that prints the document.
extern NSToolbarItemIdentifier NSToolbarPrintItemIdentifier NS_SWIFT_NAME(NSToolbarItem.Identifier.print);
/// The item that shows or hides the sidebar.
extern NSToolbarItemIdentifier NSToolbarToggleSidebarItemIdentifier NS_SWIFT_NAME(NSToolbarItem.Identifier.toggleSidebar);
/// The item that shows or hides the inspector.
extern NSToolbarItemIdentifier NSToolbarToggleInspectorItemIdentifier API_AVAILABLE(macos(14.0)) NS_SWIFT_NAME(NSToolbarItem.Identifier.toggleInspector);
/// The item that shares through iCloud.
extern NSToolbarItemIdentifier NSToolbarCloudSharingItemIdentifier NS_SWIFT_NAME(NSToolbarItem.Identifier.cloudSharing);
/// The item that shows the writing tools.
extern NSToolbarItemIdentifier NSToolbarWritingToolsItemIdentifier API_AVAILABLE(macos(15.2)) NS_SWIFT_NAME(NSToolbarItem.Identifier.writingToolsItemIdentifier);
/// A separator over the sidebar's divider.
extern NSToolbarItemIdentifier NSToolbarSidebarTrackingSeparatorItemIdentifier API_AVAILABLE(macos(11.0)) NS_SWIFT_NAME(NSToolbarItem.Identifier.sidebarTrackingSeparator);
/// A separator over the inspector's divider.
extern NSToolbarItemIdentifier NSToolbarInspectorTrackingSeparatorItemIdentifier API_AVAILABLE(macos(14.0)) NS_SWIFT_NAME(NSToolbarItem.Identifier.inspectorTrackingSeparator);
/// A line between items.
extern NSToolbarItemIdentifier NSToolbarSeparatorItemIdentifier API_DEPRECATED("This item is no longer recommended and will be ignored on 10.7 and later.", macos(10.0, 11.0)) NS_SWIFT_NAME(NSToolbarItem.Identifier.separator);
/// The item that shows the customization sheet.
extern NSToolbarItemIdentifier NSToolbarCustomizeToolbarItemIdentifier API_DEPRECATED("This item is no longer recommended and will be ignored on 10.7 and later.", macos(10.0, 11.0)) NS_SWIFT_NAME(NSToolbarItem.Identifier.customizeToolbar);

/// The item's badge.
@interface NSToolbarItem (NSToolbarItemBadge)
/// The badge shown on the item.
@property (nullable, copy) NSItemBadge *badge API_AVAILABLE(macos(26.0)) NS_REFINED_FOR_SWIFT;
@end

NS_ASSUME_NONNULL_END

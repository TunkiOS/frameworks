#import <TargetConditionals.h>
#if TARGET_OS_MACCATALYST
#import <Foundation/Foundation.h>
#import <UIKit/UIKitDefines.h>
#import <UIKit/UIActivityItemsConfigurationReading.h>
// AppKit's toolbar classes, from this repository's AppKit. Its umbrella
// header is the one that declares the sharing toolbar item.
#import <AppKit/AppKit.h>

@class UIBarButtonItem, UIMenu, UIMenuElement, UIView;

NS_ASSUME_NONNULL_BEGIN

/// The separator a toolbar shows where the primary sidebar ends, moving with it.
extern NSToolbarItemIdentifier NSToolbarPrimarySidebarTrackingSeparatorItemIdentifier API_AVAILABLE(ios(14.0));
/// The separator a toolbar shows where the supplementary sidebar ends, moving with it.
extern NSToolbarItemIdentifier NSToolbarSupplementarySidebarTrackingSeparatorItemIdentifier API_AVAILABLE(ios(14.0));

/// What UIKit adds to AppKit's toolbar item on the Mac.
@interface NSToolbarItem (NSToolbarAdditions)
/// A toolbar item with what a bar button item shows: its title and image, or
/// those of its system item, and its target and action. An item with a menu
/// gives a menu toolbar item, and one with a custom view the item that shows
/// a view; a space raises.
/// See <https://developer.apple.com/documentation/appkit/nstoolbaritem/3375792-itemwithitemidentifier>.
+ (instancetype)itemWithItemIdentifier:(NSToolbarItemIdentifier)itemIdentifier barButtonItem:(UIBarButtonItem *)barButtonItem API_AVAILABLE(macCatalyst(13.0));
/// The menu element that stands for the item in the menu of items the
/// toolbar has no room for. It is copied when set, and nil until then.
@property (nonatomic, nullable, copy) UIMenuElement *itemMenuFormRepresentation API_AVAILABLE(macCatalyst(13.0));
@end

/// A toolbar item that shows a UIKit view.
API_AVAILABLE(macCatalyst(16.0))
@interface NSUIViewToolbarItem : NSToolbarItem
/// Makes an item of the identifier that shows the view.
- (instancetype)initWithItemIdentifier:(NSToolbarItemIdentifier)identifier uiView:(UIView *)uiView NS_DESIGNATED_INITIALIZER;
/// The view the item shows.
@property (nonatomic, strong, setter=setUIView:) UIView *uiView;
@end

/// What UIKit adds to AppKit's menu toolbar item on the Mac.
@interface NSMenuToolbarItem (NSToolbarAdditions)
/// The menu the item opens, as a UIKit menu. It is copied when set.
@property (nonatomic, copy) UIMenu *itemMenu API_AVAILABLE(macCatalyst(13.0));
@end

/// What a sharing toolbar item shares, given the way UIKit describes it.
@interface NSSharingServicePickerToolbarItem (UIActivityItemsConfiguration)
/// The items to share; kept as given, and nil until set.
@property (nonatomic, strong, nullable) id<UIActivityItemsConfigurationReading> activityItemsConfiguration API_AVAILABLE(macCatalyst(13.0));
@end

NS_ASSUME_NONNULL_END

#endif

#import <AppKit/NSToolbarItem.h>

@class NSMenu;

NS_ASSUME_NONNULL_BEGIN

/// A toolbar item that shows a menu when pressed.
@interface NSMenuToolbarItem : NSToolbarItem
/// The menu the item shows.
@property (strong) NSMenu *menu;
/// Whether the item shows an arrow saying it has a menu.
@property BOOL showsIndicator;
@end

NS_ASSUME_NONNULL_END

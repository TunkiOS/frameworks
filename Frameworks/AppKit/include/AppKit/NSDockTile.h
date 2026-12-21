#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSApplication.h>
#import <AppKit/NSWindow.h>

@class NSView, NSMenu, NSImage;

NS_ASSUME_NONNULL_BEGIN

/// The AppKit version from which Dock tile plug-ins are supported.
static const NSAppKitVersion NSAppKitVersionNumberWithDockTilePlugInSupport = 1001.0;

/// The application's or a minimized window's tile in the Dock: a badge and,
/// in place of the icon, a view drawn when asked. The application's tile
/// hands both to the platform's dock service.
@interface NSDockTile : NSObject

/// The tile's size in points.
@property (readonly) NSSize size;
/// A view drawn in place of the icon by display; it is sized to the tile.
@property (nullable, strong) NSView *contentView;
/// Draws the content view and shows the picture.
- (void)display;
/// Whether the application's badge shows on a window's tile.
@property BOOL showsApplicationBadge;
/// The text on the badge; nil for no badge.
@property (nullable, copy) NSString *badgeLabel;
/// The application or window the tile belongs to.
@property (readonly, weak) id owner;

@end

/// A plug-in that draws the application's tile while it is not running.
@protocol NSDockTilePlugIn <NSObject>
@required
/// Gives the plug-in the tile, or nil when it is to stop.
- (void)setDockTile:(nullable NSDockTile *)dockTile;
@optional
/// The menu shown for the tile.
- (nullable NSMenu *)dockMenu;
@end

/// The application's place in the Dock.
@interface NSApplication (NSDockTileSupport)
/// Bounces the tile; a critical request goes on until cancelled. Gives the request's number.
- (NSInteger)requestUserAttention:(NSRequestUserAttentionType)requestType;
/// Stops a request for attention.
- (void)cancelUserAttentionRequest:(NSInteger)request;
/// The icon in the Dock; setting nil goes back to the bundle's icon.
@property (strong, null_resettable) NSImage *applicationIconImage;
/// The application's tile.
@property (readonly, strong) NSDockTile *dockTile;
@end

/// A minimized window's place in the Dock.
@interface NSWindow (NSDockTileSupport)
/// The window's tile.
@property (readonly, strong) NSDockTile *dockTile;
@end

NS_ASSUME_NONNULL_END

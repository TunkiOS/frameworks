#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSResponder.h>
#import <AppKit/NSWindow.h>

NS_ASSUME_NONNULL_BEGIN

@protocol NSDrawerDelegate;

/// A panel that slides out from one edge of a window and stays attached to it. The drawer's
/// content sits in a borderless child window placed outside the parent's frame at that edge.
API_DEPRECATED("Drawers are deprecated; consider using NSSplitViewController", macos(10.0,10.13))
@interface NSDrawer : NSResponder
/// Makes a closed drawer with the content size and the edge it prefers.
- (instancetype)initWithContentSize:(NSSize)contentSize preferredEdge:(NSRectEdge)edge;
/// The window the drawer is attached to; not retained.
@property (nullable, assign) NSWindow *parentWindow;
/// The view the drawer shows.
@property (nullable, strong) NSView *contentView;
/// The edge the drawer opens on when none is given.
@property NSRectEdge preferredEdge;
/// The object told about opening and closing; not retained.
@property (nullable, assign) id<NSDrawerDelegate> delegate;
/// Opens the drawer on the preferred edge.
- (void)open;
/// Opens the drawer on the edge.
- (void)openOnEdge:(NSRectEdge)edge;
/// Closes the drawer.
- (void)close;
/// Opens the drawer, as an action.
- (void)open:(nullable id)sender;
/// Closes the drawer, as an action.
- (void)close:(nullable id)sender;
/// Opens a closed drawer and closes an open one.
- (void)toggle:(nullable id)sender;
/// Whether the drawer is closed, opening, open or closing.
@property (readonly) NSInteger state;
/// The edge the drawer is open on, or the preferred one when it is closed.
@property (readonly) NSRectEdge edge;
/// The size of the content view, kept between the minimum and maximum.
@property NSSize contentSize;
/// The smallest content size.
@property NSSize minContentSize;
/// The largest content size; zero means no limit.
@property NSSize maxContentSize;
/// The gap between the drawer and the parent's corner where the edge begins.
@property CGFloat leadingOffset;
/// The gap between the drawer and the parent's corner where the edge ends.
@property CGFloat trailingOffset;
@end

@interface NSWindow (NSDrawers)
/// The drawers attached to the window.
@property (nullable, readonly, copy) NSArray<NSDrawer *> *drawers API_DEPRECATED("Drawers are deprecated; consider using NSSplitViewController", macos(10.0,10.13));
@end

/// What a drawer asks and tells the object that looks after it.
@protocol NSDrawerDelegate <NSObject>
@optional
/// Whether the drawer may open.
- (BOOL)drawerShouldOpen:(NSDrawer *)sender API_DEPRECATED("Drawers are deprecated; consider using NSSplitViewController", macos(10.0,10.13));
/// Whether the drawer may close.
- (BOOL)drawerShouldClose:(NSDrawer *)sender API_DEPRECATED("Drawers are deprecated; consider using NSSplitViewController", macos(10.0,10.13));
/// The size the drawer's content may take when it is about to change; the answer is used.
- (NSSize)drawerWillResizeContents:(NSDrawer *)sender toSize:(NSSize)contentSize API_DEPRECATED("Drawers are deprecated; consider using NSSplitViewController", macos(10.0,10.13));
/// The drawer is about to open.
- (void)drawerWillOpen:(NSNotification *)notification API_DEPRECATED("Drawers are deprecated; consider using NSSplitViewController", macos(10.0,10.13));
/// The drawer opened.
- (void)drawerDidOpen:(NSNotification *)notification API_DEPRECATED("Drawers are deprecated; consider using NSSplitViewController", macos(10.0,10.13));
/// The drawer is about to close.
- (void)drawerWillClose:(NSNotification *)notification API_DEPRECATED("Drawers are deprecated; consider using NSSplitViewController", macos(10.0,10.13));
/// The drawer closed.
- (void)drawerDidClose:(NSNotification *)notification API_DEPRECATED("Drawers are deprecated; consider using NSSplitViewController", macos(10.0,10.13));
@end

NS_ASSUME_NONNULL_END

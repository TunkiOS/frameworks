#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSAppearance.h>
#import <AppKit/NSResponder.h>

@class NSView, NSViewController, NSAppearance, NSToolbarItem, NSWindow;
@protocol NSPopoverDelegate;

NS_ASSUME_NONNULL_BEGIN

/// A view controller's view shown beside a rectangle of another view, in a
/// window of its own with an arrow pointing at the rectangle. It goes on the
/// edge it prefers or, where the screen has no room there, another. It closes
/// when told to, or when its delegate agrees to a request to close.
NS_SWIFT_UI_ACTOR
@interface NSPopover : NSResponder <NSAppearanceCustomization>

/// Makes a popover with no content, closed.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a popover from an archive: its behavior, animation and content size.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// The object told of showing and closing, and asked whether to close. Not retained.
@property (nullable, weak) id<NSPopoverDelegate> delegate;
/// The appearance the content is drawn in; nil inherits the window's.
@property (nullable, strong) NSAppearance *appearance API_UNAVAILABLE(macCatalyst);
/// The appearance the content is drawn in: the popover's own, or that of the window it belongs to.
@property (readonly, strong) NSAppearance *effectiveAppearance API_UNAVAILABLE(macCatalyst);
/// When the popover closes by itself: application-defined (never), transient or semitransient.
@property NSPopoverBehavior behavior;
/// Whether showing and closing are animated.
@property BOOL animates;
/// The controller whose view the popover shows.
@property (nullable, retain) NSViewController *contentViewController;
/// The size of the content; taken from the content view when it is shown without one.
@property NSSize contentSize;
/// Whether the popover is showing.
@property (readonly, getter=isShown) BOOL shown;
/// Whether the popover was pulled off into a window of its own; it never is.
@property (readonly, getter=isDetached) BOOL detached;
/// The rectangle of the view the popover points at.
@property NSRect positioningRect;

/// Shows the content against the rectangle of the view (its bounds when the rectangle is empty), on the preferred edge.
- (void)showRelativeToRect:(NSRect)positioningRect ofView:(NSView *)positioningView preferredEdge:(NSRectEdge)preferredEdge NS_SWIFT_NAME(show(relativeTo:of:preferredEdge:));
/// Closes the popover if its delegate agrees.
- (void)performClose:(nullable id)sender;
/// Closes the popover.
- (void)close;
/// Whether the content reaches under the arrow, to the edges of the popover's window.
@property BOOL hasFullSizeContent API_AVAILABLE(macos(14.0));
/// Shows the content against the view of the toolbar item, below it; raises NSInvalidArgumentException when the item is not in a window's toolbar.
- (void)showRelativeToToolbarItem:(NSToolbarItem *)toolbarItem NS_SWIFT_NAME(show(relativeTo:)) API_AVAILABLE(macos(14.0));

@end

/// What a popover tells its delegate, and what it asks it.
@protocol NSPopoverDelegate <NSObject>
@optional
/// Whether the popover may close when asked to.
- (BOOL)popoverShouldClose:(NSPopover *)popover NS_SWIFT_UI_ACTOR;
/// Whether the popover may be dragged off into a window of its own.
- (BOOL)popoverShouldDetach:(NSPopover *)popover NS_SWIFT_UI_ACTOR API_AVAILABLE(macos(10.10));
/// The popover was dragged off into a window of its own.
- (void)popoverDidDetach:(NSPopover *)popover NS_SWIFT_UI_ACTOR API_AVAILABLE(macos(10.10));
/// The window a dragged-off popover becomes.
- (nullable NSWindow *)detachableWindowForPopover:(NSPopover *)popover NS_SWIFT_UI_ACTOR;
/// The popover is about to show.
- (void)popoverWillShow:(NSNotification *)notification NS_SWIFT_UI_ACTOR;
/// The popover showed.
- (void)popoverDidShow:(NSNotification *)notification NS_SWIFT_UI_ACTOR;
/// The popover is about to close.
- (void)popoverWillClose:(NSNotification *)notification NS_SWIFT_UI_ACTOR;
/// The popover closed.
- (void)popoverDidClose:(NSNotification *)notification NS_SWIFT_UI_ACTOR;
@end

NS_ASSUME_NONNULL_END

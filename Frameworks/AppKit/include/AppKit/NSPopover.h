#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSResponder.h>

@class NSView, NSViewController, NSAppearance;
@protocol NSPopoverDelegate;

NS_ASSUME_NONNULL_BEGIN

/// A view controller's view shown beside a rectangle of another view, in a
/// window of its own with an arrow pointing at the rectangle. It goes on the
/// edge it prefers or, where the screen has no room there, another. It closes
/// when told to, or when its delegate agrees to a request to close.
NS_SWIFT_UI_ACTOR
@interface NSPopover : NSResponder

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

@end

NS_ASSUME_NONNULL_END

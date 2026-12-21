#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSView.h>

@class NSColor;
@class NSCursor;

NS_ASSUME_NONNULL_BEGIN

/// The view a scroll view shows its document through: the document view is
/// its subview, and moving the clip view's bounds origin scrolls it. Its
/// coordinates are its document's, flipped as the document is.
NS_SWIFT_UI_ACTOR
@interface NSClipView : NSView

/// Makes a clip view with the frame and no document.
- (instancetype)initWithFrame:(NSRect)frameRect NS_DESIGNATED_INITIALIZER;

/// The colour drawn behind the document.
@property (copy) NSColor *backgroundColor API_UNAVAILABLE(macCatalyst);
/// Whether the background colour is drawn; yes by default.
@property BOOL drawsBackground;
/// The view scrolled, which becomes the only subview of its kind.
@property (nullable, strong) __kindof NSView *documentView;
/// The document's frame, or an empty rectangle without one.
@property (readonly) NSRect documentRect;
/// The cursor shown over the document; only kept.
@property (nullable, strong) NSCursor *documentCursor;
/// The part of the document in view, in the document's coordinates.
@property (readonly) NSRect documentVisibleRect;
/// Called when the document's frame changes: the bounds are kept within it and the scroll view's scrollers follow.
- (void)viewFrameChanged:(NSNotification *)notification;
/// Called when the document's bounds change; nothing here.
- (void)viewBoundsChanged:(NSNotification *)notification;
/// Scrolls toward an event outside the view while dragging; no here.
- (BOOL)autoscroll:(NSEvent *)event NS_SWIFT_NAME(autoscroll(with:));
/// Moves the bounds origin to a point of the document, and tells the scroll view.
- (void)scrollToPoint:(NSPoint)newOrigin;
/// The bounds nearest to the ones proposed that stay within the document and its content insets.
- (NSRect)constrainBoundsRect:(NSRect)proposedBounds;
/// Space around the document that the bounds may scroll into.
@property NSEdgeInsets contentInsets;
/// Whether the insets follow the window's toolbar and title bar; only kept.
@property BOOL automaticallyAdjustsContentInsets;

@end

/// Older members of clip views.
@interface NSClipView (NSDeprecated)
/// The origin nearest to the one proposed that keeps the bounds within the document.
- (NSPoint)constrainScrollPoint:(NSPoint)newOrigin;
/// Whether scrolling copies what is drawn; only kept.
@property BOOL copiesOnScroll;
@end

/// What a view does for a clip view that is its subview.
@interface NSView (NSClipViewSuperview)
/// Updates whatever shows the clip view's position; nothing for a plain view.
- (void)reflectScrolledClipView:(NSClipView *)clipView;
/// Moves the clip view's bounds origin to the point.
- (void)scrollClipView:(NSClipView *)clipView toPoint:(NSPoint)point;
@end

NS_ASSUME_NONNULL_END

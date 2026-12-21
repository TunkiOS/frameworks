#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSGestureRecognizer.h>
#import <AppKit/NSRefreshController.h>
#import <AppKit/NSTextFinder.h>
#import <AppKit/NSView.h>
#import <AppKit/NSClipView.h>
#import <AppKit/NSScroller.h>
#import <AppKit/NSRulerView.h>

@class NSColor;
@class NSCursor;

NS_ASSUME_NONNULL_BEGIN

/// A view that shows part of a larger document view through a clip view,
/// with scrollers that show and change the part in view, and optional rulers.
/// It is flipped, and lays out its parts when its size or settings change.
NS_SWIFT_UI_ACTOR
@interface NSScrollView : NSView <NSTextFinderBarContainer>

/// Makes a scroll view with the frame and an empty clip view filling it.
- (instancetype)initWithFrame:(NSRect)frameRect NS_DESIGNATED_INITIALIZER;
/// Makes a scroll view from an archive, with a new clip view.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// The frame size a scroll view needs around a content size.
+ (NSSize)frameSizeForContentSize:(NSSize)cSize horizontalScrollerClass:(nullable Class)horizontalScrollerClass verticalScrollerClass:(nullable Class)verticalScrollerClass borderType:(NSBorderType)type controlSize:(NSControlSize)controlSize scrollerStyle:(NSScrollerStyle)scrollerStyle;
/// The content size inside a scroll view of a frame size.
+ (NSSize)contentSizeForFrameSize:(NSSize)fSize horizontalScrollerClass:(nullable Class)horizontalScrollerClass verticalScrollerClass:(nullable Class)verticalScrollerClass borderType:(NSBorderType)type controlSize:(NSControlSize)controlSize scrollerStyle:(NSScrollerStyle)scrollerStyle;
/// The frame size around a content size, in the form from before scroller classes: scrollers lie over the content, so only the border counts.
+ (NSSize)frameSizeForContentSize:(NSSize)cSize hasHorizontalScroller:(BOOL)hFlag hasVerticalScroller:(BOOL)vFlag borderType:(NSBorderType)type;
/// The content size inside a frame size, in the form from before scroller classes: only the border counts.
+ (NSSize)contentSizeForFrameSize:(NSSize)fSize hasHorizontalScroller:(BOOL)hFlag hasVerticalScroller:(BOOL)vFlag borderType:(NSBorderType)type;
/// The part of the document in view, in the document's coordinates.
@property (readonly) NSRect documentVisibleRect;
/// The size of the clip view.
@property (readonly) NSSize contentSize;
/// The view scrolled: the clip view's document view.
@property (nullable, strong) __kindof NSView *documentView;
/// The clip view the document shows through.
@property (strong) NSClipView *contentView;
/// The cursor over the document; the clip view's.
@property (nullable, strong) NSCursor *documentCursor;
/// The border drawn around the scroll view.
@property NSBorderType borderType;
/// The colour behind the document; the clip view's.
@property (copy) NSColor *backgroundColor API_UNAVAILABLE(macCatalyst);
/// Whether the clip view draws its background.
@property BOOL drawsBackground;
/// Whether there is a vertical scroller; one is made when it is set.
@property BOOL hasVerticalScroller;
/// Whether there is a horizontal scroller; one is made when it is set.
@property BOOL hasHorizontalScroller;
/// The vertical scroller.
@property (nullable, strong) NSScroller *verticalScroller;
/// The horizontal scroller.
@property (nullable, strong) NSScroller *horizontalScroller;
/// Whether a scroller hides when there is nothing to scroll.
@property BOOL autohidesScrollers;
/// How far an arrow or line step scrolls sideways.
@property CGFloat horizontalLineScroll;
/// How far an arrow or line step scrolls up or down.
@property CGFloat verticalLineScroll;
/// Both line scrolls; reading it gives the vertical one.
@property CGFloat lineScroll;
/// How much of a page stays in view when paging sideways.
@property CGFloat horizontalPageScroll;
/// How much of a page stays in view when paging up or down.
@property CGFloat verticalPageScroll;
/// Both page scrolls; reading it gives the vertical one.
@property CGFloat pageScroll;
/// Whether the document scrolls as a scroller is dragged; always here.
@property BOOL scrollsDynamically;
/// Lays out the clip view, the scrollers, the rulers and the header.
- (void)tile;
/// Makes the scrollers show where the clip view is.
- (void)reflectScrolledClipView:(NSClipView *)cView;
/// Scrolls by the event's deltas.
- (void)scrollWheel:(NSEvent *)event NS_SWIFT_NAME(scrollWheel(with:));
/// Whether the scrollers overlay the content or sit beside it.
@property NSScrollerStyle scrollerStyle;
/// The colouring of the scrollers' knobs.
@property NSScrollerKnobStyle scrollerKnobStyle;
/// Shows overlay scrollers briefly; nothing here.
- (void)flashScrollers;
/// Whether the content may bounce past its edges sideways; only kept.
@property NSScrollElasticity horizontalScrollElasticity;
/// Whether the content may bounce past its edges up and down; only kept.
@property NSScrollElasticity verticalScrollElasticity;
/// Whether a scroll that is mostly along one axis moves along that axis alone.
@property BOOL usesPredominantAxisScrolling;
/// Whether the user may zoom; the magnification can be set either way.
@property BOOL allowsMagnification;
/// How much the document is enlarged; kept between the minimum and the maximum.
@property CGFloat magnification;
/// The most the document may be enlarged.
@property CGFloat maxMagnification;
/// The least the document may be enlarged.
@property CGFloat minMagnification;
/// Magnifies so that the rectangle of the document fills the view, and centres it.
- (void)magnifyToFitRect:(NSRect)rect;
/// Magnifies about a point of the document, which stays where it is in the view.
- (void)setMagnification:(CGFloat)magnification centeredAtPoint:(NSPoint)point;
/// Adds a view that keeps its place along an axis as the document scrolls; here it is added to the scroll view itself.
- (void)addFloatingSubview:(NSView *)view forAxis:(NSEventGestureAxis)axis;
/// Whether the insets follow the window's toolbar and title bar; only kept.
@property BOOL automaticallyAdjustsContentInsets;
/// Space around the document that the content can scroll into; the clip view's.
@property NSEdgeInsets contentInsets;
/// Space between the edges and the scrollers; only kept.
@property NSEdgeInsets scrollerInsets;
/// Whether touches scroll the view.
@property (getter=isTouchScrollingEnabled) BOOL touchScrollingEnabled;
/// The fewest fingers that scroll the view by touch.
@property NSInteger minimumNumberOfTouchesForScrolling;
/// The most fingers that scroll the view by touch.
@property NSInteger maximumNumberOfTouchesForScrolling;

@end

/// Rulers of scroll views.
@interface NSScrollView (NSRulerSupport)
/// The class of the rulers scroll views make.
@property (class, null_resettable) Class rulerViewClass;
/// Whether the rulers the scroll view has are shown.
@property BOOL rulersVisible;
/// Whether there is a horizontal ruler; one is made when it is set.
@property BOOL hasHorizontalRuler;
/// Whether there is a vertical ruler; one is made when it is set.
@property BOOL hasVerticalRuler;
/// The horizontal ruler.
@property (strong, nullable) NSRulerView *horizontalRulerView;
/// The vertical ruler.
@property (strong, nullable) NSRulerView *verticalRulerView;
@end

/// The find bar of scroll views.
@interface NSScrollView (NSFindBarSupport)
/// Where the find bar goes; only kept.
@property NSScrollViewFindBarPosition findBarPosition;
/// The pan recognizer that scrolls the view, for other recognizers to be related to.
@property (readonly, strong) NSGestureRecognizer *scrollGestureForRelationships API_AVAILABLE(macos(27.0));
/// The pull-to-refresh controller of the view; setting one attaches it, nil removes it.
@property (nullable, strong) NSRefreshController *refreshController API_AVAILABLE(macos(27.0));
/// The find bar, placed along the top of the view while it is visible.
@property (nullable, strong) NSView *findBarView;
/// Whether the find bar shows.
@property (getter=isFindBarVisible) BOOL findBarVisible;
@end

/// Scrolling for views inside a scroll view.
@interface NSView (NSScrollViewSupport)
/// The nearest scroll view the view is in.
@property (readonly, strong, nullable) NSScrollView *enclosingScrollView;
/// Scrolls the nearest clip view the view is in so that a point of the view is at its origin.
- (void)scrollPoint:(NSPoint)point;
/// Scrolls the nearest clip view the view is in as little as shows a rectangle of the view; whether it moved.
- (BOOL)scrollRectToVisible:(NSRect)rect NS_SWIFT_NAME(scrollToVisible(_:));
/// Scrolls toward an event outside the view while dragging; no here.
- (BOOL)autoscroll:(NSEvent *)event NS_SWIFT_NAME(autoscroll(with:));
/// Changes a rectangle about to be scrolled into view; it is kept as it is.
- (NSRect)adjustScroll:(NSRect)newVisible;
/// Moves what is drawn in a rectangle; the view is drawn again here.
- (void)scrollRect:(NSRect)rect by:(NSSize)delta;
@end

NS_ASSUME_NONNULL_END

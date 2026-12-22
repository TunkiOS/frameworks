#import <Foundation/Foundation.h>
#import <AppKit/NSAppearance.h>
#import <QuartzCore/CALayer.h>
#import <AppKit/NSEvent.h>
#import <AppKit/NSResponder.h>
#import <AppKit/NSLayoutConstraint.h>
#import <AppKit/NSTrackingArea.h>
#import <AppKit/NSWindow.h>
#import <AppKit/NSPasteboard.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSDragging.h>
#import <AppKit/NSDraggingSession.h>
#import <AppKit/NSUserInterfaceItemIdentification.h>
#import <AppKit/NSAnimation.h>

@class NSBitmapImageRep;
@class NSTextSelectionManager;

NS_ASSUME_NONNULL_BEGIN

/// How a view resizes when its superview's size changes. The values combine.
/// A flexible margin or size takes a share of the change in proportion to
/// its current length; a view with none keeps its size and place.
typedef NS_OPTIONS(NSUInteger, NSAutoresizingMaskOptions) {
    /// The view keeps its size and place.
    NSViewNotSizable NS_SWIFT_NAME(notSizable) = 0,
    /// The margin at the low x edge is flexible.
    NSViewMinXMargin NS_SWIFT_NAME(minXMargin) = 1,
    /// The width is flexible.
    NSViewWidthSizable NS_SWIFT_NAME(width) = 2,
    /// The margin at the high x edge is flexible.
    NSViewMaxXMargin NS_SWIFT_NAME(maxXMargin) = 4,
    /// The margin at the low y edge is flexible.
    NSViewMinYMargin NS_SWIFT_NAME(minYMargin) = 8,
    /// The height is flexible.
    NSViewHeightSizable NS_SWIFT_NAME(height) = 16,
    /// The margin at the high y edge is flexible.
    NSViewMaxYMargin NS_SWIFT_NAME(maxYMargin) = 32,
} NS_SWIFT_NAME(NSView.AutoresizingMask);

/// A rectangle in a window with a coordinate system of its own, on which
/// events land. Views form a tree: each has one superview and any number of
/// subviews, drawn back to front, and the top of the tree is a window's
/// content view. This class keeps geometry, hierarchy, hit testing, layer
/// backing, autoresizing and the pending-work flags, and draws: displaying
/// a view sets up a graphics context over the window's backing bitmap, with
/// the view's coordinate system and a clip to its bounds, and sends drawRect:
/// to it and then to its subviews, back to front. A platform backend reads the
/// window's bitmap to show it.
NS_SWIFT_UI_ACTOR
@interface NSView : NSResponder <NSAppearanceCustomization>
/// Called after the resolved appearance changes.
- (void)viewDidChangeEffectiveAppearance API_AVAILABLE(macos(10.14));


/// Makes a view with the frame, whose bounds start at the origin.
- (instancetype)initWithFrame:(NSRect)frameRect NS_DESIGNATED_INITIALIZER;
/// Makes a view with an empty frame.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a view from an archive, such as a nib: its frame, flags, subviews and identifier.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

// MARK: Hierarchy

/// The subviews, back to front. Setting it replaces them.
@property (copy) NSArray<__kindof NSView *> *subviews;
/// Whether the view is the other one or inside it.
- (BOOL)isDescendantOf:(NSView *)view;
/// The closest view that holds both this one and the other, or nil.
- (nullable NSView *)ancestorSharedWithView:(NSView *)view NS_SWIFT_NAME(ancestorShared(with:));
/// Adds a view on top of the subviews, moving it from its old superview.
- (void)addSubview:(NSView *)view;
/// Adds a view above or below another subview, or at the front or back if that is nil.
- (void)addSubview:(NSView *)view positioned:(NSWindowOrderingMode)place relativeTo:(nullable NSView *)otherView;
/// Takes the view out of its superview.
- (void)removeFromSuperview;
/// Puts a view in place of one of the subviews.
- (void)replaceSubview:(NSView *)oldView with:(NSView *)newView;
/// Called before the view gets a new superview, or none.
- (void)viewWillMoveToSuperview:(nullable NSView *)newSuperview NS_SWIFT_NAME(viewWillMove(toSuperview:));
/// Called after the view has a new superview, or none.
- (void)viewDidMoveToSuperview;
/// Called before the view gets a new window, or none.
- (void)viewWillMoveToWindow:(nullable NSWindow *)newWindow NS_SWIFT_NAME(viewWillMove(toWindow:));
/// Called after the view has a new window, or none.
- (void)viewDidMoveToWindow;
/// Called after a subview was added.
- (void)didAddSubview:(NSView *)subview;
/// Called just before a subview is removed.
- (void)willRemoveSubview:(NSView *)subview;

/// A number to find the view by; negative one unless a subclass says otherwise.
@property (readonly) NSInteger tag;
/// This view or the first one below it, depth first, whose tag is the number.
- (nullable __kindof NSView *)viewWithTag:(NSInteger)tag NS_SWIFT_NAME(viewWithTag(_:));

// MARK: Geometry

/// The view's rectangle in its superview's coordinates, before any rotation.
@property NSRect frame;
/// Moves the frame, keeping its size.
- (void)setFrameOrigin:(NSPoint)newOrigin;
/// Resizes the frame, resizing the subviews that autoresize.
- (void)setFrameSize:(NSSize)newSize;
/// The angle in degrees, counterclockwise, the frame is turned about its origin.
@property CGFloat frameRotation;
/// The view's own rectangle: the part of its coordinate system its frame shows.
@property NSRect bounds;
/// Moves the bounds, keeping their size.
- (void)setBoundsOrigin:(NSPoint)newOrigin;
/// Resizes the bounds, which scales the contents against the frame.
- (void)setBoundsSize:(NSSize)newSize;
/// The angle in degrees the coordinate system is turned about the bounds origin.
@property CGFloat boundsRotation;
/// Moves the bounds origin so that the point is where the origin was.
- (void)translateOriginToPoint:(NSPoint)translation;
/// Scales the coordinate system by the factors.
- (void)scaleUnitSquareToSize:(NSSize)newUnitSize;
/// Turns the coordinate system by more degrees.
- (void)rotateByAngle:(CGFloat)angle NS_SWIFT_NAME(rotate(byDegrees:));
/// Whether the view or an ancestor has a frame or bounds rotation.
@property (getter=isRotatedFromBase, readonly) BOOL rotatedFromBase NS_SWIFT_NAME(isRotatedFromBase);
/// Whether the view or an ancestor has a rotation or a bounds scale other than one.
@property (getter=isRotatedOrScaledFromBase, readonly) BOOL rotatedOrScaledFromBase NS_SWIFT_NAME(isRotatedOrScaledFromBase);
/// Whether y grows downward, with the origin at the top left. No by default.
@property (readonly, getter=isFlipped) BOOL flipped NS_SWIFT_NAME(isFlipped);
/// Whether the view paints every pixel of its frame. No by default.
@property (readonly, getter=isOpaque) BOOL opaque NS_SWIFT_NAME(isOpaque);

// MARK: Hit testing and conversion

/// The deepest visible view at the point, in the superview's coordinates, or nil.
- (nullable NSView *)hitTest:(NSPoint)point;
/// Whether the point, in the view's coordinates, is inside the rectangle.
- (BOOL)mouse:(NSPoint)point inRect:(NSRect)rect NS_SWIFT_NAME(isMousePoint(_:in:));
/// Converts a point from another view's coordinates, or the window's if nil.
- (NSPoint)convertPoint:(NSPoint)point fromView:(nullable NSView *)view NS_SWIFT_NAME(convert(_:from:));
/// Converts a point to another view's coordinates, or the window's if nil.
- (NSPoint)convertPoint:(NSPoint)point toView:(nullable NSView *)view NS_SWIFT_NAME(convert(_:to:));
/// Converts a size from another view's coordinates.
- (NSSize)convertSize:(NSSize)size fromView:(nullable NSView *)view NS_SWIFT_NAME(convert(_:from:));
/// Converts a size to another view's coordinates.
- (NSSize)convertSize:(NSSize)size toView:(nullable NSView *)view NS_SWIFT_NAME(convert(_:to:));
/// Converts a rectangle from another view's coordinates; the result is the box around the converted corners.
- (NSRect)convertRect:(NSRect)rect fromView:(nullable NSView *)view NS_SWIFT_NAME(convert(_:from:));
/// Converts a rectangle to another view's coordinates; the result is the box around the converted corners.
- (NSRect)convertRect:(NSRect)rect toView:(nullable NSView *)view NS_SWIFT_NAME(convert(_:to:));

// MARK: Appearance and layer

/// Whether the view and its subviews are left out of display and hit tests.
@property (getter=isHidden) BOOL hidden NS_SWIFT_NAME(isHidden);
/// Whether the view or one of its ancestors is hidden.
@property (readonly, getter=isHiddenOrHasHiddenAncestor) BOOL hiddenOrHasHiddenAncestor NS_SWIFT_NAME(isHiddenOrHasHiddenAncestor);
/// The opacity from 0 to 1, passed to the layer.
@property CGFloat alphaValue;
/// Whether the view is backed by a layer. Turning it on makes a backing layer if there is none; turning it off drops the layer.
@property BOOL wantsLayer;
/// The layer the view is backed by, nil until the view wants one. A layer set here replaces the backing one; either takes the view's frame, visibility and opacity.
@property (nullable, strong) CALayer *layer;
/// Makes the layer that backs the view; a subclass returns another kind.
- (CALayer *)makeBackingLayer;

// MARK: Autoresizing

/// How the view resizes when its superview does.
@property NSAutoresizingMaskOptions autoresizingMask;
/// Whether the subviews resize when this view's size changes. Yes by default.
@property BOOL autoresizesSubviews;
/// Resizes each subview according to its mask after this view changed size.
- (void)resizeSubviewsWithOldSize:(NSSize)oldSize NS_SWIFT_NAME(resizeSubviews(withOldSize:));
/// Resizes this view according to its mask after its superview changed size.
- (void)resizeWithOldSuperviewSize:(NSSize)oldSize NS_SWIFT_NAME(resize(withOldSuperviewSize:));
/// Whether the view's autoresizing mask places it, rather than constraints. A view with constraints of its own sets this to no.
@property BOOL translatesAutoresizingMaskIntoConstraints;

// MARK: Layout and display

/// Whether the view's subviews need to be laid out.
@property BOOL needsLayout;
/// Lays out the subviews; clears the mark. A subclass lays out its own.
- (void)layout;
/// Lays out this view if it is marked, then each view below it that is, outer ones first.
- (void)layoutSubtreeIfNeeded;
/// Whether the view needs to draw again. Only a view in a window can be marked.
@property BOOL needsDisplay;
/// Marks part of the view as needing to draw again; the marked parts add up, and only a view in a window can be marked.
- (void)setNeedsDisplayInRect:(NSRect)invalidRect NS_SWIFT_NAME(setNeedsDisplay(_:));
/// Draws the dirty rectangle; nothing here, for subclasses to override. The current context is set up for the view: its coordinates, flipping if the view is flipped, and a clip to the bounds.
- (void)drawRect:(NSRect)dirtyRect NS_SWIFT_NAME(draw(_:));
/// Called before drawing, once the layout is done.
- (void)viewWillDraw;
/// Draws the view and its subviews, and what is behind them, into the window's backing bitmap if the window is visible, clearing the marks.
- (void)display;
/// Draws the marked parts of the view and the views below it into the window's backing bitmap if the window is visible.
- (void)displayIfNeeded;


// MARK: Tracking

/// The tracking areas, in the order they were added.
@property (readonly, copy) NSArray<NSTrackingArea *> *trackingAreas;
/// Adds a tracking area.
- (void)addTrackingArea:(NSTrackingArea *)trackingArea;
/// Removes a tracking area.
- (void)removeTrackingArea:(NSTrackingArea *)trackingArea;
/// Called when the areas should be recomputed; a subclass removes and re-adds its own.
- (void)updateTrackingAreas;

// MARK: Events

/// Whether a click that activates the window is also delivered to the view; no by default.
- (BOOL)acceptsFirstMouse:(nullable NSEvent *)event NS_SWIFT_NAME(acceptsFirstMouse(for:));

@end

/// References the system declares as not retained (assign, unsafe_unretained or weak). Here each
/// reads nil once its object is gone, where an assign reference of the system would dangle.
@interface NSView (UnretainedReferences)

/// The window the view is in, or nil if its tree is not in one. The view does not keep the window alive.
@property (nullable, readonly, unsafe_unretained) NSWindow *window;
/// The view this one is a subview of. The view does not keep it alive.
@property (nullable, readonly, unsafe_unretained) NSView *superview;

@end

/// Drawing a part of a view, drawing into it from outside, and snapshots.
@interface NSView (NSViewDrawing)

/// Draws the part of the view inside the rectangle, in the view's coordinates, if the window is visible.
- (void)displayRect:(NSRect)rect;
/// Draws the part of the view inside the rectangle only where it is marked.
- (void)displayIfNeededInRect:(NSRect)rect NS_SWIFT_NAME(displayIfNeeded(_:));
/// Whether the view can be drawn in: it is in a window.
@property (readonly) BOOL canDraw;
/// The part of the bounds inside its ancestors' bounds, in the view's coordinates.
@property (readonly) NSRect visibleRect;
/// Whether the rectangle overlaps the part being drawn; always yes outside a draw.
- (BOOL)needsToDrawRect:(NSRect)rect NS_SWIFT_NAME(needsToDraw(_:));
/// Makes a context over the window's backing bitmap current, with this view's coordinates and a clip to its bounds, saving the previous context. Nothing happens for a view with no window. Must be matched by unlockFocus.
- (void)lockFocus;
/// Ends what lockFocus began and makes the previous context current again.
- (void)unlockFocus;
/// A bitmap that holds the rectangle of the view, in the view's coordinates, at the window's scale, or nil if the rectangle is empty. Fill it with cacheDisplayInRect:toBitmapImageRep:.
- (nullable NSBitmapImageRep *)bitmapImageRepForCachingDisplayInRect:(NSRect)rect NS_SWIFT_NAME(bitmapImageRepForCachingDisplay(in:));
/// Draws the rectangle of the view and its subviews into the bitmap, which should come from bitmapImageRepForCachingDisplayInRect:. The window need not be visible.
- (void)cacheDisplayInRect:(NSRect)rect toBitmapImageRep:(NSBitmapImageRep *)bitmapImageRep NS_SWIFT_NAME(cacheDisplay(in:to:));

@end

/// Auto Layout: constraints on the views of a tree, anchors to make them from,
/// intrinsic sizes and the priorities that weigh them.
@interface NSView (NSViewLayout)

/// The anchors of the view's edges, centers and sizes.
@property (readonly, strong) NSLayoutXAxisAnchor *leadingAnchor;
@property (readonly, strong) NSLayoutXAxisAnchor *trailingAnchor;
@property (readonly, strong) NSLayoutXAxisAnchor *leftAnchor;
@property (readonly, strong) NSLayoutXAxisAnchor *rightAnchor;
@property (readonly, strong) NSLayoutYAxisAnchor *topAnchor;
@property (readonly, strong) NSLayoutYAxisAnchor *bottomAnchor;
@property (readonly, strong) NSLayoutDimension *widthAnchor;
@property (readonly, strong) NSLayoutDimension *heightAnchor;
@property (readonly, strong) NSLayoutXAxisAnchor *centerXAnchor;
@property (readonly, strong) NSLayoutYAxisAnchor *centerYAnchor;
@property (readonly, strong) NSLayoutYAxisAnchor *firstBaselineAnchor;
@property (readonly, strong) NSLayoutYAxisAnchor *lastBaselineAnchor;

/// The constraints held by this view: those between it and its descendants, or among them.
@property (readonly, copy) NSArray<NSLayoutConstraint *> *constraints;
/// Adds a constraint; the view must be the nearest one that holds all the items it names.
- (void)addConstraint:(NSLayoutConstraint *)constraint;
/// Adds each constraint.
- (void)addConstraints:(NSArray<NSLayoutConstraint *> *)constraints;
/// Removes a constraint.
- (void)removeConstraint:(NSLayoutConstraint *)constraint;
/// Removes each constraint.
- (void)removeConstraints:(NSArray<NSLayoutConstraint *> *)constraints;
/// Lets this view and each below it refresh its constraints if they need it.
- (void)updateConstraintsForSubtreeIfNeeded;
/// Called when the view's constraints should be refreshed; a subclass adds its own, then calls super.
- (void)updateConstraints;
/// Whether `updateConstraints` should run before the next layout.
@property BOOL needsUpdateConstraints;
/// Whether the class needs Auto Layout; no by default.
@property (readonly, class) BOOL requiresConstraintBasedLayout;

/// The rectangle that constraints align, for a frame; the frame less the alignment insets.
- (NSRect)alignmentRectForFrame:(NSRect)frame;
/// The frame for an alignment rectangle.
- (NSRect)frameForAlignmentRect:(NSRect)alignmentRect;
/// The insets between the frame and the alignment rectangle; zero by default.
@property (readonly) NSEdgeInsets alignmentRectInsets;
/// The distance from the top of the alignment rectangle to the first baseline; zero by default.
@property (readonly) CGFloat firstBaselineOffsetFromTop;
/// The distance from the last baseline to the bottom of the alignment rectangle; zero by default.
@property (readonly) CGFloat lastBaselineOffsetFromBottom;
/// The same as `lastBaselineOffsetFromBottom`.
@property (readonly) CGFloat baselineOffsetFromBottom;

/// The size the view wants when nothing else decides; -1 in a direction for none.
@property (readonly) NSSize intrinsicContentSize;
/// Tells the layout that `intrinsicContentSize` changed.
- (void)invalidateIntrinsicContentSize;
/// How strongly the view resists being larger than its intrinsic size, in a direction.
- (NSLayoutPriority)contentHuggingPriorityForOrientation:(NSLayoutConstraintOrientation)orientation;
/// Sets how strongly the view resists being larger than its intrinsic size.
- (void)setContentHuggingPriority:(NSLayoutPriority)priority forOrientation:(NSLayoutConstraintOrientation)orientation;
/// How strongly the view resists being smaller than its intrinsic size, in a direction.
- (NSLayoutPriority)contentCompressionResistancePriorityForOrientation:(NSLayoutConstraintOrientation)orientation;
/// Sets how strongly the view resists being smaller than its intrinsic size.
- (void)setContentCompressionResistancePriority:(NSLayoutPriority)priority forOrientation:(NSLayoutConstraintOrientation)orientation;
/// Whether the intrinsic width takes part in the layout; yes by default.
@property (getter=isHorizontalContentSizeConstraintActive) BOOL horizontalContentSizeConstraintActive;
/// Whether the intrinsic height takes part in the layout; yes by default.
@property (getter=isVerticalContentSizeConstraintActive) BOOL verticalContentSizeConstraintActive;
/// The smallest size the view's constraints allow, or its intrinsic size.
@property (readonly) NSSize fittingSize;

/// The constraints that determine the view's size or position in one direction.
- (NSArray<NSLayoutConstraint *> *)constraintsAffectingLayoutForOrientation:(NSLayoutConstraintOrientation)orientation;
/// Whether the constraints leave the view's frame undecided; only a view in a window says so.
@property (readonly) BOOL hasAmbiguousLayout;
/// Tries another solution of an ambiguous layout; nothing, here.
- (void)exerciseAmbiguityInLayout;

/// Adds a layout guide to the view.
- (void)addLayoutGuide:(NSLayoutGuide *)guide;
/// Removes a layout guide.
- (void)removeLayoutGuide:(NSLayoutGuide *)guide;
/// The view's layout guides.
@property (readonly, copy) NSArray<NSLayoutGuide *> *layoutGuides;

@end

@interface NSView (NSSafeAreas)
/// How far content should stay from each edge: the extra insets given, and
/// the part of the superview's safe area edges the view overlaps.
@property (readonly) NSEdgeInsets safeAreaInsets;
/// Insets added to the safe area.
@property NSEdgeInsets additionalSafeAreaInsets;
/// A guide over the bounds inside the safe area insets.
@property (readonly, strong) NSLayoutGuide *safeAreaLayoutGuide;
/// The bounds inside the safe area insets.
@property (readonly) NSRect safeAreaRect;
/// A guide over the safe area inside the standard 20-point margins.
@property (readonly, strong) NSLayoutGuide *layoutMarginsGuide;
@end

@class CIFilter, NSCursor, NSGestureRecognizer, NSImage, NSMenu, NSMenuItem, NSPasteboard, NSScreen, NSShadow;

@interface NSView (NSViewDisplay)
/// Gives the rectangles being drawn: the dirty rectangle while drawRect: runs, none otherwise.
- (void)getRectsBeingDrawn:(const NSRect * _Nullable * _Nullable)rects count:(nullable NSInteger *)count;
/// Whether drawing is clipped to the view's bounds; yes.
@property (readonly) BOOL wantsDefaultClipping;
/// Called when the view, or an ancestor, is hidden; nothing here.
- (void)viewDidHide API_AVAILABLE(macos(10.5));
/// Called when the view, or an ancestor, is shown again; nothing here.
- (void)viewDidUnhide API_AVAILABLE(macos(10.5));
/// Puts the subviews in the order the function gives: it answers ascending when the first goes behind the second.
- (void)sortSubviewsUsingFunction:(NSComparisonResult (NS_NOESCAPE *)(__kindof NSView *, __kindof NSView *, void * _Nullable))compare context:(nullable void *)context;
/// Takes the view out of its superview, like removeFromSuperview.
- (void)removeFromSuperviewWithoutNeedingDisplay;
/// Called when the backing scale or colour space changes; nothing here.
- (void)viewDidChangeBackingProperties API_AVAILABLE(macos(10.7));
/// Whether a frame change posts NSViewFrameDidChangeNotification; yes at first.
@property BOOL postsFrameChangedNotifications;
/// Whether a bounds change posts NSViewBoundsDidChangeNotification; yes at first.
@property BOOL postsBoundsChangedNotifications;
/// The rectangle with its edges moved onto whole backing pixels by the options.
- (NSRect)backingAlignedRect:(NSRect)rect options:(NSAlignmentOptions)options API_AVAILABLE(macos(10.7));
/// The rectangle with its edges moved to the nearest whole backing pixels.
- (NSRect)centerScanRect:(NSRect)rect;
/// The point in backing pixels.
- (NSPoint)convertPointToBacking:(NSPoint)point NS_SWIFT_NAME(convertToBacking(_:)) API_AVAILABLE(macos(10.7));
/// The point in the view's coordinates, from backing pixels.
- (NSPoint)convertPointFromBacking:(NSPoint)point NS_SWIFT_NAME(convertFromBacking(_:)) API_AVAILABLE(macos(10.7));
/// The size in backing pixels.
- (NSSize)convertSizeToBacking:(NSSize)size NS_SWIFT_NAME(convertToBacking(_:)) API_AVAILABLE(macos(10.7));
/// The size in the view's coordinates, from backing pixels.
- (NSSize)convertSizeFromBacking:(NSSize)size NS_SWIFT_NAME(convertFromBacking(_:)) API_AVAILABLE(macos(10.7));
/// The rectangle in backing pixels.
- (NSRect)convertRectToBacking:(NSRect)rect NS_SWIFT_NAME(convertToBacking(_:)) API_AVAILABLE(macos(10.7));
/// The rectangle in the view's coordinates, from backing pixels.
- (NSRect)convertRectFromBacking:(NSRect)rect NS_SWIFT_NAME(convertFromBacking(_:)) API_AVAILABLE(macos(10.7));
/// The point in the coordinates of the view's layer.
- (NSPoint)convertPointToLayer:(NSPoint)point NS_SWIFT_NAME(convertToLayer(_:)) API_AVAILABLE(macos(10.7));
/// The point in the view's coordinates, from its layer's.
- (NSPoint)convertPointFromLayer:(NSPoint)point NS_SWIFT_NAME(convertFromLayer(_:)) API_AVAILABLE(macos(10.7));
/// The size in the coordinates of the view's layer.
- (NSSize)convertSizeToLayer:(NSSize)size NS_SWIFT_NAME(convertToLayer(_:)) API_AVAILABLE(macos(10.7));
/// The size in the view's coordinates, from its layer's.
- (NSSize)convertSizeFromLayer:(NSSize)size NS_SWIFT_NAME(convertFromLayer(_:)) API_AVAILABLE(macos(10.7));
/// The rectangle in the coordinates of the view's layer.
- (NSRect)convertRectToLayer:(NSRect)rect NS_SWIFT_NAME(convertToLayer(_:)) API_AVAILABLE(macos(10.7));
/// The rectangle in the view's coordinates, from its layer's.
- (NSRect)convertRectFromLayer:(NSRect)rect NS_SWIFT_NAME(convertFromLayer(_:)) API_AVAILABLE(macos(10.7));
/// Locking focus is not supported; no.
- (BOOL)lockFocusIfCanDraw API_DEPRECATED("To draw, subclass NSView and implement -drawRect:; AppKit's automatic deferred display mechanism will call -drawRect: as necessary to display the view.", macos(10.0,10.14));
/// The view drawing now, if any.
@property (class, readonly, nullable, strong) NSView *focusView NS_SWIFT_NAME(focusView);
/// Draws the marked parts, like displayIfNeeded.
- (void)displayIfNeededIgnoringOpacity;
/// Draws the rectangle, like displayRect:.
- (void)displayRectIgnoringOpacity:(NSRect)rect NS_SWIFT_NAME(displayIgnoringOpacity(_:));
/// Draws the marked parts in the rectangle, like displayIfNeededInRect:.
- (void)displayIfNeededInRectIgnoringOpacity:(NSRect)rect NS_SWIFT_NAME(displayIfNeededIgnoringOpacity(_:));
/// Marks the view to draw again after content in the rectangle moved by the offset.
- (void)translateRectsNeedingDisplayInRect:(NSRect)clipRect by:(NSSize)delta API_AVAILABLE(macos(10.5));
/// Whether a click needs a panel to become key; no.
@property (readonly) BOOL needsPanelToBecomeKey;
/// Whether dragging the view moves its window; no.
@property (readonly) BOOL mouseDownCanMoveWindow;
/// Whether the view gets touch events.
@property BOOL acceptsTouchEvents API_DEPRECATED("Use allowedTouchTypes instead", macos(10.6,10.12.2));
/// Whether the view gets resting touches.
@property BOOL wantsRestingTouches API_AVAILABLE(macos(10.6));
/// When the layer redraws; on setNeedsDisplay at first.
@property NSViewLayerContentsRedrawPolicy layerContentsRedrawPolicy API_AVAILABLE(macos(10.6));
/// Where the layer's contents sit when the size changes.
@property NSViewLayerContentsPlacement layerContentsPlacement API_AVAILABLE(macos(10.6));
/// Whether the view fills its layer in updateLayer rather than drawRect:; no.
@property (readonly) BOOL wantsUpdateLayer API_AVAILABLE(macos(10.8));
/// Fills the layer; nothing here.
- (void)updateLayer API_AVAILABLE(macos(10.8));
/// Whether the subviews draw into this view's layer.
@property BOOL canDrawSubviewsIntoLayer API_AVAILABLE(macos(10.9));
/// Whether the layer may use Core Image filters.
@property BOOL layerUsesCoreImageFilters API_AVAILABLE(macos(10.9));
/// The filter compositing the view over what is behind it, also given to the layer.
@property (nullable, strong) CIFilter *compositingFilter API_AVAILABLE(macos(10.5));
/// The filters applied to the view's content, also given to the layer.
@property (copy) NSArray<__kindof CIFilter *> *contentFilters API_AVAILABLE(macos(10.5));
/// The shadow the view casts.
@property (nullable, copy) NSShadow *shadow API_AVAILABLE(macos(10.5));
/// Whether the view clips its content and subviews to its bounds; follows the layer's masking when there is one.
@property BOOL clipsToBounds API_AVAILABLE(macos(10.9));
/// Called before a live resize; nothing here.
- (void)viewWillStartLiveResize;
/// Called after a live resize; nothing here.
- (void)viewDidEndLiveResize;
/// Whether a live resize is going on.
@property (readonly) BOOL inLiveResize;
/// Whether the view lays out left to right or right to left; inherited from the application when not set.
@property NSUserInterfaceLayoutDirection userInterfaceLayoutDirection API_AVAILABLE(macos(10.8));
/// Makes a recycled view look new: shown and opaque.
- (void)prepareForReuse API_AVAILABLE(macos(10.7));
/// The menu item the view is in; none.
@property (nullable, readonly, strong) NSMenuItem *enclosingMenuItem API_AVAILABLE(macos(10.5));
/// Whether an OpenGL surface uses the full backing resolution.
@property BOOL wantsBestResolutionOpenGLSurface API_DEPRECATED("Use NSOpenGLView instead.", macos(10.7,10.14));
/// Whether an OpenGL surface may hold extended range colour.
@property BOOL wantsExtendedDynamicRangeOpenGLSurface API_DEPRECATED("Use NSOpenGLView instead.", macos(10.11,10.14));
@end

@interface NSView (NSKeyboardUI)
/// Offers the key equivalent to the shown subviews, front to back; whether one took it.
- (BOOL)performKeyEquivalent:(NSEvent *)event NS_SWIFT_NAME(performKeyEquivalent(with:));
/// Whether the view can take keyboard focus: it accepts first responder and is not hidden.
@property (readonly) BOOL canBecomeKeyView;
/// Marks the focus ring to draw again.
- (void)setKeyboardFocusRingNeedsDisplayInRect:(NSRect)rect NS_SWIFT_NAME(setKeyboardFocusRingNeedsDisplay(_:));
/// The kind of focus ring the view draws.
@property NSFocusRingType focusRingType;
/// The kind of focus ring views draw unless told otherwise: the default.
@property (class, readonly) NSFocusRingType defaultFocusRingType;
/// The menu for a click: the view's menu.
- (nullable NSMenu *)menuForEvent:(NSEvent *)event;
@end

@interface NSView (NSToolTipSupport)
/// The text shown when the pointer rests on the view.
@property (nullable, copy) NSString *toolTip;
/// Adds a tooltip rectangle; there is no tooltip service, so its tag is 0.
- (NSToolTipTag)addToolTipRect:(NSRect)rect owner:(id)owner userData:(nullable void *)data;
/// Removes a tooltip rectangle.
- (void)removeToolTip:(NSToolTipTag)tag;
/// Removes the tooltip and the tooltip rectangles.
- (void)removeAllToolTips;
@end

@interface NSView (NSTrackingRectSupport)
/// Adds a cursor rectangle; the cursor is not changed here.
- (void)addCursorRect:(NSRect)rect cursor:(NSCursor *)object;
/// Removes a cursor rectangle.
- (void)removeCursorRect:(NSRect)rect cursor:(NSCursor *)object;
/// Removes the cursor rectangles.
- (void)discardCursorRects;
/// Sets the cursor rectangles up again; nothing here.
- (void)resetCursorRects;
/// Adds a rectangle that sends the owner mouseEntered: and mouseExited:, and returns its tag.
- (NSTrackingRectTag)addTrackingRect:(NSRect)rect owner:(id)owner userData:(nullable void *)data assumeInside:(BOOL)flag;
/// Removes the tracking rectangle with the tag.
- (void)removeTrackingRect:(NSTrackingRectTag)tag;
@end

@interface NSView (NSDrag)
/// The pasteboard types the view takes in drops.
@property (readonly, copy) NSArray<NSPasteboardType> *registeredDraggedTypes;
/// Adds pasteboard types the view takes in drops.
- (void)registerForDraggedTypes:(NSArray<NSPasteboardType> *)newTypes NS_SWIFT_NAME(registerForDraggedTypes(_:));
/// Takes no more drops.
- (void)unregisterDraggedTypes;
@end

@interface NSView (NSFullScreenMode)
/// Makes the view fill its window, which fills the screen.
- (BOOL)enterFullScreenMode:(NSScreen *)screen withOptions:(nullable NSDictionary<NSViewFullScreenModeOptionKey, id> *)options API_AVAILABLE(macos(10.5));
/// Puts the view and its window back.
- (void)exitFullScreenModeWithOptions:(nullable NSDictionary<NSViewFullScreenModeOptionKey, id> *)options API_AVAILABLE(macos(10.5));
/// Whether the view fills the screen.
@property (getter=isInFullScreenMode, readonly) BOOL inFullScreenMode API_AVAILABLE(macos(10.5));
@end

@interface NSView (NSGestureRecognizer)
/// The recognizers attached to the view.
@property (copy) NSArray<__kindof NSGestureRecognizer *> *gestureRecognizers API_AVAILABLE(macos(10.10));
/// Attaches a recognizer, taking it from any other view.
- (void)addGestureRecognizer:(NSGestureRecognizer *)gestureRecognizer API_AVAILABLE(macos(10.10));
/// Detaches a recognizer.
- (void)removeGestureRecognizer:(NSGestureRecognizer *)gestureRecognizer API_AVAILABLE(macos(10.10));
@end

/// Members the SDK deprecated before Swift could call them; written in Objective-C.
@interface NSView (NSViewDeprecated)
/// The point in the window's coordinates.
- (NSPoint)convertPointToBase:(NSPoint)point API_DEPRECATED("", macos(10.5,10.7));
/// The point in the view's coordinates, from the window's.
- (NSPoint)convertPointFromBase:(NSPoint)point API_DEPRECATED("", macos(10.5,10.7));
/// The rectangle in the window's coordinates.
- (NSRect)convertRectToBase:(NSRect)rect API_DEPRECATED("", macos(10.5,10.7));
/// The rectangle in the view's coordinates, from the window's.
- (NSRect)convertRectFromBase:(NSRect)rect API_DEPRECATED("", macos(10.5,10.7));
/// Drags the image with the pasteboard's data until the button comes up, telling the source and the destinations under the pointer.
- (void)dragImage:(NSImage *)image at:(NSPoint)viewLocation offset:(NSSize)initialOffset event:(NSEvent *)event pasteboard:(NSPasteboard *)pboard source:(id)sourceObj slideBack:(BOOL)slideFlag API_DEPRECATED("Use -beginDraggingSessionWithItems:event:source: instead", macos(10.0,10.7));
/// Drags a file from a rectangle of the view, as a file URL on the drag pasteboard; yes when the drag ran.
- (BOOL)dragFile:(NSString *)filename fromRect:(NSRect)rect slideBack:(BOOL)flag event:(NSEvent *)event API_DEPRECATED("Use -beginDraggingSessionWithItems:event:source: instead", macos(10.0,10.13));
/// Drags a promise of files of the types from a rectangle of the view; yes when the drag ran.
- (BOOL)dragPromisedFilesOfTypes:(NSArray<NSString *> *)typeArray fromRect:(NSRect)rect source:(id)sourceObject slideBack:(BOOL)flag event:(NSEvent *)event API_DEPRECATED("Use -beginDraggingSessionWithItems:event:source: with an NSFilePromiseProvider instead", macos(10.0,10.13));
/// The size in the window's coordinates.
- (NSSize)convertSizeToBase:(NSSize)size API_DEPRECATED("", macos(10.5,10.7));
/// The size in the view's coordinates, from the window's.
- (NSSize)convertSizeFromBase:(NSSize)size API_DEPRECATED("", macos(10.5,10.7));
/// Mnemonics do nothing on the Mac: no.
- (BOOL)performMnemonic:(NSString *)string API_DEPRECATED("This has always returned NO and had no effect on macOS", macos(10.0,10.8));
/// Whether the view should draw in colour: yes.
- (BOOL)shouldDrawColor API_DEPRECATED("This method no longer does anything", macos(10.0,10.10));
/// The graphics state of the view: 0, as views keep none.
- (NSInteger)gState API_DEPRECATED("", macos(10.0,10.10));
/// Does nothing.
- (void)allocateGState API_DEPRECATED("", macos(10.0,10.10));
/// Does nothing.
- (oneway void)releaseGState API_DEPRECATED("", macos(10.0,10.10));
/// Does nothing.
- (void)setUpGState API_DEPRECATED("", macos(10.0,10.10));
/// Does nothing.
- (void)renewGState API_DEPRECATED("", macos(10.0,10.10));
/// Makes the context current with the view's coordinates and clip, as lockFocus does for the window; yes.
- (BOOL)lockFocusIfCanDrawInContext:(NSGraphicsContext *)context API_DEPRECATED("Use -[NSView displayRectIgnoringOpacity:inContext:] to draw a view subtree into a graphics context.", macos(10.4,10.13));
@end

/// The key view loop, whose links do not retain the views, which Swift cannot write; in Objective-C.
@interface NSView (NSKeyViewLoop)
/// The view the Tab key goes to next; setting it makes this view the other's previous key view.
@property (nullable, assign) NSView *nextKeyView NS_SWIFT_NAME(nextKeyView);
/// The view whose next key view this one is.
@property (nullable, readonly, assign) NSView *previousKeyView NS_SWIFT_NAME(previousKeyView);
/// The first view along the key view loop, from the next key view, that can become key; nil when the loop comes round without one.
@property (nullable, readonly, assign) NSView *nextValidKeyView NS_SWIFT_NAME(nextValidKeyView);
/// The first view back along the key view loop, from the previous key view, that can become key; nil when the loop comes round without one.
@property (nullable, readonly, assign) NSView *previousValidKeyView NS_SWIFT_NAME(previousValidKeyView);
@end

/// Members of the view kept as state, or drawn into a context given.
@interface NSView (NSViewAdditions) <NSUserInterfaceItemIdentification, NSDraggingDestination>
/// The rotation of the frame about its center, in degrees; setting it moves the origin so the center stays.
@property CGFloat frameCenterRotation API_AVAILABLE(macos(10.5));
/// Whether the view may draw on a thread of its own; no until set.
@property BOOL canDrawConcurrently API_AVAILABLE(macos(10.6));
/// Draws the rectangle of the view and its subviews into the context, whether or not the view is opaque.
- (void)displayRectIgnoringOpacity:(NSRect)rect inContext:(NSGraphicsContext *)context NS_SWIFT_NAME(displayIgnoringOpacity(_:in:));
/// Whether a click should leave the window where it is in the order until the mouse comes up; no.
- (BOOL)shouldDelayWindowOrderingForEvent:(NSEvent *)event;
/// The filters for what is behind the view; none until set.
@property (copy) NSArray<__kindof CIFilter *> *backgroundFilters API_AVAILABLE(macos(10.5));
/// The menu views of this class show by default; none.
@property (class, readonly, nullable, strong) NSMenu *defaultMenu;
/// Told before the view's context menu opens.
- (void)willOpenMenu:(NSMenu *)menu withEvent:(NSEvent *)event API_AVAILABLE(macos(10.11));
/// Told after the view's context menu closed.
- (void)didCloseMenu:(NSMenu *)menu withEvent:(nullable NSEvent *)event API_AVAILABLE(macos(10.11));
/// Whether the view keeps its drawing during a live resize; no.
@property (readonly) BOOL preservesContentDuringLiveResize;
/// The rectangle kept during a live resize; empty, as nothing is kept.
@property (readonly) NSRect rectPreservedDuringLiveResize;
/// The rectangles a live resize uncovered: the whole bounds, as one rectangle.
- (void)getRectsExposedDuringLiveResize:(NSRect[_Nonnull 4])exposedRects count:(NSInteger *)count;
/// The rectangle a smart zoom at the point should show; empty, for no particular part.
- (NSRect)rectForSmartMagnificationAtPoint:(NSPoint)location inRect:(NSRect)visibleRect API_AVAILABLE(macos(10.8));
/// Whether views of the class can scroll without drawing again: yes unless the class overrides lockFocus.
@property (class, readonly, getter=isCompatibleWithResponsiveScrolling) BOOL compatibleWithResponsiveScrolling API_AVAILABLE(macos(10.9));
/// Notes the rectangle the view should have ready to show.
- (void)prepareContentInRect:(NSRect)rect API_AVAILABLE(macos(10.9));
/// The rectangle the view has ready to show; empty until prepared.
@property NSRect preparedContentRect API_AVAILABLE(macos(10.9));
/// Whether the view's drawing may blend with what is behind it; no.
@property (readonly) BOOL allowsVibrancy API_AVAILABLE(macos(10.10));
/// Draws the shape of the focus ring: the view's bounds.
- (void)drawFocusRingMask API_AVAILABLE(macos(10.7));
/// The rectangle the focus ring takes; empty for a plain view.
@property (readonly) NSRect focusRingMaskBounds API_AVAILABLE(macos(10.7));
/// The shape of the focus ring changed; it is drawn again.
- (void)noteFocusRingMaskChanged API_AVAILABLE(macos(10.7));
/// Shows the dictionary entry for the text; nothing is shown here.
- (void)showDefinitionForAttributedString:(nullable NSAttributedString *)attrString atPoint:(NSPoint)textBaselineOrigin API_AVAILABLE(macos(10.6));
/// Shows the dictionary entry for a range of the text; nothing is shown here.
- (void)showDefinitionForAttributedString:(nullable NSAttributedString *)attrString range:(NSRange)targetRange options:(nullable NSDictionary<NSDefinitionOptionKey, id> *)options baselineOriginProvider:(NSPoint (^ _Nullable)(NSRange adjustedRange))originProvider API_AVAILABLE(macos(10.6));
/// Whether the view is drawing for a find indicator; no.
@property (getter=isDrawingFindIndicator, readonly) BOOL drawingFindIndicator API_AVAILABLE(macos(10.7));
/// How the view's gestures share events with its superviews'; automatic until set.
@property NSViewExclusiveGestureBehavior exclusiveGestureBehavior API_AVAILABLE(macos(27.0));
/// The corners the view asks for; none for a plain view, which subclasses override.
@property (readonly, nullable, copy) NSViewCornerConfiguration *cornerConfiguration API_AVAILABLE(macos(27.0));
/// The radii the configuration gives the corners, worked out once and kept until invalidated; nil without a configuration.
@property (readonly, nullable, copy) NSViewCornerRadii *effectiveCornerRadii API_AVAILABLE(macos(27.0));
/// Told when the effective corner radii changed.
- (void)viewDidChangeEffectiveCornerRadii API_AVAILABLE(macos(27.0));
/// Drops the kept radii of the view and its subviews, to be worked out again.
- (void)invalidateCornerConfiguration API_AVAILABLE(macos(27.0));
/// Whether controls in the view should use their compact sizes; no until set.
@property BOOL prefersCompactControlSizeMetrics API_AVAILABLE(macos(26.0));
/// A display link that sends the selector to the target once a frame.
- (CADisplayLink *)displayLinkWithTarget:(id)target selector:(SEL)selector NS_SWIFT_NAME(displayLink(target:selector:));
/// The writing tools coordinator of the view; none until set.
@property (nullable) NSWritingToolsCoordinator *writingToolsCoordinator;
/// The candidate list item of the view's Touch Bar; none for a plain view.
@property (nullable, readonly, strong) NSCandidateListTouchBarItem *candidateListTouchBarItem API_AVAILABLE(macos(10.12.2));
/// The text selection manager of the view; none until set.
@property (nullable, strong) NSTextSelectionManager *textSelectionManager API_AVAILABLE(macos(27.0));
/// A name that tells the view apart; none until set.
@property (nullable, copy) NSUserInterfaceItemIdentifier identifier;
@end

/// Animating the view's changes; here they apply at once, and the animations are only kept.
@interface NSView (NSAnimation) <NSAnimatablePropertyContainer>
@end

/// Printing and writing the view's drawing out as PDF or EPS.
@interface NSView (NSPrinting)
/// Writes the rectangle's drawing to the pasteboard as EPS.
- (void)writeEPSInsideRect:(NSRect)rect toPasteboard:(NSPasteboard *)pasteboard;
/// The rectangle's drawing as EPS: an image of it in a PostScript wrapper.
- (NSData *)dataWithEPSInsideRect:(NSRect)rect;
/// Writes the rectangle's drawing to the pasteboard as PDF.
- (void)writePDFInsideRect:(NSRect)rect toPasteboard:(NSPasteboard *)pasteboard;
/// The rectangle's drawing as a one-page PDF.
- (NSData *)dataWithPDFInsideRect:(NSRect)rect;
/// Prints the view through a print operation.
- (void)print:(nullable id)sender NS_SWIFT_NAME(printView(_:));
/// Whether the view gives its own pages; no, so its bounds are paginated.
- (BOOL)knowsPageRange:(NSRangePointer)range;
/// How much of a page's height pagination may move a page break up: a fifth.
@property (readonly) CGFloat heightAdjustLimit;
/// How much of a page's width pagination may move a page break left: a fifth.
@property (readonly) CGFloat widthAdjustLimit;
/// Moves a page's right edge to a better place; it stays where it is.
- (void)adjustPageWidthNew:(CGFloat *)newRight left:(CGFloat)oldLeft right:(CGFloat)oldRight limit:(CGFloat)rightLimit;
/// Moves a page's bottom edge to a better place; it stays where it is.
- (void)adjustPageHeightNew:(CGFloat *)newBottom top:(CGFloat)oldTop bottom:(CGFloat)oldBottom limit:(CGFloat)bottomLimit;
/// The rectangle of a page, for a view that gives its own pages; empty.
- (NSRect)rectForPage:(NSInteger)page NS_SWIFT_NAME(rectForPage(_:));
/// Where the rectangle goes on the page.
- (NSPoint)locationOfPrintRect:(NSRect)rect NS_SWIFT_NAME(locationOfPrintRect(_:));
/// Draws the page's header and footer.
- (void)drawPageBorderWithSize:(NSSize)borderSize;
/// The page header: the job's title and the date.
@property (readonly, copy) NSAttributedString *pageHeader;
/// The page footer: the page number and the page count.
@property (readonly, copy) NSAttributedString *pageFooter;
/// Does nothing.
- (void)drawSheetBorderWithSize:(NSSize)borderSize API_DEPRECATED("This is never invoked and the NSView implementation does nothing", macos(10.0,10.14));
/// The title of a print job of the view: its window's title or Untitled.
@property (readonly, copy) NSString *printJobTitle;
/// Told when printing begins.
- (void)beginDocument;
/// Told when printing ends.
- (void)endDocument;
/// Told before a page is drawn, with the rectangle and where it goes.
- (void)beginPageInRect:(NSRect)rect atPlacement:(NSPoint)location;
/// Told after a page is drawn.
- (void)endPage;
@end

/// Drags that start in the view.
@interface NSView (NSDraggingSessions)
/// Starts a drag of the items from the pointer of the gesture; nil when the gesture has no window.
- (nullable NSDraggingSession *)beginDraggingSessionWithItems:(NSArray<NSDraggingItem *> *)items gesture:(NSGestureRecognizer *)gesture source:(id<NSDraggingSource>)source NS_SWIFT_NAME(beginDraggingSession(items:gesture:source:)) API_AVAILABLE(macos(27.0));
/// Starts a drag of the items from the mouse-down event; it runs as the mouse moves.
- (NSDraggingSession *)beginDraggingSessionWithItems:(NSArray<NSDraggingItem *> *)items event:(NSEvent *)event source:(id<NSDraggingSource>)source API_AVAILABLE(macos(10.7));
@end

/// Messages a ruler view sends its client view. A plain view answers none of them; a client
/// implements those it needs.
@interface NSView (NSRulerMarkerClientViewDelegation)
- (BOOL)rulerView:(NSRulerView *)ruler shouldMoveMarker:(NSRulerMarker *)marker;
- (CGFloat)rulerView:(NSRulerView *)ruler willMoveMarker:(NSRulerMarker *)marker toLocation:(CGFloat)location;
- (void)rulerView:(NSRulerView *)ruler didMoveMarker:(NSRulerMarker *)marker;
- (BOOL)rulerView:(NSRulerView *)ruler shouldRemoveMarker:(NSRulerMarker *)marker;
- (void)rulerView:(NSRulerView *)ruler didRemoveMarker:(NSRulerMarker *)marker;
- (BOOL)rulerView:(NSRulerView *)ruler shouldAddMarker:(NSRulerMarker *)marker;
- (CGFloat)rulerView:(NSRulerView *)ruler willAddMarker:(NSRulerMarker *)marker atLocation:(CGFloat)location;
- (void)rulerView:(NSRulerView *)ruler didAddMarker:(NSRulerMarker *)marker;
- (void)rulerView:(NSRulerView *)ruler handleMouseDown:(NSEvent *)event NS_SWIFT_NAME(rulerView(_:handleMouseDownWith:));
- (void)rulerView:(NSRulerView *)ruler willSetClientView:(NSView *)newClient;
- (CGFloat)rulerView:(NSRulerView *)ruler locationForPoint:(NSPoint)point API_AVAILABLE(macos(10.7));
- (NSPoint)rulerView:(NSRulerView *)ruler pointForLocation:(CGFloat)point API_AVAILABLE(macos(10.7));
@end

/// The view's closest ancestor that draws opaquely, which Swift cannot declare unretained; in Objective-C.
@interface NSView (NSOpaqueAncestor)
/// The view itself or the nearest superview that is opaque; nil outside a window.
@property (nullable, readonly, assign) NSView *opaqueAncestor;
@end

/// What a layer of a view answers about taking the window's scale.
@protocol NSViewLayerContentScaleDelegate <NSObject>
@optional
/// Whether the layer takes the window's new backing scale.
- (BOOL)layer:(CALayer *)layer shouldInheritContentsScale:(CGFloat)newScale fromWindow:(NSWindow *)window NS_SWIFT_NONISOLATED API_AVAILABLE(macos(10.7)); 
@end

/// What gives the text of a help tag a view added with an owner.
@protocol NSViewToolTipOwner <NSObject>
/// The text of the tag at the point.
- (NSString *)view:(NSView *)view stringForToolTip:(NSToolTipTag)tag point:(NSPoint)point userData:(nullable void *)data NS_SWIFT_UI_ACTOR;
@end

/// What a view answers about where its selection is.
@protocol NSViewContentSelectionInfo <NSObject>
@optional
/// The rectangle that menus about the selection point at.
@property (readonly) NSRect selectionAnchorRect API_AVAILABLE(macos(15.0));
@end

NS_ASSUME_NONNULL_END

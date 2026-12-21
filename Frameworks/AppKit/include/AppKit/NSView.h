#import <Foundation/Foundation.h>
#import <AppKit/NSAppearance.h>
#import <QuartzCore/CALayer.h>
#import <AppKit/NSEvent.h>
#import <AppKit/NSResponder.h>
#import <AppKit/NSLayoutConstraint.h>
#import <AppKit/NSTrackingArea.h>
#import <AppKit/NSWindow.h>

@class NSBitmapImageRep;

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
- (void)displayIfNeededInRect:(NSRect)rect;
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

NS_ASSUME_NONNULL_END

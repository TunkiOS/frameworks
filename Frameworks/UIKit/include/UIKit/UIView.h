#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <QuartzCore/CALayer.h>
#import <UIKit/UIResponder.h>
#import <UIKit/UIEvent.h>
#import <UIKit/UIColor.h>
#import <CoreLocation/CLBody.h>
#if __has_include(<CoreMotion/CMBody.h>)
#import <CoreMotion/CMBody.h>
#endif

NS_ASSUME_NONNULL_BEGIN

@class UIWindow, UIGestureRecognizer;

/// Which parts of a view stretch when its superview changes size.
typedef NS_OPTIONS(NSUInteger, UIViewAutoresizing) {
    /// Nothing stretches: the view keeps its size and its distance from the
    /// top left.
    UIViewAutoresizingNone                 = 0,
    /// The gap on the left may change.
    UIViewAutoresizingFlexibleLeftMargin   = 1 << 0,
    /// The width may change.
    UIViewAutoresizingFlexibleWidth        = 1 << 1,
    /// The gap on the right may change.
    UIViewAutoresizingFlexibleRightMargin  = 1 << 2,
    /// The gap above may change.
    UIViewAutoresizingFlexibleTopMargin    = 1 << 3,
    /// The height may change.
    UIViewAutoresizingFlexibleHeight       = 1 << 4,
    /// The gap below may change.
    UIViewAutoresizingFlexibleBottomMargin = 1 << 5,
} NS_SWIFT_NAME(UIView.AutoresizingMask);

/// A rectangle of the screen that holds content and takes touches. It keeps
/// its geometry in a layer, its children in a tree, and is a responder whose
/// next responder is its superview.
API_AVAILABLE(ios(2.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIView : UIResponder <CALayerDelegate>

/// Makes a view with an empty frame.
- (instancetype)init NS_DESIGNATED_INITIALIZER API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Makes a view with a frame in its (future) superview's coordinates.
- (instancetype)initWithFrame:(CGRect)frame NS_DESIGNATED_INITIALIZER API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Makes a view from an archive or nib: its geometry, appearance,
/// subviews, constraints and layout values, under the keys nibs use.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER API_AVAILABLE(ios(2.0), macCatalyst(13.1));

/// The class of the layer that backs a view; subclasses override it.
@property (class, nonatomic, readonly) Class layerClass API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// The layer that holds the view's geometry and appearance.
@property (nonatomic, readonly, strong) CALayer *layer API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Whether the view takes touches.
@property (nonatomic, getter=isUserInteractionEnabled) BOOL userInteractionEnabled API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// A number of the app's choosing that finds the view again.
@property (nonatomic) NSInteger tag API_AVAILABLE(ios(2.0), macCatalyst(13.1));

/// Draws the view and its subviews, as they would show, scaled into a rectangle of the current context; false if there is nothing to draw into.
- (BOOL)drawViewHierarchyInRect:(CGRect)rect afterScreenUpdates:(BOOL)afterUpdates API_AVAILABLE(ios(7.0), macCatalyst(13.1));
/// A view that shows an image of this one as it is now, or nil if it cannot be drawn.
- (nullable UIView *)snapshotViewAfterScreenUpdates:(BOOL)afterUpdates API_AVAILABLE(ios(7.0), macCatalyst(13.1));

// MARK: Gesture recognizers

/// The recognizers watching this view's touches, and the touches of its subviews.
@property (nullable, nonatomic, copy) NSArray<__kindof UIGestureRecognizer *> *gestureRecognizers API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// Attaches a recognizer, taking it from the view it was on.
- (void)addGestureRecognizer:(UIGestureRecognizer *)gestureRecognizer API_AVAILABLE(ios(3.2), macCatalyst(13.1));
/// Detaches a recognizer; one that has begun is cancelled.
- (void)removeGestureRecognizer:(UIGestureRecognizer *)gestureRecognizer API_AVAILABLE(ios(3.2), macCatalyst(13.1));

// MARK: Code that runs layout and display, and the tests

/// Whether the view is marked for layout, for the code that runs layout.
@property (nonatomic, readonly) BOOL _compatNeedsLayout;
/// Whether the view is marked for drawing.
@property (nonatomic, readonly) BOOL _compatNeedsDisplay;
/// The part of the view marked for drawing; the null rectangle when none is.
@property (nonatomic, readonly) CGRect _compatDirtyRect;
/// Calls `drawRect:` for the marked part if there is one, and clears the mark.
- (void)_compatDisplayIfNeeded;
/// The responder, a view controller once there is one, that comes before
/// the superview in the responder chain.
- (nullable UIResponder *)_compatOwningResponder;
/// Sets the owning responder, which is not retained.
- (void)_compatSetOwningResponder:(nullable UIResponder *)responder;

@end

/// Where a view is and how big, and what is at a point of it.
@interface UIView (UIViewGeometry)

/// The view's rectangle in its superview's coordinates.
@property (nonatomic) CGRect frame;
/// The view's rectangle in its own coordinates.
@property (nonatomic) CGRect bounds;
/// The position of the middle of the view, in its superview's coordinates.
@property (nonatomic) CGPoint center;
/// A transform applied about the center, in the superview's space.
@property (nonatomic) CGAffineTransform transform;
/// The layer's transform, with its depth: a view with perspective in it is seen in perspective.
@property (nonatomic) CATransform3D transform3D API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// Which sides of the view follow a change in its superview's size.
@property (nonatomic) UIViewAutoresizing autoresizingMask;
/// Whether the subviews are resized by their masks when this view's size changes.
@property (nonatomic) BOOL autoresizesSubviews;
/// The size that fits the content; the current size unless a subclass says more.
- (CGSize)sizeThatFits:(CGSize)size;
/// Resizes the view to the size that fits its content.
- (void)sizeToFit;

// MARK: Hit testing and coordinates

/// The deepest visible, interactive view at a point (in the view's own
/// coordinates), or nil if the point is outside it.
- (nullable UIView *)hitTest:(CGPoint)point withEvent:(nullable UIEvent *)event;
/// Whether a point is within the view's bounds.
- (BOOL)pointInside:(CGPoint)point withEvent:(nullable UIEvent *)event;
/// Conversions between the view's coordinates and another view's; nil
/// stands for the window, or for the topmost view if there is no window.
/// Transforms count. This one takes a point of this view to the other.
- (CGPoint)convertPoint:(CGPoint)point toView:(nullable UIView *)view;
/// A point of the other view in this view's coordinates.
- (CGPoint)convertPoint:(CGPoint)point fromView:(nullable UIView *)view;
/// A rectangle of this view in the other's coordinates: the box around it
/// once converted.
- (CGRect)convertRect:(CGRect)rect toView:(nullable UIView *)view;
/// A rectangle of the other view in this view's coordinates, as the box
/// around it.
- (CGRect)convertRect:(CGRect)rect fromView:(nullable UIView *)view;

@end

/// A view's place in the tree of views, and the layout of its subviews.
@interface UIView (UIViewHierarchy)

/// The view this one is a subview of.
@property (nonatomic, readonly, nullable) UIView *superview;
/// The subviews, back to front.
@property (nonatomic, readonly, copy) NSArray<__kindof UIView *> *subviews;
/// The window the view is in, or nil; a window's own is itself.
@property (nonatomic, readonly, nullable) UIWindow *window;

/// Takes the view out of its superview and window; a first responder
/// inside it resigns.
- (void)removeFromSuperview;
/// Puts a subview at an index, clamped to the subviews there are, taking it
/// from any superview it had.
- (void)insertSubview:(UIView *)view atIndex:(NSInteger)index;
/// Swaps two subviews; an index out of range changes nothing.
- (void)exchangeSubviewAtIndex:(NSInteger)index1 withSubviewAtIndex:(NSInteger)index2;
/// Puts a subview in front of all the others.
- (void)addSubview:(UIView *)view;
/// Puts a subview right behind a sibling; at the back if the sibling is
/// not a subview.
- (void)insertSubview:(UIView *)view belowSubview:(UIView *)siblingSubview;
/// Puts a subview right in front of a sibling; in front of all if the
/// sibling is not a subview.
- (void)insertSubview:(UIView *)view aboveSubview:(UIView *)siblingSubview;
/// Moves a subview in front of the others; any other view is left alone.
- (void)bringSubviewToFront:(UIView *)view;
/// Moves a subview behind the others; any other view is left alone.
- (void)sendSubviewToBack:(UIView *)view;
/// Whether the view is the given view or somewhere below it.
- (BOOL)isDescendantOfView:(UIView *)view;

/// Hooks a subclass overrides to follow changes of the hierarchy; they do
/// nothing here. A subview was added.
- (void)didAddSubview:(UIView *)subview;
/// A subview is about to be removed.
- (void)willRemoveSubview:(UIView *)subview;
/// The view is about to get a new superview, or none.
- (void)willMoveToSuperview:(nullable UIView *)newSuperview NS_SWIFT_NAME(willMove(toSuperview:));
/// The view's superview changed.
- (void)didMoveToSuperview;
/// The view is about to move to a new window, or none.
- (void)willMoveToWindow:(nullable UIWindow *)newWindow NS_SWIFT_NAME(willMove(toWindow:));
/// The view's window changed.
- (void)didMoveToWindow;
/// The view, or one below it, with the tag; nil if none has it.
- (nullable __kindof UIView *)viewWithTag:(NSInteger)tag NS_SWIFT_NAME(viewWithTag(_:));

// MARK: Layout

/// Marks the view as needing its subviews laid out.
- (void)setNeedsLayout;
/// Lays out the view, then its subviews, if they are marked.
- (void)layoutIfNeeded;
/// Called to lay out the subviews; a subclass overrides it.
- (void)layoutSubviews;

@end

/// How a view shows: what it draws and what covers it.
@interface UIView (UIViewRendering)

/// Whether the view and its subviews are left out of drawing and hit
/// testing.
@property (nonatomic, getter=isHidden) BOOL hidden;
/// How opaque the view is, from 0 to 1.
@property (nonatomic) CGFloat alpha;
/// Whether the view is promised to cover its whole rectangle.
@property (nonatomic, getter=isOpaque) BOOL opaque;
/// The color filled in behind the content; the layer gets its CGColor.
@property (nonatomic, copy, nullable) UIColor *backgroundColor;
/// Whether subviews are cut off at the view's bounds.
@property (nonatomic) BOOL clipsToBounds;
/// A view whose alpha decides how much of this one is drawn; it is held by this view without being one of its
/// subviews, and does not change what hit testing finds.
@property (nullable, nonatomic, strong) UIView *maskView API_AVAILABLE(ios(8.0));

// MARK: Drawing

/// Marks the whole view as needing to be drawn again.
- (void)setNeedsDisplay;
/// Marks a part of the view as needing to be drawn again; marked parts are
/// joined into one rectangle.
- (void)setNeedsDisplayInRect:(CGRect)rect NS_SWIFT_NAME(setNeedsDisplay(_:));
/// Called to draw the view's content; a subclass overrides it.
- (void)drawRect:(CGRect)rect;

@end

/// A view can stand for a body whose location Core Location reports. The
/// protocol asks for nothing, so the adoption only marks the class.
@interface UIView (CLBodyIdentifiable) <CLBodyIdentifiable>
@end

#if __has_include(<CoreMotion/CMBody.h>)
/// A view can stand for a body whose motion Core Motion reports. Like the
/// Core Location protocol, this one asks for nothing.
@interface UIView (CMBodyIdentifiable) <CMBodyIdentifiable>
@end
#endif

NS_ASSUME_NONNULL_END

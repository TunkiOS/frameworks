#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <QuartzCore/CALayer.h>
#import <UIKit/UIResponder.h>
#import <UIKit/UIEvent.h>
#import <UIKit/UIColor.h>

NS_ASSUME_NONNULL_BEGIN

@class UIWindow, UIGestureRecognizer;

/// Which parts of a view stretch when its superview changes size.
typedef NS_OPTIONS(NSUInteger, UIViewAutoresizing) {
    UIViewAutoresizingNone                 = 0,
    UIViewAutoresizingFlexibleLeftMargin   = 1 << 0,
    UIViewAutoresizingFlexibleWidth        = 1 << 1,
    UIViewAutoresizingFlexibleRightMargin  = 1 << 2,
    UIViewAutoresizingFlexibleTopMargin    = 1 << 3,
    UIViewAutoresizingFlexibleHeight       = 1 << 4,
    UIViewAutoresizingFlexibleBottomMargin = 1 << 5,
} NS_SWIFT_NAME(UIView.AutoresizingMask);

/// A rectangle of the screen that holds content and takes touches. It keeps
/// its geometry in a layer, its children in a tree, and is a responder whose
/// next responder is its superview.
NS_SWIFT_UI_ACTOR
@interface UIView : UIResponder <CALayerDelegate>

- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a view with a frame in its (future) superview's coordinates.
- (instancetype)initWithFrame:(CGRect)frame NS_DESIGNATED_INITIALIZER;

/// The class of the layer that backs a view; subclasses override it.
@property (class, nonatomic, readonly) Class layerClass;
/// The layer that holds the view's geometry and appearance.
@property (nonatomic, readonly, strong) CALayer *layer;

// MARK: Geometry

/// The view's rectangle in its superview's coordinates.
@property (nonatomic) CGRect frame;
/// The view's rectangle in its own coordinates.
@property (nonatomic) CGRect bounds;
/// The position of the middle of the view, in its superview's coordinates.
@property (nonatomic) CGPoint center;
/// A transform applied about the center, in the superview's space.
@property (nonatomic) CGAffineTransform transform;
/// Which sides of the view follow a change in its superview's size.
@property (nonatomic) UIViewAutoresizing autoresizingMask;
/// Whether the subviews are resized by their masks when this view's size changes.
@property (nonatomic) BOOL autoresizesSubviews;
/// The size that fits the content; the current size unless a subclass says more.
- (CGSize)sizeThatFits:(CGSize)size;
/// Resizes the view to the size that fits its content.
- (void)sizeToFit;

// MARK: Appearance

@property (nonatomic, getter=isHidden) BOOL hidden;
/// How opaque the view is, from 0 to 1.
@property (nonatomic) CGFloat alpha;
/// Whether the view is promised to cover its whole rectangle.
@property (nonatomic, getter=isOpaque) BOOL opaque;
@property (nonatomic, copy, nullable) UIColor *backgroundColor;
/// Whether subviews are cut off at the view's bounds.
@property (nonatomic) BOOL clipsToBounds;
/// Whether the view takes touches.
@property (nonatomic, getter=isUserInteractionEnabled) BOOL userInteractionEnabled;
/// A number of the app's choosing that finds the view again.
@property (nonatomic) NSInteger tag;
/// The view, or one below it, with the tag; nil if none has it.
- (nullable __kindof UIView *)viewWithTag:(NSInteger)tag NS_SWIFT_NAME(viewWithTag(_:));

// MARK: Hierarchy

@property (nonatomic, readonly, nullable) UIView *superview;
/// The subviews, back to front.
@property (nonatomic, readonly, copy) NSArray<__kindof UIView *> *subviews;
/// The window the view is in, or nil; a window's own is itself.
@property (nonatomic, readonly, nullable) UIWindow *window;

- (void)removeFromSuperview;
- (void)insertSubview:(UIView *)view atIndex:(NSInteger)index;
- (void)exchangeSubviewAtIndex:(NSInteger)index1 withSubviewAtIndex:(NSInteger)index2;
- (void)addSubview:(UIView *)view;
- (void)insertSubview:(UIView *)view belowSubview:(UIView *)siblingSubview;
- (void)insertSubview:(UIView *)view aboveSubview:(UIView *)siblingSubview;
- (void)bringSubviewToFront:(UIView *)view;
- (void)sendSubviewToBack:(UIView *)view;
/// Whether the view is the given view or somewhere below it.
- (BOOL)isDescendantOfView:(UIView *)view;

/// Hooks a subclass overrides to follow changes of the hierarchy.
- (void)didAddSubview:(UIView *)subview;
- (void)willRemoveSubview:(UIView *)subview;
- (void)willMoveToSuperview:(nullable UIView *)newSuperview NS_SWIFT_NAME(willMove(toSuperview:));
- (void)didMoveToSuperview;
- (void)willMoveToWindow:(nullable UIWindow *)newWindow NS_SWIFT_NAME(willMove(toWindow:));
- (void)didMoveToWindow;

// MARK: Hit testing and coordinates

/// The deepest visible, interactive view at a point (in the view's own
/// coordinates), or nil if the point is outside it.
- (nullable UIView *)hitTest:(CGPoint)point withEvent:(nullable UIEvent *)event;
/// Whether a point is within the view's bounds.
- (BOOL)pointInside:(CGPoint)point withEvent:(nullable UIEvent *)event;
/// Conversions between the view's coordinates and another view's; nil
/// stands for the window, or for the topmost view if there is no window.
- (CGPoint)convertPoint:(CGPoint)point toView:(nullable UIView *)view;
- (CGPoint)convertPoint:(CGPoint)point fromView:(nullable UIView *)view;
- (CGRect)convertRect:(CGRect)rect toView:(nullable UIView *)view;
- (CGRect)convertRect:(CGRect)rect fromView:(nullable UIView *)view;

// MARK: Layout and display

/// Marks the view as needing its subviews laid out.
- (void)setNeedsLayout;
/// Lays out the view, then its subviews, if they are marked.
- (void)layoutIfNeeded;
/// Called to lay out the subviews; a subclass overrides it.
- (void)layoutSubviews;
/// Marks the whole view, or a part of it, as needing to be drawn again.
- (void)setNeedsDisplay;
- (void)setNeedsDisplayInRect:(CGRect)rect NS_SWIFT_NAME(setNeedsDisplay(_:));
/// Called to draw the view's content; a subclass overrides it.
- (void)drawRect:(CGRect)rect;

/// Draws the view and its subviews, as they would show, scaled into a rectangle of the current context; false if there is nothing to draw into.
- (BOOL)drawViewHierarchyInRect:(CGRect)rect afterScreenUpdates:(BOOL)afterUpdates;
/// A view that shows an image of this one as it is now, or nil if it cannot be drawn.
- (nullable UIView *)snapshotViewAfterScreenUpdates:(BOOL)afterUpdates;

// MARK: Gesture recognizers

/// The recognizers watching this view's touches, and the touches of its subviews.
@property (nullable, nonatomic, copy) NSArray<__kindof UIGestureRecognizer *> *gestureRecognizers;
/// Attaches a recognizer, taking it from the view it was on; removes one.
- (void)addGestureRecognizer:(UIGestureRecognizer *)gestureRecognizer;
- (void)removeGestureRecognizer:(UIGestureRecognizer *)gestureRecognizer;

// MARK: Code that runs layout and display, and the tests

/// Whether the view is marked for layout, for the code that runs layout.
@property (nonatomic, readonly) BOOL _compatNeedsLayout;
/// Whether the view is marked for drawing, and the part of it that is.
@property (nonatomic, readonly) BOOL _compatNeedsDisplay;
@property (nonatomic, readonly) CGRect _compatDirtyRect;
/// Calls `drawRect:` for the marked part if there is one, and clears the mark.
- (void)_compatDisplayIfNeeded;
/// The responder, a view controller once there is one, that comes before
/// the superview in the responder chain.
- (nullable UIResponder *)_compatOwningResponder;
- (void)_compatSetOwningResponder:(nullable UIResponder *)responder;

@end

NS_ASSUME_NONNULL_END

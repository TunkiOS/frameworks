#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIView.h>
#import <UIKit/UIEdgeInsets.h>

NS_ASSUME_NONNULL_BEGIN

/// The look of the scroll indicators.
typedef NS_ENUM(NSInteger, UIScrollViewIndicatorStyle) {
    /// Follows the interface style.
    UIScrollViewIndicatorStyleDefault,
    /// Dark indicators, for light content.
    UIScrollViewIndicatorStyleBlack,
    /// Light indicators, for dark content.
    UIScrollViewIndicatorStyleWhite
} NS_SWIFT_NAME(UIScrollView.IndicatorStyle) API_UNAVAILABLE(watchos);

/// When dragging the content puts the keyboard away.
typedef NS_ENUM(NSInteger, UIScrollViewKeyboardDismissMode) {
    /// Never.
    UIScrollViewKeyboardDismissModeNone,
    /// As soon as a drag begins.
    UIScrollViewKeyboardDismissModeOnDrag,
    /// The keyboard follows the finger down and can be pulled back up.
    UIScrollViewKeyboardDismissModeInteractive,
    /// As soon as a drag begins, with the keyboard's accessory view.
    UIScrollViewKeyboardDismissModeOnDragWithAccessory,
    /// Following the finger, with the keyboard's accessory view.
    UIScrollViewKeyboardDismissModeInteractiveWithAccessory
} NS_SWIFT_NAME(UIScrollView.KeyboardDismissMode) API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(visionos, watchos);

/// Whether a table's section index shows.
typedef NS_ENUM(NSInteger, UIScrollViewIndexDisplayMode) {
    /// Shown or hidden as needed.
    UIScrollViewIndexDisplayModeAutomatic,
    /// Never shown.
    UIScrollViewIndexDisplayModeAlwaysHidden,
} NS_SWIFT_NAME(UIScrollView.IndexDisplayMode) API_AVAILABLE(tvos(10.2)) API_UNAVAILABLE(watchos);

/// Which edges of the safe area are added to the content inset.
typedef NS_ENUM(NSInteger, UIScrollViewContentInsetAdjustmentBehavior) {
    /// As scrollable axes, with the top and bottom always adjusted.
    UIScrollViewContentInsetAdjustmentAutomatic,
    /// The edges of the axes that scroll.
    UIScrollViewContentInsetAdjustmentScrollableAxes,
    /// None.
    UIScrollViewContentInsetAdjustmentNever,
    /// All of them.
    UIScrollViewContentInsetAdjustmentAlways,
} NS_SWIFT_NAME(UIScrollView.ContentInsetAdjustmentBehavior) API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);

/// How quickly coasting content slows: the share of its speed kept each millisecond.
typedef CGFloat UIScrollViewDecelerationRate NS_TYPED_ENUM NS_SWIFT_NAME(UIScrollView.DecelerationRate) API_UNAVAILABLE(watchos);

/// The usual deceleration rate, 0.998.
extern const UIScrollViewDecelerationRate UIScrollViewDecelerationRateNormal NS_SWIFT_NAME(UIScrollView.DecelerationRate.normal) API_AVAILABLE(ios(3.0)) API_UNAVAILABLE(watchos);
/// A quicker deceleration rate, 0.99.
extern const UIScrollViewDecelerationRate UIScrollViewDecelerationRateFast NS_SWIFT_NAME(UIScrollView.DecelerationRate.fast) API_AVAILABLE(ios(3.0)) API_UNAVAILABLE(watchos);

@class UIPanGestureRecognizer, UIPinchGestureRecognizer, UIRefreshControl, UILayoutGuide, UIGestureRecognizer;
@protocol UIScrollViewDelegate;

/// A view whose bounds move over content larger than itself, following drags,
/// coasting after flicks and springing back at the edges, and zooming a view of
/// the content.
API_AVAILABLE(ios(2.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIScrollView : UIView

/// The point of the content at the view's top left corner: the bounds' origin.
@property (nonatomic) CGPoint contentOffset;
/// The size of the content.
@property (nonatomic) CGSize contentSize;
/// Extra space around the content that can be scrolled to.
@property (nonatomic) UIEdgeInsets contentInset;
/// The content inset with the safe area that the adjustment behavior adds.
@property (nonatomic, readonly) UIEdgeInsets adjustedContentInset API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
/// Called when the adjusted content inset changes; subclasses call super.
- (void)adjustedContentInsetDidChange NS_REQUIRES_SUPER API_AVAILABLE(ios(11.0),tvos(11.0)) API_UNAVAILABLE(watchos);
/// Which edges of the safe area the adjusted inset takes in.
@property (nonatomic) UIScrollViewContentInsetAdjustmentBehavior contentInsetAdjustmentBehavior API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
/// Whether the indicator insets take in the safe area.
@property (nonatomic) BOOL automaticallyAdjustsScrollIndicatorInsets API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos);

/// The object told about scrolling and zooming; not retained.
@property (nullable, nonatomic, weak) id<UIScrollViewDelegate> delegate;

/// Whether a drag that starts along one axis keeps to it.
@property (nonatomic, getter=isDirectionalLockEnabled) BOOL directionalLockEnabled;
/// Whether the content can be pulled past its edges and springs back.
@property (nonatomic) BOOL bounces;
/// Whether the content bounces sideways, when `bounces` allows.
@property (nonatomic) BOOL bouncesHorizontally API_AVAILABLE(ios(17.4)) API_UNAVAILABLE(watchos);
/// Whether the content bounces up and down, when `bounces` allows.
@property (nonatomic) BOOL bouncesVertically API_AVAILABLE(ios(17.4)) API_UNAVAILABLE(watchos);
/// Whether a vertical drag bounces even when the content is not taller than the view.
@property (nonatomic) BOOL alwaysBounceVertical;
/// Whether a sideways drag bounces even when the content is not wider than the view.
@property (nonatomic) BOOL alwaysBounceHorizontal;
/// Whether scrolling stops on multiples of the view's size.
@property (nonatomic, getter=isPagingEnabled) BOOL pagingEnabled API_UNAVAILABLE(tvos);
/// Whether the user can drag the content.
@property (nonatomic, getter=isScrollEnabled) BOOL scrollEnabled;

/// Whether the vertical indicator shows while the content moves.
@property (nonatomic) BOOL showsVerticalScrollIndicator;
/// Whether the horizontal indicator shows while the content moves.
@property (nonatomic) BOOL showsHorizontalScrollIndicator;
/// The indicators' look.
@property (nonatomic) UIScrollViewIndicatorStyle indicatorStyle;
/// Insets of the vertical indicator's track.
@property (nonatomic) UIEdgeInsets verticalScrollIndicatorInsets API_AVAILABLE(ios(11.1), tvos(11.1)) API_UNAVAILABLE(watchos);
/// Insets of the horizontal indicator's track.
@property (nonatomic) UIEdgeInsets horizontalScrollIndicatorInsets API_AVAILABLE(ios(11.1), tvos(11.1)) API_UNAVAILABLE(watchos);
/// Sets both indicators' insets; reading it gives the vertical one's.
@property (nonatomic) UIEdgeInsets scrollIndicatorInsets;
/// How quickly the content slows after a flick.
@property (nonatomic) UIScrollViewDecelerationRate decelerationRate API_AVAILABLE(ios(3.0));
/// Whether a table's section index shows.
@property (nonatomic) UIScrollViewIndexDisplayMode indexDisplayMode API_AVAILABLE(tvos(10.2)) API_UNAVAILABLE(watchos);

/// Moves the content to an offset, gliding there when animated.
- (void)setContentOffset:(CGPoint)contentOffset animated:(BOOL)animated;
/// Scrolls as little as needed to show a rectangle of the content.
- (void)scrollRectToVisible:(CGRect)rect animated:(BOOL)animated;
/// Shows the indicators for a moment.
- (void)flashScrollIndicators;
/// Runs the changes of offset in the block with the indicators showing.
- (void)withScrollIndicatorsShownForContentOffsetChanges:(void (NS_NOESCAPE ^)(void))changes API_AVAILABLE(ios(17.4)) API_UNAVAILABLE(watchos);

/// Whether a finger is down on the content.
@property (nonatomic, readonly, getter=isTracking) BOOL tracking;
/// Whether the user is dragging the content.
@property (nonatomic, readonly, getter=isDragging) BOOL dragging;
/// Whether the content is coasting after the user let go.
@property (nonatomic, readonly, getter=isDecelerating) BOOL decelerating;
/// Whether an animated change of offset is under way.
@property (nonatomic, readonly, getter=isScrollAnimating) BOOL scrollAnimating API_AVAILABLE(ios(17.4)) API_UNAVAILABLE(watchos);

/// Whether touches on the content wait a moment to see if they become a drag.
@property (nonatomic) BOOL delaysContentTouches;
/// Whether a drag can take over touches the content has begun to handle.
@property (nonatomic) BOOL canCancelContentTouches;
/// Whether touches go to a view of the content; YES unless a subclass says otherwise.
- (BOOL)touchesShouldBegin:(NSSet<UITouch *> *)touches withEvent:(nullable UIEvent *)event inContentView:(UIView *)view NS_SWIFT_NAME(touchesShouldBegin(_:with:in:));
/// Whether a drag may take over a view's touches: YES, except for controls.
- (BOOL)touchesShouldCancelInContentView:(UIView *)view NS_SWIFT_NAME(touchesShouldCancel(in:));

/// The smallest zoom scale, 1 by default.
@property (nonatomic) CGFloat minimumZoomScale;
/// The largest zoom scale, 1 by default; zooming needs it above the minimum.
@property (nonatomic) CGFloat maximumZoomScale;
/// The scale of the zoomed view.
@property (nonatomic) CGFloat zoomScale API_AVAILABLE(ios(3.0));
/// Zooms to a scale, about the middle of what shows.
- (void)setZoomScale:(CGFloat)scale animated:(BOOL)animated API_AVAILABLE(ios(3.0));
/// Zooms so a rectangle of the zoomed view fills the view as far as the scales allow.
- (void)zoomToRect:(CGRect)rect animated:(BOOL)animated API_AVAILABLE(ios(3.0));
/// Whether a pinch may go a little past the scales and spring back.
@property (nonatomic) BOOL bouncesZoom;
/// Whether the user is zooming.
@property (nonatomic, readonly, getter=isZooming) BOOL zooming;
/// Whether the scale is springing back inside its limits.
@property (nonatomic, readonly, getter=isZoomBouncing) BOOL zoomBouncing;
/// Whether an animated zoom is under way.
@property (nonatomic, readonly, getter=isZoomAnimating) BOOL zoomAnimating API_AVAILABLE(ios(17.4)) API_UNAVAILABLE(watchos);

/// Whether a tap on the status bar scrolls to the top.
@property (nonatomic) BOOL scrollsToTop API_UNAVAILABLE(tvos);
/// Stops any scrolling or zooming where it is.
- (void)stopScrollingAndZooming API_AVAILABLE(ios(17.4)) API_UNAVAILABLE(watchos);

/// The recognizer that drags the content.
@property (nonatomic, readonly) UIPanGestureRecognizer *panGestureRecognizer API_AVAILABLE(ios(5.0));
/// The recognizer that zooms, when zooming is possible.
@property (nullable, nonatomic, readonly) UIPinchGestureRecognizer *pinchGestureRecognizer API_AVAILABLE(ios(5.0)) API_UNAVAILABLE(tvos);

/// When dragging puts the keyboard away.
@property (nonatomic) UIScrollViewKeyboardDismissMode keyboardDismissMode API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(visionos);
/// Whether the keyboard's arrow keys scroll the content.
@property (nonatomic, assign) BOOL allowsKeyboardScrolling API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(watchos) API_UNAVAILABLE(tvos);

/// The control a pull past the top starts refreshing; the scroll view puts it above the content.
@property (nonatomic, strong, nullable) UIRefreshControl *refreshControl API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(tvos, watchos);

@end

/// Messages a scroll view sends about its scrolling and zooming.
API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@protocol UIScrollViewDelegate <NSObject>
@optional
/// The content offset changed.
- (void)scrollViewDidScroll:(UIScrollView *)scrollView;
/// The zoom scale changed.
- (void)scrollViewDidZoom:(UIScrollView *)scrollView API_AVAILABLE(ios(3.2));
/// A drag is starting.
- (void)scrollViewWillBeginDragging:(UIScrollView *)scrollView;
/// The finger lifted; the delegate may change where the content comes to rest.
- (void)scrollViewWillEndDragging:(UIScrollView *)scrollView withVelocity:(CGPoint)velocity targetContentOffset:(inout CGPoint *)targetContentOffset API_AVAILABLE(ios(5.0));
/// The drag ended, and whether the content goes on moving.
- (void)scrollViewDidEndDragging:(UIScrollView *)scrollView willDecelerate:(BOOL)decelerate;
/// The content starts coasting.
- (void)scrollViewWillBeginDecelerating:(UIScrollView *)scrollView;
/// The content came to rest after coasting.
- (void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView;
/// An animated change of offset finished.
- (void)scrollViewDidEndScrollingAnimation:(UIScrollView *)scrollView;
/// The view that zooming scales; nil turns zooming off.
- (nullable UIView *)viewForZoomingInScrollView:(UIScrollView *)scrollView;
/// Zooming is about to start.
- (void)scrollViewWillBeginZooming:(UIScrollView *)scrollView withView:(nullable UIView *)view API_AVAILABLE(ios(3.2));
/// Zooming ended, at a scale.
- (void)scrollViewDidEndZooming:(UIScrollView *)scrollView withView:(nullable UIView *)view atScale:(CGFloat)scale;
/// Whether a tap on the status bar may scroll to the top; YES when not implemented.
- (BOOL)scrollViewShouldScrollToTop:(UIScrollView *)scrollView;
/// The content scrolled to the top after a tap on the status bar.
- (void)scrollViewDidScrollToTop:(UIScrollView *)scrollView;
/// The adjusted content inset changed.
- (void)scrollViewDidChangeAdjustedContentInset:(UIScrollView *)scrollView API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
@end

/// How strongly a scroll view's edge effect marks the edge.
NS_SWIFT_UI_ACTOR API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIScrollEdgeEffect.Style)
__attribute__((objc_subclassing_restricted))
@interface UIScrollEdgeEffectStyle : NSObject
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
/// The style the system picks; the same object each time.
@property (nonatomic, readonly, class) UIScrollEdgeEffectStyle *automaticStyle;
/// A soft fade at the edge; the same object each time.
@property (nonatomic, readonly, class) UIScrollEdgeEffectStyle *softStyle;
/// A hard line at the edge; the same object each time.
@property (nonatomic, readonly, class) UIScrollEdgeEffectStyle *hardStyle;
@end

/// The effect at one edge of a scroll view where content scrolls under
/// what is above it. It keeps its style and whether it is hidden; nothing
/// draws it here.
NS_SWIFT_UI_ACTOR API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos)
__attribute__((objc_subclassing_restricted))
@interface UIScrollEdgeEffect : NSObject
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
/// The style; automatic at first.
@property (nonatomic, strong) UIScrollEdgeEffectStyle *style;
/// Whether the effect is hidden; NO at first.
@property (nonatomic, getter=isHidden) BOOL hidden;
/// Makes the effect of one edge, in the automatic style; for the scroll
/// view that owns it.
+ (instancetype)_compatMakeEdgeEffect;
@end

/// The layout guides of a scroll view, its visible size and its edges.
@interface UIScrollView (UIScrollViewLayoutAdditions)
/// A guide for the content: constraints between it and the subviews set
/// the content size. Made when first asked for, at the content's origin.
@property (nonatomic, readonly, strong) UILayoutGuide *contentLayoutGuide API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
/// A guide that follows the scroll view's bounds, so what is constrained
/// to it stays put as the content scrolls.
@property (nonatomic, readonly, strong) UILayoutGuide *frameLayoutGuide API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
/// The size of the bounds, the part of the content on screen.
@property (nonatomic, readonly) CGSize visibleSize API_AVAILABLE(ios(12.0)) API_UNAVAILABLE(watchos);
/// Where content smaller than the view sits in it, in unit coordinates;
/// kept.
@property (nonatomic) CGPoint contentAlignmentPoint API_AVAILABLE(ios(17.4)) API_UNAVAILABLE(watchos);
/// Whether horizontal scrolling at an edge passes to an enclosing scroll
/// view; YES by default, and kept.
@property (nonatomic) BOOL transfersHorizontalScrollingToParent API_AVAILABLE(ios(17.4)) API_UNAVAILABLE(watchos);
/// Whether vertical scrolling at an edge passes to an enclosing scroll
/// view; YES by default, and kept.
@property (nonatomic) BOOL transfersVerticalScrollingToParent API_AVAILABLE(ios(17.4)) API_UNAVAILABLE(watchos);
/// The effect at the top edge; the same object each time.
@property (nonatomic, readonly) UIScrollEdgeEffect *topEdgeEffect API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
/// The effect at the left edge.
@property (nonatomic, readonly) UIScrollEdgeEffect *leftEdgeEffect API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
/// The effect at the bottom edge.
@property (nonatomic, readonly) UIScrollEdgeEffect *bottomEdgeEffect API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
/// The effect at the right edge.
@property (nonatomic, readonly) UIScrollEdgeEffect *rightEdgeEffect API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
/// The recognizer of arrow presses that scroll; none, as presses do not
/// reach recognizers here.
@property (nonatomic, readonly) UIGestureRecognizer *directionalPressGestureRecognizer API_DEPRECATED("", tvos(9.0, 11.0)) API_UNAVAILABLE(watchos) API_AVAILABLE(ios(2.0), macCatalyst(13.1));
@end

NS_ASSUME_NONNULL_END

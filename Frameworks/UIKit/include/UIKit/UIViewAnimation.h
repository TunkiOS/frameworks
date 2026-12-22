#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIView.h>
#import <UIKit/UIColor.h>

NS_ASSUME_NONNULL_BEGIN

/// The pace of an animation over its duration.
typedef NS_ENUM(NSInteger, UIViewAnimationCurve) {
    /// Slow at the start and the end.
    UIViewAnimationCurveEaseInOut,
    /// Slow at the start.
    UIViewAnimationCurveEaseIn,
    /// Slow at the end.
    UIViewAnimationCurveEaseOut,
    /// Even throughout.
    UIViewAnimationCurveLinear,
} NS_SWIFT_NAME(UIView.AnimationCurve) API_UNAVAILABLE(watchos);

/// How a view's content is placed in its bounds when their sizes differ.
typedef NS_ENUM(NSInteger, UIViewContentMode) {
    /// Stretched to fill the bounds.
    UIViewContentModeScaleToFill,
    /// Scaled, keeping its shape, to fit inside the bounds.
    UIViewContentModeScaleAspectFit,
    /// Scaled, keeping its shape, to cover the bounds.
    UIViewContentModeScaleAspectFill,
    /// Drawn again when the bounds change.
    UIViewContentModeRedraw,
    /// Centered, unscaled.
    UIViewContentModeCenter,
    /// At the top middle, unscaled.
    UIViewContentModeTop,
    /// At the bottom middle, unscaled.
    UIViewContentModeBottom,
    /// At the left middle, unscaled.
    UIViewContentModeLeft,
    /// At the right middle, unscaled.
    UIViewContentModeRight,
    /// In the top left corner, unscaled.
    UIViewContentModeTopLeft,
    /// In the top right corner, unscaled.
    UIViewContentModeTopRight,
    /// In the bottom left corner, unscaled.
    UIViewContentModeBottomLeft,
    /// In the bottom right corner, unscaled.
    UIViewContentModeBottomRight,
} NS_SWIFT_NAME(UIView.ContentMode) API_UNAVAILABLE(watchos);

/// A transition of the old animation API.
typedef NS_ENUM(NSInteger, UIViewAnimationTransition) {
    /// No transition.
    UIViewAnimationTransitionNone,
    /// A flip about the vertical axis, from the left.
    UIViewAnimationTransitionFlipFromLeft,
    /// A flip about the vertical axis, from the right.
    UIViewAnimationTransitionFlipFromRight,
    /// A page curling up.
    UIViewAnimationTransitionCurlUp,
    /// A page curling down.
    UIViewAnimationTransitionCurlDown,
} NS_SWIFT_NAME(UIView.AnimationTransition) API_UNAVAILABLE(watchos);

/// Options of block animations.
typedef NS_OPTIONS(NSUInteger, UIViewAnimationOptions) {
    /// Lays out subviews as the animation is committed.
    UIViewAnimationOptionLayoutSubviews = 1 << 0,
    /// Lets the animating views take touches.
    UIViewAnimationOptionAllowUserInteraction = 1 << 1,
    /// Starts from what is on screen instead of the model value.
    UIViewAnimationOptionBeginFromCurrentState = 1 << 2,
    /// Repeats without end.
    UIViewAnimationOptionRepeat = 1 << 3,
    /// Runs back and forth.
    UIViewAnimationOptionAutoreverse = 1 << 4,
    /// Uses this animation's duration inside an enclosing one.
    UIViewAnimationOptionOverrideInheritedDuration = 1 << 5,
    /// Uses this animation's curve inside an enclosing one.
    UIViewAnimationOptionOverrideInheritedCurve = 1 << 6,
    /// Animates content drawn again during the animation.
    UIViewAnimationOptionAllowAnimatedContent = 1 << 7,
    /// Hides and shows views in a transition instead of removing and adding them.
    UIViewAnimationOptionShowHideTransitionViews = 1 << 8,
    /// Does not take on an enclosing animation's options.
    UIViewAnimationOptionOverrideInheritedOptions = 1 << 9,
    /// Slow at the start and the end.
    UIViewAnimationOptionCurveEaseInOut = 0 << 16,
    /// Slow at the start.
    UIViewAnimationOptionCurveEaseIn = 1 << 16,
    /// Slow at the end.
    UIViewAnimationOptionCurveEaseOut = 2 << 16,
    /// Even throughout.
    UIViewAnimationOptionCurveLinear = 3 << 16,
    /// No transition.
    UIViewAnimationOptionTransitionNone = 0 << 20,
    /// A flip about the vertical axis, from the left.
    UIViewAnimationOptionTransitionFlipFromLeft = 1 << 20,
    /// A flip about the vertical axis, from the right.
    UIViewAnimationOptionTransitionFlipFromRight = 2 << 20,
    /// A page curling up.
    UIViewAnimationOptionTransitionCurlUp = 3 << 20,
    /// A page curling down.
    UIViewAnimationOptionTransitionCurlDown = 4 << 20,
    /// A fade from one to the other.
    UIViewAnimationOptionTransitionCrossDissolve = 5 << 20,
    /// A flip about the horizontal axis, from the top.
    UIViewAnimationOptionTransitionFlipFromTop = 6 << 20,
    /// A flip about the horizontal axis, from the bottom.
    UIViewAnimationOptionTransitionFlipFromBottom = 7 << 20,
    /// The system's frame rate.
    UIViewAnimationOptionPreferredFramesPerSecondDefault = 0 << 24,
    /// Sixty frames a second.
    UIViewAnimationOptionPreferredFramesPerSecond60 = 3 << 24,
    /// Thirty frames a second.
    UIViewAnimationOptionPreferredFramesPerSecond30 = 7 << 24,
    /// Applies pending property updates before and after the animations.
    UIViewAnimationOptionFlushUpdates API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos) = 1 << 28,
} NS_SWIFT_NAME(UIView.AnimationOptions) API_AVAILABLE(ios(4.0)) API_UNAVAILABLE(watchos);

/// Options of keyframe animations.
typedef NS_OPTIONS(NSUInteger, UIViewKeyframeAnimationOptions) {
    /// Lays out subviews as the animation is committed.
    UIViewKeyframeAnimationOptionLayoutSubviews = UIViewAnimationOptionLayoutSubviews,
    /// Lets the animating views take touches.
    UIViewKeyframeAnimationOptionAllowUserInteraction = UIViewAnimationOptionAllowUserInteraction,
    /// Starts from what is on screen instead of the model value.
    UIViewKeyframeAnimationOptionBeginFromCurrentState = UIViewAnimationOptionBeginFromCurrentState,
    /// Repeats without end.
    UIViewKeyframeAnimationOptionRepeat = UIViewAnimationOptionRepeat,
    /// Runs back and forth.
    UIViewKeyframeAnimationOptionAutoreverse = UIViewAnimationOptionAutoreverse,
    /// Uses this animation's duration inside an enclosing one.
    UIViewKeyframeAnimationOptionOverrideInheritedDuration = UIViewAnimationOptionOverrideInheritedDuration,
    /// Does not take on an enclosing animation's options.
    UIViewKeyframeAnimationOptionOverrideInheritedOptions = UIViewAnimationOptionOverrideInheritedOptions,
    /// Straight lines between keyframes.
    UIViewKeyframeAnimationOptionCalculationModeLinear = 0 << 10,
    /// Jumps from keyframe to keyframe.
    UIViewKeyframeAnimationOptionCalculationModeDiscrete = 1 << 10,
    /// Lines between keyframes at an even pace.
    UIViewKeyframeAnimationOptionCalculationModePaced = 2 << 10,
    /// Curves through the keyframes.
    UIViewKeyframeAnimationOptionCalculationModeCubic = 3 << 10,
    /// Curves through the keyframes at an even pace.
    UIViewKeyframeAnimationOptionCalculationModeCubicPaced = 4 << 10,
} NS_SWIFT_NAME(UIView.KeyframeAnimationOptions) API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(watchos);

/// An animation the system provides.
typedef NS_ENUM(NSUInteger, UISystemAnimation) {
    /// Takes views away, as on deletion.
    UISystemAnimationDelete,
} NS_SWIFT_NAME(UIView.SystemAnimation) API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(watchos);

/// Whether a view's tint is shown as is or dimmed.
typedef NS_ENUM(NSInteger, UIViewTintAdjustmentMode) {
    /// The superview's mode, or normal at the top.
    UIViewTintAdjustmentModeAutomatic,
    /// The tint as is.
    UIViewTintAdjustmentModeNormal,
    /// The tint in gray, as when a modal view covers the view.
    UIViewTintAdjustmentModeDimmed,
} NS_SWIFT_NAME(UIView.TintAdjustmentMode) API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(watchos);

/// A coordinate system that points and rectangles can be converted into and out of.
NS_SWIFT_UI_ACTOR
@protocol UICoordinateSpace <NSObject>
/// A point in this space, in another.
- (CGPoint)convertPoint:(CGPoint)point toCoordinateSpace:(id<UICoordinateSpace>)coordinateSpace;
/// A point in another space, in this one.
- (CGPoint)convertPoint:(CGPoint)point fromCoordinateSpace:(id<UICoordinateSpace>)coordinateSpace;
/// A rectangle in this space, in another.
- (CGRect)convertRect:(CGRect)rect toCoordinateSpace:(id<UICoordinateSpace>)coordinateSpace;
/// A rectangle in another space, in this one.
- (CGRect)convertRect:(CGRect)rect fromCoordinateSpace:(id<UICoordinateSpace>)coordinateSpace;
/// The space's own rectangle.
@property (readonly, nonatomic) CGRect bounds;
@end

/// A view is a coordinate space: its bounds' coordinates.
@interface UIView (UICoordinateSpace) <UICoordinateSpace>
@end

/// Touches, content mode and tint.
@interface UIView (UIViewAppearanceCore)
/// Whether the view takes more than one touch at a time; NO by default.
@property (nonatomic, getter=isMultipleTouchEnabled) BOOL multipleTouchEnabled API_UNAVAILABLE(tvos);
/// Whether a touch in the view keeps other views in the window from taking touches; NO by default.
@property (nonatomic, getter=isExclusiveTouch) BOOL exclusiveTouch API_UNAVAILABLE(tvos);
/// How the layer's content is placed in the bounds; scale to fill by default.
@property (nonatomic) UIViewContentMode contentMode;
/// The color controls use to stand out: the view's own, else the superview's, else the system's.
@property (null_resettable, nonatomic, strong) UIColor *tintColor API_AVAILABLE(ios(7.0));
/// Whether the tint is shown dimmed: the view's own setting, else the superview's, else normal.
@property (nonatomic) UIViewTintAdjustmentMode tintAdjustmentMode API_AVAILABLE(ios(7.0));
/// Called when the view's tint color or adjustment mode changes, on the view and each subview it reaches.
- (void)tintColorDidChange API_AVAILABLE(ios(7.0));
@end

/// Turning animation on and off.
@interface UIView (UIViewAnimation)
/// Turns animations on or off for every view.
+ (void)setAnimationsEnabled:(BOOL)enabled;
/// Whether animations are on.
@property (class, nonatomic, readonly) BOOL areAnimationsEnabled;
/// Runs a block with animations off.
+ (void)performWithoutAnimation:(void (NS_NOESCAPE ^)(void))actionsWithoutAnimation API_AVAILABLE(ios(7.0));
/// The duration of the animation block being run; zero outside one.
@property (class, nonatomic, readonly) NSTimeInterval inheritedAnimationDuration API_AVAILABLE(ios(9.0));
@end

/// Block animations.
@interface UIView (UIViewAnimationWithBlocks)
/// Animates the changes a block makes to animatable view properties, after a delay, with options; the completion
/// is called when the animations end, with whether they ran to the end.
+ (void)animateWithDuration:(NSTimeInterval)duration delay:(NSTimeInterval)delay options:(UIViewAnimationOptions)options animations:(void (NS_NOESCAPE ^)(void))animations completion:(void (^ __nullable)(BOOL finished))completion NS_SWIFT_DISABLE_ASYNC API_AVAILABLE(ios(4.0));
/// Animates a block's changes at once, ease in and out, with a completion.
+ (void)animateWithDuration:(NSTimeInterval)duration animations:(void (NS_NOESCAPE ^)(void))animations completion:(void (^ __nullable)(BOOL finished))completion NS_SWIFT_DISABLE_ASYNC API_AVAILABLE(ios(4.0));
/// Animates a block's changes at once, ease in and out.
+ (void)animateWithDuration:(NSTimeInterval)duration animations:(void (NS_NOESCAPE ^)(void))animations API_AVAILABLE(ios(4.0));
/// Animates a block's changes with a spring that settles in about `duration` and bounces by `bounce`.
+ (void)animateWithSpringDuration:(NSTimeInterval)duration bounce:(CGFloat)bounce initialSpringVelocity:(CGFloat)velocity delay:(NSTimeInterval)delay options:(UIViewAnimationOptions)options animations:(void (NS_NOESCAPE ^)(void))animations completion:(void (^ __nullable)(BOOL finished))completion NS_SWIFT_DISABLE_ASYNC NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(watchos);
/// Animates a block's changes with a spring of a damping ratio that settles in `duration`.
+ (void)animateWithDuration:(NSTimeInterval)duration delay:(NSTimeInterval)delay usingSpringWithDamping:(CGFloat)dampingRatio initialSpringVelocity:(CGFloat)velocity options:(UIViewAnimationOptions)options animations:(void (NS_NOESCAPE ^)(void))animations completion:(void (^ __nullable)(BOOL finished))completion NS_SWIFT_DISABLE_ASYNC API_AVAILABLE(ios(7.0));
/// Runs a block of changes to a view as a transition, such as a flip or a fade, of the whole view.
+ (void)transitionWithView:(UIView *)view duration:(NSTimeInterval)duration options:(UIViewAnimationOptions)options animations:(void (^ __nullable)(void))animations completion:(void (^ __nullable)(BOOL finished))completion NS_SWIFT_DISABLE_ASYNC API_AVAILABLE(ios(4.0));
/// Replaces one view with another in a transition: the new view takes the old one's place in its superview, or
/// with the show-hide option the old view is hidden and the new one shown.
+ (void)transitionFromView:(UIView *)fromView toView:(UIView *)toView duration:(NSTimeInterval)duration options:(UIViewAnimationOptions)options completion:(void (^ __nullable)(BOOL finished))completion NS_SWIFT_DISABLE_ASYNC API_AVAILABLE(ios(4.0));
/// Runs a system animation on views, with other animations alongside; deleting fades the views and takes them out.
+ (void)performSystemAnimation:(UISystemAnimation)animation onViews:(NSArray<__kindof UIView *> *)views options:(UIViewAnimationOptions)options animations:(void (^ __nullable)(void))parallelAnimations completion:(void (^ __nullable)(BOOL finished))completion NS_SWIFT_DISABLE_ASYNC API_AVAILABLE(ios(7.0));
/// Makes the animations of a block, inside an animation block, repeat and reverse.
+ (void)modifyAnimationsWithRepeatCount:(CGFloat)count autoreverses:(BOOL)autoreverses animations:(void (NS_NOESCAPE ^)(void))animations API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos);
@end

/// Keyframe animations.
@interface UIView (UIViewKeyframeAnimations)
/// Animates the keyframes a block adds over one duration.
+ (void)animateKeyframesWithDuration:(NSTimeInterval)duration delay:(NSTimeInterval)delay options:(UIViewKeyframeAnimationOptions)options animations:(void (NS_NOESCAPE ^)(void))animations completion:(void (^ __nullable)(BOOL finished))completion API_AVAILABLE(ios(7.0));
/// Adds a keyframe, from a share of the way through for a share of the duration, inside a keyframe animation.
+ (void)addKeyframeWithRelativeStartTime:(double)frameStartTime relativeDuration:(double)frameDuration animations:(void (NS_NOESCAPE ^)(void))animations API_AVAILABLE(ios(7.0));
@end

/// The animation API from before blocks.
@interface UIView (UIViewAnimationsWithoutBlocks)
/// Starts collecting changes into an animation, named and with a context for the delegate.
+ (void)beginAnimations:(nullable NSString *)animationID context:(nullable void *)context API_DEPRECATED("Use the block-based animation API instead", ios(2.0, 13.0)) API_UNAVAILABLE(visionos, watchos);
/// Animates the changes collected since the matching `beginAnimations:context:`.
+ (void)commitAnimations API_DEPRECATED("Use the block-based animation API instead", ios(2.0, 13.0)) API_UNAVAILABLE(visionos, watchos);
/// The object told when the animation starts and stops.
+ (void)setAnimationDelegate:(nullable id)delegate API_DEPRECATED("Use the block-based animation API instead", ios(2.0, 13.0)) API_UNAVAILABLE(visionos, watchos);
/// The delegate's method called when the animation starts.
+ (void)setAnimationWillStartSelector:(nullable SEL)selector API_DEPRECATED("Use the block-based animation API instead", ios(2.0, 13.0)) API_UNAVAILABLE(visionos, watchos);
/// The delegate's method called when the animation stops.
+ (void)setAnimationDidStopSelector:(nullable SEL)selector API_DEPRECATED("Use the block-based animation API instead", ios(2.0, 13.0)) API_UNAVAILABLE(visionos, watchos);
/// The duration of the animation being collected.
+ (void)setAnimationDuration:(NSTimeInterval)duration API_DEPRECATED("Use the block-based animation API instead", ios(2.0, 13.0)) API_UNAVAILABLE(visionos, watchos);
/// The delay of the animation being collected.
+ (void)setAnimationDelay:(NSTimeInterval)delay API_DEPRECATED("Use the block-based animation API instead", ios(2.0, 13.0)) API_UNAVAILABLE(visionos, watchos);
/// When the animation being collected starts.
+ (void)setAnimationStartDate:(NSDate *)startDate API_DEPRECATED("Use the block-based animation API instead", ios(2.0, 13.0)) API_UNAVAILABLE(visionos, watchos);
/// The curve of the animation being collected.
+ (void)setAnimationCurve:(UIViewAnimationCurve)curve API_DEPRECATED("Use the block-based animation API instead", ios(2.0, 13.0)) API_UNAVAILABLE(visionos, watchos);
/// How many times the animation being collected repeats.
+ (void)setAnimationRepeatCount:(float)repeatCount API_DEPRECATED("Use the block-based animation API instead", ios(2.0, 13.0)) API_UNAVAILABLE(visionos, watchos);
/// Whether the animation being collected runs back and forth.
+ (void)setAnimationRepeatAutoreverses:(BOOL)repeatAutoreverses API_DEPRECATED("Use the block-based animation API instead", ios(2.0, 13.0)) API_UNAVAILABLE(visionos, watchos);
/// Whether the animation being collected starts from what is on screen.
+ (void)setAnimationBeginsFromCurrentState:(BOOL)fromCurrentState API_DEPRECATED("Use the block-based animation API instead", ios(2.0, 13.0)) API_UNAVAILABLE(visionos, watchos);
/// A transition for a view in the animation being collected.
+ (void)setAnimationTransition:(UIViewAnimationTransition)transition forView:(UIView *)view cache:(BOOL)cache API_DEPRECATED("Use the block-based animation API instead", ios(2.0, 13.0)) API_UNAVAILABLE(visionos, watchos);
@end

NS_ASSUME_NONNULL_END

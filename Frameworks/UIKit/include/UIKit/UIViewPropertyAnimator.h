#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIViewAnimation.h>

@class UICubicTimingParameters, UISpringTimingParameters;

NS_ASSUME_NONNULL_BEGIN

/// The kind of curve a timing curve provider describes.
typedef NS_ENUM(NSInteger, UITimingCurveType) {
    /// One of the named curves.
    UITimingCurveTypeBuiltin,
    /// A cubic Bézier curve.
    UITimingCurveTypeCubic,
    /// A spring.
    UITimingCurveTypeSpring,
    /// A cubic curve and a spring together.
    UITimingCurveTypeComposed,
} API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos);

/// Where an animator is in its life.
typedef NS_ENUM(NSInteger, UIViewAnimatingState) {
    /// Not started, or finished.
    UIViewAnimatingStateInactive,
    /// Started or scrubbed, running or paused.
    UIViewAnimatingStateActive,
    /// Stopped short, waiting to be finished.
    UIViewAnimatingStateStopped,
} API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos);

/// Where an animation ended.
typedef NS_ENUM(NSInteger, UIViewAnimatingPosition) {
    /// At the end values.
    UIViewAnimatingPositionEnd,
    /// Back at the start values.
    UIViewAnimatingPositionStart,
    /// Where the animation was when it was finished.
    UIViewAnimatingPositionCurrent,
} API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos);

/// An object that describes the pace of an animation.
API_UNAVAILABLE(watchos)
@protocol UITimingCurveProvider <NSCoding, NSCopying>
/// The kind of curve.
@property (nonatomic, readonly) UITimingCurveType timingCurveType;
/// The cubic part of the curve, if it has one.
@property (nullable, nonatomic, readonly) UICubicTimingParameters *cubicTimingParameters;
/// The spring part of the curve, if it has one.
@property (nullable, nonatomic, readonly) UISpringTimingParameters *springTimingParameters;
@end

/// An object that runs an animation that can be paused, scrubbed, reversed and stopped.
NS_SWIFT_UI_ACTOR
API_UNAVAILABLE(watchos)
@protocol UIViewAnimating <NSObject>
/// Where the animator is in its life.
@property (nonatomic, readonly) UIViewAnimatingState state;
/// Whether the animation is running.
@property (nonatomic, readonly, getter=isRunning) BOOL running;
/// Whether the animation runs towards its start.
@property (nonatomic, getter=isReversed) BOOL reversed;
/// How far the animation has got, from 0 to 1; setting it pauses and scrubs.
@property (nonatomic) CGFloat fractionComplete;
/// Starts or resumes the animation.
- (void)startAnimation;
/// Starts the animation after a delay.
- (void)startAnimationAfterDelay:(NSTimeInterval)delay;
/// Pauses the animation.
- (void)pauseAnimation;
/// Stops the animation where it is; without finishing, the animator becomes inactive at once.
- (void)stopAnimation:(BOOL)withoutFinishing;
/// Finishes a stopped animation at a position, calling the completions.
- (void)finishAnimationAtPosition:(UIViewAnimatingPosition)finalPosition;
@end

/// An animator that takes on blocks of property changes and completions.
NS_SWIFT_UI_ACTOR
API_UNAVAILABLE(watchos)
@protocol UIViewImplicitlyAnimating <UIViewAnimating>
@optional
/// Adds animations that start a share of the remaining duration later.
- (void)addAnimations:(void (^)(void))animation delayFactor:(CGFloat)delayFactor;
/// Adds animations that run with the others.
- (void)addAnimations:(void (^)(void))animation;
/// Adds a block called when the animation ends, with where it ended.
- (void)addCompletion:(void (^)(UIViewAnimatingPosition finalPosition))completion;
/// Runs a paused or stopped animation on to its end with new timing and a share of the duration.
- (void)continueAnimationWithTimingParameters:(nullable id <UITimingCurveProvider>)parameters durationFactor:(CGFloat)durationFactor;
@end

/// The timing of a cubic Bézier curve from (0, 0) to (1, 1).
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos)
@interface UICubicTimingParameters : NSObject <UITimingCurveProvider>
/// The named curve, when the parameters were made from one.
@property (nonatomic, readonly) UIViewAnimationCurve animationCurve;
/// The first control point.
@property (nonatomic, readonly) CGPoint controlPoint1;
/// The second control point.
@property (nonatomic, readonly) CGPoint controlPoint2;
/// The system's default curve.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Parameters read from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// The curve of a named animation curve.
- (instancetype)initWithAnimationCurve:(UIViewAnimationCurve)curve NS_DESIGNATED_INITIALIZER;
/// A curve through two control points.
- (instancetype)initWithControlPoint1:(CGPoint)point1 controlPoint2:(CGPoint)point2 NS_DESIGNATED_INITIALIZER;
@end

/// The timing of a damped spring.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos)
@interface UISpringTimingParameters : NSObject <UITimingCurveProvider>
/// The spring's starting speed, in shares of the distance a second.
@property (nonatomic, readonly) CGVector initialVelocity;
/// The system's default spring.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Parameters read from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// A spring of a damping ratio that settles in the animator's duration.
- (instancetype)initWithDampingRatio:(CGFloat)ratio initialVelocity:(CGVector)velocity NS_DESIGNATED_INITIALIZER;
/// A spring of a mass, stiffness and damping; it takes as long as it takes to settle.
- (instancetype)initWithMass:(CGFloat)mass stiffness:(CGFloat)stiffness damping:(CGFloat)damping initialVelocity:(CGVector)velocity NS_DESIGNATED_INITIALIZER;
/// A spring of a damping ratio, starting at rest.
- (instancetype)initWithDampingRatio:(CGFloat)ratio;
/// A spring that settles in about a duration and bounces by a share from -1 to 1.
- (instancetype)initWithDuration:(NSTimeInterval)duration bounce:(CGFloat)bounce initialVelocity:(CGVector)velocity NS_DESIGNATED_INITIALIZER API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(watchos);
/// A spring that settles in about a duration and bounces by a share, starting at rest.
- (instancetype)initWithDuration:(NSTimeInterval)duration bounce:(CGFloat)bounce API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(watchos);
@end

/// An animator of view property changes that can be paused, scrubbed, reversed and stopped.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos)
@interface UIViewPropertyAnimator : NSObject <UIViewImplicitlyAnimating, NSCopying>
/// The animator's timing.
@property (nullable, nonatomic, copy, readonly) id <UITimingCurveProvider> timingParameters;
/// How long the animation runs.
@property (nonatomic, readonly) NSTimeInterval duration;
/// How long the animation waits after starting.
@property (nonatomic, readonly) NSTimeInterval delay;
/// Whether the animating views take touches; YES by default.
@property (nonatomic, getter=isUserInteractionEnabled) BOOL userInteractionEnabled;
/// Whether hit testing on the animating views is left to the app; NO by default.
@property (nonatomic, getter=isManualHitTestingEnabled) BOOL manualHitTestingEnabled;
/// Whether the animation can be paused and stopped; YES by default.
@property (nonatomic, getter=isInterruptible) BOOL interruptible;
/// Whether scrubbing moves evenly instead of along the curve; YES by default.
@property (nonatomic) BOOL scrubsLinearly API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos);
/// Whether the animator pauses at the end instead of finishing; NO by default.
@property (nonatomic) BOOL pausesOnCompletion API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos);
/// Whether pending property updates are applied before and after the animations; NO by default.
@property (nonatomic) BOOL flushUpdates API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
/// An animator of a duration and timing, without animations yet.
- (instancetype)initWithDuration:(NSTimeInterval)duration timingParameters:(id <UITimingCurveProvider>)parameters NS_DESIGNATED_INITIALIZER;
/// An animator of a named curve.
- (instancetype)initWithDuration:(NSTimeInterval)duration curve:(UIViewAnimationCurve)curve animations:(void (^ __nullable)(void))animations;
/// An animator of a cubic curve through two control points.
- (instancetype)initWithDuration:(NSTimeInterval)duration controlPoint1:(CGPoint)point1 controlPoint2:(CGPoint)point2 animations:(void (^ __nullable)(void))animations;
/// An animator of a spring with a damping ratio.
- (instancetype)initWithDuration:(NSTimeInterval)duration dampingRatio:(CGFloat)ratio animations:(void (^ __nullable)(void))animations;
/// An animator that has already started.
+ (instancetype)runningPropertyAnimatorWithDuration:(NSTimeInterval)duration delay:(NSTimeInterval)delay options:(UIViewAnimationOptions)options animations:(void (^)(void))animations completion:(void (^ __nullable)(UIViewAnimatingPosition finalPosition))completion;
/// Adds animations that start a share of the remaining duration later.
- (void)addAnimations:(void (^)(void))animation delayFactor:(CGFloat)delayFactor;
/// Adds animations that run with the others.
- (void)addAnimations:(void (^)(void))animation;
/// Adds a block called when the animation ends, with where it ended.
- (void)addCompletion:(void (^)(UIViewAnimatingPosition finalPosition))completion;
/// Runs a paused or stopped animation on to its end with new timing and a share of the duration.
- (void)continueAnimationWithTimingParameters:(nullable id <UITimingCurveProvider>)parameters durationFactor:(CGFloat)durationFactor;
@end

NS_ASSUME_NONNULL_END

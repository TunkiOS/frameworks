#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <QuartzCore/CAMediaTiming.h>
#import <QuartzCore/CALayer.h>
#import <QuartzCore/CAMediaTimingFunction.h>
#import <QuartzCore/CAValueFunction.h>

NS_ASSUME_NONNULL_BEGIN

@class CAAnimation;

/// How a keyframe animation fills in between its values, as a name.
typedef NSString * CAAnimationCalculationMode NS_TYPED_ENUM;
/// How an animation along a path turns the layer, as a name.
typedef NSString * CAAnimationRotationMode NS_TYPED_ENUM;
/// The kind of change a transition shows, as a name.
typedef NSString * CATransitionType NS_TYPED_ENUM;
/// The side a transition comes from, as a name.
typedef NSString * CATransitionSubtype NS_TYPED_ENUM;

/// Moves in a straight line from each value to the next.
extern CAAnimationCalculationMode const kCAAnimationLinear NS_SWIFT_NAME(linear);
/// Jumps from value to value with nothing between.
extern CAAnimationCalculationMode const kCAAnimationDiscrete NS_SWIFT_NAME(discrete);
/// Moves at one speed all along, so key times are ignored.
extern CAAnimationCalculationMode const kCAAnimationPaced NS_SWIFT_NAME(paced);
/// Moves along a smooth curve through the values.
extern CAAnimationCalculationMode const kCAAnimationCubic NS_SWIFT_NAME(cubic);
/// A smooth curve through the values, at one speed all along.
extern CAAnimationCalculationMode const kCAAnimationCubicPaced NS_SWIFT_NAME(cubicPaced);

/// The layer turns to face the direction of travel.
extern CAAnimationRotationMode const kCAAnimationRotateAuto NS_SWIFT_NAME(rotateAuto);
/// The layer turns to face against the direction of travel.
extern CAAnimationRotationMode const kCAAnimationRotateAutoReverse NS_SWIFT_NAME(rotateAutoReverse);

/// The new content fades in over the old.
extern CATransitionType const kCATransitionFade NS_SWIFT_NAME(fade);
/// The new content slides in over the old.
extern CATransitionType const kCATransitionMoveIn NS_SWIFT_NAME(moveIn);
/// The new content pushes the old out.
extern CATransitionType const kCATransitionPush NS_SWIFT_NAME(push);
/// The old content slides away to show the new.
extern CATransitionType const kCATransitionReveal NS_SWIFT_NAME(reveal);

/// The transition comes from the right edge.
extern CATransitionSubtype const kCATransitionFromRight NS_SWIFT_NAME(fromRight);
/// The transition comes from the left edge.
extern CATransitionSubtype const kCATransitionFromLeft NS_SWIFT_NAME(fromLeft);
/// The transition comes from the top edge.
extern CATransitionSubtype const kCATransitionFromTop NS_SWIFT_NAME(fromTop);
/// The transition comes from the bottom edge.
extern CATransitionSubtype const kCATransitionFromBottom NS_SWIFT_NAME(fromBottom);

/// What an object that runs an animation can be told as it goes.
@protocol CAAnimationDelegate <NSObject>
@optional
/// The animation has begun running.
- (void)animationDidStart:(CAAnimation *)anim;
/// The animation has stopped; the flag is YES when it ran to its end and NO when it was cut short.
- (void)animationDidStop:(CAAnimation *)anim finished:(BOOL)flag;
@end

/// The base of all animations: timing, pacing, and the delegate told how
/// it goes. An animation changes nothing by itself; the object it is
/// added to reads its values at the current time. Copies are shallow.
NS_SWIFT_NAME(CAAnimation)
@interface CAAnimation : NSObject <CAMediaTiming, NSCopying, NSSecureCoding, CAAction>

- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes an animation from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// A new animation with the default settings.
+ (instancetype)animation NS_SWIFT_NAME(animation());
/// The default of a setting by its key, or nil when it is zero, false or unset.
+ (nullable id)defaultValueForKey:(NSString *)key;
/// Whether the setting would be saved when an animation is archived:
/// when its value is not the default.
- (BOOL)shouldArchiveValueForKey:(NSString *)key;

/// The curve that paces the animation; nil is linear.
@property (nonatomic, strong, nullable) CAMediaTimingFunction *timingFunction;
/// The object told when the animation starts and stops.
@property (nonatomic, strong, nullable) id<CAAnimationDelegate> delegate;
/// Whether the object running the animation drops it when it ends.
@property (nonatomic, getter=isRemovedOnCompletion) BOOL removedOnCompletion NS_SWIFT_NAME(isRemovedOnCompletion);
/// The frame rates the animation asks for; no preference at first. Nothing here runs a display, so this is only kept.
@property (nonatomic) CAFrameRateRange preferredFrameRateRange;

/// The time of the parent's clock at which the animation ends, repeats
/// included and speed and time offset taken into account; infinity when
/// it never ends, or when the speed is not positive.
- (CFTimeInterval)_compatEndTime;
/// The length of one pass in seconds as it is used: the duration if
/// set, else a quarter second (a spring's settling time for a spring).
- (CFTimeInterval)_compatResolvedDuration;
/// How far through one pass the animation is at a time of its parent's
/// clock, from 0 to 1 (a reversed pass counts back down), as a number;
/// nil when the animation has no effect then: before it begins without a
/// fill, or after it ends without one.
- (nullable NSNumber *)_compatProgressAtTime:(CFTimeInterval)time;
/// The values the animation gives at a time of its parent's clock, by key
/// path. The model values are what the animated object has now, by key
/// path, for values an animation leaves out (a from or a to). Empty
/// when the animation has no effect then. A group gives its children's
/// values; a transition gives none.
- (NSDictionary<NSString *, id> *)_compatValuesAtTime:(CFTimeInterval)time modelValues:(NSDictionary<NSString *, id> *)modelValues;

@end

/// An animation of one named property of the object it runs on.
NS_SWIFT_NAME(CAPropertyAnimation)
@interface CAPropertyAnimation : CAAnimation

- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes an animation from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// Archiving is secure.
@property (class, readonly) BOOL supportsSecureCoding;

/// Makes an animation of the key path; the same as `+animationWithKeyPath:`, spelled as an initializer.
- (instancetype)initWithKeyPath:(nullable NSString *)path;
/// A new animation of the key path.
+ (instancetype)animationWithKeyPath:(nullable NSString *)path NS_SWIFT_NAME(animation(withKeyPath:));

/// The property the animation changes, as a key path.
@property (nonatomic, copy, nullable) NSString *keyPath;
/// Whether its values are added to the property's own instead of replacing it.
@property (nonatomic, getter=isAdditive) BOOL additive NS_SWIFT_NAME(isAdditive);
/// Whether each repeat adds to where the one before it ended.
@property (nonatomic, getter=isCumulative) BOOL cumulative NS_SWIFT_NAME(isCumulative);
/// A function that turns the animated numbers into a transform.
@property (nonatomic, strong, nullable) CAValueFunction *valueFunction;

/// The animation's value at a time of its parent's clock, given what the
/// model has now (nil when it has no value); nil when the animation has
/// no effect then or lacks the values to give one.
- (nullable id)_compatValueAtTime:(CFTimeInterval)time modelValue:(nullable id)modelValue;

@end

/// An animation from one value to another: both, or one and the model's
/// current value, or one and a difference.
NS_SWIFT_NAME(CABasicAnimation)
@interface CABasicAnimation : CAPropertyAnimation

- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes an animation from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// Archiving is secure.
@property (class, readonly) BOOL supportsSecureCoding;

/// Where the animation starts; with none, the property's current value.
@property (nonatomic, strong, nullable) id fromValue;
/// Where the animation ends; with none, the property's current value.
@property (nonatomic, strong, nullable) id toValue;
/// How far the animation goes from its start, or back from its end.
@property (nonatomic, strong, nullable) id byValue;

@end

/// An animation through a list of values, or along a path, each reached
/// at its key time.
NS_SWIFT_NAME(CAKeyframeAnimation)
@interface CAKeyframeAnimation : CAPropertyAnimation

- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes an animation from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// Archiving is secure.
@property (class, readonly) BOOL supportsSecureCoding;

/// The values, in order.
@property (nonatomic, copy, nullable) NSArray *values;
/// A path whose points are followed in place of values.
@property (nonatomic, nullable) CGPathRef path;
/// When each value is reached, from 0 to 1 and rising; evenly spaced if
/// the count does not match the values.
@property (nonatomic, copy, nullable) NSArray<NSNumber *> *keyTimes;
/// The pacing between each value and the next.
@property (nonatomic, copy, nullable) NSArray<CAMediaTimingFunction *> *timingFunctions;
/// How the values in between are found.
@property (nonatomic, copy) CAAnimationCalculationMode calculationMode;
/// How tightly the cubic curve bends at each value; zero by default.
@property (nonatomic, copy, nullable) NSArray<NSNumber *> *tensionValues;
/// How much speed and direction carry through each value of a cubic curve.
@property (nonatomic, copy, nullable) NSArray<NSNumber *> *continuityValues;
/// Whether the cubic curve leans before or after each value.
@property (nonatomic, copy, nullable) NSArray<NSNumber *> *biasValues;
/// How a path animation turns the object; nil leaves it as it is.
@property (nonatomic, copy, nullable) CAAnimationRotationMode rotationMode;

@end

/// A basic animation paced by a damped spring: it overshoots and settles
/// instead of following a curve.
NS_SWIFT_NAME(CASpringAnimation)
@interface CASpringAnimation : CABasicAnimation

- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes an animation from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// Archiving is secure.
@property (class, readonly) BOOL supportsSecureCoding;

/// Makes a spring that takes about the given time to swing and has the given bounce.
- (instancetype)initWithPerceptualDuration:(CFTimeInterval)perceptualDuration bounce:(CGFloat)bounce NS_DESIGNATED_INITIALIZER;

/// The mass on the spring; the default is 1.
@property (nonatomic) CGFloat mass;
/// How hard the spring pulls; the default is 100.
@property (nonatomic) CGFloat stiffness;
/// How strongly motion is resisted; the default is 10.
@property (nonatomic) CGFloat damping;
/// The speed at the start, as a fraction of the way to the end per second.
@property (nonatomic) CGFloat initialVelocity;
/// Whether a damping beyond the critical amount is used as it is; if not, it is capped there.
@property (nonatomic) BOOL allowsOverdamping;
/// How long until the spring stays within a thousandth of its end.
@property (nonatomic, readonly) CFTimeInterval settlingDuration;
/// The time of one swing implied by the stiffness and mass.
@property (nonatomic, readonly) CFTimeInterval perceptualDuration;
/// How bouncy the damping makes it: 0 is critical, positive overshoots, negative is overdamped.
@property (nonatomic, readonly) CGFloat bounce;

/// How far along the way from the start to the end the spring is,
/// a number that overshoots 1 while it bounces, at a time since it started.
- (double)_compatProgressAtElapsedTime:(CFTimeInterval)time;

@end

/// A change of a layer's whole content, shown as an effect in place of animating a property.
NS_SWIFT_NAME(CATransition)
@interface CATransition : CAAnimation

- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes an animation from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// Archiving is secure.
@property (class, readonly) BOOL supportsSecureCoding;

/// The effect.
@property (nonatomic, copy) CATransitionType type;
/// The side it comes from; nil if it has none.
@property (nonatomic, copy, nullable) CATransitionSubtype subtype;
/// How far through the effect it begins, 0 to 1.
@property (nonatomic) float startProgress;
/// How far through the effect it ends, 0 to 1.
@property (nonatomic) float endProgress;
/// A filter the transition applies; none at first.
@property (nonatomic, strong, nullable) id filter;

@end

/// Animations run together on one timeline: the group's timing applies to
/// the children, each of which adds its own on top. A child without a
/// duration lasts as long as the group.
NS_SWIFT_NAME(CAAnimationGroup)
@interface CAAnimationGroup : CAAnimation

- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes an animation from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// Archiving is secure.
@property (class, readonly) BOOL supportsSecureCoding;

/// The animations in the group.
@property (nonatomic, copy, nullable) NSArray<CAAnimation *> *animations;

@end

NS_ASSUME_NONNULL_END

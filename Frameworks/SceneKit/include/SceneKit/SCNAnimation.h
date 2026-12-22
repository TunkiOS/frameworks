#pragma once
#include <os/availability.h>
#import <SceneKit/SceneKitTypes.h>
#import <QuartzCore/QuartzCore.h>

@class SCNAnimation;
@class SCNAnimationEvent;
@class SCNAnimationPlayer;
@protocol SCNAnimatable;

/// A change of a property over time.
@protocol SCNAnimation <NSObject>
@end

#import <SceneKit/SCNCAAnimationExtensions.h>

/// Told when an animation starts.
typedef void (^SCNAnimationDidStartBlock)(SCNAnimation * _Nonnull __strong, id<SCNAnimatable> _Nonnull);
/// Told when an animation stops, and whether it got to the end.
typedef void (^SCNAnimationDidStopBlock)(SCNAnimation * _Nonnull __strong, id<SCNAnimatable> _Nonnull __strong, BOOL);

#ifdef __cplusplus
extern "C" {
#endif

/// How an animation speeds up and slows down.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0))
@interface SCNTimingFunction : NSObject <NSSecureCoding>
/// Makes one from a mode.
+ (nonnull SCNTimingFunction *)functionWithTimingMode:(SCNActionTimingMode)timingMode;
/// Makes one from Core Animation's.
+ (nonnull SCNTimingFunction *)functionWithCAMediaTimingFunction:(nonnull CAMediaTimingFunction *)caTimingFunction;
@end

/// What animations change.
@protocol SCNAnimatable <NSObject>
/// Adds an animation, SceneKit's or Core Animation's, under a key; without a key it gets one of its own.
- (void)addAnimation:(nonnull id<SCNAnimation>)animation forKey:(nullable NSString *)key;
/// Adds a player under a key.
- (void)addAnimationPlayer:(nonnull SCNAnimationPlayer *)player forKey:(nullable NSString *)key API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
/// Takes all animations away.
- (void)removeAllAnimations;
/// Takes all animations away, their effect fading.
- (void)removeAllAnimationsWithBlendOutDuration:(CGFloat)duration API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0));
/// Takes the animation under a key away.
- (void)removeAnimationForKey:(nonnull NSString *)key;
/// Takes an animation away, its effect fading.
- (void)removeAnimationForKey:(nonnull NSString *)key blendOutDuration:(CGFloat)duration API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
/// The keys of the animations here.
@property (readonly) NSArray<NSString *> * _Nonnull animationKeys;
/// The player under a key.
- (nullable SCNAnimationPlayer *)animationPlayerForKey:(nonnull NSString *)key API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
/// Takes an animation away, its effect fading.
- (void)removeAnimationForKey:(nonnull NSString *)key fadeOutDuration:(CGFloat)duration API_DEPRECATED("No longer supported.", macos(10.10, 10.13), ios(8.0, 11.0), tvos(9.0, 11.0), watchos(3.0, 4.0));
/// A copy of the animation under a key.
- (nullable CAAnimation *)animationForKey:(nonnull NSString *)key API_DEPRECATED("No longer supported.", macos(10.8, 10.13), ios(8.0, 11.0), tvos(9.0, 11.0));
/// Stops an animation where it is.
- (void)pauseAnimationForKey:(nonnull NSString *)key API_DEPRECATED("No longer supported.", macos(10.9, 10.13), ios(8.0, 11.0), tvos(9.0, 11.0), watchos(3.0, 4.0));
/// Goes on with an animation from where it stopped.
- (void)resumeAnimationForKey:(nonnull NSString *)key API_DEPRECATED("No longer supported.", macos(10.9, 10.13), ios(8.0, 11.0), tvos(9.0, 11.0), watchos(3.0, 4.0));
/// Changes how fast an animation goes.
- (void)setSpeed:(CGFloat)speed forAnimationKey:(nonnull NSString *)key API_DEPRECATED("No longer supported.", macos(10.12, 10.13), ios(10.0, 11.0), tvos(10.0, 11.0), watchos(3.0, 4.0));
/// Whether an animation stands still.
- (BOOL)isAnimationForKeyPaused:(nonnull NSString *)key API_DEPRECATED("No longer supported.", macos(10.9, 10.13), ios(8.0, 11.0), tvos(9.0, 11.0), watchos(3.0, 4.0));
@end

/// A change of a property over time.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0))
@interface SCNAnimation : NSObject <SCNAnimation, NSCopying, NSSecureCoding>
/// Reads the animation in a file.
+ (nonnull SCNAnimation *)animationWithContentsOfURL:(nonnull NSURL *)animationUrl;
/// Reads the animation in a file of the main bundle.
+ (nonnull SCNAnimation *)animationNamed:(nonnull NSString *)animationName;
/// Makes one from Core Animation's.
+ (nonnull SCNAnimation *)animationWithCAAnimation:(nonnull CAAnimation *)caAnimation;
/// How long it takes once.
@property (nonatomic) NSTimeInterval duration;
/// The path of the property it changes.
@property (copy, nonatomic, nullable) NSString *keyPath;
/// How it speeds up and slows down.
@property (retain, nonatomic) SCNTimingFunction * _Nonnull timingFunction;
/// How long its effect takes to be full.
@property (nonatomic) NSTimeInterval blendInDuration;
/// How long its effect takes to fade at the end.
@property (nonatomic) NSTimeInterval blendOutDuration;
/// Whether it goes away at its end.
@property (getter=isRemovedOnCompletion, nonatomic) BOOL removedOnCompletion;
/// Whether the property keeps the last value once it is over.
@property (getter=isAppliedOnCompletion, nonatomic) BOOL appliedOnCompletion;
/// How many times it runs; 0 is once.
@property (nonatomic) CGFloat repeatCount;
/// Whether it runs backward after each time.
@property (nonatomic) BOOL autoreverses;
/// How long it waits first.
@property (nonatomic) NSTimeInterval startDelay;
/// Where in it to start.
@property (nonatomic) NSTimeInterval timeOffset;
/// Whether the last value stays after the end.
@property (nonatomic) BOOL fillsForward;
/// Whether the first value holds before the start.
@property (nonatomic) BOOL fillsBackward;
/// Whether it goes by the scene's time, and not from when it was added.
@property (nonatomic) BOOL usesSceneTimeBase;
/// Run when it starts.
@property (copy, nonatomic, nullable) SCNAnimationDidStartBlock animationDidStart;
/// Run when it stops.
@property (copy, nonatomic, nullable) SCNAnimationDidStopBlock animationDidStop;
/// What to run as the animation passes some points.
@property (copy, nonatomic, nullable) NSArray<SCNAnimationEvent *> *animationEvents;
/// Whether its values are added to the property's own.
@property (getter=isAdditive, nonatomic) BOOL additive;
/// Whether each time goes on from where the last ended.
@property (getter=isCumulative, nonatomic) BOOL cumulative;
@end

/// Plays an animation on an object.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0))
@interface SCNAnimationPlayer : NSObject <SCNAnimatable, NSCopying, NSSecureCoding>
/// Makes one for an animation.
+ (nonnull SCNAnimationPlayer *)animationPlayerWithAnimation:(nonnull SCNAnimation *)animation;
/// What it plays.
@property (readonly, nonatomic) SCNAnimation * _Nonnull animation;
/// How fast time goes for it; 1 is as usual.
@property (nonatomic) CGFloat speed;
/// How much of the effect there is, from 0 to 1.
@property (nonatomic) CGFloat blendFactor;
/// Whether its time stands still.
@property (nonatomic) BOOL paused;
/// Starts, or goes on.
- (void)play;
/// Stops and goes back to the start.
- (void)stop;
/// Stops, the effect fading.
- (void)stopWithBlendOutDuration:(NSTimeInterval)duration;
@end

/// Run at an event, told whether the animation goes backward.
typedef void (^SCNAnimationEventBlock)(id<SCNAnimation> _Nonnull __strong, id _Nonnull __strong, BOOL);

/// A block at a point of an animation.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.9))
@interface SCNAnimationEvent : NSObject
/// Makes one for a point from 0, the start, to 1, the end.
+ (nonnull instancetype)animationEventWithKeyTime:(CGFloat)time block:(nonnull SCNAnimationEventBlock)eventBlock;
@end

#ifdef __cplusplus
}
#endif

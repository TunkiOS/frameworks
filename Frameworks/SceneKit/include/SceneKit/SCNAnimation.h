#pragma once
#include <os/availability.h>
#import <SceneKit/SceneKitTypes.h>
#import <QuartzCore/QuartzCore.h>

@class SCNAnimation;
@class SCNAnimationEvent;
@class SCNAnimationPlayer;
@protocol SCNAnimatable;

@protocol SCNAnimation <NSObject>
@end

#import <SceneKit/SCNCAAnimationExtensions.h>

typedef void (^SCNAnimationDidStartBlock)(SCNAnimation * _Nonnull __strong, id<SCNAnimatable> _Nonnull);
typedef void (^SCNAnimationDidStopBlock)(SCNAnimation * _Nonnull __strong, id<SCNAnimatable> _Nonnull __strong, BOOL);

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0))
@interface SCNTimingFunction : NSObject <NSSecureCoding>
+ (nonnull SCNTimingFunction *)functionWithTimingMode:(SCNActionTimingMode)timingMode;
+ (nonnull SCNTimingFunction *)functionWithCAMediaTimingFunction:(nonnull CAMediaTimingFunction *)caTimingFunction;
@end

@protocol SCNAnimatable <NSObject>
- (void)addAnimation:(nonnull id<SCNAnimation>)animation forKey:(nullable NSString *)key;
- (void)addAnimationPlayer:(nonnull SCNAnimationPlayer *)player forKey:(nullable NSString *)key API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
- (void)removeAllAnimations;
- (void)removeAllAnimationsWithBlendOutDuration:(CGFloat)duration API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0));
- (void)removeAnimationForKey:(nonnull NSString *)key;
- (void)removeAnimationForKey:(nonnull NSString *)key blendOutDuration:(CGFloat)duration API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
@property (readonly) NSArray<NSString *> * _Nonnull animationKeys;
- (nullable SCNAnimationPlayer *)animationPlayerForKey:(nonnull NSString *)key API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
- (void)removeAnimationForKey:(nonnull NSString *)key fadeOutDuration:(CGFloat)duration API_DEPRECATED("No longer supported.", macos(10.10, 10.13), ios(8.0, 11.0), tvos(9.0, 11.0), watchos(3.0, 4.0));
- (nullable CAAnimation *)animationForKey:(nonnull NSString *)key API_DEPRECATED("No longer supported.", macos(10.8, 10.13), ios(8.0, 11.0), tvos(9.0, 11.0));
- (void)pauseAnimationForKey:(nonnull NSString *)key API_DEPRECATED("No longer supported.", macos(10.9, 10.13), ios(8.0, 11.0), tvos(9.0, 11.0), watchos(3.0, 4.0));
- (void)resumeAnimationForKey:(nonnull NSString *)key API_DEPRECATED("No longer supported.", macos(10.9, 10.13), ios(8.0, 11.0), tvos(9.0, 11.0), watchos(3.0, 4.0));
- (void)setSpeed:(CGFloat)speed forAnimationKey:(nonnull NSString *)key API_DEPRECATED("No longer supported.", macos(10.12, 10.13), ios(10.0, 11.0), tvos(10.0, 11.0), watchos(3.0, 4.0));
- (BOOL)isAnimationForKeyPaused:(nonnull NSString *)key API_DEPRECATED("No longer supported.", macos(10.9, 10.13), ios(8.0, 11.0), tvos(9.0, 11.0), watchos(3.0, 4.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0))
@interface SCNAnimation : NSObject <SCNAnimation, NSCopying, NSSecureCoding>
+ (nonnull SCNAnimation *)animationWithContentsOfURL:(nonnull NSURL *)animationUrl;
+ (nonnull SCNAnimation *)animationNamed:(nonnull NSString *)animationName;
+ (nonnull SCNAnimation *)animationWithCAAnimation:(nonnull CAAnimation *)caAnimation;
@property (nonatomic) NSTimeInterval duration;
@property (copy, nonatomic, nullable) NSString *keyPath;
@property (retain, nonatomic) SCNTimingFunction * _Nonnull timingFunction;
@property (nonatomic) NSTimeInterval blendInDuration;
@property (nonatomic) NSTimeInterval blendOutDuration;
@property (getter=isRemovedOnCompletion, nonatomic) BOOL removedOnCompletion;
@property (getter=isAppliedOnCompletion, nonatomic) BOOL appliedOnCompletion;
@property (nonatomic) CGFloat repeatCount;
@property (nonatomic) BOOL autoreverses;
@property (nonatomic) NSTimeInterval startDelay;
@property (nonatomic) NSTimeInterval timeOffset;
@property (nonatomic) BOOL fillsForward;
@property (nonatomic) BOOL fillsBackward;
@property (nonatomic) BOOL usesSceneTimeBase;
@property (copy, nonatomic, nullable) SCNAnimationDidStartBlock animationDidStart;
@property (copy, nonatomic, nullable) SCNAnimationDidStopBlock animationDidStop;
@property (copy, nonatomic, nullable) NSArray<SCNAnimationEvent *> *animationEvents;
@property (getter=isAdditive, nonatomic) BOOL additive;
@property (getter=isCumulative, nonatomic) BOOL cumulative;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0))
@interface SCNAnimationPlayer : NSObject <SCNAnimatable, NSCopying, NSSecureCoding>
+ (nonnull SCNAnimationPlayer *)animationPlayerWithAnimation:(nonnull SCNAnimation *)animation;
@property (readonly, nonatomic) SCNAnimation * _Nonnull animation;
@property (nonatomic) CGFloat speed;
@property (nonatomic) CGFloat blendFactor;
@property (nonatomic) BOOL paused;
- (void)play;
- (void)stop;
- (void)stopWithBlendOutDuration:(NSTimeInterval)duration;
@end

typedef void (^SCNAnimationEventBlock)(id<SCNAnimation> _Nonnull __strong, id _Nonnull __strong, BOOL);

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.9))
@interface SCNAnimationEvent : NSObject
+ (nonnull instancetype)animationEventWithKeyTime:(CGFloat)time block:(nonnull SCNAnimationEventBlock)eventBlock;
@end

#ifdef __cplusplus
}
#endif

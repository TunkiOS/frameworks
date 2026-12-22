#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0)) __attribute__((swift_private))
@interface NSSymbolEffectOptionsRepeatBehavior : NSObject <NSCopying, NSSecureCoding>
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)behaviorPeriodic;
+ (nonnull instancetype)behaviorPeriodicWithCount:(NSInteger)count;
+ (nonnull instancetype)behaviorPeriodicWithDelay:(double)delay;
+ (nonnull instancetype)behaviorPeriodicWithCount:(NSInteger)count delay:(double)delay;
+ (nonnull instancetype)behaviorContinuous;
@end

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((swift_private))
@interface NSSymbolEffectOptions : NSObject <NSCopying, NSSecureCoding>
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)options;
+ (nonnull instancetype)optionsWithRepeating API_DEPRECATED("No longer supported.", macos(14.0, 100000), ios(17.0, 100000), tvos(17.0, 100000), watchos(10.0, 100000), visionos(1.0, 100000));
- (nonnull instancetype)optionsWithRepeating API_DEPRECATED("No longer supported.", macos(14.0, 100000), ios(17.0, 100000), tvos(17.0, 100000), watchos(10.0, 100000), visionos(1.0, 100000));
+ (nonnull instancetype)optionsWithNonRepeating;
- (nonnull instancetype)optionsWithNonRepeating;
+ (nonnull instancetype)optionsWithRepeatCount:(NSInteger)count API_DEPRECATED("No longer supported.", macos(14.0, 100000), ios(17.0, 100000), tvos(17.0, 100000), watchos(10.0, 100000), visionos(1.0, 100000));
- (nonnull instancetype)optionsWithRepeatCount:(NSInteger)count API_DEPRECATED("No longer supported.", macos(14.0, 100000), ios(17.0, 100000), tvos(17.0, 100000), watchos(10.0, 100000), visionos(1.0, 100000));
+ (nonnull instancetype)optionsWithSpeed:(double)speed;
- (nonnull instancetype)optionsWithSpeed:(double)speed;
+ (nonnull instancetype)optionsWithRepeatBehavior:(nonnull NSSymbolEffectOptionsRepeatBehavior *)behavior API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0));
- (nonnull instancetype)optionsWithRepeatBehavior:(nonnull NSSymbolEffectOptionsRepeatBehavior *)behavior API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0));
@end

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((swift_private))
@interface NSSymbolEffect : NSObject <NSCopying, NSSecureCoding>
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@end

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((swift_private))
@interface NSSymbolPulseEffect : NSSymbolEffect
+ (nonnull instancetype)effect;
- (nonnull instancetype)effectWithByLayer;
- (nonnull instancetype)effectWithWholeSymbol;
@end

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((swift_private))
@interface NSSymbolBounceEffect : NSSymbolEffect
+ (nonnull instancetype)effect;
+ (nonnull instancetype)bounceUpEffect;
+ (nonnull instancetype)bounceDownEffect;
- (nonnull instancetype)effectWithByLayer;
- (nonnull instancetype)effectWithWholeSymbol;
@end

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((swift_private))
@interface NSSymbolVariableColorEffect : NSSymbolEffect
+ (nonnull instancetype)effect;
- (nonnull instancetype)effectWithIterative;
- (nonnull instancetype)effectWithCumulative;
- (nonnull instancetype)effectWithReversing;
- (nonnull instancetype)effectWithNonReversing;
- (nonnull instancetype)effectWithHideInactiveLayers;
- (nonnull instancetype)effectWithDimInactiveLayers;
@end

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((swift_private))
@interface NSSymbolScaleEffect : NSSymbolEffect
+ (nonnull instancetype)effect;
+ (nonnull instancetype)scaleUpEffect;
+ (nonnull instancetype)scaleDownEffect;
- (nonnull instancetype)effectWithByLayer;
- (nonnull instancetype)effectWithWholeSymbol;
@end

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((swift_private))
@interface NSSymbolAppearEffect : NSSymbolEffect
+ (nonnull instancetype)effect;
+ (nonnull instancetype)appearUpEffect;
+ (nonnull instancetype)appearDownEffect;
- (nonnull instancetype)effectWithByLayer;
- (nonnull instancetype)effectWithWholeSymbol;
@end

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((swift_private))
@interface NSSymbolDisappearEffect : NSSymbolEffect
+ (nonnull instancetype)effect;
+ (nonnull instancetype)disappearUpEffect;
+ (nonnull instancetype)disappearDownEffect;
- (nonnull instancetype)effectWithByLayer;
- (nonnull instancetype)effectWithWholeSymbol;
@end

API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0)) __attribute__((swift_private))
@interface NSSymbolWiggleEffect : NSSymbolEffect
+ (nonnull instancetype)effect;
+ (nonnull instancetype)wiggleClockwiseEffect;
+ (nonnull instancetype)wiggleCounterClockwiseEffect;
+ (nonnull instancetype)wiggleLeftEffect;
+ (nonnull instancetype)wiggleRightEffect;
+ (nonnull instancetype)wiggleUpEffect;
+ (nonnull instancetype)wiggleDownEffect;
+ (nonnull instancetype)wiggleForwardEffect;
+ (nonnull instancetype)wiggleBackwardEffect;
+ (nonnull instancetype)wiggleCustomAngleEffect:(double)angle;
- (nonnull instancetype)effectWithByLayer;
- (nonnull instancetype)effectWithWholeSymbol;
@end

API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0)) __attribute__((swift_private))
@interface NSSymbolRotateEffect : NSSymbolEffect
+ (nonnull instancetype)effect;
+ (nonnull instancetype)rotateClockwiseEffect;
+ (nonnull instancetype)rotateCounterClockwiseEffect;
- (nonnull instancetype)effectWithByLayer;
- (nonnull instancetype)effectWithWholeSymbol;
@end

API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0)) __attribute__((swift_private))
@interface NSSymbolBreatheEffect : NSSymbolEffect
+ (nonnull instancetype)effect;
+ (nonnull instancetype)breathePulseEffect;
+ (nonnull instancetype)breathePlainEffect;
- (nonnull instancetype)effectWithByLayer;
- (nonnull instancetype)effectWithWholeSymbol;
@end

API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0)) __attribute__((swift_private))
@interface NSSymbolDrawOnEffect : NSSymbolEffect
+ (nonnull instancetype)effect;
- (nonnull instancetype)effectWithByLayer;
- (nonnull instancetype)effectWithWholeSymbol;
- (nonnull instancetype)effectWithIndividually;
@end

API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0)) __attribute__((swift_private))
@interface NSSymbolDrawOffEffect : NSSymbolEffect
+ (nonnull instancetype)effect;
- (nonnull instancetype)effectWithByLayer;
- (nonnull instancetype)effectWithWholeSymbol;
- (nonnull instancetype)effectWithIndividually;
- (nonnull instancetype)effectWithReversed;
- (nonnull instancetype)effectWithNonReversed;
@end

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((swift_private))
@interface NSSymbolContentTransition : NSObject <NSCopying, NSSecureCoding>
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@end

API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0)) __attribute__((swift_private))
@interface NSSymbolMagicReplaceContentTransition : NSSymbolContentTransition
@end

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((swift_private))
@interface NSSymbolReplaceContentTransition : NSSymbolContentTransition
+ (nonnull instancetype)transition;
+ (nonnull instancetype)replaceDownUpTransition;
+ (nonnull instancetype)replaceUpUpTransition;
+ (nonnull instancetype)replaceOffUpTransition;
- (nonnull instancetype)transitionWithByLayer;
- (nonnull instancetype)transitionWithWholeSymbol;
+ (nonnull NSSymbolMagicReplaceContentTransition *)magicTransitionWithFallback:(nonnull NSSymbolReplaceContentTransition *)fallback API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0));
@end

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) __attribute__((swift_private))
@interface NSSymbolAutomaticContentTransition : NSSymbolContentTransition
+ (nonnull instancetype)transition;
@end

#ifdef __cplusplus
}
#endif

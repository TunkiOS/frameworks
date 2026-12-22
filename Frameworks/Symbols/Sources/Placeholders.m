// Placeholder bodies for what Symbols declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <Symbols/Symbols.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "Symbols: %s is not implemented\n", name);
    abort();
}


@implementation NSSymbolAppearEffect
+ (nonnull instancetype)effect { Stop(__func__); }
+ (nonnull instancetype)appearUpEffect { Stop(__func__); }
+ (nonnull instancetype)appearDownEffect { Stop(__func__); }
- (nonnull instancetype)effectWithByLayer { Stop(__func__); }
- (nonnull instancetype)effectWithWholeSymbol { Stop(__func__); }
@end

@implementation NSSymbolAutomaticContentTransition
+ (nonnull instancetype)transition { Stop(__func__); }
@end

@implementation NSSymbolBounceEffect
+ (nonnull instancetype)effect { Stop(__func__); }
+ (nonnull instancetype)bounceUpEffect { Stop(__func__); }
+ (nonnull instancetype)bounceDownEffect { Stop(__func__); }
- (nonnull instancetype)effectWithByLayer { Stop(__func__); }
- (nonnull instancetype)effectWithWholeSymbol { Stop(__func__); }
@end

@implementation NSSymbolBreatheEffect
+ (nonnull instancetype)effect { Stop(__func__); }
+ (nonnull instancetype)breathePulseEffect { Stop(__func__); }
+ (nonnull instancetype)breathePlainEffect { Stop(__func__); }
- (nonnull instancetype)effectWithByLayer { Stop(__func__); }
- (nonnull instancetype)effectWithWholeSymbol { Stop(__func__); }
@end

@implementation NSSymbolContentTransition
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation NSSymbolDisappearEffect
+ (nonnull instancetype)effect { Stop(__func__); }
+ (nonnull instancetype)disappearUpEffect { Stop(__func__); }
+ (nonnull instancetype)disappearDownEffect { Stop(__func__); }
- (nonnull instancetype)effectWithByLayer { Stop(__func__); }
- (nonnull instancetype)effectWithWholeSymbol { Stop(__func__); }
@end

@implementation NSSymbolDrawOffEffect
+ (nonnull instancetype)effect { Stop(__func__); }
- (nonnull instancetype)effectWithByLayer { Stop(__func__); }
- (nonnull instancetype)effectWithWholeSymbol { Stop(__func__); }
- (nonnull instancetype)effectWithIndividually { Stop(__func__); }
- (nonnull instancetype)effectWithReversed { Stop(__func__); }
- (nonnull instancetype)effectWithNonReversed { Stop(__func__); }
@end

@implementation NSSymbolDrawOnEffect
+ (nonnull instancetype)effect { Stop(__func__); }
- (nonnull instancetype)effectWithByLayer { Stop(__func__); }
- (nonnull instancetype)effectWithWholeSymbol { Stop(__func__); }
- (nonnull instancetype)effectWithIndividually { Stop(__func__); }
@end

@implementation NSSymbolEffect
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation NSSymbolEffectOptions
+ (nonnull instancetype)options { Stop(__func__); }
+ (nonnull instancetype)optionsWithRepeating { Stop(__func__); }
- (nonnull instancetype)optionsWithRepeating { Stop(__func__); }
+ (nonnull instancetype)optionsWithNonRepeating { Stop(__func__); }
- (nonnull instancetype)optionsWithNonRepeating { Stop(__func__); }
+ (nonnull instancetype)optionsWithRepeatCount:(NSInteger)count { Stop(__func__); }
- (nonnull instancetype)optionsWithRepeatCount:(NSInteger)count { Stop(__func__); }
+ (nonnull instancetype)optionsWithSpeed:(double)speed { Stop(__func__); }
- (nonnull instancetype)optionsWithSpeed:(double)speed { Stop(__func__); }
+ (nonnull instancetype)optionsWithRepeatBehavior:(nonnull NSSymbolEffectOptionsRepeatBehavior *)behavior { Stop(__func__); }
- (nonnull instancetype)optionsWithRepeatBehavior:(nonnull NSSymbolEffectOptionsRepeatBehavior *)behavior { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation NSSymbolEffectOptionsRepeatBehavior
+ (nonnull instancetype)behaviorPeriodic { Stop(__func__); }
+ (nonnull instancetype)behaviorPeriodicWithCount:(NSInteger)count { Stop(__func__); }
+ (nonnull instancetype)behaviorPeriodicWithDelay:(double)delay { Stop(__func__); }
+ (nonnull instancetype)behaviorPeriodicWithCount:(NSInteger)count delay:(double)delay { Stop(__func__); }
+ (nonnull instancetype)behaviorContinuous { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation NSSymbolMagicReplaceContentTransition
@end

@implementation NSSymbolPulseEffect
+ (nonnull instancetype)effect { Stop(__func__); }
- (nonnull instancetype)effectWithByLayer { Stop(__func__); }
- (nonnull instancetype)effectWithWholeSymbol { Stop(__func__); }
@end

@implementation NSSymbolReplaceContentTransition
+ (nonnull instancetype)transition { Stop(__func__); }
+ (nonnull instancetype)replaceDownUpTransition { Stop(__func__); }
+ (nonnull instancetype)replaceUpUpTransition { Stop(__func__); }
+ (nonnull instancetype)replaceOffUpTransition { Stop(__func__); }
- (nonnull instancetype)transitionWithByLayer { Stop(__func__); }
- (nonnull instancetype)transitionWithWholeSymbol { Stop(__func__); }
+ (nonnull NSSymbolMagicReplaceContentTransition *)magicTransitionWithFallback:(nonnull NSSymbolReplaceContentTransition *)fallback { Stop(__func__); }
@end

@implementation NSSymbolRotateEffect
+ (nonnull instancetype)effect { Stop(__func__); }
+ (nonnull instancetype)rotateClockwiseEffect { Stop(__func__); }
+ (nonnull instancetype)rotateCounterClockwiseEffect { Stop(__func__); }
- (nonnull instancetype)effectWithByLayer { Stop(__func__); }
- (nonnull instancetype)effectWithWholeSymbol { Stop(__func__); }
@end

@implementation NSSymbolScaleEffect
+ (nonnull instancetype)effect { Stop(__func__); }
+ (nonnull instancetype)scaleUpEffect { Stop(__func__); }
+ (nonnull instancetype)scaleDownEffect { Stop(__func__); }
- (nonnull instancetype)effectWithByLayer { Stop(__func__); }
- (nonnull instancetype)effectWithWholeSymbol { Stop(__func__); }
@end

@implementation NSSymbolVariableColorEffect
+ (nonnull instancetype)effect { Stop(__func__); }
- (nonnull instancetype)effectWithIterative { Stop(__func__); }
- (nonnull instancetype)effectWithCumulative { Stop(__func__); }
- (nonnull instancetype)effectWithReversing { Stop(__func__); }
- (nonnull instancetype)effectWithNonReversing { Stop(__func__); }
- (nonnull instancetype)effectWithHideInactiveLayers { Stop(__func__); }
- (nonnull instancetype)effectWithDimInactiveLayers { Stop(__func__); }
@end

@implementation NSSymbolWiggleEffect
+ (nonnull instancetype)effect { Stop(__func__); }
+ (nonnull instancetype)wiggleClockwiseEffect { Stop(__func__); }
+ (nonnull instancetype)wiggleCounterClockwiseEffect { Stop(__func__); }
+ (nonnull instancetype)wiggleLeftEffect { Stop(__func__); }
+ (nonnull instancetype)wiggleRightEffect { Stop(__func__); }
+ (nonnull instancetype)wiggleUpEffect { Stop(__func__); }
+ (nonnull instancetype)wiggleDownEffect { Stop(__func__); }
+ (nonnull instancetype)wiggleForwardEffect { Stop(__func__); }
+ (nonnull instancetype)wiggleBackwardEffect { Stop(__func__); }
+ (nonnull instancetype)wiggleCustomAngleEffect:(double)angle { Stop(__func__); }
- (nonnull instancetype)effectWithByLayer { Stop(__func__); }
- (nonnull instancetype)effectWithWholeSymbol { Stop(__func__); }
@end

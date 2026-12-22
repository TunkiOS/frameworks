#pragma once
#include <os/availability.h>
#import <GameplayKit/GKRandomSource.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKRandomDistribution : NSObject <GKRandom>
@property (readonly, assign, nonatomic) NSInteger lowestValue;
@property (readonly, assign, nonatomic) NSInteger highestValue;
@property (readonly, assign, nonatomic) NSUInteger numberOfPossibleOutcomes;
- (nonnull instancetype)initWithRandomSource:(nonnull id<GKRandom>)source lowestValue:(NSInteger)lowestInclusive highestValue:(NSInteger)highestInclusive __attribute__((objc_designated_initializer));
- (NSInteger)nextInt;
- (NSUInteger)nextIntWithUpperBound:(NSUInteger)upperBound;
- (float)nextUniform;
- (BOOL)nextBool;
+ (nonnull instancetype)distributionWithLowestValue:(NSInteger)lowestInclusive highestValue:(NSInteger)highestInclusive;
+ (nonnull instancetype)distributionForDieWithSideCount:(NSInteger)sideCount;
+ (nonnull instancetype)d6;
+ (nonnull instancetype)d20;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKGaussianDistribution : GKRandomDistribution
@property (readonly, assign, nonatomic) float mean;
@property (readonly, assign, nonatomic) float deviation;
- (nonnull instancetype)initWithRandomSource:(nonnull id<GKRandom>)source lowestValue:(NSInteger)lowestInclusive highestValue:(NSInteger)highestInclusive __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithRandomSource:(nonnull id<GKRandom>)source mean:(float)mean deviation:(float)deviation __attribute__((objc_designated_initializer));
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKShuffledDistribution : GKRandomDistribution
@end

#ifdef __cplusplus
}
#endif

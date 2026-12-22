#pragma once
#include <os/availability.h>
#import <GameplayKit/GKRandomSource.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Whole numbers in a range, each as likely as the others.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKRandomDistribution : NSObject <GKRandom>
/// The lowest number that can come.
@property (readonly, assign, nonatomic) NSInteger lowestValue;
/// The highest number that can come.
@property (readonly, assign, nonatomic) NSInteger highestValue;
/// How many different numbers can come.
@property (readonly, assign, nonatomic) NSUInteger numberOfPossibleOutcomes;
/// Makes a distribution over a range, with the random numbers of a source.
- (nonnull instancetype)initWithRandomSource:(nonnull id<GKRandom>)source lowestValue:(NSInteger)lowestInclusive highestValue:(NSInteger)highestInclusive __attribute__((objc_designated_initializer));
/// The next number in the range.
- (NSInteger)nextInt;
/// The next number that is in the range and below a bound.
- (NSUInteger)nextIntWithUpperBound:(NSUInteger)upperBound;
/// The next number as a part of the highest one.
- (float)nextUniform;
/// The next answer of the source, true or false.
- (BOOL)nextBool;
/// Makes a distribution over a range.
+ (nonnull instancetype)distributionWithLowestValue:(NSInteger)lowestInclusive highestValue:(NSInteger)highestInclusive;
/// Makes a die, from 1 to the number of its sides.
+ (nonnull instancetype)distributionForDieWithSideCount:(NSInteger)sideCount;
/// A die with 6 sides.
+ (nonnull instancetype)d6;
/// A die with 20 sides.
+ (nonnull instancetype)d20;
@end

/// Whole numbers in a range, of which those in the middle come more often than those at the ends.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKGaussianDistribution : GKRandomDistribution
/// The number that comes most often.
@property (readonly, assign, nonatomic) float mean;
/// How far from the mean most numbers are. The range is three times that to each side.
@property (readonly, assign, nonatomic) float deviation;
/// Makes a distribution over a range. Its middle is the mean.
- (nonnull instancetype)initWithRandomSource:(nonnull id<GKRandom>)source lowestValue:(NSInteger)lowestInclusive highestValue:(NSInteger)highestInclusive __attribute__((objc_designated_initializer));
/// Makes a distribution around a mean. The range follows from the deviation.
- (nonnull instancetype)initWithRandomSource:(nonnull id<GKRandom>)source mean:(float)mean deviation:(float)deviation __attribute__((objc_designated_initializer));
@end

/// Whole numbers in a range, each of which comes once before any comes again.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKShuffledDistribution : GKRandomDistribution
@end

#ifdef __cplusplus
}
#endif

#pragma once
#include <os/availability.h>
#import <GameplayKit/GameplayKitBase.h>

/// Something that gives random numbers.
@protocol GKRandom
/// The next whole number, of any size from -2147483648 to 2147483647.
- (NSInteger)nextInt;
/// The next whole number from 0 to just below a bound.
- (NSUInteger)nextIntWithUpperBound:(NSUInteger)upperBound;
/// The next number from 0 to 1.
- (float)nextUniform;
/// True or false.
- (BOOL)nextBool;
@end

#ifdef __cplusplus
extern "C" {
#endif

/// Random numbers from the system. The subclasses always give the same ones for a seed.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKRandomSource : NSObject <GKRandom, NSSecureCoding, NSCopying>
/// Makes a source with a seed that nobody knows.
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
/// Reads a source from an archive. It goes on where it was.
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)aDecoder __attribute__((objc_designated_initializer));
/// The source that is used where none is given. It uses the system's random numbers.
+ (nonnull GKRandomSource *)sharedRandom;
/// The objects of an array in a random order.
- (nonnull NSArray *)arrayByShufflingObjectsInArray:(nonnull NSArray *)array;
@end

/// Arrays in a random order.
@interface NSArray<__covariant ObjectType>(GameplayKit)
/// The objects of the array in an order that a source decides.
- (nonnull NSArray<ObjectType> *)shuffledArrayWithRandomSource:(nonnull GKRandomSource *)randomSource;
/// The objects of the array in a random order.
- (nonnull NSArray<ObjectType> *)shuffledArray;
@end

/// The ARC4 algorithm, a good choice for most games. It is not meant for secrets.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKARC4RandomSource : GKRandomSource
/// What the numbers follow from. Setting it mixes it into the current state.
@property (copy, nonatomic) NSData * _Nonnull seed;
/// Makes a source with a random seed.
- (nonnull instancetype)init;
/// Makes a source with a seed.
- (nonnull instancetype)initWithSeed:(nonnull NSData *)seed __attribute__((objc_designated_initializer));
/// Leaves out numbers. The first ones after seeding are less random than the later ones.
- (void)dropValuesWithCount:(NSUInteger)count;
@end

/// A linear congruential generator, which is fast and not as random as the others.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKLinearCongruentialRandomSource : GKRandomSource
/// The state that the next numbers follow from. It changes with each one.
@property (assign, nonatomic) uint64_t seed;
/// Makes a source with a random seed.
- (nonnull instancetype)init;
/// Makes a source with a seed.
- (nonnull instancetype)initWithSeed:(uint64_t)seed __attribute__((objc_designated_initializer));
@end

/// The Mersenne Twister, which is slower and more random than the others.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKMersenneTwisterRandomSource : GKRandomSource
/// What the numbers follow from. Setting it starts anew.
@property (assign, nonatomic) uint64_t seed;
/// Makes a source with a random seed.
- (nonnull instancetype)init;
/// Makes a source with a seed.
- (nonnull instancetype)initWithSeed:(uint64_t)seed __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif

#pragma once
#include <os/availability.h>
#import <GameplayKit/GameplayKitBase.h>

@protocol GKRandom
- (NSInteger)nextInt;
- (NSUInteger)nextIntWithUpperBound:(NSUInteger)upperBound;
- (float)nextUniform;
- (BOOL)nextBool;
@end

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKRandomSource : NSObject <GKRandom, NSSecureCoding, NSCopying>
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)aDecoder __attribute__((objc_designated_initializer));
+ (nonnull GKRandomSource *)sharedRandom;
- (nonnull NSArray *)arrayByShufflingObjectsInArray:(nonnull NSArray *)array;
@end

@interface NSArray<__covariant ObjectType>(GameplayKit)
- (nonnull NSArray<ObjectType> *)shuffledArrayWithRandomSource:(nonnull GKRandomSource *)randomSource;
- (nonnull NSArray<ObjectType> *)shuffledArray;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKARC4RandomSource : GKRandomSource
@property (copy, nonatomic) NSData * _Nonnull seed;
- (nonnull instancetype)init;
- (nonnull instancetype)initWithSeed:(nonnull NSData *)seed __attribute__((objc_designated_initializer));
- (void)dropValuesWithCount:(NSUInteger)count;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKLinearCongruentialRandomSource : GKRandomSource
@property (assign, nonatomic) uint64_t seed;
- (nonnull instancetype)init;
- (nonnull instancetype)initWithSeed:(uint64_t)seed __attribute__((objc_designated_initializer));
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKMersenneTwisterRandomSource : GKRandomSource
@property (assign, nonatomic) uint64_t seed;
- (nonnull instancetype)init;
- (nonnull instancetype)initWithSeed:(uint64_t)seed __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif

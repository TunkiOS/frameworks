#pragma once
#include <os/availability.h>
#import <GameplayKit/GameplayKitBase.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKNoiseSource : NSObject
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKCoherentNoiseSource : GKNoiseSource
@property (nonatomic) double frequency;
@property (nonatomic) NSInteger octaveCount;
@property (nonatomic) double lacunarity;
@property (nonatomic) int32_t seed;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKPerlinNoiseSource : GKCoherentNoiseSource
@property (nonatomic) double persistence;
+ (nonnull instancetype)perlinNoiseSourceWithFrequency:(double)frequency octaveCount:(NSInteger)octaveCount persistence:(double)persistence lacunarity:(double)lacunarity seed:(int32_t)seed;
- (nonnull instancetype)initWithFrequency:(double)frequency octaveCount:(NSInteger)octaveCount persistence:(double)persistence lacunarity:(double)lacunarity seed:(int32_t)seed __attribute__((objc_designated_initializer));
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKBillowNoiseSource : GKCoherentNoiseSource
@property (nonatomic) double persistence;
+ (nonnull instancetype)billowNoiseSourceWithFrequency:(double)frequency octaveCount:(NSInteger)octaveCount persistence:(double)persistence lacunarity:(double)lacunarity seed:(int32_t)seed;
- (nonnull instancetype)initWithFrequency:(double)frequency octaveCount:(NSInteger)octaveCount persistence:(double)persistence lacunarity:(double)lacunarity seed:(int32_t)seed __attribute__((objc_designated_initializer));
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKRidgedNoiseSource : GKCoherentNoiseSource
+ (nonnull instancetype)ridgedNoiseSourceWithFrequency:(double)frequency octaveCount:(NSInteger)octaveCount lacunarity:(double)lacunarity seed:(int32_t)seed;
- (nonnull instancetype)initWithFrequency:(double)frequency octaveCount:(NSInteger)octaveCount lacunarity:(double)lacunarity seed:(int32_t)seed __attribute__((objc_designated_initializer));
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKVoronoiNoiseSource : GKNoiseSource
@property (nonatomic) double frequency;
@property (nonatomic) double displacement;
@property (getter=isDistanceEnabled, nonatomic) BOOL distanceEnabled;
@property (nonatomic) int32_t seed;
+ (nonnull instancetype)voronoiNoiseWithFrequency:(double)frequency displacement:(double)displacement distanceEnabled:(BOOL)distanceEnabled seed:(int32_t)seed;
- (nonnull instancetype)initWithFrequency:(double)frequency displacement:(double)displacement distanceEnabled:(BOOL)distanceEnabled seed:(int32_t)seed __attribute__((objc_designated_initializer));
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKConstantNoiseSource : GKNoiseSource
@property (nonatomic) double value;
+ (nonnull instancetype)constantNoiseWithValue:(double)value;
- (nonnull instancetype)initWithValue:(double)value __attribute__((objc_designated_initializer));
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKCylindersNoiseSource : GKNoiseSource
@property (nonatomic) double frequency;
+ (nonnull instancetype)cylindersNoiseWithFrequency:(double)frequency;
- (nonnull instancetype)initWithFrequency:(double)frequency __attribute__((objc_designated_initializer));
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKSpheresNoiseSource : GKNoiseSource
@property (nonatomic) double frequency;
+ (nonnull instancetype)spheresNoiseWithFrequency:(double)frequency;
- (nonnull instancetype)initWithFrequency:(double)frequency __attribute__((objc_designated_initializer));
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKCheckerboardNoiseSource : GKNoiseSource
@property (nonatomic) double squareSize;
+ (nonnull instancetype)checkerboardNoiseWithSquareSize:(double)squareSize;
- (nonnull instancetype)initWithSquareSize:(double)squareSize __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif

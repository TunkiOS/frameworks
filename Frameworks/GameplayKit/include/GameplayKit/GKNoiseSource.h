#pragma once
#include <os/availability.h>
#import <GameplayKit/GameplayKitBase.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What noise is made from. Each subclass is another kind.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKNoiseSource : NSObject
@end

/// Noise that changes smoothly, made of several layers, each finer than the last.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKCoherentNoiseSource : GKNoiseSource
/// How many features there are in a unit of length, in the first layer.
@property (nonatomic) double frequency;
/// How many layers are added.
@property (nonatomic) NSInteger octaveCount;
/// How many times finer each layer is than the one before.
@property (nonatomic) double lacunarity;
/// Chooses one of the many patterns.
@property (nonatomic) int32_t seed;
@end

/// Noise like clouds or hills.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKPerlinNoiseSource : GKCoherentNoiseSource
/// How much of a layer's strength the next one has.
@property (nonatomic) double persistence;
/// Makes a source with the given values.
+ (nonnull instancetype)perlinNoiseSourceWithFrequency:(double)frequency octaveCount:(NSInteger)octaveCount persistence:(double)persistence lacunarity:(double)lacunarity seed:(int32_t)seed;
/// Makes a source with the given values.
- (nonnull instancetype)initWithFrequency:(double)frequency octaveCount:(NSInteger)octaveCount persistence:(double)persistence lacunarity:(double)lacunarity seed:(int32_t)seed __attribute__((objc_designated_initializer));
@end

/// Noise with round lumps and sharp creases between them.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKBillowNoiseSource : GKCoherentNoiseSource
/// How much of a layer's strength the next one has.
@property (nonatomic) double persistence;
/// Makes a source with the given values.
+ (nonnull instancetype)billowNoiseSourceWithFrequency:(double)frequency octaveCount:(NSInteger)octaveCount persistence:(double)persistence lacunarity:(double)lacunarity seed:(int32_t)seed;
/// Makes a source with the given values.
- (nonnull instancetype)initWithFrequency:(double)frequency octaveCount:(NSInteger)octaveCount persistence:(double)persistence lacunarity:(double)lacunarity seed:(int32_t)seed __attribute__((objc_designated_initializer));
@end

/// Noise with sharp ridges, like mountains.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKRidgedNoiseSource : GKCoherentNoiseSource
/// Makes a source with the given values.
+ (nonnull instancetype)ridgedNoiseSourceWithFrequency:(double)frequency octaveCount:(NSInteger)octaveCount lacunarity:(double)lacunarity seed:(int32_t)seed;
/// Makes a source with the given values.
- (nonnull instancetype)initWithFrequency:(double)frequency octaveCount:(NSInteger)octaveCount lacunarity:(double)lacunarity seed:(int32_t)seed __attribute__((objc_designated_initializer));
@end

/// Noise of cells around random points, like crystals.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKVoronoiNoiseSource : GKNoiseSource
/// How many cells there are in a unit of length.
@property (nonatomic) double frequency;
/// How much the value differs from cell to cell.
@property (nonatomic) double displacement;
/// Whether the distance to the cell's point is added to the value.
@property (getter=isDistanceEnabled, nonatomic) BOOL distanceEnabled;
/// Chooses one of the many patterns.
@property (nonatomic) int32_t seed;
/// Makes a source with the given values.
+ (nonnull instancetype)voronoiNoiseWithFrequency:(double)frequency displacement:(double)displacement distanceEnabled:(BOOL)distanceEnabled seed:(int32_t)seed;
/// Makes a source with the given values.
- (nonnull instancetype)initWithFrequency:(double)frequency displacement:(double)displacement distanceEnabled:(BOOL)distanceEnabled seed:(int32_t)seed __attribute__((objc_designated_initializer));
@end

/// The same value everywhere.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKConstantNoiseSource : GKNoiseSource
/// The value.
@property (nonatomic) double value;
/// Makes a source of one value.
+ (nonnull instancetype)constantNoiseWithValue:(double)value;
/// Makes a source of one value.
- (nonnull instancetype)initWithValue:(double)value __attribute__((objc_designated_initializer));
@end

/// Cylinders inside each other, around the y axis.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKCylindersNoiseSource : GKNoiseSource
/// How many cylinders there are in a unit of length.
@property (nonatomic) double frequency;
/// Makes a source with a frequency.
+ (nonnull instancetype)cylindersNoiseWithFrequency:(double)frequency;
/// Makes a source with a frequency.
- (nonnull instancetype)initWithFrequency:(double)frequency __attribute__((objc_designated_initializer));
@end

/// Spheres inside each other, around the origin.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKSpheresNoiseSource : GKNoiseSource
/// How many spheres there are in a unit of length.
@property (nonatomic) double frequency;
/// Makes a source with a frequency.
+ (nonnull instancetype)spheresNoiseWithFrequency:(double)frequency;
/// Makes a source with a frequency.
- (nonnull instancetype)initWithFrequency:(double)frequency __attribute__((objc_designated_initializer));
@end

/// Squares that are -1 and 1 by turns.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKCheckerboardNoiseSource : GKNoiseSource
/// The length of a square's sides.
@property (nonatomic) double squareSize;
/// Makes a source with squares of a size.
+ (nonnull instancetype)checkerboardNoiseWithSquareSize:(double)squareSize;
/// Makes a source with squares of a size.
- (nonnull instancetype)initWithSquareSize:(double)squareSize __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif

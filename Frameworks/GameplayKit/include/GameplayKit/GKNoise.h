#pragma once
#include <os/availability.h>
#import <GameplayKit/GameplayKitBase.h>
#import <SpriteKit/SpriteKitBase.h>

@class GKNoiseSource;

#ifdef __cplusplus
extern "C" {
#endif

/// Noise from a source, which can be changed and mixed. It has a value from -1 to 1 at each point.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKNoise : NSObject
/// Colors for values from -1 to 1. Those between are mixed.
@property (copy, nonatomic) NSDictionary<NSNumber *,SKColor *> * _Nonnull gradientColors;
/// Makes noise that is 0 everywhere.
- (nonnull instancetype)init;
/// Makes noise from a source, with a gradient from black to white.
+ (nonnull instancetype)noiseWithNoiseSource:(nonnull GKNoiseSource *)noiseSource;
/// Makes noise from a source, with colors.
+ (nonnull instancetype)noiseWithNoiseSource:(nonnull GKNoiseSource *)noiseSource gradientColors:(nonnull NSDictionary<NSNumber *,SKColor *> *)gradientColors;
/// Makes noise from a source, with a gradient from black to white.
- (nonnull instancetype)initWithNoiseSource:(nonnull GKNoiseSource *)noiseSource;
/// Makes noise from a source, with colors.
- (nonnull instancetype)initWithNoiseSource:(nonnull GKNoiseSource *)noiseSource gradientColors:(nonnull NSDictionary<NSNumber *,SKColor *> *)gradientColors __attribute__((objc_designated_initializer));
/// Makes noise that takes its value from one of several, by the value of another. Each has as much of that range.
+ (nonnull instancetype)noiseWithComponentNoises:(nonnull NSArray<GKNoise *> *)noises selectionNoise:(nonnull GKNoise *)selectionNoise;
/// Makes noise that takes its value from one of several, by which boundaries the value of another is between. Near a boundary
/// both are blended.
+ (nonnull instancetype)noiseWithComponentNoises:(nonnull NSArray<GKNoise *> *)noises selectionNoise:(nonnull GKNoise *)selectionNoise componentBoundaries:(nonnull NSArray<NSNumber *> *)componentBoundaries boundaryBlendDistances:(nonnull NSArray<NSNumber *> *)blendDistances;
/// The value at a point.
- (float)valueAtPosition:(vector_float2)position;
/// Makes negative values positive.
- (void)applyAbsoluteValue;
/// Limits the values to a range.
- (void)clampWithLowerBound:(double)lowerBound upperBound:(double)upperBound;
/// Raises each value to a power.
- (void)raiseToPower:(double)power;
/// Changes the sign of each value.
- (void)invert;
/// Moves each point at random, by an amount that is up to the power.
- (void)applyTurbulenceWithFrequency:(double)frequency power:(double)power roughness:(int)roughness seed:(int32_t)seed;
/// Replaces each value by that of a smooth curve through points.
- (void)remapValuesToCurveWithControlPoints:(nonnull NSDictionary<NSNumber *,NSNumber *> *)controlPoints;
/// Replaces each value by that of a curve with terraces at some values.
- (void)remapValuesToTerracesWithPeaks:(nonnull NSArray<NSNumber *> *)peakInputValues terracesInverted:(BOOL)inverted;
/// Moves the noise.
- (void)moveBy:(vector_double3)delta;
/// Changes the size of the noise along each axis.
- (void)scaleBy:(vector_double3)factor;
/// Turns the noise around each axis, by angles in radians.
- (void)rotateBy:(vector_double3)radians;
/// Adds the values of other noise.
- (void)addWithNoise:(nonnull GKNoise *)noise;
/// Multiplies by the values of other noise.
- (void)multiplyWithNoise:(nonnull GKNoise *)noise;
/// Takes the smaller value of this and other noise.
- (void)minimumWithNoise:(nonnull GKNoise *)noise;
/// Takes the larger value of this and other noise.
- (void)maximumWithNoise:(nonnull GKNoise *)noise;
/// Raises each value to the power that other noise has there.
- (void)raiseToPowerWithNoise:(nonnull GKNoise *)noise;
/// Moves each point by the values that three other noises have there.
- (void)displaceXWithNoise:(nonnull GKNoise *)xDisplacementNoise yWithNoise:(nonnull GKNoise *)yDisplacementNoise zWithNoise:(nonnull GKNoise *)zDisplacementNoise;
@end

#ifdef __cplusplus
}
#endif

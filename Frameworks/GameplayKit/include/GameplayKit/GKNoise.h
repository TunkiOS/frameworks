#pragma once
#include <os/availability.h>
#import <GameplayKit/GameplayKitBase.h>
#import <SpriteKit/SpriteKitBase.h>

@class GKNoiseSource;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKNoise : NSObject
@property (copy, nonatomic) NSDictionary<NSNumber *,NSColor *> * _Nonnull gradientColors;
- (nonnull instancetype)init;
+ (nonnull instancetype)noiseWithNoiseSource:(nonnull GKNoiseSource *)noiseSource;
+ (nonnull instancetype)noiseWithNoiseSource:(nonnull GKNoiseSource *)noiseSource gradientColors:(nonnull NSDictionary<NSNumber *,NSColor *> *)gradientColors;
- (nonnull instancetype)initWithNoiseSource:(nonnull GKNoiseSource *)noiseSource;
- (nonnull instancetype)initWithNoiseSource:(nonnull GKNoiseSource *)noiseSource gradientColors:(nonnull NSDictionary<NSNumber *,NSColor *> *)gradientColors __attribute__((objc_designated_initializer));
+ (nonnull instancetype)noiseWithComponentNoises:(nonnull NSArray<GKNoise *> *)noises selectionNoise:(nonnull GKNoise *)selectionNoise;
+ (nonnull instancetype)noiseWithComponentNoises:(nonnull NSArray<GKNoise *> *)noises selectionNoise:(nonnull GKNoise *)selectionNoise componentBoundaries:(nonnull NSArray<NSNumber *> *)componentBoundaries boundaryBlendDistances:(nonnull NSArray<NSNumber *> *)blendDistances;
- (float)valueAtPosition:(vector_float2)position;
- (void)applyAbsoluteValue;
- (void)clampWithLowerBound:(double)lowerBound upperBound:(double)upperBound;
- (void)raiseToPower:(double)power;
- (void)invert;
- (void)applyTurbulenceWithFrequency:(double)frequency power:(double)power roughness:(int)roughness seed:(int32_t)seed;
- (void)remapValuesToCurveWithControlPoints:(nonnull NSDictionary<NSNumber *,NSNumber *> *)controlPoints;
- (void)remapValuesToTerracesWithPeaks:(nonnull NSArray<NSNumber *> *)peakInputValues terracesInverted:(BOOL)inverted;
- (void)moveBy:(vector_double3)delta;
- (void)scaleBy:(vector_double3)factor;
- (void)rotateBy:(vector_double3)radians;
- (void)addWithNoise:(nonnull GKNoise *)noise;
- (void)multiplyWithNoise:(nonnull GKNoise *)noise;
- (void)minimumWithNoise:(nonnull GKNoise *)noise;
- (void)maximumWithNoise:(nonnull GKNoise *)noise;
- (void)raiseToPowerWithNoise:(nonnull GKNoise *)noise;
- (void)displaceXWithNoise:(nonnull GKNoise *)xDisplacementNoise yWithNoise:(nonnull GKNoise *)yDisplacementNoise zWithNoise:(nonnull GKNoise *)zDisplacementNoise;
@end

#ifdef __cplusplus
}
#endif

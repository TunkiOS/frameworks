#pragma once
#include <os/availability.h>
#import <GameplayKit/GameplayKitBase.h>

@class GKNoiseSource;
@class GKNoise;

#ifdef __cplusplus
extern "C" {
#endif

/// The values of noise in the cells of a rectangle.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKNoiseMap : NSObject
/// How much of the noise the map covers.
@property (readonly, nonatomic) vector_double2 size;
/// Where in the noise the map starts.
@property (readonly, nonatomic) vector_double2 origin;
/// How many columns and rows of values there are.
@property (readonly, nonatomic) vector_int2 sampleCount;
/// Whether the edges fit to each other, so that copies can lie side by side.
@property (readonly, getter=isSeamless, nonatomic) BOOL seamless;
/// Makes a map of noise that is 0 everywhere.
- (nonnull instancetype)init;
/// Makes a map of 100 by 100 values, of the square from 0 to 1.
+ (nonnull instancetype)noiseMapWithNoise:(nonnull GKNoise *)noise;
/// Makes a map of a part of noise.
+ (nonnull instancetype)noiseMapWithNoise:(nonnull GKNoise *)noise size:(vector_double2)size origin:(vector_double2)origin sampleCount:(vector_int2)sampleCount seamless:(BOOL)seamless;
/// Makes a map of 100 by 100 values, of the square from 0 to 1.
- (nonnull instancetype)initWithNoise:(nonnull GKNoise *)noise;
/// Makes a map of a part of noise.
- (nonnull instancetype)initWithNoise:(nonnull GKNoise *)noise size:(vector_double2)size origin:(vector_double2)origin sampleCount:(vector_int2)sampleCount seamless:(BOOL)seamless __attribute__((objc_designated_initializer));
/// The value in a column and row.
- (float)valueAtPosition:(vector_int2)position;
/// The value between cells, mixed from those around it.
- (float)interpolatedValueAtPosition:(vector_float2)position;
/// Changes the value in a column and row.
- (void)setValue:(float)value atPosition:(vector_int2)position;
@end

#ifdef __cplusplus
}
#endif

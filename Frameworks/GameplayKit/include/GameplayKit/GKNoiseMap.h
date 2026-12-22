#pragma once
#include <os/availability.h>
#import <GameplayKit/GameplayKitBase.h>

@class GKNoiseSource;
@class GKNoise;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKNoiseMap : NSObject
@property (readonly, nonatomic) vector_double2 size;
@property (readonly, nonatomic) vector_double2 origin;
@property (readonly, nonatomic) vector_int2 sampleCount;
@property (readonly, getter=isSeamless, nonatomic) BOOL seamless;
- (nonnull instancetype)init;
+ (nonnull instancetype)noiseMapWithNoise:(nonnull GKNoise *)noise;
+ (nonnull instancetype)noiseMapWithNoise:(nonnull GKNoise *)noise size:(vector_double2)size origin:(vector_double2)origin sampleCount:(vector_int2)sampleCount seamless:(BOOL)seamless;
- (nonnull instancetype)initWithNoise:(nonnull GKNoise *)noise;
- (nonnull instancetype)initWithNoise:(nonnull GKNoise *)noise size:(vector_double2)size origin:(vector_double2)origin sampleCount:(vector_int2)sampleCount seamless:(BOOL)seamless __attribute__((objc_designated_initializer));
- (float)valueAtPosition:(vector_int2)position;
- (float)interpolatedValueAtPosition:(vector_float2)position;
- (void)setValue:(float)value atPosition:(vector_int2)position;
@end

#ifdef __cplusplus
}
#endif

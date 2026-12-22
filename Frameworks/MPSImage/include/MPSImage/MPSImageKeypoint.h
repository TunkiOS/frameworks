#pragma once
#include <os/availability.h>
#import <MPSImage/MPSImageKernel.h>
#import <simd/simd.h>

typedef struct {
    NSUInteger maximumKeypoints;
    float minimumThresholdValue;
} MPSImageKeypointRangeInfo;

typedef struct {
    vector_ushort2 keypointCoordinate;
    float keypointColorValue;
} MPSImageKeypointData;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSImageFindKeypoints : MPSKernel
@property (readonly, nonatomic) MPSImageKeypointRangeInfo keypointRangeInfo;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device info:(const MPSImageKeypointRangeInfo * _Nonnull)info __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceTexture:(nonnull id<MTLTexture>)source regions:(const MTLRegion * _Nonnull)regions numberOfRegions:(NSUInteger)numberOfRegions keypointCountBuffer:(nonnull id<MTLBuffer>)keypointCountBuffer keypointCountBufferOffset:(NSUInteger)keypointCountBufferOffset keypointDataBuffer:(nonnull id<MTLBuffer>)keypointDataBuffer keypointDataBufferOffset:(NSUInteger)keypointDataBufferOffset;
@end

#ifdef __cplusplus
}
#endif

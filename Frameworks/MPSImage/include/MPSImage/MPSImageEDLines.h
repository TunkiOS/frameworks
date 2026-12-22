#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

API_AVAILABLE(macos(10.15.4), ios(13.4), macCatalyst(13.4), tvos(13.4))
@interface MPSImageEDLines : MPSKernel
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device gaussianSigma:(const float)gaussianSigma minLineLength:(const unsigned short)minLineLength maxLines:(const NSUInteger)maxLines detailRatio:(const unsigned short)detailRatio gradientThreshold:(const float)gradientThreshold lineErrorThreshold:(const float)lineErrorThreshold mergeLocalityThreshold:(const float)mergeLocalityThreshold __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceTexture:(nonnull id<MTLTexture>)source destinationTexture:(nullable id<MTLTexture>)dest endpointBuffer:(nonnull id<MTLBuffer>)endpointBuffer endpointOffset:(NSUInteger)endpointOffset;
@property (readwrite, nonatomic) MTLRegion clipRectSource;
@property (readonly, nonatomic) float gaussianSigma;
@property (readwrite, nonatomic) unsigned short minLineLength;
@property (readwrite, nonatomic) NSUInteger maxLines;
@property (readwrite, nonatomic) unsigned short detailRatio;
@property (readwrite, nonatomic) float gradientThreshold;
@property (readwrite, nonatomic) float lineErrorThreshold;
@property (readwrite, nonatomic) float mergeLocalityThreshold;
@end

#else
int (nullable);
#endif

#ifdef __cplusplus
}
#endif

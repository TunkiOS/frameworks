#pragma once
#include <os/availability.h>
#import <MPSNDArray/MPSNDArrayKernel.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.15), ios(13), macCatalyst(13), tvos(13))
@interface MPSNDArrayStridedSlice : MPSNDArrayUnaryKernel
@property (readwrite, nonatomic) MPSNDArrayOffsets strides;
@end

API_AVAILABLE(macos(10.15), ios(13), macCatalyst(13), tvos(13))
@interface MPSNDArrayStridedSliceGradient : MPSNDArrayUnaryGradientKernel
@end

#ifdef __cplusplus
}
#endif

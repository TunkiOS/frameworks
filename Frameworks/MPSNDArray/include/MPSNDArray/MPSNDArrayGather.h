#pragma once
#include <os/availability.h>
#import <MPSNDArray/MPSNDArrayKernel.h>
#import <MPSNDArray/MPSNDArrayGradientState.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0))
@interface MPSNDArrayGatherGradientState : MPSNDArrayGradientState
@end

API_AVAILABLE(macos(10.15), ios(13), macCatalyst(13), tvos(13))
@interface MPSNDArrayGather : MPSNDArrayBinaryKernel
@property (readwrite, nonatomic) NSUInteger axis;
@end

API_AVAILABLE(macos(10.15), ios(13), macCatalyst(13), tvos(13))
@interface MPSNDArrayGatherGradient : MPSNDArrayBinaryPrimaryGradientKernel
@end

#ifdef __cplusplus
}
#endif

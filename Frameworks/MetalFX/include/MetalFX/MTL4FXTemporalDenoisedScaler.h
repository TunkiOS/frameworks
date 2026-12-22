#pragma once
#include <os/availability.h>
#import <Metal/Metal.h>
#import <Metal/MTL4Compiler.h>
#import <MetalFX/MTLFXTemporalDenoisedScaler.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(26.0), macos(26.0), tvos(27.2))
@protocol MTL4FXTemporalDenoisedScaler <MTLFXTemporalDenoisedScalerBase>
- (void)encodeToCommandBuffer:(nonnull id<MTL4CommandBuffer>)commandBuffer;
@end

#ifdef __cplusplus
}
#endif

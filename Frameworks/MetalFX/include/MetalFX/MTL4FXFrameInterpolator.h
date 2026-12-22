#pragma once
#include <os/availability.h>
#import <Metal/Metal.h>
#import <MetalFX/MTLFXFrameInterpolator.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(26.0), macos(26.0), tvos(27.2))
@protocol MTL4FXFrameInterpolator <MTLFXFrameInterpolatorBase>
- (void)encodeToCommandBuffer:(nonnull id<MTL4CommandBuffer>)commandBuffer;
@end

#ifdef __cplusplus
}
#endif

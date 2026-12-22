#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLTypes.h>
#import <Metal/MTLRenderPass.h>
#import <Metal/MTLCommandEncoder.h>

@protocol MTLDevice;
@protocol MTLRenderCommandEncoder;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(8.0), macos(10.11))
@protocol MTLParallelRenderCommandEncoder <MTLCommandEncoder>
- (nullable id<MTLRenderCommandEncoder>)renderCommandEncoder;
- (void)setColorStoreAction:(MTLStoreAction)storeAction atIndex:(NSUInteger)colorAttachmentIndex API_AVAILABLE(macos(10.12), ios(10.0));
- (void)setDepthStoreAction:(MTLStoreAction)storeAction API_AVAILABLE(macos(10.12), ios(10.0));
- (void)setStencilStoreAction:(MTLStoreAction)storeAction API_AVAILABLE(macos(10.12), ios(10.0));
- (void)setColorStoreActionOptions:(MTLStoreActionOptions)storeActionOptions atIndex:(NSUInteger)colorAttachmentIndex API_DEPRECATED("No longer supported.", macos(10.13, 27.0), ios(11.0, 27.0));
- (void)setDepthStoreActionOptions:(MTLStoreActionOptions)storeActionOptions API_DEPRECATED("No longer supported.", macos(10.13, 27.0), ios(11.0, 27.0));
- (void)setStencilStoreActionOptions:(MTLStoreActionOptions)storeActionOptions API_DEPRECATED("No longer supported.", macos(10.13, 27.0), ios(11.0, 27.0));
@end

#ifdef __cplusplus
}
#endif

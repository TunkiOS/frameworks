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

/// Lets several threads record one pass.
API_AVAILABLE(ios(8.0), macos(10.11))
@protocol MTLParallelRenderCommandEncoder <MTLCommandEncoder>
/// Starts a pass for render commands.
- (nullable id<MTLRenderCommandEncoder>)renderCommandEncoder;
/// Sets what becomes of the color image.
- (void)setColorStoreAction:(MTLStoreAction)storeAction atIndex:(NSUInteger)colorAttachmentIndex API_AVAILABLE(macos(10.12), ios(10.0));
/// Sets what becomes of the depth image.
- (void)setDepthStoreAction:(MTLStoreAction)storeAction API_AVAILABLE(macos(10.12), ios(10.0));
/// Sets what becomes of the stencil image.
- (void)setStencilStoreAction:(MTLStoreAction)storeAction API_AVAILABLE(macos(10.12), ios(10.0));
/// Sets what becomes of the color image.
- (void)setColorStoreActionOptions:(MTLStoreActionOptions)storeActionOptions atIndex:(NSUInteger)colorAttachmentIndex API_DEPRECATED("No longer supported.", macos(10.13, 27.0), ios(11.0, 27.0));
/// Sets what becomes of the depth image.
- (void)setDepthStoreActionOptions:(MTLStoreActionOptions)storeActionOptions API_DEPRECATED("No longer supported.", macos(10.13, 27.0), ios(11.0, 27.0));
/// Sets what becomes of the stencil image.
- (void)setStencilStoreActionOptions:(MTLStoreActionOptions)storeActionOptions API_DEPRECATED("No longer supported.", macos(10.13, 27.0), ios(11.0, 27.0));
@end

#ifdef __cplusplus
}
#endif

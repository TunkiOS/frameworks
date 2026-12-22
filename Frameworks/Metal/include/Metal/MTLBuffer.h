#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLPixelFormat.h>
#import <Metal/MTLResource.h>
#import <Metal/MTLTensor.h>
#import <Metal/MTLGPUAddress.h>

@class MTLTextureDescriptor;
@protocol MTLTexture;
@protocol MTLResource;

#ifdef __cplusplus
extern "C" {
#endif

/// Memory for a GPU.
API_AVAILABLE(ios(8.0), macos(10.11))
@protocol MTLBuffer <MTLResource>
/// The length.
@property (readonly) NSUInteger length;
/// The memory, for the CPU, or null if only the GPU uses it.
- (nonnull void *)contents __attribute__((objc_returns_inner_pointer));
/// Says that the CPU has changed something.
- (void)didModifyRange:(NSRange)range API_DEPRECATED("No longer supported.", macos(10.11, 27.0), macCatalyst(13.0, 27.0)) API_UNAVAILABLE(ios);
/// Makes a texture.
- (nullable id<MTLTexture>)newTextureWithDescriptor:(nonnull MTLTextureDescriptor *)descriptor offset:(NSUInteger)offset bytesPerRow:(NSUInteger)bytesPerRow API_AVAILABLE(macos(10.13), ios(8.0));
/// Makes a tensor.
- (nullable id<MTLTensor>)newTensorWithDescriptor:(nonnull MTLTensorDescriptor *)descriptor offset:(NSUInteger)offset error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(26.0), ios(26.0));
/// Names a part of it, for looking at later.
- (void)addDebugMarker:(nonnull NSString *)marker range:(NSRange)range API_AVAILABLE(macos(10.12), ios(10.0));
/// Removes all such names.
- (void)removeAllDebugMarkers API_AVAILABLE(macos(10.12), ios(10.0));
/// The remote storage buffer.
@property (readonly, nullable) id<MTLBuffer> remoteStorageBuffer API_DEPRECATED("No longer supported.", macos(10.15, 27.0)) API_UNAVAILABLE(ios);
/// Makes a remote buffer view.
- (nullable id<MTLBuffer>)newRemoteBufferViewForDevice:(nonnull id<MTLDevice>)device API_DEPRECATED("No longer supported.", macos(10.15, 27.0)) API_UNAVAILABLE(ios);
/// The gpu address.
@property (readonly) MTLGPUAddress gpuAddress API_AVAILABLE(ios(16.0), macos(13.0));
/// The sparse buffer tier.
@property (readonly) MTLBufferSparseTier sparseBufferTier API_AVAILABLE(ios(26.0), macos(26.0));
@end

#ifdef __cplusplus
}
#endif

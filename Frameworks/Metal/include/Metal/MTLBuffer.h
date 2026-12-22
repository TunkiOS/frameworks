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

API_AVAILABLE(ios(8.0), macos(10.11))
@protocol MTLBuffer <MTLResource>
@property (readonly) NSUInteger length;
- (nonnull void *)contents __attribute__((objc_returns_inner_pointer));
- (void)didModifyRange:(NSRange)range API_DEPRECATED("No longer supported.", macos(10.11, 27.0), macCatalyst(13.0, 27.0)) API_UNAVAILABLE(ios);
- (nullable id<MTLTexture>)newTextureWithDescriptor:(nonnull MTLTextureDescriptor *)descriptor offset:(NSUInteger)offset bytesPerRow:(NSUInteger)bytesPerRow API_AVAILABLE(macos(10.13), ios(8.0));
- (nullable id<MTLTensor>)newTensorWithDescriptor:(nonnull MTLTensorDescriptor *)descriptor offset:(NSUInteger)offset error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(26.0), ios(26.0));
- (void)addDebugMarker:(nonnull NSString *)marker range:(NSRange)range API_AVAILABLE(macos(10.12), ios(10.0));
- (void)removeAllDebugMarkers API_AVAILABLE(macos(10.12), ios(10.0));
@property (readonly, nullable) id<MTLBuffer> remoteStorageBuffer API_DEPRECATED("No longer supported.", macos(10.15, 27.0)) API_UNAVAILABLE(ios);
- (nullable id<MTLBuffer>)newRemoteBufferViewForDevice:(nonnull id<MTLDevice>)device API_DEPRECATED("No longer supported.", macos(10.15, 27.0)) API_UNAVAILABLE(ios);
@property (readonly) MTLGPUAddress gpuAddress API_AVAILABLE(ios(16.0), macos(13.0));
@property (readonly) MTLBufferSparseTier sparseBufferTier API_AVAILABLE(ios(26.0), macos(26.0));
@end

#ifdef __cplusplus
}
#endif

#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLTypes.h>
#import <Metal/MTLCommandEncoder.h>
#import <Metal/MTLResourceStateCommandEncoder.h>
#import <Metal/MTLBuffer.h>
#import <Metal/MTLTexture.h>
#import <Metal/MTLFence.h>
#import <Metal/MTLRenderPass.h>
#import <Metal/MTLBlitPass.h>
#import <Metal/MTLCounters.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MTLBlitOption : NSUInteger;
typedef enum MTLBlitOption MTLBlitOption;

enum API_AVAILABLE(macos(10.11), ios(9.0)) MTLBlitOption : NSUInteger {
    MTLBlitOptionNone = 0,
    MTLBlitOptionDepthFromDepthStencil = 1 << 0,
    MTLBlitOptionStencilFromDepthStencil = 1 << 1,
    MTLBlitOptionRowLinearPVRTC API_AVAILABLE(ios(9.0), macos(11.0), macCatalyst(14.0)) = 1 << 2
};

API_AVAILABLE(ios(8.0), macos(10.11))
@protocol MTLBlitCommandEncoder <MTLCommandEncoder>
- (void)synchronizeResource:(nonnull id<MTLResource>)resource API_DEPRECATED("No longer supported.", macos(10.11, 27.0), macCatalyst(13.0, 27.0)) API_UNAVAILABLE(ios);
- (void)synchronizeTexture:(nonnull id<MTLTexture>)texture slice:(NSUInteger)slice level:(NSUInteger)level API_DEPRECATED("No longer supported.", macos(10.11, 27.0), macCatalyst(13.0, 27.0)) API_UNAVAILABLE(ios);
- (void)copyFromTexture:(nonnull id<MTLTexture>)sourceTexture sourceSlice:(NSUInteger)sourceSlice sourceLevel:(NSUInteger)sourceLevel sourceOrigin:(MTLOrigin)sourceOrigin sourceSize:(MTLSize)sourceSize toTexture:(nonnull id<MTLTexture>)destinationTexture destinationSlice:(NSUInteger)destinationSlice destinationLevel:(NSUInteger)destinationLevel destinationOrigin:(MTLOrigin)destinationOrigin;
- (void)copyFromBuffer:(nonnull id<MTLBuffer>)sourceBuffer sourceOffset:(NSUInteger)sourceOffset sourceBytesPerRow:(NSUInteger)sourceBytesPerRow sourceBytesPerImage:(NSUInteger)sourceBytesPerImage sourceSize:(MTLSize)sourceSize toTexture:(nonnull id<MTLTexture>)destinationTexture destinationSlice:(NSUInteger)destinationSlice destinationLevel:(NSUInteger)destinationLevel destinationOrigin:(MTLOrigin)destinationOrigin;
- (void)copyFromBuffer:(nonnull id<MTLBuffer>)sourceBuffer sourceOffset:(NSUInteger)sourceOffset sourceBytesPerRow:(NSUInteger)sourceBytesPerRow sourceBytesPerImage:(NSUInteger)sourceBytesPerImage sourceSize:(MTLSize)sourceSize toTexture:(nonnull id<MTLTexture>)destinationTexture destinationSlice:(NSUInteger)destinationSlice destinationLevel:(NSUInteger)destinationLevel destinationOrigin:(MTLOrigin)destinationOrigin options:(MTLBlitOption)options API_AVAILABLE(macos(10.11), ios(9.0));
- (void)copyFromTexture:(nonnull id<MTLTexture>)sourceTexture sourceSlice:(NSUInteger)sourceSlice sourceLevel:(NSUInteger)sourceLevel sourceOrigin:(MTLOrigin)sourceOrigin sourceSize:(MTLSize)sourceSize toBuffer:(nonnull id<MTLBuffer>)destinationBuffer destinationOffset:(NSUInteger)destinationOffset destinationBytesPerRow:(NSUInteger)destinationBytesPerRow destinationBytesPerImage:(NSUInteger)destinationBytesPerImage;
- (void)copyFromTexture:(nonnull id<MTLTexture>)sourceTexture sourceSlice:(NSUInteger)sourceSlice sourceLevel:(NSUInteger)sourceLevel sourceOrigin:(MTLOrigin)sourceOrigin sourceSize:(MTLSize)sourceSize toBuffer:(nonnull id<MTLBuffer>)destinationBuffer destinationOffset:(NSUInteger)destinationOffset destinationBytesPerRow:(NSUInteger)destinationBytesPerRow destinationBytesPerImage:(NSUInteger)destinationBytesPerImage options:(MTLBlitOption)options API_AVAILABLE(macos(10.11), ios(9.0));
- (void)generateMipmapsForTexture:(nonnull id<MTLTexture>)texture;
- (void)fillBuffer:(nonnull id<MTLBuffer>)buffer range:(NSRange)range value:(uint8_t)value;
- (void)copyFromTexture:(nonnull id<MTLTexture>)sourceTexture sourceSlice:(NSUInteger)sourceSlice sourceLevel:(NSUInteger)sourceLevel toTexture:(nonnull id<MTLTexture>)destinationTexture destinationSlice:(NSUInteger)destinationSlice destinationLevel:(NSUInteger)destinationLevel sliceCount:(NSUInteger)sliceCount levelCount:(NSUInteger)levelCount API_AVAILABLE(macos(10.15), ios(13.0));
- (void)copyFromTexture:(nonnull id<MTLTexture>)sourceTexture toTexture:(nonnull id<MTLTexture>)destinationTexture API_AVAILABLE(macos(10.15), ios(13.0));
- (void)copyFromBuffer:(nonnull id<MTLBuffer>)sourceBuffer sourceOffset:(NSUInteger)sourceOffset toBuffer:(nonnull id<MTLBuffer>)destinationBuffer destinationOffset:(NSUInteger)destinationOffset size:(NSUInteger)size;
- (void)updateFence:(nonnull id<MTLFence>)fence API_AVAILABLE(macos(10.13), ios(10.0));
- (void)waitForFence:(nonnull id<MTLFence>)fence API_AVAILABLE(macos(10.13), ios(10.0));
@optional
- (void)getTextureAccessCounters:(nonnull id<MTLTexture>)texture region:(MTLRegion)region mipLevel:(NSUInteger)mipLevel slice:(NSUInteger)slice resetCounters:(BOOL)resetCounters countersBuffer:(nonnull id<MTLBuffer>)countersBuffer countersBufferOffset:(NSUInteger)countersBufferOffset API_DEPRECATED("No longer supported.", macos(11.0, 26.4), macCatalyst(14.0, 26.4), ios(13.0, 26.4), tvos(16.0, 26.4));
- (void)resetTextureAccessCounters:(nonnull id<MTLTexture>)texture region:(MTLRegion)region mipLevel:(NSUInteger)mipLevel slice:(NSUInteger)slice API_DEPRECATED("No longer supported.", macos(11.0, 26.4), macCatalyst(14.0, 26.4), ios(13.0, 26.4), tvos(16.0, 26.4));
@required
- (void)optimizeContentsForGPUAccess:(nonnull id<MTLTexture>)texture API_AVAILABLE(macos(10.14), ios(12.0));
- (void)optimizeContentsForGPUAccess:(nonnull id<MTLTexture>)texture slice:(NSUInteger)slice level:(NSUInteger)level API_AVAILABLE(macos(10.14), ios(12.0));
- (void)optimizeContentsForCPUAccess:(nonnull id<MTLTexture>)texture API_AVAILABLE(macos(10.14), ios(12.0));
- (void)optimizeContentsForCPUAccess:(nonnull id<MTLTexture>)texture slice:(NSUInteger)slice level:(NSUInteger)level API_AVAILABLE(macos(10.14), ios(12.0));
- (void)resetCommandsInBuffer:(nonnull id<MTLIndirectCommandBuffer>)buffer withRange:(NSRange)range API_AVAILABLE(macos(10.14), ios(12.0));
- (void)copyIndirectCommandBuffer:(nonnull id<MTLIndirectCommandBuffer>)source sourceRange:(NSRange)sourceRange destination:(nonnull id<MTLIndirectCommandBuffer>)destination destinationIndex:(NSUInteger)destinationIndex API_AVAILABLE(macos(10.14), ios(12.0));
- (void)optimizeIndirectCommandBuffer:(nonnull id<MTLIndirectCommandBuffer>)indirectCommandBuffer withRange:(NSRange)range API_AVAILABLE(macos(10.14), ios(12.0));
- (void)sampleCountersInBuffer:(nonnull id<MTLCounterSampleBuffer>)sampleBuffer atSampleIndex:(NSUInteger)sampleIndex withBarrier:(BOOL)barrier API_AVAILABLE(macos(10.15), ios(14.0));
- (void)resolveCounters:(nonnull id<MTLCounterSampleBuffer>)sampleBuffer inRange:(NSRange)range destinationBuffer:(nonnull id<MTLBuffer>)destinationBuffer destinationOffset:(NSUInteger)destinationOffset API_AVAILABLE(macos(10.15), ios(14.0));
- (void)copyFromTensor:(nonnull id<MTLTensor>)sourceTensor sourceOrigin:(nonnull MTLTensorExtents *)sourceOrigin sourceDimensions:(nonnull MTLTensorExtents *)sourceDimensions toTensor:(nonnull id<MTLTensor>)destinationTensor destinationOrigin:(nonnull MTLTensorExtents *)destinationOrigin destinationDimensions:(nonnull MTLTensorExtents *)destinationDimensions API_AVAILABLE(macos(26.0), ios(26.0));
- (void)copyFromTensor:(nonnull id<MTLTensor>)sourceTensor sourceOrigin:(nonnull MTLTensorExtents *)sourceOrigin sourceDimensions:(nonnull MTLTensorExtents *)sourceDimensions sourcePlane:(MTLTensorPlaneType)sourcePlane toTensor:(nonnull id<MTLTensor>)destinationTensor destinationOrigin:(nonnull MTLTensorExtents *)destinationOrigin destinationDimensions:(nonnull MTLTensorExtents *)destinationDimensions destinationPlane:(MTLTensorPlaneType)destinationPlane API_AVAILABLE(macos(27.0), ios(27.0));
@end

#ifdef __cplusplus
}
#endif

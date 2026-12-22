#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLBlitCommandEncoder.h>
#import <Metal/MTL4CommandEncoder.h>
#import <Metal/MTL4AccelerationStructure.h>
#import <Metal/MTL4Counters.h>

@protocol MTL4ArgumentTable;
@protocol MTLComputePipelineState;
@protocol MTL4CounterHeap;

#ifdef __cplusplus
extern "C" {
#endif

/// For the newer commands: compute command encoder.
API_AVAILABLE(ios(26.0), macos(26.0))
@protocol MTL4ComputeCommandEncoder <MTL4CommandEncoder>
/// The stages that were used.
- (MTLStages)stages;
/// Sets the function that is run.
- (void)setComputePipelineState:(nonnull id<MTLComputePipelineState>)state;
/// Sets the threadgroup memory length.
- (void)setThreadgroupMemoryLength:(NSUInteger)length atIndex:(NSUInteger)index;
/// Sets the imageblock width.
- (void)setImageblockWidth:(NSUInteger)width height:(NSUInteger)height;
/// Runs the function in many threads.
- (void)dispatchThreads:(MTLSize)threadsPerGrid threadsPerThreadgroup:(MTLSize)threadsPerThreadgroup;
/// Runs the function in many threads.
- (void)dispatchThreadgroups:(MTLSize)threadgroupsPerGrid threadsPerThreadgroup:(MTLSize)threadsPerThreadgroup;
/// Runs the function in many threads.
- (void)dispatchThreadgroupsWithIndirectBuffer:(MTLGPUAddress)indirectBuffer threadsPerThreadgroup:(MTLSize)threadsPerThreadgroup;
/// Runs the function in many threads.
- (void)dispatchThreadsWithIndirectBuffer:(MTLGPUAddress)indirectBuffer;
/// Does commands of a buffer.
- (void)executeCommandsInBuffer:(nonnull id<MTLIndirectCommandBuffer>)indirectCommandBuffer withRange:(NSRange)executionRange;
/// Does commands of a buffer.
- (void)executeCommandsInBuffer:(nonnull id<MTLIndirectCommandBuffer>)indirectCommandbuffer indirectBuffer:(MTLGPUAddress)indirectRangeBuffer;
/// Copies from a texture.
- (void)copyFromTexture:(nonnull id<MTLTexture>)sourceTexture toTexture:(nonnull id<MTLTexture>)destinationTexture;
/// Copies from a texture.
- (void)copyFromTexture:(nonnull id<MTLTexture>)sourceTexture sourceSlice:(NSUInteger)sourceSlice sourceLevel:(NSUInteger)sourceLevel toTexture:(nonnull id<MTLTexture>)destinationTexture destinationSlice:(NSUInteger)destinationSlice destinationLevel:(NSUInteger)destinationLevel sliceCount:(NSUInteger)sliceCount levelCount:(NSUInteger)levelCount;
/// Copies from a texture.
- (void)copyFromTexture:(nonnull id<MTLTexture>)sourceTexture sourceSlice:(NSUInteger)sourceSlice sourceLevel:(NSUInteger)sourceLevel sourceOrigin:(MTLOrigin)sourceOrigin sourceSize:(MTLSize)sourceSize toTexture:(nonnull id<MTLTexture>)destinationTexture destinationSlice:(NSUInteger)destinationSlice destinationLevel:(NSUInteger)destinationLevel destinationOrigin:(MTLOrigin)destinationOrigin;
/// Copies from a texture.
- (void)copyFromTexture:(nonnull id<MTLTexture>)sourceTexture sourceSlice:(NSUInteger)sourceSlice sourceLevel:(NSUInteger)sourceLevel sourceOrigin:(MTLOrigin)sourceOrigin sourceSize:(MTLSize)sourceSize toBuffer:(nonnull id<MTLBuffer>)destinationBuffer destinationOffset:(NSUInteger)destinationOffset destinationBytesPerRow:(NSUInteger)destinationBytesPerRow destinationBytesPerImage:(NSUInteger)destinationBytesPerImage;
/// Copies from a texture.
- (void)copyFromTexture:(nonnull id<MTLTexture>)sourceTexture sourceSlice:(NSUInteger)sourceSlice sourceLevel:(NSUInteger)sourceLevel sourceOrigin:(MTLOrigin)sourceOrigin sourceSize:(MTLSize)sourceSize toBuffer:(nonnull id<MTLBuffer>)destinationBuffer destinationOffset:(NSUInteger)destinationOffset destinationBytesPerRow:(NSUInteger)destinationBytesPerRow destinationBytesPerImage:(NSUInteger)destinationBytesPerImage options:(MTLBlitOption)options;
/// Copies from a buffer.
- (void)copyFromBuffer:(nonnull id<MTLBuffer>)sourceBuffer sourceOffset:(NSUInteger)sourceOffset toBuffer:(nonnull id<MTLBuffer>)destinationBuffer destinationOffset:(NSUInteger)destinationOffset size:(NSUInteger)size;
/// Copies from a buffer.
- (void)copyFromBuffer:(nonnull id<MTLBuffer>)sourceBuffer sourceOffset:(NSUInteger)sourceOffset sourceBytesPerRow:(NSUInteger)sourceBytesPerRow sourceBytesPerImage:(NSUInteger)sourceBytesPerImage sourceSize:(MTLSize)sourceSize toTexture:(nonnull id<MTLTexture>)destinationTexture destinationSlice:(NSUInteger)destinationSlice destinationLevel:(NSUInteger)destinationLevel destinationOrigin:(MTLOrigin)destinationOrigin;
/// Copies from a buffer.
- (void)copyFromBuffer:(nonnull id<MTLBuffer>)sourceBuffer sourceOffset:(NSUInteger)sourceOffset sourceBytesPerRow:(NSUInteger)sourceBytesPerRow sourceBytesPerImage:(NSUInteger)sourceBytesPerImage sourceSize:(MTLSize)sourceSize toTexture:(nonnull id<MTLTexture>)destinationTexture destinationSlice:(NSUInteger)destinationSlice destinationLevel:(NSUInteger)destinationLevel destinationOrigin:(MTLOrigin)destinationOrigin options:(MTLBlitOption)options;
/// Copies from a tensor.
- (void)copyFromTensor:(nonnull id<MTLTensor>)sourceTensor sourceOrigin:(nonnull MTLTensorExtents *)sourceOrigin sourceDimensions:(nonnull MTLTensorExtents *)sourceDimensions toTensor:(nonnull id<MTLTensor>)destinationTensor destinationOrigin:(nonnull MTLTensorExtents *)destinationOrigin destinationDimensions:(nonnull MTLTensorExtents *)destinationDimensions;
/// Copies from a tensor.
- (void)copyFromTensor:(nonnull id<MTLTensor>)sourceTensor sourceOrigin:(nonnull MTLTensorExtents *)sourceOrigin sourceDimensions:(nonnull MTLTensorExtents *)sourceDimensions sourcePlane:(MTLTensorPlaneType)sourcePlane toTensor:(nonnull id<MTLTensor>)destinationTensor destinationOrigin:(nonnull MTLTensorExtents *)destinationOrigin destinationDimensions:(nonnull MTLTensorExtents *)destinationDimensions destinationPlane:(MTLTensorPlaneType)destinationPlane API_AVAILABLE(macos(27.0), ios(27.0));
/// Makes the smaller sizes of an image.
- (void)generateMipmapsForTexture:(nonnull id<MTLTexture>)texture;
/// Fills a buffer with a byte.
- (void)fillBuffer:(nonnull id<MTLBuffer>)buffer range:(NSRange)range value:(uint8_t)value;
/// Lays an image out so that the GPU is fast.
- (void)optimizeContentsForGPUAccess:(nonnull id<MTLTexture>)texture;
/// Lays an image out so that the GPU is fast.
- (void)optimizeContentsForGPUAccess:(nonnull id<MTLTexture>)texture slice:(NSUInteger)slice level:(NSUInteger)level;
/// Lays an image out so that the CPU is fast.
- (void)optimizeContentsForCPUAccess:(nonnull id<MTLTexture>)texture;
/// Lays an image out so that the CPU is fast.
- (void)optimizeContentsForCPUAccess:(nonnull id<MTLTexture>)texture slice:(NSUInteger)slice level:(NSUInteger)level;
/// Makes commands empty or faster: reset.
- (void)resetCommandsInBuffer:(nonnull id<MTLIndirectCommandBuffer>)buffer withRange:(NSRange)range;
/// Copies commands.
- (void)copyIndirectCommandBuffer:(nonnull id<MTLIndirectCommandBuffer>)source sourceRange:(NSRange)sourceRange destination:(nonnull id<MTLIndirectCommandBuffer>)destination destinationIndex:(NSUInteger)destinationIndex;
/// Makes commands empty or faster: optimize.
- (void)optimizeIndirectCommandBuffer:(nonnull id<MTLIndirectCommandBuffer>)indirectCommandBuffer withRange:(NSRange)range;
/// Sets the arguments.
- (void)setArgumentTable:(nullable id<MTL4ArgumentTable>)argumentTable;
/// Has a structure made or renewed: build.
- (void)buildAccelerationStructure:(nonnull id<MTLAccelerationStructure>)accelerationStructure descriptor:(nonnull MTL4AccelerationStructureDescriptor *)descriptor scratchBuffer:(MTL4BufferRange)scratchBuffer;
/// Has a structure made or renewed: refit.
- (void)refitAccelerationStructure:(nonnull id<MTLAccelerationStructure>)sourceAccelerationStructure descriptor:(nonnull MTL4AccelerationStructureDescriptor *)descriptor destination:(nullable id<MTLAccelerationStructure>)destinationAccelerationStructure scratchBuffer:(MTL4BufferRange)scratchBuffer;
/// Has a structure made or renewed: refit.
- (void)refitAccelerationStructure:(nonnull id<MTLAccelerationStructure>)sourceAccelerationStructure descriptor:(nonnull MTL4AccelerationStructureDescriptor *)descriptor destination:(nullable id<MTLAccelerationStructure>)destinationAccelerationStructure scratchBuffer:(MTL4BufferRange)scratchBuffer options:(MTLAccelerationStructureRefitOptions)options;
/// Copies a structure.
- (void)copyAccelerationStructure:(nonnull id<MTLAccelerationStructure>)sourceAccelerationStructure toAccelerationStructure:(nonnull id<MTLAccelerationStructure>)destinationAccelerationStructure;
/// Writes down how small a structure could be.
- (void)writeCompactedAccelerationStructureSize:(nonnull id<MTLAccelerationStructure>)accelerationStructure toBuffer:(MTL4BufferRange)buffer;
/// Copies a structure and makes it smaller.
- (void)copyAndCompactAccelerationStructure:(nonnull id<MTLAccelerationStructure>)sourceAccelerationStructure toAccelerationStructure:(nonnull id<MTLAccelerationStructure>)destinationAccelerationStructure;
/// Writes the time down.
- (void)writeTimestampWithGranularity:(MTL4TimestampGranularity)granularity intoHeap:(nonnull id<MTL4CounterHeap>)counterHeap atIndex:(NSUInteger)index;
@end

#ifdef __cplusplus
}
#endif

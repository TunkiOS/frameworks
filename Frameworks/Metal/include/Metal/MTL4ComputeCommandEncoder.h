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

API_AVAILABLE(ios(26.0), macos(26.0))
@protocol MTL4ComputeCommandEncoder <MTL4CommandEncoder>
- (MTLStages)stages;
- (void)setComputePipelineState:(nonnull id<MTLComputePipelineState>)state;
- (void)setThreadgroupMemoryLength:(NSUInteger)length atIndex:(NSUInteger)index;
- (void)setImageblockWidth:(NSUInteger)width height:(NSUInteger)height;
- (void)dispatchThreads:(MTLSize)threadsPerGrid threadsPerThreadgroup:(MTLSize)threadsPerThreadgroup;
- (void)dispatchThreadgroups:(MTLSize)threadgroupsPerGrid threadsPerThreadgroup:(MTLSize)threadsPerThreadgroup;
- (void)dispatchThreadgroupsWithIndirectBuffer:(MTLGPUAddress)indirectBuffer threadsPerThreadgroup:(MTLSize)threadsPerThreadgroup;
- (void)dispatchThreadsWithIndirectBuffer:(MTLGPUAddress)indirectBuffer;
- (void)executeCommandsInBuffer:(nonnull id<MTLIndirectCommandBuffer>)indirectCommandBuffer withRange:(NSRange)executionRange;
- (void)executeCommandsInBuffer:(nonnull id<MTLIndirectCommandBuffer>)indirectCommandbuffer indirectBuffer:(MTLGPUAddress)indirectRangeBuffer;
- (void)copyFromTexture:(nonnull id<MTLTexture>)sourceTexture toTexture:(nonnull id<MTLTexture>)destinationTexture;
- (void)copyFromTexture:(nonnull id<MTLTexture>)sourceTexture sourceSlice:(NSUInteger)sourceSlice sourceLevel:(NSUInteger)sourceLevel toTexture:(nonnull id<MTLTexture>)destinationTexture destinationSlice:(NSUInteger)destinationSlice destinationLevel:(NSUInteger)destinationLevel sliceCount:(NSUInteger)sliceCount levelCount:(NSUInteger)levelCount;
- (void)copyFromTexture:(nonnull id<MTLTexture>)sourceTexture sourceSlice:(NSUInteger)sourceSlice sourceLevel:(NSUInteger)sourceLevel sourceOrigin:(MTLOrigin)sourceOrigin sourceSize:(MTLSize)sourceSize toTexture:(nonnull id<MTLTexture>)destinationTexture destinationSlice:(NSUInteger)destinationSlice destinationLevel:(NSUInteger)destinationLevel destinationOrigin:(MTLOrigin)destinationOrigin;
- (void)copyFromTexture:(nonnull id<MTLTexture>)sourceTexture sourceSlice:(NSUInteger)sourceSlice sourceLevel:(NSUInteger)sourceLevel sourceOrigin:(MTLOrigin)sourceOrigin sourceSize:(MTLSize)sourceSize toBuffer:(nonnull id<MTLBuffer>)destinationBuffer destinationOffset:(NSUInteger)destinationOffset destinationBytesPerRow:(NSUInteger)destinationBytesPerRow destinationBytesPerImage:(NSUInteger)destinationBytesPerImage;
- (void)copyFromTexture:(nonnull id<MTLTexture>)sourceTexture sourceSlice:(NSUInteger)sourceSlice sourceLevel:(NSUInteger)sourceLevel sourceOrigin:(MTLOrigin)sourceOrigin sourceSize:(MTLSize)sourceSize toBuffer:(nonnull id<MTLBuffer>)destinationBuffer destinationOffset:(NSUInteger)destinationOffset destinationBytesPerRow:(NSUInteger)destinationBytesPerRow destinationBytesPerImage:(NSUInteger)destinationBytesPerImage options:(MTLBlitOption)options;
- (void)copyFromBuffer:(nonnull id<MTLBuffer>)sourceBuffer sourceOffset:(NSUInteger)sourceOffset toBuffer:(nonnull id<MTLBuffer>)destinationBuffer destinationOffset:(NSUInteger)destinationOffset size:(NSUInteger)size;
- (void)copyFromBuffer:(nonnull id<MTLBuffer>)sourceBuffer sourceOffset:(NSUInteger)sourceOffset sourceBytesPerRow:(NSUInteger)sourceBytesPerRow sourceBytesPerImage:(NSUInteger)sourceBytesPerImage sourceSize:(MTLSize)sourceSize toTexture:(nonnull id<MTLTexture>)destinationTexture destinationSlice:(NSUInteger)destinationSlice destinationLevel:(NSUInteger)destinationLevel destinationOrigin:(MTLOrigin)destinationOrigin;
- (void)copyFromBuffer:(nonnull id<MTLBuffer>)sourceBuffer sourceOffset:(NSUInteger)sourceOffset sourceBytesPerRow:(NSUInteger)sourceBytesPerRow sourceBytesPerImage:(NSUInteger)sourceBytesPerImage sourceSize:(MTLSize)sourceSize toTexture:(nonnull id<MTLTexture>)destinationTexture destinationSlice:(NSUInteger)destinationSlice destinationLevel:(NSUInteger)destinationLevel destinationOrigin:(MTLOrigin)destinationOrigin options:(MTLBlitOption)options;
- (void)copyFromTensor:(nonnull id<MTLTensor>)sourceTensor sourceOrigin:(nonnull MTLTensorExtents *)sourceOrigin sourceDimensions:(nonnull MTLTensorExtents *)sourceDimensions toTensor:(nonnull id<MTLTensor>)destinationTensor destinationOrigin:(nonnull MTLTensorExtents *)destinationOrigin destinationDimensions:(nonnull MTLTensorExtents *)destinationDimensions;
- (void)copyFromTensor:(nonnull id<MTLTensor>)sourceTensor sourceOrigin:(nonnull MTLTensorExtents *)sourceOrigin sourceDimensions:(nonnull MTLTensorExtents *)sourceDimensions sourcePlane:(MTLTensorPlaneType)sourcePlane toTensor:(nonnull id<MTLTensor>)destinationTensor destinationOrigin:(nonnull MTLTensorExtents *)destinationOrigin destinationDimensions:(nonnull MTLTensorExtents *)destinationDimensions destinationPlane:(MTLTensorPlaneType)destinationPlane API_AVAILABLE(macos(27.0), ios(27.0));
- (void)generateMipmapsForTexture:(nonnull id<MTLTexture>)texture;
- (void)fillBuffer:(nonnull id<MTLBuffer>)buffer range:(NSRange)range value:(uint8_t)value;
- (void)optimizeContentsForGPUAccess:(nonnull id<MTLTexture>)texture;
- (void)optimizeContentsForGPUAccess:(nonnull id<MTLTexture>)texture slice:(NSUInteger)slice level:(NSUInteger)level;
- (void)optimizeContentsForCPUAccess:(nonnull id<MTLTexture>)texture;
- (void)optimizeContentsForCPUAccess:(nonnull id<MTLTexture>)texture slice:(NSUInteger)slice level:(NSUInteger)level;
- (void)resetCommandsInBuffer:(nonnull id<MTLIndirectCommandBuffer>)buffer withRange:(NSRange)range;
- (void)copyIndirectCommandBuffer:(nonnull id<MTLIndirectCommandBuffer>)source sourceRange:(NSRange)sourceRange destination:(nonnull id<MTLIndirectCommandBuffer>)destination destinationIndex:(NSUInteger)destinationIndex;
- (void)optimizeIndirectCommandBuffer:(nonnull id<MTLIndirectCommandBuffer>)indirectCommandBuffer withRange:(NSRange)range;
- (void)setArgumentTable:(nullable id<MTL4ArgumentTable>)argumentTable;
- (void)buildAccelerationStructure:(nonnull id<MTLAccelerationStructure>)accelerationStructure descriptor:(nonnull MTL4AccelerationStructureDescriptor *)descriptor scratchBuffer:(MTL4BufferRange)scratchBuffer;
- (void)refitAccelerationStructure:(nonnull id<MTLAccelerationStructure>)sourceAccelerationStructure descriptor:(nonnull MTL4AccelerationStructureDescriptor *)descriptor destination:(nullable id<MTLAccelerationStructure>)destinationAccelerationStructure scratchBuffer:(MTL4BufferRange)scratchBuffer;
- (void)refitAccelerationStructure:(nonnull id<MTLAccelerationStructure>)sourceAccelerationStructure descriptor:(nonnull MTL4AccelerationStructureDescriptor *)descriptor destination:(nullable id<MTLAccelerationStructure>)destinationAccelerationStructure scratchBuffer:(MTL4BufferRange)scratchBuffer options:(MTLAccelerationStructureRefitOptions)options;
- (void)copyAccelerationStructure:(nonnull id<MTLAccelerationStructure>)sourceAccelerationStructure toAccelerationStructure:(nonnull id<MTLAccelerationStructure>)destinationAccelerationStructure;
- (void)writeCompactedAccelerationStructureSize:(nonnull id<MTLAccelerationStructure>)accelerationStructure toBuffer:(MTL4BufferRange)buffer;
- (void)copyAndCompactAccelerationStructure:(nonnull id<MTLAccelerationStructure>)sourceAccelerationStructure toAccelerationStructure:(nonnull id<MTLAccelerationStructure>)destinationAccelerationStructure;
- (void)writeTimestampWithGranularity:(MTL4TimestampGranularity)granularity intoHeap:(nonnull id<MTL4CounterHeap>)counterHeap atIndex:(NSUInteger)index;
@end

#ifdef __cplusplus
}
#endif

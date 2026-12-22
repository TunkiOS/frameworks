#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLTypes.h>
#import <Metal/MTLCommandEncoder.h>
#import <Metal/MTLTexture.h>
#import <Metal/MTLCommandBuffer.h>
#import <Metal/MTLComputePass.h>
#import <Metal/MTLFence.h>

@protocol MTLFunction;
@protocol MTLBuffer;
@protocol MTLSamplerState;
@protocol MTLTexture;
@protocol MTLComputePipelineState;
@protocol MTLResource;
@protocol MTLVisibleFunctionTable;
@protocol MTLAccelerationStructure;

/// How many threadgroups to run, from a buffer.
typedef struct {
    /// The threadgroups per grid.
    uint32_t threadgroupsPerGrid[3];
} MTLDispatchThreadgroupsIndirectArguments;

/// How many threads to run, from a buffer.
typedef struct {
    /// The threads per grid.
    uint32_t threadsPerGrid[3];
    /// The threads per threadgroup.
    uint32_t threadsPerThreadgroup[3];
} MTLDispatchThreadsIndirectArguments;

/// Where threads begin, from a buffer.
typedef struct {
    /// The stage in origin.
    uint32_t stageInOrigin[3];
    /// The stage in size.
    uint32_t stageInSize[3];
} MTLStageInRegionIndirectArguments API_AVAILABLE(macos(10.14), ios(12.0));

#ifdef __cplusplus
extern "C" {
#endif

/// Records commands that compute.
API_AVAILABLE(ios(8.0), macos(10.11))
@protocol MTLComputeCommandEncoder <MTLCommandEncoder>
/// The dispatch type.
@property (readonly) MTLDispatchType dispatchType API_AVAILABLE(ios(12.0), macos(10.14));
/// Sets the function that is run.
- (void)setComputePipelineState:(nonnull id<MTLComputePipelineState>)state;
/// Gives the function a few bytes without a buffer.
- (void)setBytes:(nonnull const void *)bytes length:(NSUInteger)length atIndex:(NSUInteger)index API_AVAILABLE(macos(10.11), ios(8.3));
/// Sets a buffer of the function.
- (void)setBuffer:(nullable id<MTLBuffer>)buffer offset:(NSUInteger)offset atIndex:(NSUInteger)index;
/// Moves where a bound buffer starts.
- (void)setBufferOffset:(NSUInteger)offset atIndex:(NSUInteger)index API_AVAILABLE(macos(10.11), ios(8.3));
/// Sets several buffers of the function.
- (void)setBuffers:(id<MTLBuffer> _Nullable const __unsafe_unretained * _Nonnull)buffers offsets:(const NSUInteger * _Nonnull)offsets withRange:(NSRange)range;
/// Sets a buffer of the function.
- (void)setBuffer:(nonnull id<MTLBuffer>)buffer offset:(NSUInteger)offset attributeStride:(NSUInteger)stride atIndex:(NSUInteger)index API_AVAILABLE(macos(14.0), ios(17.0));
/// Sets several buffers of the function.
- (void)setBuffers:(id<MTLBuffer> _Nullable const __unsafe_unretained * _Nonnull)buffers offsets:(const NSUInteger * _Nonnull)offsets attributeStrides:(const NSUInteger * _Nonnull)strides withRange:(NSRange)range API_AVAILABLE(macos(14.0), ios(17.0));
/// Moves where a bound buffer starts.
- (void)setBufferOffset:(NSUInteger)offset attributeStride:(NSUInteger)stride atIndex:(NSUInteger)index API_AVAILABLE(macos(14.0), ios(17.0));
/// Gives the function a few bytes without a buffer.
- (void)setBytes:(nonnull const void *)bytes length:(NSUInteger)length attributeStride:(NSUInteger)stride atIndex:(NSUInteger)index API_AVAILABLE(macos(14.0), ios(17.0));
/// Sets the visible function table at an index.
- (void)setVisibleFunctionTable:(nullable id<MTLVisibleFunctionTable>)visibleFunctionTable atBufferIndex:(NSUInteger)bufferIndex API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0));
/// Sets several visible function tables of the function.
- (void)setVisibleFunctionTables:(id<MTLVisibleFunctionTable> _Nullable const __unsafe_unretained * _Nonnull)visibleFunctionTables withBufferRange:(NSRange)range API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0));
/// Sets the intersection function table at an index.
- (void)setIntersectionFunctionTable:(nullable id<MTLIntersectionFunctionTable>)intersectionFunctionTable atBufferIndex:(NSUInteger)bufferIndex API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0));
/// Sets several intersection function tables of the function.
- (void)setIntersectionFunctionTables:(id<MTLIntersectionFunctionTable> _Nullable const __unsafe_unretained * _Nonnull)intersectionFunctionTables withBufferRange:(NSRange)range API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0));
/// Sets the acceleration structure at an index.
- (void)setAccelerationStructure:(nullable id<MTLAccelerationStructure>)accelerationStructure atBufferIndex:(NSUInteger)bufferIndex API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0));
/// Sets the texture at an index.
- (void)setTexture:(nullable id<MTLTexture>)texture atIndex:(NSUInteger)index;
/// Sets several textures of the function.
- (void)setTextures:(id<MTLTexture> _Nullable const __unsafe_unretained * _Nonnull)textures withRange:(NSRange)range;
/// Sets the sampler state at an index.
- (void)setSamplerState:(nullable id<MTLSamplerState>)sampler atIndex:(NSUInteger)index;
/// Sets several sampler states of the function.
- (void)setSamplerStates:(id<MTLSamplerState> _Nullable const __unsafe_unretained * _Nonnull)samplers withRange:(NSRange)range;
/// Sets the sampler state at an index.
- (void)setSamplerState:(nullable id<MTLSamplerState>)sampler lodMinClamp:(float)lodMinClamp lodMaxClamp:(float)lodMaxClamp atIndex:(NSUInteger)index;
/// Sets several sampler states of the function.
- (void)setSamplerStates:(id<MTLSamplerState> _Nullable const __unsafe_unretained * _Nonnull)samplers lodMinClamps:(const float * _Nonnull)lodMinClamps lodMaxClamps:(const float * _Nonnull)lodMaxClamps withRange:(NSRange)range;
/// Sets the threadgroup memory length.
- (void)setThreadgroupMemoryLength:(NSUInteger)length atIndex:(NSUInteger)index;
/// Sets the imageblock width.
- (void)setImageblockWidth:(NSUInteger)width height:(NSUInteger)height API_AVAILABLE(ios(11.0), macos(11.0), macCatalyst(14.0), tvos(14.5));
/// Sets the stage in region.
- (void)setStageInRegion:(MTLRegion)region API_AVAILABLE(macos(10.12), ios(10.0));
/// Sets the stage in region with indirect buffer.
- (void)setStageInRegionWithIndirectBuffer:(nonnull id<MTLBuffer>)indirectBuffer indirectBufferOffset:(NSUInteger)indirectBufferOffset API_AVAILABLE(macos(10.14), ios(12.0));
/// Runs the function in many threads.
- (void)dispatchThreadgroups:(MTLSize)threadgroupsPerGrid threadsPerThreadgroup:(MTLSize)threadsPerThreadgroup;
/// Runs the function in many threads.
- (void)dispatchThreadgroupsWithIndirectBuffer:(nonnull id<MTLBuffer>)indirectBuffer indirectBufferOffset:(NSUInteger)indirectBufferOffset threadsPerThreadgroup:(MTLSize)threadsPerThreadgroup API_AVAILABLE(macos(10.11), ios(9.0));
/// Runs the function in many threads.
- (void)dispatchThreads:(MTLSize)threadsPerGrid threadsPerThreadgroup:(MTLSize)threadsPerThreadgroup API_AVAILABLE(macos(10.13), ios(11.0), tvos(14.5));
/// Lets go who waits for a fence after this pass.
- (void)updateFence:(nonnull id<MTLFence>)fence API_AVAILABLE(macos(10.13), ios(10.0));
/// Waits for a fence before this pass.
- (void)waitForFence:(nonnull id<MTLFence>)fence API_AVAILABLE(macos(10.13), ios(10.0));
/// Says that shaders use resources that aren't bound.
- (void)useResource:(nonnull id<MTLResource>)resource usage:(MTLResourceUsage)usage API_AVAILABLE(macos(10.13), ios(11.0));
/// Says that shaders use resources that aren't bound.
- (void)useResources:(id<MTLResource> _Nonnull const __unsafe_unretained * _Nonnull)resources count:(NSUInteger)count usage:(MTLResourceUsage)usage API_AVAILABLE(macos(10.13), ios(11.0));
/// Says that shaders use what is in heaps.
- (void)useHeap:(nonnull id<MTLHeap>)heap API_AVAILABLE(macos(10.13), ios(11.0));
/// Says that shaders use what is in heaps.
- (void)useHeaps:(id<MTLHeap> _Nonnull const __unsafe_unretained * _Nonnull)heaps count:(NSUInteger)count API_AVAILABLE(macos(10.13), ios(11.0));
/// Does commands of a buffer.
- (void)executeCommandsInBuffer:(nonnull id<MTLIndirectCommandBuffer>)indirectCommandBuffer withRange:(NSRange)executionRange API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0));
/// Does commands of a buffer.
- (void)executeCommandsInBuffer:(nonnull id<MTLIndirectCommandBuffer>)indirectCommandbuffer indirectBuffer:(nonnull id<MTLBuffer>)indirectRangeBuffer indirectBufferOffset:(NSUInteger)indirectBufferOffset API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0));
/// Makes what was written visible to what follows.
- (void)memoryBarrierWithScope:(MTLBarrierScope)scope API_AVAILABLE(macos(10.14), ios(12.0));
/// Makes what was written visible to what follows.
- (void)memoryBarrierWithResources:(id<MTLResource> _Nonnull const __unsafe_unretained * _Nonnull)resources count:(NSUInteger)count API_AVAILABLE(macos(10.14), ios(12.0));
/// Writes counters down.
- (void)sampleCountersInBuffer:(nonnull id<MTLCounterSampleBuffer>)sampleBuffer atSampleIndex:(NSUInteger)sampleIndex withBarrier:(BOOL)barrier API_AVAILABLE(macos(10.15), ios(14.0));
@end

#ifdef __cplusplus
}
#endif

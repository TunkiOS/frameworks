#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLRenderCommandEncoder.h>
#import <Metal/MTL4CommandEncoder.h>
#import <Metal/MTL4Counters.h>

@protocol MTL4ArgumentTable;
@class MTLLogicalToPhysicalColorAttachmentMap;
@protocol MTL4CounterHeap;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MTL4RenderEncoderOptions : NSUInteger;
typedef enum MTL4RenderEncoderOptions MTL4RenderEncoderOptions;

/// For the newer commands: how to make a render encoder.
enum API_AVAILABLE(macos(26.0), ios(26.0)) MTL4RenderEncoderOptions : NSUInteger {
    /// Nothing.
    MTL4RenderEncoderOptionNone = 0,
    /// Suspending.
    MTL4RenderEncoderOptionSuspending = (1 << 0),
    /// Resuming.
    MTL4RenderEncoderOptionResuming = (1 << 1)
};

/// For the newer commands: render command encoder.
API_AVAILABLE(ios(26.0), macos(26.0))
@protocol MTL4RenderCommandEncoder <MTL4CommandEncoder>
/// The tile width.
@property (readonly) NSUInteger tileWidth;
/// The tile height.
@property (readonly) NSUInteger tileHeight;
/// Sets the color attachment map.
- (void)setColorAttachmentMap:(nullable MTLLogicalToPhysicalColorAttachmentMap *)mapping;
/// Sets the functions that draw.
- (void)setRenderPipelineState:(nonnull id<MTLRenderPipelineState>)pipelineState;
/// Sets where in the image things are drawn.
- (void)setViewport:(MTLViewport)viewport;
/// Sets where in the image things are drawn.
- (void)setViewports:(const MTLViewport * _Nonnull)viewports count:(NSUInteger)count;
/// Sets an amplification count of the vertex function.
- (void)setVertexAmplificationCount:(NSUInteger)count viewMappings:(nullable const MTLVertexAmplificationViewMapping *)viewMappings;
/// Sets the cull mode.
- (void)setCullMode:(MTLCullMode)cullMode;
/// Sets the depth clip mode.
- (void)setDepthClipMode:(MTLDepthClipMode)depthClipMode;
/// Moves everything a little nearer or farther.
- (void)setDepthBias:(float)depthBias slopeScale:(float)slopeScale clamp:(float)clamp;
/// Sets the depth test min bound.
- (void)setDepthTestMinBound:(float)minBound maxBound:(float)maxBound;
/// Sets which part can be drawn into.
- (void)setScissorRect:(MTLScissorRect)rect;
/// Sets which part can be drawn into.
- (void)setScissorRects:(const MTLScissorRect * _Nonnull)scissorRects count:(NSUInteger)count;
/// Sets the triangle fill mode.
- (void)setTriangleFillMode:(MTLTriangleFillMode)fillMode;
/// Sets the color that blending can use.
- (void)setBlendColorRed:(float)red green:(float)green blue:(float)blue alpha:(float)alpha;
/// Sets the depth stencil state.
- (void)setDepthStencilState:(nullable id<MTLDepthStencilState>)depthStencilState;
/// Sets what the stencil is compared with.
- (void)setStencilReferenceValue:(uint32_t)referenceValue;
/// Sets what the stencil is compared with.
- (void)setStencilFrontReferenceValue:(uint32_t)frontReferenceValue backReferenceValue:(uint32_t)backReferenceValue;
/// Sets the visibility result mode.
- (void)setVisibilityResultMode:(MTLVisibilityResultMode)mode offset:(NSUInteger)offset;
/// Sets what becomes of the color image.
- (void)setColorStoreAction:(MTLStoreAction)storeAction atIndex:(NSUInteger)colorAttachmentIndex;
/// Sets what becomes of the depth image.
- (void)setDepthStoreAction:(MTLStoreAction)storeAction;
/// Sets what becomes of the stencil image.
- (void)setStencilStoreAction:(MTLStoreAction)storeAction;
/// Draws what vertices make.
- (void)drawPrimitives:(MTLPrimitiveType)primitiveType vertexStart:(NSUInteger)vertexStart vertexCount:(NSUInteger)vertexCount;
/// Draws what vertices make.
- (void)drawPrimitives:(MTLPrimitiveType)primitiveType vertexStart:(NSUInteger)vertexStart vertexCount:(NSUInteger)vertexCount instanceCount:(NSUInteger)instanceCount;
/// Draws what vertices make.
- (void)drawPrimitives:(MTLPrimitiveType)primitiveType vertexStart:(NSUInteger)vertexStart vertexCount:(NSUInteger)vertexCount instanceCount:(NSUInteger)instanceCount baseInstance:(NSUInteger)baseInstance;
/// Draws what vertices make, which are chosen by numbers.
- (void)drawIndexedPrimitives:(MTLPrimitiveType)primitiveType indexCount:(NSUInteger)indexCount indexType:(MTLIndexType)indexType indexBuffer:(MTLGPUAddress)indexBuffer indexBufferLength:(NSUInteger)indexBufferLength;
/// Draws what vertices make, which are chosen by numbers.
- (void)drawIndexedPrimitives:(MTLPrimitiveType)primitiveType indexCount:(NSUInteger)indexCount indexType:(MTLIndexType)indexType indexBuffer:(MTLGPUAddress)indexBuffer indexBufferLength:(NSUInteger)indexBufferLength instanceCount:(NSUInteger)instanceCount;
/// Draws what vertices make, which are chosen by numbers.
- (void)drawIndexedPrimitives:(MTLPrimitiveType)primitiveType indexCount:(NSUInteger)indexCount indexType:(MTLIndexType)indexType indexBuffer:(MTLGPUAddress)indexBuffer indexBufferLength:(NSUInteger)indexBufferLength instanceCount:(NSUInteger)instanceCount baseVertex:(NSInteger)baseVertex baseInstance:(NSUInteger)baseInstance;
/// Draws what vertices make.
- (void)drawPrimitives:(MTLPrimitiveType)primitiveType indirectBuffer:(MTLGPUAddress)indirectBuffer;
/// Draws what vertices make, which are chosen by numbers.
- (void)drawIndexedPrimitives:(MTLPrimitiveType)primitiveType indexType:(MTLIndexType)indexType indexBuffer:(MTLGPUAddress)indexBuffer indexBufferLength:(NSUInteger)indexBufferLength indirectBuffer:(MTLGPUAddress)indirectBuffer;
/// Does commands of a buffer.
- (void)executeCommandsInBuffer:(nonnull id<MTLIndirectCommandBuffer>)indirectCommandBuffer withRange:(NSRange)executionRange;
/// Does commands of a buffer.
- (void)executeCommandsInBuffer:(nonnull id<MTLIndirectCommandBuffer>)indirectCommandBuffer indirectBuffer:(MTLGPUAddress)indirectRangeBuffer;
/// Sets a threadgroup memory length of the object function.
- (void)setObjectThreadgroupMemoryLength:(NSUInteger)length atIndex:(NSUInteger)index;
/// Draws what mesh functions make.
- (void)drawMeshThreadgroups:(MTLSize)threadgroupsPerGrid threadsPerObjectThreadgroup:(MTLSize)threadsPerObjectThreadgroup threadsPerMeshThreadgroup:(MTLSize)threadsPerMeshThreadgroup;
/// Draws what mesh functions make.
- (void)drawMeshThreads:(MTLSize)threadsPerGrid threadsPerObjectThreadgroup:(MTLSize)threadsPerObjectThreadgroup threadsPerMeshThreadgroup:(MTLSize)threadsPerMeshThreadgroup;
/// Draws what mesh functions make.
- (void)drawMeshThreadgroupsWithIndirectBuffer:(MTLGPUAddress)indirectBuffer threadsPerObjectThreadgroup:(MTLSize)threadsPerObjectThreadgroup threadsPerMeshThreadgroup:(MTLSize)threadsPerMeshThreadgroup;
/// Runs the function in many threads.
- (void)dispatchThreadsPerTile:(MTLSize)threadsPerTile;
/// Sets the threadgroup memory length.
- (void)setThreadgroupMemoryLength:(NSUInteger)length offset:(NSUInteger)offset atIndex:(NSUInteger)index;
/// Sets the arguments of some stages.
- (void)setArgumentTable:(nullable id<MTL4ArgumentTable>)argumentTable atStages:(MTLRenderStages)stages;
/// Sets the front facing winding.
- (void)setFrontFacingWinding:(MTLWinding)frontFacingWinding;
/// Writes the time down.
- (void)writeTimestampWithGranularity:(MTL4TimestampGranularity)granularity afterStage:(MTLRenderStages)stage intoHeap:(nonnull id<MTL4CounterHeap>)counterHeap atIndex:(NSUInteger)index;
@end

#ifdef __cplusplus
}
#endif

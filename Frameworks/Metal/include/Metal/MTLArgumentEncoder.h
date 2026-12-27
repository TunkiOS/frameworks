#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>

@protocol MTLDevice;
@protocol MTLBuffer;
@protocol MTLTexture;
@protocol MTLSamplerState;
@protocol MTLRenderPipelineState;
@protocol MTLComputePipelineState;
@protocol MTLIndirectCommandBuffer;
@protocol MTLVisibleFunctionTable;
@protocol MTLAccelerationStructure;
@protocol MTLIntersectionFunctionTable;
@protocol MTLDepthStencilState;

#ifdef __cplusplus
extern "C" {
#endif

/// Stands for the distance that the pipeline says.
API_AVAILABLE(macos(14.0), ios(17.0)) static const NSUInteger MTLAttributeStrideStatic = NSUIntegerMax;

/// Writes arguments into a buffer.
API_AVAILABLE(ios(11.0), macos(10.13))
@protocol MTLArgumentEncoder <NSObject>
/// The device it belongs to.
@property (readonly) id<MTLDevice> _Nonnull device;
/// A name for looking at later.
@property (copy, atomic, nullable) NSString *label;
/// The encoded length.
@property (readonly) NSUInteger encodedLength;
/// The alignment.
@property (readonly) NSUInteger alignment;
/// Sets where the arguments are written.
- (void)setArgumentBuffer:(nullable id<MTLBuffer>)argumentBuffer offset:(NSUInteger)offset;
/// Sets where the arguments are written, in an array of them.
- (void)setArgumentBuffer:(nullable id<MTLBuffer>)argumentBuffer startOffset:(NSUInteger)startOffset arrayElement:(NSUInteger)arrayElement;
/// Sets a buffer of the function.
- (void)setBuffer:(nullable id<MTLBuffer>)buffer offset:(NSUInteger)offset atIndex:(NSUInteger)index;
/// Sets several buffers of the function.
- (void)setBuffers:(const id<MTLBuffer> _Nullable [_Nonnull])buffers offsets:(const NSUInteger * _Nonnull)offsets withRange:(NSRange)range;
/// Sets the texture at an index.
- (void)setTexture:(nullable id<MTLTexture>)texture atIndex:(NSUInteger)index;
/// Sets several textures of the function.
- (void)setTextures:(const id<MTLTexture> _Nullable [_Nonnull])textures withRange:(NSRange)range;
/// Sets the sampler state at an index.
- (void)setSamplerState:(nullable id<MTLSamplerState>)sampler atIndex:(NSUInteger)index;
/// Sets several sampler states of the function.
- (void)setSamplerStates:(const id<MTLSamplerState> _Nullable [_Nonnull])samplers withRange:(NSRange)range;
/// Where a constant is written.
- (nonnull void *)constantDataAtIndex:(NSUInteger)index;
/// Sets the render pipeline state at an index.
- (void)setRenderPipelineState:(nullable id<MTLRenderPipelineState>)pipeline atIndex:(NSUInteger)index API_AVAILABLE(macos(10.14), macCatalyst(13.0), ios(13.0));
/// Sets several render pipeline states of the function.
- (void)setRenderPipelineStates:(const id<MTLRenderPipelineState> _Nullable [_Nonnull])pipelines withRange:(NSRange)range API_AVAILABLE(macos(10.14), macCatalyst(13.0), ios(13.0));
/// Sets the compute pipeline state at an index.
- (void)setComputePipelineState:(nullable id<MTLComputePipelineState>)pipeline atIndex:(NSUInteger)index API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0));
/// Sets several compute pipeline states of the function.
- (void)setComputePipelineStates:(const id<MTLComputePipelineState> _Nullable [_Nonnull])pipelines withRange:(NSRange)range API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0));
/// Sets the indirect command buffer at an index.
- (void)setIndirectCommandBuffer:(nullable id<MTLIndirectCommandBuffer>)indirectCommandBuffer atIndex:(NSUInteger)index API_AVAILABLE(macos(10.14), ios(12.0));
/// Sets several indirect command buffers of the function.
- (void)setIndirectCommandBuffers:(const id<MTLIndirectCommandBuffer> _Nullable [_Nonnull])buffers withRange:(NSRange)range API_AVAILABLE(macos(10.14), ios(12.0));
/// Sets the acceleration structure at an index.
- (void)setAccelerationStructure:(nullable id<MTLAccelerationStructure>)accelerationStructure atIndex:(NSUInteger)index API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0));
/// Makes an argument encoder.
- (nullable id<MTLArgumentEncoder>)newArgumentEncoderForBufferAtIndex:(NSUInteger)index API_AVAILABLE(macos(10.13), ios(11.0));
/// Sets the visible function table at an index.
- (void)setVisibleFunctionTable:(nullable id<MTLVisibleFunctionTable>)visibleFunctionTable atIndex:(NSUInteger)index API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0));
/// Sets several visible function tables of the function.
- (void)setVisibleFunctionTables:(const id<MTLVisibleFunctionTable> _Nullable [_Nonnull])visibleFunctionTables withRange:(NSRange)range API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0));
/// Sets the intersection function table at an index.
- (void)setIntersectionFunctionTable:(nullable id<MTLIntersectionFunctionTable>)intersectionFunctionTable atIndex:(NSUInteger)index API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0));
/// Sets several intersection function tables of the function.
- (void)setIntersectionFunctionTables:(const id<MTLIntersectionFunctionTable> _Nullable [_Nonnull])intersectionFunctionTables withRange:(NSRange)range API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0));
/// Sets the depth stencil state at an index.
- (void)setDepthStencilState:(nullable id<MTLDepthStencilState>)depthStencilState atIndex:(NSUInteger)index API_AVAILABLE(macos(26.0), ios(26.0));
/// Sets several depth stencil states of the function.
- (void)setDepthStencilStates:(const id<MTLDepthStencilState> _Nullable [_Nonnull])depthStencilStates withRange:(NSRange)range API_AVAILABLE(macos(26.0), ios(26.0));
@end

#ifdef __cplusplus
}
#endif

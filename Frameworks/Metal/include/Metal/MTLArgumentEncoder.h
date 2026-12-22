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

API_AVAILABLE(macos(14.0), ios(17.0)) static const NSUInteger MTLAttributeStrideStatic = (9223372036854775807L * 2UL + 1UL);

API_AVAILABLE(ios(11.0), macos(10.13))
@protocol MTLArgumentEncoder <NSObject>
@property (readonly) id<MTLDevice> _Nonnull device;
@property (copy, atomic, nullable) NSString *label;
@property (readonly) NSUInteger encodedLength;
@property (readonly) NSUInteger alignment;
- (void)setArgumentBuffer:(nullable id<MTLBuffer>)argumentBuffer offset:(NSUInteger)offset;
- (void)setArgumentBuffer:(nullable id<MTLBuffer>)argumentBuffer startOffset:(NSUInteger)startOffset arrayElement:(NSUInteger)arrayElement;
- (void)setBuffer:(nullable id<MTLBuffer>)buffer offset:(NSUInteger)offset atIndex:(NSUInteger)index;
- (void)setBuffers:(id<MTLBuffer> _Nullable const __unsafe_unretained * _Nonnull)buffers offsets:(const NSUInteger * _Nonnull)offsets withRange:(NSRange)range;
- (void)setTexture:(nullable id<MTLTexture>)texture atIndex:(NSUInteger)index;
- (void)setTextures:(id<MTLTexture> _Nullable const __unsafe_unretained * _Nonnull)textures withRange:(NSRange)range;
- (void)setSamplerState:(nullable id<MTLSamplerState>)sampler atIndex:(NSUInteger)index;
- (void)setSamplerStates:(id<MTLSamplerState> _Nullable const __unsafe_unretained * _Nonnull)samplers withRange:(NSRange)range;
- (nonnull void *)constantDataAtIndex:(NSUInteger)index;
- (void)setRenderPipelineState:(nullable id<MTLRenderPipelineState>)pipeline atIndex:(NSUInteger)index API_AVAILABLE(macos(10.14), macCatalyst(13.0), ios(13.0));
- (void)setRenderPipelineStates:(id<MTLRenderPipelineState> _Nullable const __unsafe_unretained * _Nonnull)pipelines withRange:(NSRange)range API_AVAILABLE(macos(10.14), macCatalyst(13.0), ios(13.0));
- (void)setComputePipelineState:(nullable id<MTLComputePipelineState>)pipeline atIndex:(NSUInteger)index API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0));
- (void)setComputePipelineStates:(id<MTLComputePipelineState> _Nullable const __unsafe_unretained * _Nonnull)pipelines withRange:(NSRange)range API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(13.0));
- (void)setIndirectCommandBuffer:(nullable id<MTLIndirectCommandBuffer>)indirectCommandBuffer atIndex:(NSUInteger)index API_AVAILABLE(macos(10.14), ios(12.0));
- (void)setIndirectCommandBuffers:(id<MTLIndirectCommandBuffer> _Nullable const __unsafe_unretained * _Nonnull)buffers withRange:(NSRange)range API_AVAILABLE(macos(10.14), ios(12.0));
- (void)setAccelerationStructure:(nullable id<MTLAccelerationStructure>)accelerationStructure atIndex:(NSUInteger)index API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0));
- (nullable id<MTLArgumentEncoder>)newArgumentEncoderForBufferAtIndex:(NSUInteger)index API_AVAILABLE(macos(10.13), ios(11.0));
- (void)setVisibleFunctionTable:(nullable id<MTLVisibleFunctionTable>)visibleFunctionTable atIndex:(NSUInteger)index API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0));
- (void)setVisibleFunctionTables:(id<MTLVisibleFunctionTable> _Nullable const __unsafe_unretained * _Nonnull)visibleFunctionTables withRange:(NSRange)range API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0));
- (void)setIntersectionFunctionTable:(nullable id<MTLIntersectionFunctionTable>)intersectionFunctionTable atIndex:(NSUInteger)index API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0));
- (void)setIntersectionFunctionTables:(id<MTLIntersectionFunctionTable> _Nullable const __unsafe_unretained * _Nonnull)intersectionFunctionTables withRange:(NSRange)range API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0));
- (void)setDepthStencilState:(nullable id<MTLDepthStencilState>)depthStencilState atIndex:(NSUInteger)index API_AVAILABLE(macos(26.0), ios(26.0));
- (void)setDepthStencilStates:(id<MTLDepthStencilState> _Nullable const __unsafe_unretained * _Nonnull)depthStencilStates withRange:(NSRange)range API_AVAILABLE(macos(26.0), ios(26.0));
@end

#ifdef __cplusplus
}
#endif

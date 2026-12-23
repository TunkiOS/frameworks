// The encoders of command buffers. Each keeps what it is given until the work is done.
#import "Objects.h"

@implementation MetalEncoder
- (instancetype)initWithCommandBuffer:(MetalCommandBuffer *)commandBuffer handle:(TKPMetal_handle)handle release:(void (*)(TKPMetal_handle))release end:(bool (*)(TKPMetal_handle, TKPMetal_error))end {
    if (!(self = [super initWithDevice:commandBuffer.device handle:handle release:release])) return nil;
    _commandBuffer = commandBuffer;
    _end = end;
    return self;
}
- (void)endEncoding {
    TKPMetal_handle handle = _handle;
    if (!handle) return;
    // Ending takes the handle, even when it fails.
    _handle = NULL;
    char *message = NULL;
    if (!_end || !_end(handle, &message)) MetalReport(self, _cmd, _operations, message, _end != NULL);
    else if (message) _operations->string_free(message);
}
- (void)insertDebugSignpost:(NSString *)string {}
- (void)pushDebugGroup:(NSString *)string {}
- (void)popDebugGroup {}
- (void)barrierAfterQueueStages:(MTLStages)afterQueueStages beforeStages:(MTLStages)beforeStages {}
@end

/// Encodes something, unless the encoder has ended.
#define ENCODE(operation, ...) do { \
    if (_handle) METAL_CALL(operation, _handle, ##__VA_ARGS__); \
    else MetalLog(self, _cmd, @"called after endEncoding"); \
} while (0)

/// Calls a method for each of the objects of a C array, whose places are a range.
#define EACH(range, call) for (NSUInteger item = 0, place = (range).location; item < (range).length; item++, place++) call

static TKPMetal_handle BufferOf(MetalEncoder *encoder, id buffer) {
    [encoder->_commandBuffer keep:buffer];
    return MetalHandle(buffer, MetalBuffer.class);
}
static TKPMetal_handle TextureOf(MetalEncoder *encoder, id texture) {
    [encoder->_commandBuffer keep:texture];
    return MetalHandle(texture, MetalTexture.class);
}
static TKPMetal_handle SamplerOf(MetalEncoder *encoder, id sampler) {
    [encoder->_commandBuffer keep:sampler];
    return MetalHandle(sampler, MetalSampler.class);
}
static TKPMetalSize Extent(MTLSize size) { return (TKPMetalSize){size.width, size.height, size.depth}; }
static TKPMetalOrigin Origin(MTLOrigin origin) { return (TKPMetalOrigin){origin.x, origin.y, origin.z}; }

#pragma mark Compute

@implementation MetalComputeEncoder
- (void)setComputePipelineState:(id<MTLComputePipelineState>)state {
    [_commandBuffer keep:state];
    ENCODE(compute_encoder_set_compute_pipeline_state, MetalHandle(state, MetalComputePipeline.class));
}
- (void)setBytes:(const void *)bytes length:(NSUInteger)length atIndex:(NSUInteger)index { ENCODE(compute_encoder_set_bytes, bytes, length, (uint32_t)index); }
- (void)setBuffer:(id<MTLBuffer>)buffer offset:(NSUInteger)offset atIndex:(NSUInteger)index { ENCODE(compute_encoder_set_buffer, BufferOf(self, buffer), offset, (uint32_t)index); }
- (void)setBufferOffset:(NSUInteger)offset atIndex:(NSUInteger)index { ENCODE(compute_encoder_set_buffer_offset, offset, (uint32_t)index); }
- (void)setBuffers:(id<MTLBuffer> const __unsafe_unretained *)buffers offsets:(const NSUInteger *)offsets withRange:(NSRange)range {
    EACH(range, [self setBuffer:buffers[item] offset:offsets[item] atIndex:place]);
}
// Strides are the pipeline's.
- (void)setBytes:(const void *)bytes length:(NSUInteger)length attributeStride:(NSUInteger)stride atIndex:(NSUInteger)index { [self setBytes:bytes length:length atIndex:index]; }
- (void)setBuffer:(id<MTLBuffer>)buffer offset:(NSUInteger)offset attributeStride:(NSUInteger)stride atIndex:(NSUInteger)index { [self setBuffer:buffer offset:offset atIndex:index]; }
- (void)setBufferOffset:(NSUInteger)offset attributeStride:(NSUInteger)stride atIndex:(NSUInteger)index { [self setBufferOffset:offset atIndex:index]; }
- (void)setBuffers:(id<MTLBuffer> const __unsafe_unretained *)buffers offsets:(const NSUInteger *)offsets attributeStrides:(const NSUInteger *)strides withRange:(NSRange)range {
    [self setBuffers:buffers offsets:offsets withRange:range];
}
- (void)setTexture:(id<MTLTexture>)texture atIndex:(NSUInteger)index { ENCODE(compute_encoder_set_texture, TextureOf(self, texture), (uint32_t)index); }
- (void)setTextures:(id<MTLTexture> const __unsafe_unretained *)textures withRange:(NSRange)range { EACH(range, [self setTexture:textures[item] atIndex:place]); }
- (void)setSamplerState:(id<MTLSamplerState>)sampler atIndex:(NSUInteger)index { ENCODE(compute_encoder_set_sampler_state, SamplerOf(self, sampler), (uint32_t)index); }
- (void)setSamplerStates:(id<MTLSamplerState> const __unsafe_unretained *)samplers withRange:(NSRange)range { EACH(range, [self setSamplerState:samplers[item] atIndex:place]); }
// Samplers keep the levels they were made with.
- (void)setSamplerState:(id<MTLSamplerState>)sampler lodMinClamp:(float)lodMinClamp lodMaxClamp:(float)lodMaxClamp atIndex:(NSUInteger)index { [self setSamplerState:sampler atIndex:index]; }
- (void)setSamplerStates:(id<MTLSamplerState> const __unsafe_unretained *)samplers lodMinClamps:(const float *)lodMinClamps lodMaxClamps:(const float *)lodMaxClamps withRange:(NSRange)range {
    [self setSamplerStates:samplers withRange:range];
}
- (void)setThreadgroupMemoryLength:(NSUInteger)length atIndex:(NSUInteger)index { ENCODE(compute_encoder_set_threadgroup_memory_length, (uint32_t)length, (uint32_t)index); }

- (void)dispatchThreadgroups:(MTLSize)threadgroupsPerGrid threadsPerThreadgroup:(MTLSize)threadsPerThreadgroup {
    ENCODE(compute_encoder_dispatch_threadgroups, Extent(threadgroupsPerGrid), Extent(threadsPerThreadgroup));
}
- (void)dispatchThreads:(MTLSize)threadsPerGrid threadsPerThreadgroup:(MTLSize)threadsPerThreadgroup {
    ENCODE(compute_encoder_dispatch_threads, Extent(threadsPerGrid), Extent(threadsPerThreadgroup));
}
- (void)dispatchThreadgroupsWithIndirectBuffer:(id<MTLBuffer>)buffer indirectBufferOffset:(NSUInteger)offset threadsPerThreadgroup:(MTLSize)threadsPerThreadgroup {
    ENCODE(compute_encoder_dispatch_threadgroups_indirect, BufferOf(self, buffer), offset, Extent(threadsPerThreadgroup));
}

- (void)useResource:(id<MTLResource>)resource usage:(MTLResourceUsage)usage {
    // Only a library that has argument buffers needs to know.
    if (_operations->compute_encoder_use_resource) ENCODE(compute_encoder_use_resource, BufferOf(self, resource), TextureOf(self, resource), (uint32_t)usage);
}
- (void)useResources:(id<MTLResource> const __unsafe_unretained *)resources count:(NSUInteger)count usage:(MTLResourceUsage)usage {
    for (NSUInteger index = 0; index < count; index++) [self useResource:resources[index] usage:usage];
}
- (void)useHeap:(id<MTLHeap>)heap {
    if (![(id)heap isKindOfClass:MetalHeap.class]) return;
    for (id<MTLResource> resource in ((MetalHeap *)heap).resources) [self useResource:resource usage:MTLResourceUsageRead];
}
- (void)useHeaps:(id<MTLHeap> const __unsafe_unretained *)heaps count:(NSUInteger)count {
    for (NSUInteger index = 0; index < count; index++) [self useHeap:heaps[index]];
}
- (void)updateFence:(id<MTLFence>)fence {}
- (void)waitForFence:(id<MTLFence>)fence {}
- (void)memoryBarrierWithScope:(MTLBarrierScope)scope { ENCODE(compute_encoder_memory_barrier, scope); }
- (void)memoryBarrierWithResources:(id<MTLResource> const __unsafe_unretained *)resources count:(NSUInteger)count {
    MTLBarrierScope scope = 0;
    for (NSUInteger index = 0; index < count; index++) scope |= [(id)resources[index] isKindOfClass:MetalBuffer.class] ? MTLBarrierScopeBuffers : MTLBarrierScopeTextures;
    if (scope) [self memoryBarrierWithScope:scope];
}
@end

#pragma mark Render

/// The methods that bind something for the vertex or the fragment stage.
#define STAGE(Stage, stage) \
- (void)set##Stage##Bytes:(const void *)bytes length:(NSUInteger)length atIndex:(NSUInteger)index { ENCODE(render_encoder_set_##stage##_bytes, bytes, length, (uint32_t)index); } \
- (void)set##Stage##Buffer:(id<MTLBuffer>)buffer offset:(NSUInteger)offset atIndex:(NSUInteger)index { ENCODE(render_encoder_set_##stage##_buffer, BufferOf(self, buffer), offset, (uint32_t)index); } \
- (void)set##Stage##BufferOffset:(NSUInteger)offset atIndex:(NSUInteger)index { ENCODE(render_encoder_set_##stage##_buffer_offset, offset, (uint32_t)index); } \
- (void)set##Stage##Buffers:(id<MTLBuffer> const __unsafe_unretained *)buffers offsets:(const NSUInteger *)offsets withRange:(NSRange)range { \
    EACH(range, [self set##Stage##Buffer:buffers[item] offset:offsets[item] atIndex:place]); \
} \
- (void)set##Stage##Texture:(id<MTLTexture>)texture atIndex:(NSUInteger)index { ENCODE(render_encoder_set_##stage##_texture, TextureOf(self, texture), (uint32_t)index); } \
- (void)set##Stage##Textures:(id<MTLTexture> const __unsafe_unretained *)textures withRange:(NSRange)range { EACH(range, [self set##Stage##Texture:textures[item] atIndex:place]); } \
- (void)set##Stage##SamplerState:(id<MTLSamplerState>)sampler atIndex:(NSUInteger)index { ENCODE(render_encoder_set_##stage##_sampler_state, SamplerOf(self, sampler), (uint32_t)index); } \
- (void)set##Stage##SamplerStates:(id<MTLSamplerState> const __unsafe_unretained *)samplers withRange:(NSRange)range { EACH(range, [self set##Stage##SamplerState:samplers[item] atIndex:place]); } \
- (void)set##Stage##SamplerState:(id<MTLSamplerState>)sampler lodMinClamp:(float)lodMinClamp lodMaxClamp:(float)lodMaxClamp atIndex:(NSUInteger)index { \
    [self set##Stage##SamplerState:sampler atIndex:index]; \
} \
- (void)set##Stage##SamplerStates:(id<MTLSamplerState> const __unsafe_unretained *)samplers lodMinClamps:(const float *)lodMinClamps lodMaxClamps:(const float *)lodMaxClamps withRange:(NSRange)range { \
    [self set##Stage##SamplerStates:samplers withRange:range]; \
}

@implementation MetalRenderEncoder
- (void)setRenderPipelineState:(id<MTLRenderPipelineState>)state {
    [_commandBuffer keep:state];
    ENCODE(render_encoder_set_render_pipeline_state, MetalHandle(state, MetalRenderPipeline.class));
}

STAGE(Vertex, vertex)
STAGE(Fragment, fragment)
// Strides are the pipeline's.
- (void)setVertexBytes:(const void *)bytes length:(NSUInteger)length attributeStride:(NSUInteger)stride atIndex:(NSUInteger)index { [self setVertexBytes:bytes length:length atIndex:index]; }
- (void)setVertexBuffer:(id<MTLBuffer>)buffer offset:(NSUInteger)offset attributeStride:(NSUInteger)stride atIndex:(NSUInteger)index { [self setVertexBuffer:buffer offset:offset atIndex:index]; }
- (void)setVertexBufferOffset:(NSUInteger)offset attributeStride:(NSUInteger)stride atIndex:(NSUInteger)index { [self setVertexBufferOffset:offset atIndex:index]; }
- (void)setVertexBuffers:(id<MTLBuffer> const __unsafe_unretained *)buffers offsets:(const NSUInteger *)offsets attributeStrides:(const NSUInteger *)strides withRange:(NSRange)range {
    [self setVertexBuffers:buffers offsets:offsets withRange:range];
}

#pragma mark State

- (void)setViewport:(MTLViewport)viewport {
    ENCODE(render_encoder_set_viewport, ((TKPMetalViewport){viewport.originX, viewport.originY, viewport.width, viewport.height, viewport.znear, viewport.zfar}));
}
- (void)setScissorRect:(MTLScissorRect)rect { ENCODE(render_encoder_set_scissor_rect, rect.x, rect.y, rect.width, rect.height); }
// The platform library has one viewport. Only functions that choose another would use more.
- (void)setViewports:(const MTLViewport *)viewports count:(NSUInteger)count {
    if (count > 1) MetalLog(self, _cmd, @"only the first is used");
    if (count) [self setViewport:viewports[0]];
}
- (void)setScissorRects:(const MTLScissorRect *)rects count:(NSUInteger)count {
    if (count > 1) MetalLog(self, _cmd, @"only the first is used");
    if (count) [self setScissorRect:rects[0]];
}
- (void)setCullMode:(MTLCullMode)cullMode { ENCODE(render_encoder_set_cull_mode, (uint32_t)cullMode); }
- (void)setFrontFacingWinding:(MTLWinding)winding { ENCODE(render_encoder_set_front_facing_winding, (uint32_t)winding); }
- (void)setTriangleFillMode:(MTLTriangleFillMode)fillMode { ENCODE(render_encoder_set_triangle_fill_mode, (uint32_t)fillMode); }
- (void)setDepthClipMode:(MTLDepthClipMode)depthClipMode {
    if (depthClipMode != MTLDepthClipModeClip) MetalLog(self, _cmd, @"depth is always clipped");
}
- (void)setDepthBias:(float)depthBias slopeScale:(float)slopeScale clamp:(float)clamp { ENCODE(render_encoder_set_depth_bias, depthBias, slopeScale, clamp); }
- (void)setDepthStencilState:(id<MTLDepthStencilState>)state {
    [_commandBuffer keep:state];
    ENCODE(render_encoder_set_depth_stencil_state, MetalHandle(state, MetalDepthStencil.class));
}
- (void)setStencilReferenceValue:(uint32_t)value { [self setStencilFrontReferenceValue:value backReferenceValue:value]; }
- (void)setStencilFrontReferenceValue:(uint32_t)front backReferenceValue:(uint32_t)back { ENCODE(render_encoder_set_stencil_reference_values, front, back); }
- (void)setBlendColorRed:(float)red green:(float)green blue:(float)blue alpha:(float)alpha { ENCODE(render_encoder_set_blend_color, red, green, blue, alpha); }
- (void)setVisibilityResultMode:(MTLVisibilityResultMode)mode offset:(NSUInteger)offset { ENCODE(render_encoder_set_visibility_result_mode, mode, offset); }
- (void)setVertexAmplificationCount:(NSUInteger)count viewMappings:(const MTLVertexAmplificationViewMapping *)viewMappings {
    if (count > 1) MetalLog(self, _cmd, @"vertices are drawn once");
}
// An attachment whose store action was unknown is stored, which is right for what is used later and harmless for the rest.
- (void)setColorStoreAction:(MTLStoreAction)storeAction atIndex:(NSUInteger)index {}
- (void)setDepthStoreAction:(MTLStoreAction)storeAction {}
- (void)setStencilStoreAction:(MTLStoreAction)storeAction {}
- (void)setColorStoreActionOptions:(MTLStoreActionOptions)options atIndex:(NSUInteger)index {}
- (void)setDepthStoreActionOptions:(MTLStoreActionOptions)options {}
- (void)setStencilStoreActionOptions:(MTLStoreActionOptions)options {}

#pragma mark Drawing

- (void)drawPrimitives:(MTLPrimitiveType)type vertexStart:(NSUInteger)start vertexCount:(NSUInteger)count {
    [self drawPrimitives:type vertexStart:start vertexCount:count instanceCount:1 baseInstance:0];
}
- (void)drawPrimitives:(MTLPrimitiveType)type vertexStart:(NSUInteger)start vertexCount:(NSUInteger)count instanceCount:(NSUInteger)instanceCount {
    [self drawPrimitives:type vertexStart:start vertexCount:count instanceCount:instanceCount baseInstance:0];
}
- (void)drawPrimitives:(MTLPrimitiveType)type vertexStart:(NSUInteger)start vertexCount:(NSUInteger)count instanceCount:(NSUInteger)instanceCount baseInstance:(NSUInteger)baseInstance {
    ENCODE(render_encoder_draw_primitives, type, (uint32_t)start, (uint32_t)count, (uint32_t)instanceCount, (uint32_t)baseInstance);
}
- (void)drawIndexedPrimitives:(MTLPrimitiveType)type indexCount:(NSUInteger)count indexType:(MTLIndexType)indexType indexBuffer:(id<MTLBuffer>)buffer indexBufferOffset:(NSUInteger)offset {
    [self drawIndexedPrimitives:type indexCount:count indexType:indexType indexBuffer:buffer indexBufferOffset:offset instanceCount:1 baseVertex:0 baseInstance:0];
}
- (void)drawIndexedPrimitives:(MTLPrimitiveType)type indexCount:(NSUInteger)count indexType:(MTLIndexType)indexType indexBuffer:(id<MTLBuffer>)buffer indexBufferOffset:(NSUInteger)offset instanceCount:(NSUInteger)instanceCount {
    [self drawIndexedPrimitives:type indexCount:count indexType:indexType indexBuffer:buffer indexBufferOffset:offset instanceCount:instanceCount baseVertex:0 baseInstance:0];
}
- (void)drawIndexedPrimitives:(MTLPrimitiveType)type indexCount:(NSUInteger)count indexType:(MTLIndexType)indexType indexBuffer:(id<MTLBuffer>)buffer indexBufferOffset:(NSUInteger)offset instanceCount:(NSUInteger)instanceCount baseVertex:(NSInteger)baseVertex baseInstance:(NSUInteger)baseInstance {
    ENCODE(render_encoder_draw_indexed_primitives, type, (uint32_t)count, (uint32_t)indexType, BufferOf(self, buffer), offset, (uint32_t)instanceCount, (int32_t)baseVertex, (uint32_t)baseInstance);
}
- (void)drawPrimitives:(MTLPrimitiveType)type indirectBuffer:(id<MTLBuffer>)buffer indirectBufferOffset:(NSUInteger)offset {
    ENCODE(render_encoder_draw_primitives_indirect, type, BufferOf(self, buffer), offset);
}
- (void)drawIndexedPrimitives:(MTLPrimitiveType)type indexType:(MTLIndexType)indexType indexBuffer:(id<MTLBuffer>)indexBuffer indexBufferOffset:(NSUInteger)indexOffset indirectBuffer:(id<MTLBuffer>)indirectBuffer indirectBufferOffset:(NSUInteger)indirectOffset {
    ENCODE(render_encoder_draw_indexed_primitives_indirect, type, (uint32_t)indexType, BufferOf(self, indexBuffer), indexOffset, BufferOf(self, indirectBuffer), indirectOffset);
}

#pragma mark Resources

enum { AllStages = MTLRenderStageVertex | MTLRenderStageFragment };

- (void)useResource:(id<MTLResource>)resource usage:(MTLResourceUsage)usage { [self useResource:resource usage:usage stages:AllStages]; }
- (void)useResources:(id<MTLResource> const __unsafe_unretained *)resources count:(NSUInteger)count usage:(MTLResourceUsage)usage {
    [self useResources:resources count:count usage:usage stages:AllStages];
}
- (void)useResource:(id<MTLResource>)resource usage:(MTLResourceUsage)usage stages:(MTLRenderStages)stages {
    // Only a library that has argument buffers needs to know.
    if (_operations->render_encoder_use_resource) ENCODE(render_encoder_use_resource, BufferOf(self, resource), TextureOf(self, resource), (uint32_t)usage, (uint32_t)stages);
}
- (void)useResources:(id<MTLResource> const __unsafe_unretained *)resources count:(NSUInteger)count usage:(MTLResourceUsage)usage stages:(MTLRenderStages)stages {
    for (NSUInteger index = 0; index < count; index++) [self useResource:resources[index] usage:usage stages:stages];
}
- (void)useHeap:(id<MTLHeap>)heap { [self useHeap:heap stages:AllStages]; }
- (void)useHeaps:(id<MTLHeap> const __unsafe_unretained *)heaps count:(NSUInteger)count { [self useHeaps:heaps count:count stages:AllStages]; }
- (void)useHeap:(id<MTLHeap>)heap stages:(MTLRenderStages)stages {
    if (![(id)heap isKindOfClass:MetalHeap.class]) return;
    for (id<MTLResource> resource in ((MetalHeap *)heap).resources) [self useResource:resource usage:MTLResourceUsageRead stages:stages];
}
- (void)useHeaps:(id<MTLHeap> const __unsafe_unretained *)heaps count:(NSUInteger)count stages:(MTLRenderStages)stages {
    for (NSUInteger index = 0; index < count; index++) [self useHeap:heaps[index] stages:stages];
}
// The platform library keeps the draws of a pass in order.
- (void)updateFence:(id<MTLFence>)fence afterStages:(MTLRenderStages)stages {}
- (void)waitForFence:(id<MTLFence>)fence beforeStages:(MTLRenderStages)stages {}
- (void)textureBarrier {}
- (void)memoryBarrierWithScope:(MTLBarrierScope)scope afterStages:(MTLRenderStages)after beforeStages:(MTLRenderStages)before {}
- (void)memoryBarrierWithResources:(id<MTLResource> const __unsafe_unretained *)resources count:(NSUInteger)count afterStages:(MTLRenderStages)after beforeStages:(MTLRenderStages)before {}
- (NSUInteger)tileWidth { return 0; }
- (NSUInteger)tileHeight { return 0; }
@end

#pragma mark Blit

@implementation MetalBlitEncoder
- (void)copyFromBuffer:(id<MTLBuffer>)source sourceOffset:(NSUInteger)sourceOffset toBuffer:(id<MTLBuffer>)destination destinationOffset:(NSUInteger)destinationOffset size:(NSUInteger)size {
    ENCODE(blit_encoder_copy_buffer_to_buffer, BufferOf(self, source), sourceOffset, BufferOf(self, destination), destinationOffset, size);
}
- (void)copyFromBuffer:(id<MTLBuffer>)source sourceOffset:(NSUInteger)sourceOffset sourceBytesPerRow:(NSUInteger)bytesPerRow sourceBytesPerImage:(NSUInteger)bytesPerImage sourceSize:(MTLSize)size toTexture:(id<MTLTexture>)destination destinationSlice:(NSUInteger)slice destinationLevel:(NSUInteger)level destinationOrigin:(MTLOrigin)origin {
    [self copyFromBuffer:source sourceOffset:sourceOffset sourceBytesPerRow:bytesPerRow sourceBytesPerImage:bytesPerImage sourceSize:size toTexture:destination destinationSlice:slice destinationLevel:level destinationOrigin:origin options:MTLBlitOptionNone];
}
- (void)copyFromBuffer:(id<MTLBuffer>)source sourceOffset:(NSUInteger)sourceOffset sourceBytesPerRow:(NSUInteger)bytesPerRow sourceBytesPerImage:(NSUInteger)bytesPerImage sourceSize:(MTLSize)size toTexture:(id<MTLTexture>)destination destinationSlice:(NSUInteger)slice destinationLevel:(NSUInteger)level destinationOrigin:(MTLOrigin)origin options:(MTLBlitOption)options {
    ENCODE(blit_encoder_copy_buffer_to_texture, BufferOf(self, source), sourceOffset, bytesPerRow, bytesPerImage, Extent(size), TextureOf(self, destination), slice, level, Origin(origin), options);
}
- (void)copyFromTexture:(id<MTLTexture>)source sourceSlice:(NSUInteger)slice sourceLevel:(NSUInteger)level sourceOrigin:(MTLOrigin)origin sourceSize:(MTLSize)size toBuffer:(id<MTLBuffer>)destination destinationOffset:(NSUInteger)offset destinationBytesPerRow:(NSUInteger)bytesPerRow destinationBytesPerImage:(NSUInteger)bytesPerImage {
    [self copyFromTexture:source sourceSlice:slice sourceLevel:level sourceOrigin:origin sourceSize:size toBuffer:destination destinationOffset:offset destinationBytesPerRow:bytesPerRow destinationBytesPerImage:bytesPerImage options:MTLBlitOptionNone];
}
- (void)copyFromTexture:(id<MTLTexture>)source sourceSlice:(NSUInteger)slice sourceLevel:(NSUInteger)level sourceOrigin:(MTLOrigin)origin sourceSize:(MTLSize)size toBuffer:(id<MTLBuffer>)destination destinationOffset:(NSUInteger)offset destinationBytesPerRow:(NSUInteger)bytesPerRow destinationBytesPerImage:(NSUInteger)bytesPerImage options:(MTLBlitOption)options {
    ENCODE(blit_encoder_copy_texture_to_buffer, TextureOf(self, source), slice, level, Origin(origin), Extent(size), BufferOf(self, destination), offset, bytesPerRow, bytesPerImage, options);
}
- (void)copyFromTexture:(id<MTLTexture>)source sourceSlice:(NSUInteger)sourceSlice sourceLevel:(NSUInteger)sourceLevel sourceOrigin:(MTLOrigin)sourceOrigin sourceSize:(MTLSize)size toTexture:(id<MTLTexture>)destination destinationSlice:(NSUInteger)destinationSlice destinationLevel:(NSUInteger)destinationLevel destinationOrigin:(MTLOrigin)destinationOrigin {
    ENCODE(blit_encoder_copy_texture_to_texture, TextureOf(self, source), sourceSlice, sourceLevel, Origin(sourceOrigin), Extent(size), TextureOf(self, destination), destinationSlice, destinationLevel, Origin(destinationOrigin));
    [self _storeWhenDone:destination];
}
- (void)copyFromTexture:(id<MTLTexture>)source sourceSlice:(NSUInteger)sourceSlice sourceLevel:(NSUInteger)sourceLevel toTexture:(id<MTLTexture>)destination destinationSlice:(NSUInteger)destinationSlice destinationLevel:(NSUInteger)destinationLevel sliceCount:(NSUInteger)sliceCount levelCount:(NSUInteger)levelCount {
    MTLOrigin origin = MTLOriginMake(0, 0, 0);
    for (NSUInteger level = 0; level < levelCount; level++) {
        NSUInteger shift = sourceLevel + level;
        MTLSize size = MTLSizeMake(MAX(source.width >> shift, 1), MAX(source.height >> shift, 1), MAX(source.depth >> shift, 1));
        for (NSUInteger slice = 0; slice < sliceCount; slice++) {
            [self copyFromTexture:source sourceSlice:sourceSlice + slice sourceLevel:sourceLevel + level sourceOrigin:origin sourceSize:size toTexture:destination destinationSlice:destinationSlice + slice destinationLevel:destinationLevel + level destinationOrigin:origin];
        }
    }
}
- (void)copyFromTexture:(id<MTLTexture>)source toTexture:(id<MTLTexture>)destination {
    BOOL isCube = source.textureType == MTLTextureTypeCube || source.textureType == MTLTextureTypeCubeArray;
    [self copyFromTexture:source sourceSlice:0 sourceLevel:0 toTexture:destination destinationSlice:0 destinationLevel:0 sliceCount:source.arrayLength * (isCube ? 6 : 1) levelCount:source.mipmapLevelCount];
}
/// What is copied into a texture that shows a surface goes to the surface.
- (void)_storeWhenDone:(id)texture {
    if (![texture isKindOfClass:MetalTexture.class] || !((MetalTexture *)texture).iosurface) return;
    [_commandBuffer whenDone:^(BOOL succeeded) { [texture storeToSurface]; }];
}
- (void)generateMipmapsForTexture:(id<MTLTexture>)texture { ENCODE(blit_encoder_generate_mipmaps, TextureOf(self, texture)); }
- (void)fillBuffer:(id<MTLBuffer>)buffer range:(NSRange)range value:(uint8_t)value { ENCODE(blit_encoder_fill_buffer, BufferOf(self, buffer), range.location, range.length, value); }
#if TARGET_OS_OSX || TARGET_OS_MACCATALYST
- (void)synchronizeResource:(id<MTLResource>)resource { ENCODE(blit_encoder_synchronize_resource, BufferOf(self, resource), TextureOf(self, resource)); }
- (void)synchronizeTexture:(id<MTLTexture>)texture slice:(NSUInteger)slice level:(NSUInteger)level { [self synchronizeResource:texture]; }
#endif
- (void)updateFence:(id<MTLFence>)fence {}
- (void)waitForFence:(id<MTLFence>)fence {}
- (void)optimizeContentsForGPUAccess:(id<MTLTexture>)texture {}
- (void)optimizeContentsForGPUAccess:(id<MTLTexture>)texture slice:(NSUInteger)slice level:(NSUInteger)level {}
- (void)optimizeContentsForCPUAccess:(id<MTLTexture>)texture {}
- (void)optimizeContentsForCPUAccess:(id<MTLTexture>)texture slice:(NSUInteger)slice level:(NSUInteger)level {}
@end

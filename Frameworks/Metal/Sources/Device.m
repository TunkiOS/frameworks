// A device: what it can do, and everything that it makes.
#import "Objects.h"
#include <mach/mach_time.h>
#include <stdatomic.h>

@implementation MetalDevice {
    TKPMetal_device_properties _properties;
    _Atomic NSInteger _allocated;
    MTLArchitecture *_architecture;
}
@synthesize shouldMaximizeConcurrentCompilation;

- (instancetype)initWithDevice:(MetalDevice *)device handle:(TKPMetal_handle)handle release:(void (*)(TKPMetal_handle))release {
    const TKPMetalOperations *operations = _operations;
    if (!(self = [super initWithDevice:nil handle:handle release:release])) return nil;
    _operations = operations;
    if (operations->device_properties_get) operations->device_properties_get(handle, &_properties);
    return self;
}
- (void)allocate:(NSInteger)bytes { atomic_fetch_add(&_allocated, bytes); }

#pragma mark What it is

- (NSString *)name {
    const char *name = _operations->device_name ? _operations->device_name(_handle) : NULL;
    return (name ? @(name) : nil) ?: @"";
}
- (MTLArchitecture *)architecture { return MTLMakeArchitecture(self.name); }
- (uint64_t)registryID { return _properties.registry_id; }
- (MTLSize)maxThreadsPerThreadgroup {
    TKPMetalSize size = _properties.max_threads_per_threadgroup;
    return MTLSizeMake(size.width, size.height, size.depth);
}
- (NSUInteger)maxThreadgroupMemoryLength { return _properties.max_threadgroup_memory_length; }
- (NSUInteger)maxBufferLength { return _properties.max_buffer_length; }
- (BOOL)hasUnifiedMemory { return _properties.has_unified_memory; }
- (MTLReadWriteTextureTier)readWriteTextureSupport { return _properties.read_write_texture_support; }
- (MTLArgumentBuffersTier)argumentBuffersSupport { return _properties.argument_buffers_support; }
- (NSUInteger)maxArgumentBufferSamplerCount { return _properties.argument_buffers_support >= MTLArgumentBuffersTier2 ? 1024 : 16; }
// Two thirds of the machine's memory, but no more than one buffer may have.
- (uint64_t)recommendedMaxWorkingSetSize { return MIN(NSProcessInfo.processInfo.physicalMemory / 3 * 2, _properties.max_buffer_length); }
- (NSUInteger)currentAllocatedSize { return MAX(atomic_load(&_allocated), 0); }
#if TARGET_OS_OSX || TARGET_OS_MACCATALYST
- (MTLDeviceLocation)location { return _properties.kind == 0 ? MTLDeviceLocationSlot : MTLDeviceLocationBuiltIn; }
- (NSUInteger)locationNumber { return 0; }
- (uint64_t)maxTransferRate { return 0; }
- (BOOL)isLowPower { return NO; }
- (BOOL)isHeadless { return NO; }
- (BOOL)isRemovable { return NO; }
- (uint64_t)peerGroupID { return 0; }
- (uint32_t)peerIndex { return 0; }
- (uint32_t)peerCount { return 0; }
#endif
- (NSUInteger)maximumConcurrentCompilationTaskCount { return 1; }

#pragma mark What it can do

- (BOOL)supportsFamily:(MTLGPUFamily)family {
    // What these have, every device of the platform library has, and programs choose how they draw by them.
    switch (family) {
    case MTLGPUFamilyApple1: case MTLGPUFamilyApple2: case MTLGPUFamilyApple3: case MTLGPUFamilyCommon1: case MTLGPUFamilyCommon2: return YES;
    default: return _operations->device_supports_family && _operations->device_supports_family(_handle, family);
    }
}
- (BOOL)supportsFeatureSet:(MTLFeatureSet)featureSet {
#if TARGET_OS_OSX || TARGET_OS_MACCATALYST
    if (featureSet == MTLFeatureSet_macOS_ReadWriteTextureTier2) return self.readWriteTextureSupport >= MTLReadWriteTextureTier2;
#endif
    NSInteger family = MTLFamilyOfFeatureSet(featureSet);
    return family && [self supportsFamily:family];
}
- (BOOL)supportsTextureSampleCount:(NSUInteger)count {
    return _operations->device_supports_texture_sample_count && _operations->device_supports_texture_sample_count(_handle, count) == 1;
}
// What every Mac's device has. The platform library does not say more about them.
- (BOOL)supportsBCTextureCompression { return YES; }
- (BOOL)supports32BitFloatFiltering { return YES; }
- (BOOL)supports32BitMSAA { return YES; }
- (BOOL)supportsQueryTextureLOD { return YES; }

- (BOOL)isDepth24Stencil8PixelFormatSupported { return NO; }
- (BOOL)areRasterOrderGroupsSupported { return NO; }
- (BOOL)areProgrammableSamplePositionsSupported { return NO; }
- (BOOL)areBarycentricCoordsSupported { return NO; }
- (BOOL)supportsShaderBarycentricCoordinates { return NO; }
- (BOOL)supportsPullModelInterpolation { return NO; }
- (BOOL)supportsPrimitiveMotionBlur { return NO; }
- (BOOL)supportsRaytracing { return NO; }
- (BOOL)supportsRaytracingFromRender { return NO; }
- (BOOL)supportsFunctionPointers { return NO; }
- (BOOL)supportsFunctionPointersFromRender { return NO; }
- (BOOL)supportsDynamicLibraries { return NO; }
- (BOOL)supportsRenderDynamicLibraries { return NO; }
- (BOOL)supportsPlacementSparse { return NO; }
- (BOOL)supportsVertexAmplificationCount:(NSUInteger)count { return count <= 1; }
- (BOOL)supportsRasterizationRateMapWithLayerCount:(NSUInteger)layerCount { return NO; }
- (BOOL)supportsCounterSampling:(MTLCounterSamplingPoint)samplingPoint { return NO; }
- (NSArray<id<MTLCounterSet>> *)counterSets { return nil; }
- (NSUInteger)sparseTileSizeInBytes { return 0; }

- (NSUInteger)minimumLinearTextureAlignmentForPixelFormat:(MTLPixelFormat)format { return 256; }
- (NSUInteger)minimumTextureBufferAlignmentForPixelFormat:(MTLPixelFormat)format { return 256; }
- (void)getDefaultSamplePositions:(MTLSamplePosition *)positions count:(NSUInteger)count {
    if (!MTLStandardSamplePositions(count, (float *)positions)) MetalLog(self, _cmd, [NSString stringWithFormat:@"no positions for %lu samples", count]);
}
- (void)sampleTimestamps:(MTLTimestamp *)cpuTimestamp gpuTimestamp:(MTLTimestamp *)gpuTimestamp {
    *cpuTimestamp = *gpuTimestamp = clock_gettime_nsec_np(CLOCK_UPTIME_RAW);
}
- (uint64_t)queryTimestampFrequency { return NSEC_PER_SEC; }

#pragma mark Queues, events and heaps

- (id<MTLCommandQueue>)newCommandQueue {
    TKPMetal_handle queue = METAL_CALL(device_new_command_queue, _handle);
    return queue ? [[MetalQueue alloc] initWithDevice:self handle:queue release:_operations->command_queue_release] : nil;
}
- (id<MTLCommandQueue>)newCommandQueueWithMaxCommandBufferCount:(NSUInteger)maxCommandBufferCount { return [self newCommandQueue]; }
- (id<MTLCommandQueue>)newCommandQueueWithDescriptor:(MTLCommandQueueDescriptor *)descriptor { return [self newCommandQueue]; }
- (id<MTLFence>)newFence { return [[MetalFence alloc] initWithDevice:self handle:NULL release:NULL]; }
- (id<MTLEvent>)newEvent { return [[MetalEvent alloc] initWithDevice:self signal:nil]; }
- (id<MTLSharedEvent>)newSharedEvent { return [[MetalSharedEvent alloc] initWithDevice:self signal:nil]; }
- (id<MTLSharedEvent>)newSharedEventWithHandle:(MTLSharedEventHandle *)handle {
    MetalSharedEvent *event = [[MetalSharedEvent alloc] initWithDevice:self signal:MTLSignalOfHandle(handle)];
    event.label = handle.label;
    return event;
}
- (id<MTLHeap>)newHeapWithDescriptor:(MTLHeapDescriptor *)descriptor { return [[MetalHeap alloc] initWithDevice:self descriptor:descriptor]; }
- (MTLSizeAndAlign)heapBufferSizeAndAlignWithLength:(NSUInteger)length options:(MTLResourceOptions)options {
    return (MTLSizeAndAlign){(length + 255) & ~255ul, 256};
}
- (MTLSizeAndAlign)heapTextureSizeAndAlignWithDescriptor:(MTLTextureDescriptor *)descriptor {
    NSUInteger length = MTLTextureLength(descriptor.textureType, descriptor.pixelFormat, descriptor.width, descriptor.height, descriptor.depth,
                                         descriptor.mipmapLevelCount, descriptor.sampleCount, descriptor.arrayLength);
    return [self heapBufferSizeAndAlignWithLength:length options:descriptor.resourceOptions];
}

#pragma mark Buffers

- (MetalBuffer *)_newBufferWithBytes:(const void *)bytes length:(NSUInteger)length options:(MTLResourceOptions)options {
    if (!length) return nil;
    TKPMetal_handle handle = METAL_CALL(device_new_buffer, _handle, bytes, length, options);
    if (!handle) return nil;
    MetalBuffer *buffer = [[MetalBuffer alloc] initWithDevice:self handle:handle release:_operations->buffer_release];
    [buffer takeOptions:options length:length];
    return buffer;
}
- (id<MTLBuffer>)newBufferWithLength:(NSUInteger)length options:(MTLResourceOptions)options {
    return [self _newBufferWithBytes:NULL length:length options:options];
}
- (id<MTLBuffer>)newBufferWithBytes:(const void *)pointer length:(NSUInteger)length options:(MTLResourceOptions)options {
    return [self _newBufferWithBytes:pointer length:length options:options];
}
// The platform library's buffers have memory of their own, so the bytes are copied after all.
- (id<MTLBuffer>)newBufferWithBytesNoCopy:(void *)pointer length:(NSUInteger)length options:(MTLResourceOptions)options deallocator:(void (^)(void *, NSUInteger))deallocator {
    MetalBuffer *buffer = [self _newBufferWithBytes:pointer length:length options:options];
    if (deallocator) buffer.deallocator = ^{ deallocator(pointer, length); };
    return buffer;
}

#pragma mark Textures, samplers and states

- (id<MTLTexture>)newTextureWithDescriptor:(MTLTextureDescriptor *)descriptor {
    TKPMetal_texture_descriptor description = MetalTextureDescription(descriptor);
    TKPMetal_handle texture = METAL_CALL(device_new_texture, _handle, &description);
    return texture ? [[MetalTexture alloc] initWithDevice:self handle:texture descriptor:descriptor parent:nil] : nil;
}
- (id<MTLTexture>)newTextureWithDescriptor:(MTLTextureDescriptor *)descriptor iosurface:(IOSurfaceRef)surface plane:(NSUInteger)plane {
    MetalTexture *texture = (MetalTexture *)[self newTextureWithDescriptor:descriptor];
    [texture takeSurface:surface plane:plane];
    return texture;
}
- (id<MTLTexture>)newSharedTextureWithDescriptor:(MTLTextureDescriptor *)descriptor {
    MetalTexture *texture = (MetalTexture *)[self newTextureWithDescriptor:descriptor];
    texture.shareable = YES;
    return texture;
}
- (id<MTLTexture>)newSharedTextureWithHandle:(MTLSharedTextureHandle *)sharedHandle { return MTLTextureOfHandle(sharedHandle); }

- (id<MTLSamplerState>)newSamplerStateWithDescriptor:(MTLSamplerDescriptor *)descriptor {
    TKPMetal_sampler_descriptor description = {
        .min_filter = (uint32_t)descriptor.minFilter, .mag_filter = (uint32_t)descriptor.magFilter, .mip_filter = (uint32_t)descriptor.mipFilter,
        .s_address_mode = (uint32_t)descriptor.sAddressMode, .t_address_mode = (uint32_t)descriptor.tAddressMode, .r_address_mode = (uint32_t)descriptor.rAddressMode,
        .border_color = (uint32_t)descriptor.borderColor, .normalized_coordinates = descriptor.normalizedCoordinates,
        .lod_min_clamp = descriptor.lodMinClamp, .lod_max_clamp = descriptor.lodMaxClamp,
        .max_anisotropy = (uint32_t)descriptor.maxAnisotropy, .compare_function = (uint32_t)descriptor.compareFunction,
    };
    TKPMetal_handle handle = METAL_CALL(device_new_sampler_state, _handle, &description);
    if (!handle) return nil;
    MetalSampler *sampler = [[MetalSampler alloc] initWithDevice:self handle:handle release:_operations->sampler_state_release];
    sampler.label = descriptor.label;
    return sampler;
}

static TKPMetal_stencil_descriptor Stencil(MTLStencilDescriptor *stencil) {
    return (TKPMetal_stencil_descriptor){
        .compare_function = (uint32_t)stencil.stencilCompareFunction, .stencil_failure_operation = (uint32_t)stencil.stencilFailureOperation,
        .depth_failure_operation = (uint32_t)stencil.depthFailureOperation, .depth_stencil_pass_operation = (uint32_t)stencil.depthStencilPassOperation,
        .read_mask = stencil.readMask, .write_mask = stencil.writeMask,
    };
}
- (id<MTLDepthStencilState>)newDepthStencilStateWithDescriptor:(MTLDepthStencilDescriptor *)descriptor {
    TKPMetal_depth_stencil_descriptor description = {
        .depth_compare_function = (uint32_t)descriptor.depthCompareFunction, .depth_write_enabled = descriptor.depthWriteEnabled,
        .front_face_stencil = Stencil(descriptor.frontFaceStencil), .back_face_stencil = Stencil(descriptor.backFaceStencil),
    };
    TKPMetal_handle handle = METAL_CALL(device_new_depth_stencil_state, _handle, &description);
    if (!handle) return nil;
    MetalDepthStencil *state = [[MetalDepthStencil alloc] initWithDevice:self handle:handle release:_operations->depth_stencil_state_release];
    state.label = descriptor.label;
    return state;
}

- (id<MTLArgumentEncoder>)newArgumentEncoderWithArguments:(NSArray<MTLArgumentDescriptor *> *)arguments {
    NSMutableData *data = [NSMutableData dataWithLength:arguments.count * sizeof(TKPMetal_argument_descriptor)];
    TKPMetal_argument_descriptor *descriptions = data.mutableBytes;
    for (MTLArgumentDescriptor *argument in arguments) {
        *descriptions++ = (TKPMetal_argument_descriptor){
            .data_type = (uint32_t)argument.dataType, .index = (uint32_t)argument.index, .array_length = (uint32_t)argument.arrayLength,
            .access = (uint32_t)argument.access, .texture_type = (uint32_t)argument.textureType, .constant_block_alignment = (uint32_t)argument.constantBlockAlignment,
        };
    }
    TKPMetal_handle encoder = METAL_CALL(device_new_argument_encoder_with_arguments, _handle, data.bytes, arguments.count);
    return encoder ? [[MetalArgumentEncoder alloc] initWithDevice:self handle:encoder release:_operations->argument_encoder_release] : nil;
}

#pragma mark Libraries

- (id<MTLLibrary>)_newLibraryWithData:(NSData *)data error:(NSError **)error {
    NSString *reason = nil;
    TKPMetal_handle library = METAL_TRY(reason, device_new_library_with_data, _handle, data.bytes, data.length);
    if (library) return [[MetalLibrary alloc] initWithDevice:self handle:library release:_operations->library_release];
    if (error) *error = MetalError(MTLLibraryErrorDomain, MTLLibraryErrorUnsupported, reason);
    return nil;
}
- (id<MTLLibrary>)newLibraryWithData:(dispatch_data_t)data error:(NSError **)error {
    // A dispatch data object is an NSData where Foundation is, but its bytes may be in pieces.
    const void *bytes = NULL;
    size_t length = 0;
    dispatch_data_t whole = dispatch_data_create_map(data, &bytes, &length);
    id<MTLLibrary> library = [self _newLibraryWithData:[NSData dataWithBytesNoCopy:(void *)bytes length:length freeWhenDone:NO] error:error];
    (void)whole;
    return library;
}
- (id<MTLLibrary>)newLibraryWithURL:(NSURL *)url error:(NSError **)error {
    NSData *data = url ? [NSData dataWithContentsOfURL:url] : nil;
    if (data) return [self _newLibraryWithData:data error:error];
    if (error) *error = MetalError(MTLLibraryErrorDomain, MTLLibraryErrorFileNotFound, @"library not found");
    return nil;
}
- (id<MTLLibrary>)newLibraryWithFile:(NSString *)filepath error:(NSError **)error {
    return [self newLibraryWithURL:filepath ? [NSURL fileURLWithPath:filepath] : nil error:error];
}
- (id<MTLLibrary>)newDefaultLibrary { return [self newDefaultLibraryWithBundle:NSBundle.mainBundle error:NULL]; }
- (id<MTLLibrary>)newDefaultLibraryWithBundle:(NSBundle *)bundle error:(NSError **)error {
    NSURL *url = [bundle URLForResource:@"default" withExtension:@"metallib"];
    if (url) return [self newLibraryWithURL:url error:error];
    if (error) *error = MetalError(MTLLibraryErrorDomain, MTLLibraryErrorFileNotFound, @"no default library was found");
    return nil;
}

// The platform library has no compiler for Metal's language, so only compiled libraries work.
- (id<MTLLibrary>)newLibraryWithSource:(NSString *)source options:(MTLCompileOptions *)options error:(NSError **)error {
    MetalLog(self, _cmd, @"there is no compiler for source");
    if (error) *error = MetalError(MTLLibraryErrorDomain, MTLLibraryErrorCompileFailure, @"Libraries cannot be compiled from source here.");
    return nil;
}

/// Makes something away from the caller's thread.
static void Later(void (^block)(void)) { dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), block); }

- (void)newLibraryWithSource:(NSString *)source options:(MTLCompileOptions *)options completionHandler:(MTLNewLibraryCompletionHandler)completionHandler {
    Later(^{
        NSError *error = nil;
        id<MTLLibrary> library = [self newLibraryWithSource:source options:options error:&error];
        completionHandler(library, error);
    });
}
- (void)newLibraryWithStitchedDescriptor:(MTLStitchedLibraryDescriptor *)descriptor completionHandler:(MTLNewLibraryCompletionHandler)completionHandler {
    Later(^{
        NSError *error = nil;
        id<MTLLibrary> library = [self newLibraryWithStitchedDescriptor:descriptor error:&error];
        completionHandler(library, error);
    });
}

#pragma mark Pipelines

- (id<MTLRenderPipelineState>)newRenderPipelineStateWithDescriptor:(MTLRenderPipelineDescriptor *)descriptor error:(NSError **)error {
    NSString *reason = @"There is no vertex function.";
    TKPMetal_render_pipeline_descriptor description = {0};
    MetalFillPipeline(&description, descriptor);
    TKPMetal_handle handle = description.vertex_function ? METAL_TRY(reason, device_new_render_pipeline_state, _handle, &description) : NULL;
    if (!handle) {
        MetalLog(self, _cmd, [NSString stringWithFormat:@"%@ and %@: %@", descriptor.vertexFunction.name, descriptor.fragmentFunction.name, reason]);
        if (error) *error = MetalError(MTLLibraryErrorDomain, MTLLibraryErrorCompileFailure, reason);
        return nil;
    }
    MetalRenderPipeline *pipeline = [[MetalRenderPipeline alloc] initWithDevice:self handle:handle release:_operations->render_pipeline_release];
    pipeline.label = descriptor.label;
    return pipeline;
}
- (id<MTLRenderPipelineState>)newRenderPipelineStateWithDescriptor:(MTLRenderPipelineDescriptor *)descriptor options:(MTLPipelineOption)options reflection:(MTLAutoreleasedRenderPipelineReflection *)reflection error:(NSError **)error {
    id<MTLRenderPipelineState> pipeline = [self newRenderPipelineStateWithDescriptor:descriptor error:error];
    if (reflection) *reflection = ((MetalRenderPipeline *)pipeline).reflection;
    return pipeline;
}
- (void)newRenderPipelineStateWithDescriptor:(MTLRenderPipelineDescriptor *)descriptor completionHandler:(MTLNewRenderPipelineStateCompletionHandler)completionHandler {
    [self newRenderPipelineStateWithDescriptor:descriptor options:MTLPipelineOptionNone completionHandler:^(id<MTLRenderPipelineState> state, MTLRenderPipelineReflection *reflection, NSError *error) {
        completionHandler(state, error);
    }];
}
- (void)newRenderPipelineStateWithDescriptor:(MTLRenderPipelineDescriptor *)descriptor options:(MTLPipelineOption)options completionHandler:(MTLNewRenderPipelineStateWithReflectionCompletionHandler)completionHandler {
    descriptor = [descriptor copy];
    Later(^{
        NSError *error = nil;
        MetalRenderPipeline *state = (MetalRenderPipeline *)[self newRenderPipelineStateWithDescriptor:descriptor error:&error];
        completionHandler(state, options ? state.reflection : nil, error);
    });
}
- (void)newRenderPipelineStateWithTileDescriptor:(MTLTileRenderPipelineDescriptor *)descriptor options:(MTLPipelineOption)options completionHandler:(MTLNewRenderPipelineStateWithReflectionCompletionHandler)completionHandler {
    Later(^{
        NSError *error = nil;
        id<MTLRenderPipelineState> state = [self newRenderPipelineStateWithTileDescriptor:descriptor options:options reflection:nil error:&error];
        completionHandler(state, nil, error);
    });
}
- (void)newRenderPipelineStateWithMeshDescriptor:(MTLMeshRenderPipelineDescriptor *)descriptor options:(MTLPipelineOption)options completionHandler:(MTLNewRenderPipelineStateWithReflectionCompletionHandler)completionHandler {
    Later(^{
        NSError *error = nil;
        id<MTLRenderPipelineState> state = [self newRenderPipelineStateWithMeshDescriptor:descriptor options:options reflection:nil error:&error];
        completionHandler(state, nil, error);
    });
}

- (id<MTLComputePipelineState>)_newComputePipelineWithFunction:(id<MTLFunction>)function label:(NSString *)label error:(NSError **)error {
    NSString *reason = @"There is no function.";
    TKPMetal_handle kernel = MetalHandle(function, MetalFunction.class);
    TKPMetal_handle handle = kernel ? METAL_TRY(reason, device_new_compute_pipeline_state_with_function, _handle, kernel) : NULL;
    if (!handle) {
        MetalLog(self, _cmd, [NSString stringWithFormat:@"%@: %@", function.name, reason]);
        if (error) *error = MetalError(MTLLibraryErrorDomain, MTLLibraryErrorCompileFailure, reason);
        return nil;
    }
    MetalComputePipeline *pipeline = [[MetalComputePipeline alloc] initWithDevice:self handle:handle release:_operations->compute_pipeline_release];
    pipeline.label = label;
    return pipeline;
}
- (id<MTLComputePipelineState>)newComputePipelineStateWithFunction:(id<MTLFunction>)function error:(NSError **)error {
    return [self _newComputePipelineWithFunction:function label:nil error:error];
}
- (id<MTLComputePipelineState>)newComputePipelineStateWithFunction:(id<MTLFunction>)function options:(MTLPipelineOption)options reflection:(MTLAutoreleasedComputePipelineReflection *)reflection error:(NSError **)error {
    id<MTLComputePipelineState> pipeline = [self newComputePipelineStateWithFunction:function error:error];
    if (reflection) *reflection = ((MetalComputePipeline *)pipeline).reflection;
    return pipeline;
}
- (id<MTLComputePipelineState>)newComputePipelineStateWithDescriptor:(MTLComputePipelineDescriptor *)descriptor options:(MTLPipelineOption)options reflection:(MTLAutoreleasedComputePipelineReflection *)reflection error:(NSError **)error {
    id<MTLComputePipelineState> pipeline = [self _newComputePipelineWithFunction:descriptor.computeFunction label:descriptor.label error:error];
    if (reflection) *reflection = ((MetalComputePipeline *)pipeline).reflection;
    return pipeline;
}
- (void)newComputePipelineStateWithFunction:(id<MTLFunction>)function completionHandler:(MTLNewComputePipelineStateCompletionHandler)completionHandler {
    Later(^{
        NSError *error = nil;
        id<MTLComputePipelineState> state = [self newComputePipelineStateWithFunction:function error:&error];
        completionHandler(state, error);
    });
}
- (void)newComputePipelineStateWithFunction:(id<MTLFunction>)function options:(MTLPipelineOption)options completionHandler:(MTLNewComputePipelineStateWithReflectionCompletionHandler)completionHandler {
    Later(^{
        NSError *error = nil;
        MetalComputePipeline *state = (MetalComputePipeline *)[self newComputePipelineStateWithFunction:function error:&error];
        completionHandler(state, options ? state.reflection : nil, error);
    });
}
- (void)newComputePipelineStateWithDescriptor:(MTLComputePipelineDescriptor *)descriptor options:(MTLPipelineOption)options completionHandler:(MTLNewComputePipelineStateWithReflectionCompletionHandler)completionHandler {
    descriptor = [descriptor copy];
    Later(^{
        NSError *error = nil;
        MetalComputePipeline *state = (MetalComputePipeline *)[self _newComputePipelineWithFunction:descriptor.computeFunction label:descriptor.label error:&error];
        completionHandler(state, options ? state.reflection : nil, error);
    });
}
@end

#pragma mark Descriptors for the platform library

void MetalFillPipeline(TKPMetal_render_pipeline_descriptor *pipeline, MTLRenderPipelineDescriptor *descriptor) {
    pipeline->vertex_function = MetalHandle(descriptor.vertexFunction, MetalFunction.class);
    pipeline->fragment_function = MetalHandle(descriptor.fragmentFunction, MetalFunction.class);
    for (NSUInteger index = 0; index < 8; index++) {
        MTLRenderPipelineColorAttachmentDescriptor *attachment = descriptor.colorAttachments[index];
        pipeline->color_attachments[index] = (TKPMetal_color_attachment){
            .pixel_format = (uint32_t)attachment.pixelFormat, .blending_enabled = attachment.blendingEnabled,
            .source_rgb_blend_factor = (uint32_t)attachment.sourceRGBBlendFactor, .destination_rgb_blend_factor = (uint32_t)attachment.destinationRGBBlendFactor,
            .rgb_blend_operation = (uint32_t)attachment.rgbBlendOperation, .source_alpha_blend_factor = (uint32_t)attachment.sourceAlphaBlendFactor,
            .destination_alpha_blend_factor = (uint32_t)attachment.destinationAlphaBlendFactor, .alpha_blend_operation = (uint32_t)attachment.alphaBlendOperation,
            .write_mask = (uint32_t)attachment.writeMask,
        };
    }
    pipeline->depth_attachment_pixel_format = (uint32_t)descriptor.depthAttachmentPixelFormat;
    pipeline->stencil_attachment_pixel_format = (uint32_t)descriptor.stencilAttachmentPixelFormat;
    pipeline->raster_sample_count = (uint32_t)descriptor.rasterSampleCount;
    pipeline->alpha_to_coverage_enabled = descriptor.alphaToCoverageEnabled;
    pipeline->alpha_to_one_enabled = descriptor.alphaToOneEnabled;
    pipeline->rasterization_enabled = descriptor.rasterizationEnabled;
    pipeline->input_primitive_topology = (uint32_t)descriptor.inputPrimitiveTopology;
    // Programs fill in the descriptor that a pipeline's has from the start, so whether there is one is whether it says anything.
    for (NSUInteger index = 0; index < 31; index++) {
        MTLVertexAttributeDescriptor *attribute = descriptor.vertexDescriptor.attributes[index];
        MTLVertexBufferLayoutDescriptor *layout = descriptor.vertexDescriptor.layouts[index];
        pipeline->has_vertex_descriptor |= attribute.format != MTLVertexFormatInvalid;
        pipeline->attributes[index] = (TKPMetal_vertex_attribute){(uint32_t)attribute.format, (uint32_t)attribute.offset, (uint32_t)attribute.bufferIndex};
        pipeline->layouts[index] = (TKPMetal_vertex_layout){(uint32_t)layout.stride, (uint32_t)layout.stepFunction, (uint32_t)layout.stepRate};
    }
}

static TKPMetal_pass_attachment Attachment(MTLRenderPassAttachmentDescriptor *attachment, NSMutableArray *used) {
    if (attachment.texture) [used addObject:attachment.texture];
    if (attachment.resolveTexture) [used addObject:attachment.resolveTexture];
    return (TKPMetal_pass_attachment){
        .texture = MetalHandle(attachment.texture, MetalTexture.class), .level = attachment.level, .slice = attachment.slice, .depth_plane = attachment.depthPlane,
        .resolve_texture = MetalHandle(attachment.resolveTexture, MetalTexture.class), .resolve_level = attachment.resolveLevel,
        .resolve_slice = attachment.resolveSlice, .resolve_depth_plane = attachment.resolveDepthPlane,
        .load_action = attachment.loadAction, .store_action = attachment.storeAction,
    };
}

void MetalFillPass(TKPMetal_render_pass_descriptor *pass, MTLRenderPassDescriptor *descriptor, NSMutableArray *used) {
    for (NSUInteger index = 0; index < 8; index++) {
        MTLRenderPassColorAttachmentDescriptor *color = descriptor.colorAttachments[index];
        pass->color_attachments[index] = Attachment(color, used);
        MTLClearColor clear = color.clearColor;
        memcpy(pass->color_attachments[index].clear, (double[]){clear.red, clear.green, clear.blue, clear.alpha}, sizeof(double[4]));
    }
    pass->depth_attachment = Attachment(descriptor.depthAttachment, used);
    pass->depth_attachment.clear[0] = descriptor.depthAttachment.clearDepth;
    pass->stencil_attachment = Attachment(descriptor.stencilAttachment, used);
    pass->stencil_attachment.clear[0] = descriptor.stencilAttachment.clearStencil;
    if (descriptor.visibilityResultBuffer) [used addObject:descriptor.visibilityResultBuffer];
    pass->visibility_result_buffer = MetalHandle(descriptor.visibilityResultBuffer, MetalBuffer.class);
    pass->render_target_width = descriptor.renderTargetWidth;
    pass->render_target_height = descriptor.renderTargetHeight;
    pass->render_target_array_length = descriptor.renderTargetArrayLength;
    pass->default_raster_sample_count = descriptor.defaultRasterSampleCount;
}

TKPMetal_texture_descriptor MetalTextureDescription(MTLTextureDescriptor *descriptor) {
    return (TKPMetal_texture_descriptor){
        .texture_type = (uint32_t)descriptor.textureType, .pixel_format = (uint32_t)descriptor.pixelFormat,
        .width = descriptor.width, .height = descriptor.height, .depth = descriptor.depth,
        .mipmap_level_count = descriptor.mipmapLevelCount, .sample_count = descriptor.sampleCount, .array_length = descriptor.arrayLength,
        .usage = descriptor.usage, .resource_options = descriptor.resourceOptions,
    };
}

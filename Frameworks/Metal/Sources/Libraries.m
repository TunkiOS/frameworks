// Libraries, their functions, and the pipelines made from them.
#import "Objects.h"

@implementation MetalLibrary
- (MTLLibraryType)type { return MTLLibraryTypeExecutable; }
- (NSString *)installName { return nil; }
- (NSArray<NSString *> *)functionNames {
    if (!_operations->library_function_names) return @[];
    char **names = NULL;
    size_t count = _operations->library_function_names(_handle, &names);
    NSMutableArray *found = [NSMutableArray array];
    for (size_t index = 0; index < count; index++) {
        NSString *name = names[index] ? @(names[index]) : nil;
        if (name) [found addObject:name];
    }
    if (_operations->strings_free) _operations->strings_free(names, count);
    return found;
}
- (MetalFunction *)_functionWithHandle:(TKPMetal_handle)handle {
    return handle ? [[MetalFunction alloc] initWithDevice:self.device handle:handle release:_operations->function_release] : nil;
}
- (id<MTLFunction>)newFunctionWithName:(NSString *)name {
    // That there is no such function is an answer, not a failure.
    NSString *reason = nil;
    return name ? [self _functionWithHandle:METAL_TRY(reason, library_new_function_with_name, _handle, name.UTF8String)] : nil;
}
- (id<MTLFunction>)newFunctionWithName:(NSString *)name constantValues:(MTLFunctionConstantValues *)constantValues error:(NSError **)error {
    NSMutableData *data = [NSMutableData data];
    NSMutableArray *used NS_VALID_UNTIL_END_OF_SCOPE = [NSMutableArray array];
    [constantValues _enumerateConstants:^(NSString *constant, NSUInteger index, MTLDataType type, NSData *value) {
        // A string's own characters may go with the dictionary's autorelease pool.
        NSData *name = constant ? [NSData dataWithBytes:constant.UTF8String length:[constant lengthOfBytesUsingEncoding:NSUTF8StringEncoding] + 1] : nil;
        [used addObject:value];
        if (name) [used addObject:name];
        TKPMetal_function_constant_value entry = {name.bytes, (uint32_t)index, (uint32_t)type, value.bytes, value.length};
        [data appendBytes:&entry length:sizeof entry];
    }];
    NSString *reason = nil;
    TKPMetal_handle handle = name ? METAL_TRY(reason, library_new_function_with_constant_values, _handle, name.UTF8String, data.bytes, data.length / sizeof(TKPMetal_function_constant_value)) : NULL;
    if (handle) return [self _functionWithHandle:handle];
    BOOL exists = name && [self.functionNames containsObject:name];
    if (error) *error = exists ? MetalError(MTLLibraryErrorDomain, MTLLibraryErrorCompileFailure, reason)
                               : MetalError(MTLLibraryErrorDomain, MTLLibraryErrorFunctionNotFound, [NSString stringWithFormat:@"Function %@ was not found in the library", name]);
    return nil;
}
- (id<MTLFunction>)newFunctionWithDescriptor:(MTLFunctionDescriptor *)descriptor error:(NSError **)error {
    id<MTLFunction> function = [self newFunctionWithName:descriptor.name constantValues:descriptor.constantValues ?: [MTLFunctionConstantValues new] error:error];
    if (descriptor.specializedName) function.label = descriptor.specializedName;
    return function;
}
- (void)newFunctionWithName:(NSString *)name constantValues:(MTLFunctionConstantValues *)constantValues completionHandler:(void (^)(id<MTLFunction>, NSError *))completionHandler {
    constantValues = [constantValues copy];
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        NSError *error = nil;
        id<MTLFunction> function = [self newFunctionWithName:name constantValues:constantValues error:&error];
        completionHandler(function, error);
    });
}
- (void)newFunctionWithDescriptor:(MTLFunctionDescriptor *)descriptor completionHandler:(void (^)(id<MTLFunction>, NSError *))completionHandler {
    descriptor = [descriptor copy];
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        NSError *error = nil;
        id<MTLFunction> function = [self newFunctionWithDescriptor:descriptor error:&error];
        completionHandler(function, error);
    });
}
- (void)newIntersectionFunctionWithDescriptor:(MTLIntersectionFunctionDescriptor *)descriptor completionHandler:(void (^)(id<MTLFunction>, NSError *))completionHandler {
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        NSError *error = nil;
        id<MTLFunction> function = [self newIntersectionFunctionWithDescriptor:descriptor error:&error];
        completionHandler(function, error);
    });
}
@end

@implementation MetalFunction
- (NSString *)name {
    const char *name = _operations->function_name ? _operations->function_name(_handle) : NULL;
    return (name ? @(name) : nil) ?: @"";
}
- (MTLFunctionType)functionType { return _operations->function_type ? _operations->function_type(_handle) : 0; }
- (MTLPatchType)patchType { return MTLPatchTypeNone; }
- (NSInteger)patchControlPointCount { return -1; }
- (MTLFunctionOptions)options { return MTLFunctionOptionNone; }
// The platform library does not say which constants a function has.
- (NSDictionary<NSString *, MTLFunctionConstant *> *)functionConstantsDictionary { return @{}; }

/// The inputs of the function, as objects of a class that has these properties.
- (NSArray *)_attributesOfClass:(Class)class {
    if (!_operations->function_vertex_attributes) return nil;
    TKPMetal_attribute *list = NULL;
    int64_t count = _operations->function_vertex_attributes(_handle, &list);
    if (count < 0) return nil;
    NSMutableArray *attributes = [NSMutableArray array];
    for (int64_t index = 0; index < count; index++) {
        MTLVertexAttribute *attribute = [class new];
        attribute.name = list[index].name ? @(list[index].name) : nil;
        attribute.attributeIndex = list[index].attribute_index;
        attribute.attributeType = list[index].attribute_type;
        attribute.active = list[index].active;
        attribute.patchData = list[index].patch_data;
        attribute.patchControlPointData = list[index].patch_control_point_data;
        [attributes addObject:attribute];
    }
    if (_operations->attributes_free) _operations->attributes_free(list, count);
    return attributes;
}
- (NSArray<MTLVertexAttribute *> *)vertexAttributes { return self.functionType == MTLFunctionTypeVertex ? [self _attributesOfClass:MTLVertexAttribute.class] : nil; }
- (NSArray<MTLAttribute *> *)stageInputAttributes { return [self _attributesOfClass:MTLAttribute.class]; }

- (id<MTLArgumentEncoder>)newArgumentEncoderWithBufferIndex:(NSUInteger)bufferIndex {
    TKPMetal_handle encoder = METAL_CALL(function_new_argument_encoder_with_buffer_index, _handle, (uint32_t)bufferIndex);
    return encoder ? [[MetalArgumentEncoder alloc] initWithDevice:self.device handle:encoder release:_operations->argument_encoder_release] : nil;
}
- (id<MTLArgumentEncoder>)newArgumentEncoderWithBufferIndex:(NSUInteger)bufferIndex reflection:(MTLAutoreleasedArgument *)reflection {
    if (reflection) *reflection = nil;
    return [self newArgumentEncoderWithBufferIndex:bufferIndex];
}
@end

@implementation MetalRenderPipeline {
    dispatch_once_t _reflected;
}
@synthesize reflection = _reflection;
- (MTLRenderPipelineReflection *)reflection {
    dispatch_once(&_reflected, ^{
        TKPMetal_reflection tables = {0};
        if (!METAL_CALL(render_pipeline_reflection, self->_handle, &tables)) return;
        self->_reflection = [MTLRenderPipelineReflection new];
        self->_reflection.vertexBindings = MTLBindingsOf(&tables, tables.vertex, tables.vertex_count);
        self->_reflection.fragmentBindings = MTLBindingsOf(&tables, tables.fragment, tables.fragment_count);
        if (self->_operations->reflection_free) self->_operations->reflection_free(&tables);
    });
    return _reflection;
}
- (NSUInteger)allocatedSize { return 0; }
- (BOOL)supportIndirectCommandBuffers { return NO; }
- (NSUInteger)maxTotalThreadsPerThreadgroup { return 0; }
- (BOOL)threadgroupSizeMatchesTileSize { return NO; }
- (NSUInteger)imageblockSampleLength { return 0; }
- (MTLResourceID)gpuResourceID { return (MTLResourceID){0}; }
- (MTLShaderValidation)shaderValidation { return MTLShaderValidationDefault; }
@end

@implementation MetalComputePipeline {
    dispatch_once_t _reflected;
}
@synthesize reflection = _reflection;
- (MTLComputePipelineReflection *)reflection {
    dispatch_once(&_reflected, ^{
        TKPMetal_reflection tables = {0};
        if (!METAL_CALL(compute_pipeline_reflection, self->_handle, &tables)) return;
        self->_reflection = [MTLComputePipelineReflection new];
        self->_reflection.bindings = MTLBindingsOf(&tables, tables.kernel, tables.kernel_count);
        if (self->_operations->reflection_free) self->_operations->reflection_free(&tables);
    });
    return _reflection;
}
- (NSUInteger)allocatedSize { return 0; }
- (NSUInteger)maxTotalThreadsPerThreadgroup {
    return _operations->compute_pipeline_max_total_threads_per_threadgroup ? _operations->compute_pipeline_max_total_threads_per_threadgroup(_handle) : 1;
}
- (NSUInteger)threadExecutionWidth {
    return _operations->compute_pipeline_thread_execution_width ? _operations->compute_pipeline_thread_execution_width(_handle) : 1;
}
- (NSUInteger)staticThreadgroupMemoryLength {
    return _operations->compute_pipeline_static_threadgroup_memory_length ? _operations->compute_pipeline_static_threadgroup_memory_length(_handle) : 0;
}
- (BOOL)supportIndirectCommandBuffers { return NO; }
- (MTLResourceID)gpuResourceID { return (MTLResourceID){0}; }
- (MTLShaderValidation)shaderValidation { return MTLShaderValidationDefault; }
- (MTLSize)requiredThreadsPerThreadgroup { return MTLSizeMake(0, 0, 0); }
@end

@implementation MetalArgumentEncoder {
    id<MTLBuffer> _buffer;
}
- (NSUInteger)encodedLength { return _operations->argument_encoder_encoded_length ? _operations->argument_encoder_encoded_length(_handle) : 0; }
- (NSUInteger)alignment { return _operations->argument_encoder_alignment ? _operations->argument_encoder_alignment(_handle) : 1; }
- (void)setArgumentBuffer:(id<MTLBuffer>)buffer offset:(NSUInteger)offset {
    _buffer = buffer;
    METAL_CALL(argument_encoder_set_argument_buffer, _handle, MetalHandle(buffer, MetalBuffer.class), offset);
}
- (void)setArgumentBuffer:(id<MTLBuffer>)buffer startOffset:(NSUInteger)startOffset arrayElement:(NSUInteger)arrayElement {
    _buffer = buffer;
    METAL_CALL(argument_encoder_set_argument_buffer_array_element, _handle, MetalHandle(buffer, MetalBuffer.class), startOffset, arrayElement);
}
- (void)setBuffer:(id<MTLBuffer>)buffer offset:(NSUInteger)offset atIndex:(NSUInteger)index {
    METAL_CALL(argument_encoder_set_buffer, _handle, MetalHandle(buffer, MetalBuffer.class), offset, (uint32_t)index);
}
- (void)setBuffers:(id<MTLBuffer> const __unsafe_unretained *)buffers offsets:(const NSUInteger *)offsets withRange:(NSRange)range {
    for (NSUInteger index = 0; index < range.length; index++) [self setBuffer:buffers[index] offset:offsets[index] atIndex:range.location + index];
}
- (void)setTexture:(id<MTLTexture>)texture atIndex:(NSUInteger)index {
    METAL_CALL(argument_encoder_set_texture, _handle, MetalHandle(texture, MetalTexture.class), (uint32_t)index);
}
- (void)setTextures:(id<MTLTexture> const __unsafe_unretained *)textures withRange:(NSRange)range {
    for (NSUInteger index = 0; index < range.length; index++) [self setTexture:textures[index] atIndex:range.location + index];
}
- (void)setSamplerState:(id<MTLSamplerState>)sampler atIndex:(NSUInteger)index {
    METAL_CALL(argument_encoder_set_sampler_state, _handle, MetalHandle(sampler, MetalSampler.class), (uint32_t)index);
}
- (void)setSamplerStates:(id<MTLSamplerState> const __unsafe_unretained *)samplers withRange:(NSRange)range {
    for (NSUInteger index = 0; index < range.length; index++) [self setSamplerState:samplers[index] atIndex:range.location + index];
}
- (void *)constantDataAtIndex:(NSUInteger)index { return METAL_CALL(argument_encoder_constant_data, _handle, (uint32_t)index); }
- (id<MTLArgumentEncoder>)newArgumentEncoderForBufferAtIndex:(NSUInteger)index {
    TKPMetal_handle encoder = METAL_CALL(argument_encoder_new_for_buffer_at_index, _handle, (uint32_t)index);
    return encoder ? [[MetalArgumentEncoder alloc] initWithDevice:self.device handle:encoder release:_operations->argument_encoder_release] : nil;
}
@end

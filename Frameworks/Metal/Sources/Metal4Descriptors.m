// Metal 4's descriptors and options.
#import "Internal.h"

@implementation MTL4ArgumentTableDescriptor
MTL_VALUE
@end

@implementation MTL4BinaryFunctionDescriptor
MTL_VALUE
@end

@implementation MTL4CommandAllocatorDescriptor
MTL_VALUE
@end

@implementation MTL4CommandBufferOptions
MTL_COPYING
@end

@implementation MTL4CommandQueueDescriptor
MTL_COPYING
@end

@implementation MTL4CompilerDescriptor
MTL_VALUE
@end

@implementation MTL4CompilerTaskOptions
MTL_VALUE
@end

@implementation MTL4ComputePipelineDescriptor
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _staticLinkingDescriptor = [MTL4StaticLinkingDescriptor new];
    return self;
}
- (void)setStaticLinkingDescriptor:(MTL4StaticLinkingDescriptor *)staticLinkingDescriptor { _staticLinkingDescriptor = [staticLinkingDescriptor copy] ?: [MTL4StaticLinkingDescriptor new]; }
- (void)reset { MTLValueReset(self); }
@end

@implementation MTL4CounterHeapDescriptor
MTL_VALUE
@end

@implementation MTL4FunctionDescriptor
MTL_VALUE
@end

@implementation MTL4LibraryDescriptor
MTL_VALUE
@end

@implementation MTL4LibraryFunctionDescriptor
@end

@implementation MTL4StaticLinkingDescriptor
MTL_VALUE
@end

@implementation MTL4PipelineStageDynamicLinkingDescriptor
MTL_VALUE
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _maxCallStackDepth = 1;
    return self;
}
@end

@implementation MTL4RenderPipelineDynamicLinkingDescriptor
MTL_VALUE
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _vertexLinkingDescriptor = [MTL4PipelineStageDynamicLinkingDescriptor new];
    _fragmentLinkingDescriptor = [MTL4PipelineStageDynamicLinkingDescriptor new];
    _tileLinkingDescriptor = [MTL4PipelineStageDynamicLinkingDescriptor new];
    _objectLinkingDescriptor = [MTL4PipelineStageDynamicLinkingDescriptor new];
    _meshLinkingDescriptor = [MTL4PipelineStageDynamicLinkingDescriptor new];
    return self;
}
@end

@implementation MTL4MeshRenderPipelineDescriptor
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _rasterSampleCount = 1;
    _rasterizationEnabled = YES;
    _maxVertexAmplificationCount = 1;
    _colorAttachments = [MTL4RenderPipelineColorAttachmentDescriptorArray new];
    _objectStaticLinkingDescriptor = [MTL4StaticLinkingDescriptor new];
    _meshStaticLinkingDescriptor = [MTL4StaticLinkingDescriptor new];
    _fragmentStaticLinkingDescriptor = [MTL4StaticLinkingDescriptor new];
    return self;
}
- (void)setObjectStaticLinkingDescriptor:(MTL4StaticLinkingDescriptor *)objectStaticLinkingDescriptor { _objectStaticLinkingDescriptor = [objectStaticLinkingDescriptor copy] ?: [MTL4StaticLinkingDescriptor new]; }
- (void)setMeshStaticLinkingDescriptor:(MTL4StaticLinkingDescriptor *)meshStaticLinkingDescriptor { _meshStaticLinkingDescriptor = [meshStaticLinkingDescriptor copy] ?: [MTL4StaticLinkingDescriptor new]; }
- (void)setFragmentStaticLinkingDescriptor:(MTL4StaticLinkingDescriptor *)fragmentStaticLinkingDescriptor { _fragmentStaticLinkingDescriptor = [fragmentStaticLinkingDescriptor copy] ?: [MTL4StaticLinkingDescriptor new]; }
- (void)reset { MTLValueReset(self); }
@end

@implementation MTL4PipelineDataSetSerializerDescriptor
MTL_VALUE
@end

@implementation MTL4PipelineOptions
MTL_VALUE
@end

@implementation MTL4PipelineDescriptor
MTL_VALUE
@end

@implementation MTL4RenderPipelineColorAttachmentDescriptor
MTL_VALUE
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _sourceRGBBlendFactor = MTLBlendFactorOne;
    _sourceAlphaBlendFactor = MTLBlendFactorOne;
    _writeMask = MTLColorWriteMaskAll;
    return self;
}
- (void)reset { MTLValueReset(self); }
@end

@implementation MTL4RenderPipelineColorAttachmentDescriptorArray {
    NSMutableDictionary<NSNumber *, MTL4RenderPipelineColorAttachmentDescriptor *> *_elements;
}
MTL_ELEMENTS(MTL4RenderPipelineColorAttachmentDescriptor, 8)
MTL_VALUE
- (void)reset { _elements = nil; }
@end

@implementation MTL4RenderPipelineBinaryFunctionsDescriptor
MTL_VALUE
- (void)reset { MTLValueReset(self); }
@end

@implementation MTL4RenderPipelineDescriptor
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _vertexDescriptor = [MTLVertexDescriptor new];
    _rasterSampleCount = 1;
    _rasterizationEnabled = YES;
    _maxVertexAmplificationCount = 1;
    _colorAttachments = [MTL4RenderPipelineColorAttachmentDescriptorArray new];
    _vertexStaticLinkingDescriptor = [MTL4StaticLinkingDescriptor new];
    _fragmentStaticLinkingDescriptor = [MTL4StaticLinkingDescriptor new];
    return self;
}
- (void)setVertexDescriptor:(MTLVertexDescriptor *)vertexDescriptor { _vertexDescriptor = [vertexDescriptor copy] ?: [MTLVertexDescriptor new]; }
- (void)setVertexStaticLinkingDescriptor:(MTL4StaticLinkingDescriptor *)vertexStaticLinkingDescriptor { _vertexStaticLinkingDescriptor = [vertexStaticLinkingDescriptor copy] ?: [MTL4StaticLinkingDescriptor new]; }
- (void)setFragmentStaticLinkingDescriptor:(MTL4StaticLinkingDescriptor *)fragmentStaticLinkingDescriptor { _fragmentStaticLinkingDescriptor = [fragmentStaticLinkingDescriptor copy] ?: [MTL4StaticLinkingDescriptor new]; }
- (void)reset { MTLValueReset(self); }
@end

@implementation MTL4SpecializedFunctionDescriptor
@end

@implementation MTL4StitchedFunctionDescriptor
@end

@implementation MTL4TileRenderPipelineDescriptor
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _rasterSampleCount = 1;
    _colorAttachments = [MTLTileRenderPipelineColorAttachmentDescriptorArray new];
    _staticLinkingDescriptor = [MTL4StaticLinkingDescriptor new];
    return self;
}
- (void)setStaticLinkingDescriptor:(MTL4StaticLinkingDescriptor *)staticLinkingDescriptor { _staticLinkingDescriptor = [staticLinkingDescriptor copy] ?: [MTL4StaticLinkingDescriptor new]; }
- (void)reset { MTLValueReset(self); }
@end

@implementation MTL4CommitOptions {
    NSMutableArray<MTL4CommitFeedbackHandler> *_handlers;
}
- (void)addFeedbackHandler:(MTL4CommitFeedbackHandler)block {
    if (!_handlers) _handlers = [NSMutableArray array];
    [_handlers addObject:[block copy]];
}
@end

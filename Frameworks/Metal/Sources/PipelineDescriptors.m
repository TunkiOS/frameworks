// What render, compute, tile and mesh pipelines are made of.
#import "Internal.h"

@implementation MTLComputePipelineDescriptor
MTL_VALUE
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _stageInputDescriptor = [MTLStageInputOutputDescriptor new];
    _buffers = [MTLPipelineBufferDescriptorArray new];
    _insertLibraries = @[];
    _preloadedLibraries = @[];
    _linkedFunctions = [MTLLinkedFunctions new];
    _maxCallStackDepth = 1;
    return self;
}
- (void)setStageInputDescriptor:(MTLStageInputOutputDescriptor *)stageInputDescriptor { _stageInputDescriptor = [stageInputDescriptor copy] ?: [MTLStageInputOutputDescriptor new]; }
- (void)setLinkedFunctions:(MTLLinkedFunctions *)linkedFunctions { _linkedFunctions = [linkedFunctions copy] ?: [MTLLinkedFunctions new]; }
- (void)reset { MTLValueReset(self); }
@end

@implementation MTLLinkedFunctions
MTL_VALUE
+ (MTLLinkedFunctions *)linkedFunctions { return [self new]; }
@end

@implementation MTLPipelineBufferDescriptor
MTL_VALUE
@end

@implementation MTLPipelineBufferDescriptorArray {
    NSMutableDictionary<NSNumber *, MTLPipelineBufferDescriptor *> *_elements;
}
MTL_EQUALITY
MTL_ELEMENTS(MTLPipelineBufferDescriptor, 31)
@end

@implementation MTLRenderPipelineColorAttachmentDescriptor
MTL_VALUE
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _sourceRGBBlendFactor = MTLBlendFactorOne;
    _sourceAlphaBlendFactor = MTLBlendFactorOne;
    _writeMask = MTLColorWriteMaskAll;
    return self;
}
@end

@implementation MTLRenderPipelineDescriptor
MTL_VALUE
- (NSUInteger)sampleCount { return self.rasterSampleCount; }
- (void)setSampleCount:(NSUInteger)sampleCount { self.rasterSampleCount = sampleCount; }
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _vertexDescriptor = [MTLVertexDescriptor new];
    _rasterSampleCount = 1;
    _rasterizationEnabled = YES;
    _maxVertexAmplificationCount = 1;
    _colorAttachments = [MTLRenderPipelineColorAttachmentDescriptorArray new];
    _maxTessellationFactor = 16;
    _vertexBuffers = [MTLPipelineBufferDescriptorArray new];
    _fragmentBuffers = [MTLPipelineBufferDescriptorArray new];
    _vertexPreloadedLibraries = @[];
    _fragmentPreloadedLibraries = @[];
    _vertexLinkedFunctions = [MTLLinkedFunctions new];
    _fragmentLinkedFunctions = [MTLLinkedFunctions new];
    _maxVertexCallStackDepth = 1;
    _maxFragmentCallStackDepth = 1;
    return self;
}
- (void)setVertexDescriptor:(MTLVertexDescriptor *)vertexDescriptor { _vertexDescriptor = [vertexDescriptor copy] ?: [MTLVertexDescriptor new]; }
- (void)setVertexLinkedFunctions:(MTLLinkedFunctions *)vertexLinkedFunctions { _vertexLinkedFunctions = [vertexLinkedFunctions copy] ?: [MTLLinkedFunctions new]; }
- (void)setFragmentLinkedFunctions:(MTLLinkedFunctions *)fragmentLinkedFunctions { _fragmentLinkedFunctions = [fragmentLinkedFunctions copy] ?: [MTLLinkedFunctions new]; }
- (void)reset { MTLValueReset(self); }
@end

@implementation MTLRenderPipelineFunctionsDescriptor
MTL_VALUE
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _vertexAdditionalBinaryFunctions = @[];
    _fragmentAdditionalBinaryFunctions = @[];
    _tileAdditionalBinaryFunctions = @[];
    return self;
}
@end

@implementation MTLRenderPipelineColorAttachmentDescriptorArray {
    NSMutableDictionary<NSNumber *, MTLRenderPipelineColorAttachmentDescriptor *> *_elements;
}
MTL_ELEMENTS(MTLRenderPipelineColorAttachmentDescriptor, 8)
@end

@implementation MTLTileRenderPipelineColorAttachmentDescriptor
MTL_VALUE
@end

@implementation MTLTileRenderPipelineColorAttachmentDescriptorArray {
    NSMutableDictionary<NSNumber *, MTLTileRenderPipelineColorAttachmentDescriptor *> *_elements;
}
MTL_ELEMENTS(MTLTileRenderPipelineColorAttachmentDescriptor, 8)
@end

@implementation MTLTileRenderPipelineDescriptor
MTL_VALUE
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _rasterSampleCount = 1;
    _colorAttachments = [MTLTileRenderPipelineColorAttachmentDescriptorArray new];
    _tileBuffers = [MTLPipelineBufferDescriptorArray new];
    _preloadedLibraries = @[];
    _linkedFunctions = [MTLLinkedFunctions new];
    _maxCallStackDepth = 1;
    return self;
}
- (void)setLinkedFunctions:(MTLLinkedFunctions *)linkedFunctions { _linkedFunctions = [linkedFunctions copy] ?: [MTLLinkedFunctions new]; }
- (void)reset { MTLValueReset(self); }
@end

@implementation MTLMeshRenderPipelineDescriptor
MTL_VALUE
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _objectBuffers = [MTLPipelineBufferDescriptorArray new];
    _meshBuffers = [MTLPipelineBufferDescriptorArray new];
    _fragmentBuffers = [MTLPipelineBufferDescriptorArray new];
    _rasterSampleCount = 1;
    _rasterizationEnabled = YES;
    _maxVertexAmplificationCount = 1;
    _colorAttachments = [MTLRenderPipelineColorAttachmentDescriptorArray new];
    _objectLinkedFunctions = [MTLLinkedFunctions new];
    _meshLinkedFunctions = [MTLLinkedFunctions new];
    _fragmentLinkedFunctions = [MTLLinkedFunctions new];
    return self;
}
- (void)setObjectLinkedFunctions:(MTLLinkedFunctions *)objectLinkedFunctions { _objectLinkedFunctions = [objectLinkedFunctions copy] ?: [MTLLinkedFunctions new]; }
- (void)setMeshLinkedFunctions:(MTLLinkedFunctions *)meshLinkedFunctions { _meshLinkedFunctions = [meshLinkedFunctions copy] ?: [MTLLinkedFunctions new]; }
- (void)setFragmentLinkedFunctions:(MTLLinkedFunctions *)fragmentLinkedFunctions { _fragmentLinkedFunctions = [fragmentLinkedFunctions copy] ?: [MTLLinkedFunctions new]; }
- (void)reset { MTLValueReset(self); }
@end

@implementation MTLBufferLayoutDescriptor
MTL_VALUE
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _stepFunction = MTLStepFunctionPerVertex;
    _stepRate = 1;
    return self;
}
@end

@implementation MTLBufferLayoutDescriptorArray {
    NSMutableDictionary<NSNumber *, MTLBufferLayoutDescriptor *> *_elements;
}
MTL_ELEMENTS(MTLBufferLayoutDescriptor, 31)
@end

@implementation MTLAttributeDescriptor
MTL_VALUE
@end

@implementation MTLAttributeDescriptorArray {
    NSMutableDictionary<NSNumber *, MTLAttributeDescriptor *> *_elements;
}
MTL_ELEMENTS(MTLAttributeDescriptor, 31)
@end

@implementation MTLStageInputOutputDescriptor
MTL_VALUE
+ (MTLStageInputOutputDescriptor *)stageInputOutputDescriptor { return [self new]; }
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _layouts = [MTLBufferLayoutDescriptorArray new];
    _attributes = [MTLAttributeDescriptorArray new];
    return self;
}
- (void)reset { MTLValueReset(self); }
@end

@implementation MTLVertexBufferLayoutDescriptor
MTL_VALUE
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _stepFunction = MTLVertexStepFunctionPerVertex;
    _stepRate = 1;
    return self;
}
@end

@implementation MTLVertexBufferLayoutDescriptorArray {
    NSMutableDictionary<NSNumber *, MTLVertexBufferLayoutDescriptor *> *_elements;
}
MTL_ELEMENTS(MTLVertexBufferLayoutDescriptor, 31)
@end

@implementation MTLVertexAttributeDescriptor
MTL_VALUE
@end

@implementation MTLVertexAttributeDescriptorArray {
    NSMutableDictionary<NSNumber *, MTLVertexAttributeDescriptor *> *_elements;
}
MTL_ELEMENTS(MTLVertexAttributeDescriptor, 31)
@end

@implementation MTLVertexDescriptor
MTL_VALUE
+ (MTLVertexDescriptor *)vertexDescriptor { return [self new]; }
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _layouts = [MTLVertexBufferLayoutDescriptorArray new];
    _attributes = [MTLVertexAttributeDescriptorArray new];
    return self;
}
- (void)reset { MTLValueReset(self); }
@end

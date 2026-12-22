// What render, compute, blit and other passes are begun with.
#import "Internal.h"

/// Copies as many positions as were set, which a program that passes any room has to have asked for, and returns how many there are.
static NSUInteger GetSamplePositions(id object, SEL selector, NSData *data, MTLSamplePosition *positions, NSUInteger count) {
    NSUInteger known = data.length / sizeof *positions;
    if (count && count != known) {
        [NSException raise:NSInvalidArgumentException format:@"-[%@ %@]: there are %lu positions, not %lu", [object class], NSStringFromSelector(selector), known, count];
    }
    if (count) memcpy(positions, data.bytes, data.length);
    return known;
}

@implementation MTL4RenderPassDescriptor {
    NSData *_samplePositions;
}
MTL_VALUE
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _colorAttachments = [MTLRenderPassColorAttachmentDescriptorArray new];
    _depthAttachment = [MTLRenderPassDepthAttachmentDescriptor new];
    _stencilAttachment = [MTLRenderPassStencilAttachmentDescriptor new];
    return self;
}
- (void)setDepthAttachment:(MTLRenderPassDepthAttachmentDescriptor *)depthAttachment { _depthAttachment = [depthAttachment copy] ?: [MTLRenderPassDepthAttachmentDescriptor new]; }
- (void)setStencilAttachment:(MTLRenderPassStencilAttachmentDescriptor *)stencilAttachment { _stencilAttachment = [stencilAttachment copy] ?: [MTLRenderPassStencilAttachmentDescriptor new]; }
- (void)setSamplePositions:(const MTLSamplePosition *)positions count:(NSUInteger)count { _samplePositions = count ? [NSData dataWithBytes:positions length:count * sizeof *positions] : nil; }
- (NSUInteger)getSamplePositions:(MTLSamplePosition *)positions count:(NSUInteger)count { return GetSamplePositions(self, _cmd, _samplePositions, positions, count); }
@end

@implementation MTLAccelerationStructurePassSampleBufferAttachmentDescriptor
MTL_VALUE
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _startOfEncoderSampleIndex = MTLCounterDontSample;
    _endOfEncoderSampleIndex = MTLCounterDontSample;
    return self;
}
@end

@implementation MTLAccelerationStructurePassSampleBufferAttachmentDescriptorArray {
    NSMutableDictionary<NSNumber *, MTLAccelerationStructurePassSampleBufferAttachmentDescriptor *> *_elements;
}
MTL_EQUALITY
MTL_ELEMENTS(MTLAccelerationStructurePassSampleBufferAttachmentDescriptor, 4)
@end

@implementation MTLAccelerationStructurePassDescriptor
MTL_VALUE
+ (MTLAccelerationStructurePassDescriptor *)accelerationStructurePassDescriptor { return [self new]; }
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _sampleBufferAttachments = [MTLAccelerationStructurePassSampleBufferAttachmentDescriptorArray new];
    return self;
}
@end

@implementation MTLBlitPassSampleBufferAttachmentDescriptor
MTL_VALUE
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _startOfEncoderSampleIndex = MTLCounterDontSample;
    _endOfEncoderSampleIndex = MTLCounterDontSample;
    return self;
}
@end

@implementation MTLBlitPassSampleBufferAttachmentDescriptorArray {
    NSMutableDictionary<NSNumber *, MTLBlitPassSampleBufferAttachmentDescriptor *> *_elements;
}
MTL_ELEMENTS(MTLBlitPassSampleBufferAttachmentDescriptor, 4)
@end

@implementation MTLBlitPassDescriptor
MTL_VALUE
+ (MTLBlitPassDescriptor *)blitPassDescriptor { return [self new]; }
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _sampleBufferAttachments = [MTLBlitPassSampleBufferAttachmentDescriptorArray new];
    return self;
}
@end

@implementation MTLComputePassSampleBufferAttachmentDescriptor
MTL_VALUE
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _startOfEncoderSampleIndex = MTLCounterDontSample;
    _endOfEncoderSampleIndex = MTLCounterDontSample;
    return self;
}
@end

@implementation MTLComputePassSampleBufferAttachmentDescriptorArray {
    NSMutableDictionary<NSNumber *, MTLComputePassSampleBufferAttachmentDescriptor *> *_elements;
}
MTL_ELEMENTS(MTLComputePassSampleBufferAttachmentDescriptor, 4)
@end

@implementation MTLComputePassDescriptor
MTL_VALUE
+ (MTLComputePassDescriptor *)computePassDescriptor { return [self new]; }
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _sampleBufferAttachments = [MTLComputePassSampleBufferAttachmentDescriptorArray new];
    return self;
}
@end

@implementation MTLRenderPassAttachmentDescriptor
MTL_VALUE
@end

@implementation MTLRenderPassColorAttachmentDescriptor
- (instancetype)init {
    if (!(self = [super init])) return nil;
    self.storeAction = MTLStoreActionStore;
    _clearColor = (MTLClearColor){0, 0, 0, 1};
    return self;
}
@end

@implementation MTLRenderPassDepthAttachmentDescriptor
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _clearDepth = 1;
    self.loadAction = MTLLoadActionClear;
    return self;
}
@end

@implementation MTLRenderPassStencilAttachmentDescriptor
- (instancetype)init {
    if (!(self = [super init])) return nil;
    self.loadAction = MTLLoadActionClear;
    return self;
}
@end

@implementation MTLRenderPassColorAttachmentDescriptorArray {
    NSMutableDictionary<NSNumber *, MTLRenderPassColorAttachmentDescriptor *> *_elements;
}
MTL_ELEMENTS(MTLRenderPassColorAttachmentDescriptor, 8)
@end

@implementation MTLRenderPassSampleBufferAttachmentDescriptor
MTL_VALUE
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _startOfVertexSampleIndex = MTLCounterDontSample;
    _endOfVertexSampleIndex = MTLCounterDontSample;
    _startOfFragmentSampleIndex = MTLCounterDontSample;
    _endOfFragmentSampleIndex = MTLCounterDontSample;
    return self;
}
@end

@implementation MTLRenderPassSampleBufferAttachmentDescriptorArray {
    NSMutableDictionary<NSNumber *, MTLRenderPassSampleBufferAttachmentDescriptor *> *_elements;
}
MTL_ELEMENTS(MTLRenderPassSampleBufferAttachmentDescriptor, 4)
@end

@implementation MTLRenderPassDescriptor {
    NSData *_samplePositions;
}
MTL_VALUE
+ (MTLRenderPassDescriptor *)renderPassDescriptor { return [self new]; }
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _colorAttachments = [MTLRenderPassColorAttachmentDescriptorArray new];
    _depthAttachment = [MTLRenderPassDepthAttachmentDescriptor new];
    _stencilAttachment = [MTLRenderPassStencilAttachmentDescriptor new];
    _sampleBufferAttachments = [MTLRenderPassSampleBufferAttachmentDescriptorArray new];
    return self;
}
- (void)setDepthAttachment:(MTLRenderPassDepthAttachmentDescriptor *)depthAttachment { _depthAttachment = [depthAttachment copy] ?: [MTLRenderPassDepthAttachmentDescriptor new]; }
- (void)setStencilAttachment:(MTLRenderPassStencilAttachmentDescriptor *)stencilAttachment { _stencilAttachment = [stencilAttachment copy] ?: [MTLRenderPassStencilAttachmentDescriptor new]; }
- (void)setSamplePositions:(const MTLSamplePosition *)positions count:(NSUInteger)count { _samplePositions = count ? [NSData dataWithBytes:positions length:count * sizeof *positions] : nil; }
- (NSUInteger)getSamplePositions:(MTLSamplePosition *)positions count:(NSUInteger)count { return GetSamplePositions(self, _cmd, _samplePositions, positions, count); }
@end

@implementation MTLResourceStatePassSampleBufferAttachmentDescriptor
MTL_VALUE
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _startOfEncoderSampleIndex = MTLCounterDontSample;
    _endOfEncoderSampleIndex = MTLCounterDontSample;
    return self;
}
@end

@implementation MTLResourceStatePassSampleBufferAttachmentDescriptorArray {
    NSMutableDictionary<NSNumber *, MTLResourceStatePassSampleBufferAttachmentDescriptor *> *_elements;
}
MTL_ELEMENTS(MTLResourceStatePassSampleBufferAttachmentDescriptor, 4)
@end

@implementation MTLResourceStatePassDescriptor
MTL_VALUE
+ (MTLResourceStatePassDescriptor *)resourceStatePassDescriptor { return [self new]; }
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _sampleBufferAttachments = [MTLResourceStatePassSampleBufferAttachmentDescriptorArray new];
    return self;
}
@end

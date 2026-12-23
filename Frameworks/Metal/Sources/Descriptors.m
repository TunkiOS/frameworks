// What states, resources and queues are made with.
#import "Internal.h"

/// A resource's options are its other modes in one number.
#define MTL_RESOURCE_OPTIONS \
    - (MTLResourceOptions)resourceOptions { \
        return _cpuCacheMode << MTLResourceCPUCacheModeShift | _storageMode << MTLResourceStorageModeShift | _hazardTrackingMode << MTLResourceHazardTrackingModeShift; \
    } \
    - (void)setResourceOptions:(MTLResourceOptions)options { \
        _cpuCacheMode = (options & MTLResourceCPUCacheModeMask) >> MTLResourceCPUCacheModeShift; \
        _storageMode = (options & MTLResourceStorageModeMask) >> MTLResourceStorageModeShift; \
        _hazardTrackingMode = (options & MTLResourceHazardTrackingModeMask) >> MTLResourceHazardTrackingModeShift; \
    }

static MTLTensorExtents *MTLSingleExtent(NSInteger extent) { return [[MTLTensorExtents alloc] initWithRank:1 values:&extent]; }

@implementation MTLCaptureDescriptor
MTL_VALUE
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _destination = MTLCaptureDestinationDeveloperTools;
    return self;
}
@end

@implementation MTLCommandBufferDescriptor
MTL_COPYING
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _retainedReferences = YES;
    return self;
}
@end

@implementation MTLCommandQueueDescriptor
MTL_COPYING
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _maxCommandBufferCount = 64;
    return self;
}
@end

@implementation MTLCounterSampleBufferDescriptor
MTL_VALUE
@end

@implementation MTLStencilDescriptor
MTL_VALUE
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _stencilCompareFunction = MTLCompareFunctionAlways;
    _readMask = UINT32_MAX;
    _writeMask = UINT32_MAX;
    return self;
}
@end

@implementation MTLDepthStencilDescriptor
MTL_VALUE
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _depthCompareFunction = MTLCompareFunctionAlways;
    _frontFaceStencil = [MTLStencilDescriptor new];
    _backFaceStencil = [MTLStencilDescriptor new];
    return self;
}
- (void)setFrontFaceStencil:(MTLStencilDescriptor *)frontFaceStencil { _frontFaceStencil = [frontFaceStencil copy] ?: [MTLStencilDescriptor new]; }
- (void)setBackFaceStencil:(MTLStencilDescriptor *)backFaceStencil { _backFaceStencil = [backFaceStencil copy] ?: [MTLStencilDescriptor new]; }
@end

@implementation MTLArgumentDescriptor
MTL_VALUE
+ (MTLArgumentDescriptor *)argumentDescriptor { return [self new]; }
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _textureType = MTLTextureType2D;
    return self;
}
@end

@implementation MTLHeapDescriptor
MTL_VALUE
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _storageMode = MTLStorageModePrivate;
    _sparsePageSize = MTLSparsePageSize16;
    return self;
}
MTL_RESOURCE_OPTIONS
@end

@implementation MTLIOCommandQueueDescriptor
MTL_VALUE
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _maxCommandBufferCount = 64;
    _priority = MTLIOPriorityNormal;
    return self;
}
@end

@implementation MTLIndirectCommandBufferDescriptor
MTL_VALUE
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _inheritDepthStencilState = YES;
    _inheritDepthBias = YES;
    _inheritDepthClipMode = YES;
    _inheritCullMode = YES;
    _inheritFrontFacingWinding = YES;
    _inheritTriangleFillMode = YES;
    _maxKernelThreadgroupMemoryBindCount = 31;
    return self;
}
@end

@implementation MTLLogStateDescriptor
MTL_VALUE
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _level = MTLLogLevelDebug;
    _bufferSize = 1 << 20;
    return self;
}
@end

@implementation MTLResidencySetDescriptor
MTL_VALUE
@end

@implementation MTLResourceViewPoolDescriptor
MTL_VALUE
@end

@implementation MTLSamplerDescriptor
MTL_VALUE
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _maxAnisotropy = 1;
    _normalizedCoordinates = YES;
    _lodMaxClamp = FLT_MAX;
    return self;
}
@end

@implementation MTLTensorAuxiliaryPlaneDescriptor
MTL_VALUE
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _dataType = MTLTensorDataTypeMetalFloat8UE8M0;
    _blockFactors = MTLSingleExtent(32);
    return self;
}
- (void)setBlockFactors:(MTLTensorExtents *)blockFactors { _blockFactors = [blockFactors copy] ?: MTLSingleExtent(32); }
@end

@implementation MTLTensorDescriptor
MTL_VALUE
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _dimensions = MTLSingleExtent(1);
    _dataType = MTLTensorDataTypeFloat32;
    _usage = MTLTensorUsageCompute | MTLTensorUsageRender;
    return self;
}
MTL_RESOURCE_OPTIONS
- (void)setDimensions:(MTLTensorExtents *)dimensions { _dimensions = [dimensions copy] ?: MTLSingleExtent(1); }
@end

@implementation MTLTextureViewDescriptor
MTL_VALUE
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _pixelFormat = MTLPixelFormatRGBA8Unorm;
    _textureType = MTLTextureType2D;
    _levelRange = _sliceRange = NSMakeRange(0, 1);
    _swizzle = (MTLTextureSwizzleChannels){MTLTextureSwizzleRed, MTLTextureSwizzleGreen, MTLTextureSwizzleBlue, MTLTextureSwizzleAlpha};
    return self;
}
@end

@implementation MTLTextureDescriptor
MTL_VALUE
+ (MTLTextureDescriptor *)texture2DDescriptorWithPixelFormat:(MTLPixelFormat)pixelFormat width:(NSUInteger)width height:(NSUInteger)height mipmapped:(BOOL)mipmapped {
    MTLTextureDescriptor *descriptor = [self new];
    descriptor.pixelFormat = pixelFormat;
    descriptor.width = width;
    descriptor.height = height;
    if (mipmapped) descriptor.mipmapLevelCount = MTLMipmapLevels(width, height, 1);
    return descriptor;
}
+ (MTLTextureDescriptor *)textureCubeDescriptorWithPixelFormat:(MTLPixelFormat)pixelFormat size:(NSUInteger)size mipmapped:(BOOL)mipmapped {
    MTLTextureDescriptor *descriptor = [self texture2DDescriptorWithPixelFormat:pixelFormat width:size height:size mipmapped:mipmapped];
    descriptor.textureType = MTLTextureTypeCube;
    return descriptor;
}
+ (MTLTextureDescriptor *)textureBufferDescriptorWithPixelFormat:(MTLPixelFormat)pixelFormat width:(NSUInteger)width resourceOptions:(MTLResourceOptions)resourceOptions usage:(MTLTextureUsage)usage {
    MTLTextureDescriptor *descriptor = [self texture2DDescriptorWithPixelFormat:pixelFormat width:width height:1 mipmapped:NO];
    descriptor.textureType = MTLTextureTypeTextureBuffer;
    descriptor.resourceOptions = resourceOptions;
    descriptor.usage = usage;
    return descriptor;
}
- (instancetype)init {
    if (!(self = [super init])) return nil;
    _textureType = MTLTextureType2D;
    _pixelFormat = MTLPixelFormatRGBA8Unorm;
    _width = _height = _depth = _mipmapLevelCount = _sampleCount = _arrayLength = 1;
#if TARGET_OS_OSX || TARGET_OS_MACCATALYST
    _storageMode = MTLStorageModeManaged;
#endif
    _usage = MTLTextureUsageShaderRead;
    _allowGPUOptimizedContents = YES;
    _swizzle = (MTLTextureSwizzleChannels){MTLTextureSwizzleRed, MTLTextureSwizzleGreen, MTLTextureSwizzleBlue, MTLTextureSwizzleAlpha};
    return self;
}
MTL_RESOURCE_OPTIONS
@end

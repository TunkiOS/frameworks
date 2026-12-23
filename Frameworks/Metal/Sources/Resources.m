// Buffers, textures, heaps, samplers and states.
#import "Objects.h"

@implementation MetalResource
@synthesize resourceOptions = _resourceOptions, allocatedSize = _allocatedSize;
- (void)takeOptions:(MTLResourceOptions)options length:(NSUInteger)length {
    // QUIRK: what a device makes with the default hazard tracking says it is tracked (seen on macOS 27.0, pinned by the test "a buffer").
    if (!(options & MTLResourceHazardTrackingModeMask)) options |= MTLResourceHazardTrackingModeTracked;
    _resourceOptions = options;
    _allocatedSize = length;
    [self.device allocate:length];
}
- (void)dealloc { [self.device allocate:-(NSInteger)_allocatedSize]; }
- (MTLCPUCacheMode)cpuCacheMode { return (_resourceOptions & MTLResourceCPUCacheModeMask) >> MTLResourceCPUCacheModeShift; }
- (MTLStorageMode)storageMode { return (_resourceOptions & MTLResourceStorageModeMask) >> MTLResourceStorageModeShift; }
- (MTLHazardTrackingMode)hazardTrackingMode { return (_resourceOptions & MTLResourceHazardTrackingModeMask) >> MTLResourceHazardTrackingModeShift; }
// Nothing is purged here.
- (MTLPurgeableState)setPurgeableState:(MTLPurgeableState)state { return MTLPurgeableStateNonVolatile; }
- (void)makeAliasable {}
- (BOOL)isAliasable { return NO; }
- (kern_return_t)setOwnerWithIdentity:(task_id_token_t)identity { return KERN_NOT_SUPPORTED; }
@end

@implementation MetalBuffer
- (void)dealloc { if (_deallocator) _deallocator(); }
- (NSUInteger)length { return _operations->buffer_length ? _operations->buffer_length(_handle) : self.allocatedSize; }
- (void *)contents { return _operations->buffer_contents ? _operations->buffer_contents(_handle) : NULL; }
- (MTLGPUAddress)gpuAddress { return _operations->buffer_gpu_address ? _operations->buffer_gpu_address(_handle) : 0; }
- (void)didModifyRange:(NSRange)range { METAL_CALL(buffer_did_modify_range, _handle, range.location, range.length); }
- (void)addDebugMarker:(NSString *)marker range:(NSRange)range {}
- (void)removeAllDebugMarkers {}
- (id<MTLBuffer>)remoteStorageBuffer { return nil; }
- (MTLBufferSparseTier)sparseBufferTier { return MTLBufferSparseTierNone; }
@end

static const MTLTextureSwizzleChannels Unchanged = {MTLTextureSwizzleRed, MTLTextureSwizzleGreen, MTLTextureSwizzleBlue, MTLTextureSwizzleAlpha};

@implementation MetalTexture {
    TKPMetal_texture_descriptor _description;
    MetalTexture *_parent;
    NSUInteger _level, _slice, _plane;
    IOSurfaceRef _surface;
    BOOL _optimizes;
}
- (instancetype)initWithDevice:(MetalDevice *)device handle:(TKPMetal_handle)handle descriptor:(MTLTextureDescriptor *)descriptor parent:(MetalTexture *)parent {
    if (!(self = [super initWithDevice:device handle:handle release:device->_operations->texture_release])) return nil;
    if (_operations->texture_descriptor_get) _operations->texture_descriptor_get(handle, &_description);
    else if (descriptor) _description = MetalTextureDescription(descriptor);
    _parent = parent;
    _optimizes = descriptor ? descriptor.allowGPUOptimizedContents : parent.allowGPUOptimizedContents;
    // A view has its parent's memory.
    TKPMetal_texture_descriptor size = _description;
    NSUInteger length = parent ? 0 : MTLTextureLength(size.texture_type, size.pixel_format, size.width, size.height, size.depth, size.mipmap_level_count, size.sample_count, size.array_length);
    [self takeOptions:size.resource_options length:length];
    if (descriptor && memcmp(&(MTLTextureSwizzleChannels){descriptor.swizzle.red, descriptor.swizzle.green, descriptor.swizzle.blue, descriptor.swizzle.alpha}, &Unchanged, sizeof Unchanged)) {
        MetalLog(self, @selector(swizzle), @"channels are read in their own order");
    }
    return self;
}
- (void)dealloc { if (_surface) CFRelease(_surface); }

- (MTLTextureType)textureType { return _description.texture_type; }
- (MTLPixelFormat)pixelFormat { return _description.pixel_format; }
- (NSUInteger)width { return _description.width; }
- (NSUInteger)height { return _description.height; }
- (NSUInteger)depth { return _description.depth; }
- (NSUInteger)mipmapLevelCount { return _description.mipmap_level_count; }
- (NSUInteger)sampleCount { return _description.sample_count; }
- (NSUInteger)arrayLength { return _description.array_length; }
- (MTLTextureUsage)usage { return _description.usage; }
- (id<MTLResource>)rootResource { return _parent ? (_parent.rootResource ?: _parent) : nil; }
- (id<MTLTexture>)parentTexture { return _parent; }
- (NSUInteger)parentRelativeLevel { return _level; }
- (NSUInteger)parentRelativeSlice { return _slice; }
- (id<MTLBuffer>)buffer { return nil; }
- (NSUInteger)bufferOffset { return 0; }
- (NSUInteger)bufferBytesPerRow { return 0; }
- (IOSurfaceRef)iosurface { return _surface; }
- (NSUInteger)iosurfacePlane { return _plane; }
- (BOOL)isFramebufferOnly { return NO; }
- (BOOL)allowGPUOptimizedContents { return _optimizes; }
- (MTLTextureCompressionType)compressionType { return MTLTextureCompressionTypeLossless; }
- (MTLTextureSwizzleChannels)swizzle { return Unchanged; }
- (MTLTextureSparseTier)sparseTextureTier { return MTLTextureSparseTierNone; }
- (id<MTLTexture>)remoteStorageTexture { return nil; }
- (float)minLOD { return 0; }
- (MTLResourceID)gpuResourceID {
    return (MTLResourceID){_operations->texture_gpu_resource_id ? _operations->texture_gpu_resource_id(_handle) : 0};
}
- (MTLSharedTextureHandle *)newSharedTextureHandle { return self.shareable ? MTLMakeTextureHandle(self) : nil; }

#pragma mark Contents

static TKPMetalRegion Region(MTLRegion region) {
    return (TKPMetalRegion){{region.origin.x, region.origin.y, region.origin.z}, {region.size.width, region.size.height, region.size.depth}};
}
- (void)replaceRegion:(MTLRegion)region mipmapLevel:(NSUInteger)level slice:(NSUInteger)slice withBytes:(const void *)bytes bytesPerRow:(NSUInteger)bytesPerRow bytesPerImage:(NSUInteger)bytesPerImage {
    NSUInteger length = MTLTransferLength(self.pixelFormat, region.size.width, region.size.height, region.size.depth, bytesPerRow, bytesPerImage);
    METAL_CALL(texture_replace_region, _handle, Region(region), level, slice, bytes, length, bytesPerRow, bytesPerImage);
}
- (void)replaceRegion:(MTLRegion)region mipmapLevel:(NSUInteger)level withBytes:(const void *)bytes bytesPerRow:(NSUInteger)bytesPerRow {
    [self replaceRegion:region mipmapLevel:level slice:0 withBytes:bytes bytesPerRow:bytesPerRow bytesPerImage:0];
}
- (void)getBytes:(void *)bytes bytesPerRow:(NSUInteger)bytesPerRow bytesPerImage:(NSUInteger)bytesPerImage fromRegion:(MTLRegion)region mipmapLevel:(NSUInteger)level slice:(NSUInteger)slice {
    NSUInteger length = MTLTransferLength(self.pixelFormat, region.size.width, region.size.height, region.size.depth, bytesPerRow, bytesPerImage);
    METAL_CALL(texture_get_bytes, _handle, bytes, length, bytesPerRow, bytesPerImage, Region(region), level, slice);
}
- (void)getBytes:(void *)bytes bytesPerRow:(NSUInteger)bytesPerRow fromRegion:(MTLRegion)region mipmapLevel:(NSUInteger)level {
    [self getBytes:bytes bytesPerRow:bytesPerRow bytesPerImage:0 fromRegion:region mipmapLevel:level slice:0];
}

#pragma mark Surfaces

// A surface's memory is the program's and a texture's is the device's, so the pixels are copied: into the texture when it is made,
// and back once work that draws into it is done.

/// What of the texture the surface's plane covers.
- (MTLRegion)_surfaceRegion {
    return MTLRegionMake2D(0, 0, MIN(self.width, IOSurfaceGetWidthOfPlane(_surface, _plane)), MIN(self.height, IOSurfaceGetHeightOfPlane(_surface, _plane)));
}
- (void)takeSurface:(IOSurfaceRef)surface plane:(NSUInteger)plane {
    _surface = (IOSurfaceRef)CFRetain(surface);
    _plane = plane;
    IOSurfaceLock(surface, kIOSurfaceLockReadOnly, NULL);
    [self replaceRegion:[self _surfaceRegion] mipmapLevel:0 withBytes:IOSurfaceGetBaseAddressOfPlane(surface, plane) bytesPerRow:IOSurfaceGetBytesPerRowOfPlane(surface, plane)];
    IOSurfaceUnlock(surface, kIOSurfaceLockReadOnly, NULL);
}
- (void)storeToSurface {
    if (_parent) [_parent storeToSurface];
    if (!_surface) return;
    IOSurfaceLock(_surface, 0, NULL);
    [self getBytes:IOSurfaceGetBaseAddressOfPlane(_surface, _plane) bytesPerRow:IOSurfaceGetBytesPerRowOfPlane(_surface, _plane) fromRegion:[self _surfaceRegion] mipmapLevel:0];
    IOSurfaceUnlock(_surface, 0, NULL);
}

#pragma mark Views

- (id<MTLTexture>)newTextureViewWithPixelFormat:(MTLPixelFormat)pixelFormat {
    BOOL isCube = self.textureType == MTLTextureTypeCube || self.textureType == MTLTextureTypeCubeArray;
    return [self newTextureViewWithPixelFormat:pixelFormat textureType:self.textureType levels:NSMakeRange(0, self.mipmapLevelCount) slices:NSMakeRange(0, self.arrayLength * (isCube ? 6 : 1))];
}
- (id<MTLTexture>)newTextureViewWithPixelFormat:(MTLPixelFormat)pixelFormat textureType:(MTLTextureType)textureType levels:(NSRange)levels slices:(NSRange)slices {
    TKPMetal_handle handle = METAL_CALL(texture_new_view, _handle, (uint32_t)pixelFormat, (uint32_t)textureType, levels.location, levels.length, slices.location, slices.length);
    if (!handle) return nil;
    MetalTexture *view = [[MetalTexture alloc] initWithDevice:self.device handle:handle descriptor:nil parent:self];
    view->_level = levels.location;
    view->_slice = slices.location;
    return view;
}
- (id<MTLTexture>)newTextureViewWithPixelFormat:(MTLPixelFormat)pixelFormat textureType:(MTLTextureType)textureType levels:(NSRange)levels slices:(NSRange)slices swizzle:(MTLTextureSwizzleChannels)swizzle {
    if (memcmp(&swizzle, &Unchanged, sizeof swizzle)) MetalLog(self, _cmd, @"channels are read in their own order");
    return [self newTextureViewWithPixelFormat:pixelFormat textureType:textureType levels:levels slices:slices];
}
- (id<MTLTexture>)newTextureViewWithDescriptor:(MTLTextureViewDescriptor *)descriptor {
    return [self newTextureViewWithPixelFormat:descriptor.pixelFormat textureType:descriptor.textureType levels:descriptor.levelRange slices:descriptor.sliceRange swizzle:descriptor.swizzle];
}
@end

// The platform library gives every resource memory of its own, so a heap only counts what is made from it.
@implementation MetalHeap {
    NSHashTable<id<MTLResource>> *_made;
    MTLHeapDescriptor *_descriptor;
}
- (instancetype)initWithDevice:(MetalDevice *)device descriptor:(MTLHeapDescriptor *)descriptor {
    if (!(self = [super initWithDevice:device handle:NULL release:NULL])) return nil;
    _descriptor = [descriptor copy];
    _made = [NSHashTable weakObjectsHashTable];
    return self;
}
- (NSUInteger)size { return _descriptor.size; }
- (NSUInteger)allocatedSize { return _descriptor.size; }
- (NSUInteger)currentAllocatedSize { return _descriptor.size; }
- (MTLResourceOptions)resourceOptions { return _descriptor.resourceOptions; }
- (MTLCPUCacheMode)cpuCacheMode { return _descriptor.cpuCacheMode; }
- (MTLStorageMode)storageMode { return _descriptor.storageMode; }
- (MTLHazardTrackingMode)hazardTrackingMode { return _descriptor.hazardTrackingMode ?: MTLHazardTrackingModeUntracked; }
- (MTLHeapType)type { return _descriptor.type; }
- (NSArray<id<MTLResource>> *)resources { @synchronized (_made) { return _made.allObjects; } }
- (NSUInteger)usedSize {
    NSUInteger used = 0;
    for (id<MTLResource> resource in self.resources) used += (resource.allocatedSize + 255) & ~255ul;
    return used;
}
- (NSUInteger)maxAvailableSizeWithAlignment:(NSUInteger)alignment { return self.size - MIN(self.usedSize, self.size); }
- (MTLPurgeableState)setPurgeableState:(MTLPurgeableState)state { return MTLPurgeableStateNonVolatile; }

- (id)_add:(id)made offset:(NSUInteger)offset {
    MetalResource *resource = made;
    if (!resource) return nil;
    resource.heap = self;
    resource.heapOffset = offset;
    @synchronized (_made) { [_made addObject:made]; }
    return made;
}
- (BOOL)_hasRoomFor:(NSUInteger)length { return _descriptor.type == MTLHeapTypePlacement || length <= [self maxAvailableSizeWithAlignment:1]; }
- (id<MTLBuffer>)newBufferWithLength:(NSUInteger)length options:(MTLResourceOptions)options {
    return [self _hasRoomFor:length] ? [self newBufferWithLength:length options:options offset:self.usedSize] : nil;
}
- (id<MTLBuffer>)newBufferWithLength:(NSUInteger)length options:(MTLResourceOptions)options offset:(NSUInteger)offset {
    return [self _add:[self.device newBufferWithLength:length options:options] offset:offset];
}
- (id<MTLTexture>)newTextureWithDescriptor:(MTLTextureDescriptor *)descriptor {
    return [self _hasRoomFor:[self.device heapTextureSizeAndAlignWithDescriptor:descriptor].size] ? [self newTextureWithDescriptor:descriptor offset:self.usedSize] : nil;
}
- (id<MTLTexture>)newTextureWithDescriptor:(MTLTextureDescriptor *)descriptor offset:(NSUInteger)offset {
    return [self _add:[self.device newTextureWithDescriptor:descriptor] offset:offset];
}
@end

@implementation MetalSampler
- (MTLResourceID)gpuResourceID {
    return (MTLResourceID){_operations->sampler_state_gpu_resource_id ? _operations->sampler_state_gpu_resource_id(_handle) : 0};
}
@end

@implementation MetalDepthStencil
- (MTLResourceID)gpuResourceID { return (MTLResourceID){0}; }
@end

// The platform library keeps what encoders do in order, so that fences have nothing to do.
@implementation MetalFence
@end

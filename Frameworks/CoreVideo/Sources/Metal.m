// CVMetalTexture and CVMetalBuffer: Metal's views of the memory of pixel buffers.
#import "Internal.h"
#import <Metal/Metal.h>

#pragma mark Textures

HIDDEN @interface CVXMetalTexture : CVXImage
@end

@implementation CVXMetalTexture {
    @public
    id<MTLTexture> _texture;
    // Its memory is the texture's.
    CVXPixelBuffer *_source;
}
+ (CFTypeID)typeID {
    static CFTypeID type;
    return CVXType("CVMetalTexture", &type);
}
- (CGSize)encodedSize { return CGSizeMake(_texture.width, _texture.height); }

// QUIRK: a texture without attachments has no dictionaries of them, where a pixel buffer has empty ones. Observed on macOS 27.0;
// testMetalTextures pins it.
- (NSDictionary *)attachmentsForMode:(CVAttachmentMode)mode {
    NSDictionary *attachments = [super attachmentsForMode:mode];
    return attachments.count ? attachments : nil;
}
@end

HIDDEN @interface CVXMetalTextureCache : NSObject
@end

@implementation CVXMetalTextureCache {
    @public
    id<MTLDevice> _device;
    NSDictionary *_textureAttributes;
}
- (CFTypeID)_cfTypeID { return CVMetalTextureCacheGetTypeID(); }
@end

NS_RETURNS_RETAINED static CVXMetalTexture *Texture(CVMetalTextureRef texture) { return CVXObject(texture, CVXMetalTexture.class); }

CFTypeID CVMetalTextureGetTypeID(void) { return CVXMetalTexture.typeID; }
CFTypeID CVMetalTextureCacheGetTypeID(void) {
    static CFTypeID type;
    return CVXType("CVMetalTextureCache", &type);
}

id<MTLTexture> CVMetalTextureGetTexture(CVMetalTextureRef texture) {
    CVXMetalTexture *object = Texture(texture);
    return object ? object->_texture : nil;
}

Boolean CVMetalTextureIsFlipped(CVMetalTextureRef texture) { return Texture(texture).isFlipped; }

// QUIRK: these are the corners of the whole texture, whatever aperture the picture has. Observed on macOS 27.0; testMetalTextures
// pins it.
void CVMetalTextureGetCleanTexCoords(CVMetalTextureRef texture, float lowerLeft[2], float lowerRight[2], float upperRight[2], float upperLeft[2]) {
    lowerLeft[0] = upperLeft[0] = 0;
    lowerRight[0] = upperRight[0] = 1;
    lowerLeft[1] = lowerRight[1] = 1;
    upperLeft[1] = upperRight[1] = 0;
}

CVReturn CVMetalTextureCacheCreate(CFAllocatorRef allocator, CFDictionaryRef attributes, id<MTLDevice> device, CFDictionaryRef textureAttributes,
                                   CVMetalTextureCacheRef *out) {
    if (!out || !device) return kCVReturnInvalidArgument;
    CVXMetalTextureCache *cache = [CVXMetalTextureCache new];
    cache->_device = device;
    cache->_textureAttributes = [(__bridge NSDictionary *)textureAttributes copy];
    *out = (CVMetalTextureCacheRef)CFBridgingRetain(cache);
    return kCVReturnSuccess;
}

CVReturn CVMetalTextureCacheCreateTextureFromImage(CFAllocatorRef allocator, CVMetalTextureCacheRef cache, CVImageBufferRef image,
                                                   CFDictionaryRef textureAttributes, MTLPixelFormat format, size_t width, size_t height,
                                                   size_t plane, CVMetalTextureRef *out) {
    CVXMetalTextureCache *object = (__bridge id)cache;
    CVXPixelBuffer *buffer = CVXPixelBufferOf(image);
    if (![object isKindOfClass:CVXMetalTextureCache.class] || !buffer || !out || !width || !height || plane >= MAX(buffer.planeCount, 1))
        return kCVReturnInvalidArgument;
    *out = NULL;
    // QUIRK: the error for memory that isn't a surface is this one, not kCVReturnPixelBufferNotMetalCompatible. Observed on macOS 27.0;
    // testMetalTextures pins it.
    if (!buffer.surface) return kCVReturnError;
    NSInteger pixel = [CVXRules bytesPerPixelOfMetalFormat:format];
    if (!pixel || width > CVPixelBufferGetBytesPerRowOfPlane(image, plane) / pixel || height > CVPixelBufferGetHeightOfPlane(image, plane)
        || (NSUInteger)pixel * CVPixelBufferGetWidthOfPlane(image, plane) > CVPixelBufferGetBytesPerRowOfPlane(image, plane)
        || pixel != IOSurfaceGetBytesPerElementOfPlane(buffer.surface, plane) / (NSInteger)IOSurfaceGetElementWidthOfPlane(buffer.surface, plane))
        return kCVReturnPixelBufferNotMetalCompatible;
    NSDictionary *attributes = (__bridge NSDictionary *)textureAttributes ?: object->_textureAttributes;
    NSNumber *usage = attributes[(id)kCVMetalTextureUsage], *storage = attributes[(id)kCVMetalTextureStorageMode];
    MTLTextureDescriptor *descriptor = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:format width:width height:height mipmapped:NO];
    descriptor.usage = usage ? usage.unsignedIntegerValue
                             : MTLTextureUsageShaderRead | MTLTextureUsageShaderWrite | MTLTextureUsageRenderTarget | MTLTextureUsagePixelFormatView;
#if TARGET_OS_OSX
    descriptor.storageMode = storage ? storage.unsignedIntegerValue : MTLStorageModeManaged;
#else
    descriptor.storageMode = storage ? storage.unsignedIntegerValue : MTLStorageModeShared;
#endif
    id<MTLTexture> texture = [object->_device newTextureWithDescriptor:descriptor iosurface:buffer.surface plane:plane];
    if (!texture) return kCVReturnPixelBufferNotMetalCompatible;
    CVXMetalTexture *result = [CVXMetalTexture new];
    result->_texture = texture;
    result->_source = buffer;
    *out = (CVMetalTextureRef)CFBridgingRetain(result);
    return kCVReturnSuccess;
}

// A texture is only a view, which is made each time, so the cache has nothing to let go.
void CVMetalTextureCacheFlush(CVMetalTextureCacheRef cache, CVOptionFlags options) {}

#pragma mark Buffers

HIDDEN @interface CVXMetalBuffer : CVXBuffer
@end

@implementation CVXMetalBuffer {
    @public
    id<MTLBuffer> _buffer;
}
+ (CFTypeID)typeID {
    static CFTypeID type;
    return CVXType("CVMetalBuffer", &type);
}
@end

HIDDEN @interface CVXMetalBufferCache : NSObject
@end

@implementation CVXMetalBufferCache {
    @public
    id<MTLDevice> _device;
}
- (CFTypeID)_cfTypeID { return CVMetalBufferCacheGetTypeID(); }
@end

CFTypeID CVMetalBufferGetTypeID(void) { return CVXMetalBuffer.typeID; }
CFTypeID CVMetalBufferCacheGetTypeID(void) {
    static CFTypeID type;
    return CVXType("CVMetalBufferCache", &type);
}

id<MTLBuffer> CVMetalBufferGetBuffer(CVMetalBufferRef buffer) {
    CVXMetalBuffer *object = (__bridge id)buffer;
    return [object isKindOfClass:CVXMetalBuffer.class] ? object->_buffer : nil;
}

CVReturn CVMetalBufferCacheCreate(CFAllocatorRef allocator, CFDictionaryRef attributes, id<MTLDevice> device, CVMetalBufferCacheRef *out) {
    if (!out || !device) return kCVReturnInvalidArgument;
    CVXMetalBufferCache *cache = [CVXMetalBufferCache new];
    cache->_device = device;
    *out = (CVMetalBufferCacheRef)CFBridgingRetain(cache);
    return kCVReturnSuccess;
}

CVReturn CVMetalBufferCacheCreateBufferFromImage(CFAllocatorRef allocator, CVMetalBufferCacheRef cache, CVImageBufferRef image, CVMetalBufferRef *out) {
    CVXMetalBufferCache *object = (__bridge id)cache;
    CVXPixelBuffer *source = CVXPixelBufferOf(image);
    if (![object isKindOfClass:CVXMetalBufferCache.class] || !source || !out) return kCVReturnInvalidArgument;
    *out = NULL;
    if (!source.surface) return kCVReturnPixelBufferNotMetalCompatible;
    // Metal takes whole pages, and the memory of a surface is some.
    size_t page = getpagesize();
    uintptr_t first = (uintptr_t)IOSurfaceGetBaseAddress(source.surface), start = first / page * page;
    size_t length = (first - start + IOSurfaceGetAllocSize(source.surface) + page - 1) / page * page;
    id<MTLBuffer> buffer = [object->_device newBufferWithBytesNoCopy:(void *)start length:length options:MTLResourceStorageModeShared
                                                         deallocator:^(void *pointer, NSUInteger size) { (void)source; }];
    if (!buffer) return kCVReturnPixelBufferNotMetalCompatible;
    CVXMetalBuffer *result = [CVXMetalBuffer new];
    result->_buffer = buffer;
    *out = (CVMetalBufferRef)CFBridgingRetain(result);
    return kCVReturnSuccess;
}

void CVMetalBufferCacheFlush(CVMetalBufferCacheRef cache, CVOptionFlags options) {}

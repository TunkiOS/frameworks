// CVOpenGLTexture and CVOpenGLBuffer: OpenGL's views of pictures.
#import "Internal.h"
#if TARGET_OS_OSX || TARGET_OS_MACCATALYST
#import <OpenGL/CGLIOSurface.h>
#import <OpenGL/OpenGL.h>
#import <OpenGL/gl.h>
#import <OpenGL/glext.h>

#pragma clang diagnostic ignored "-Wdeprecated-declarations"

static CFTypeID CacheType(void) {
    static CFTypeID type;
    return CVXType("CVOpenGLTextureCache", &type);
}

HIDDEN @interface CVXOpenGLTextureCache : NSObject
@end

@implementation CVXOpenGLTextureCache {
    @public
    CGLContextObj _context;
}
- (CFTypeID)_cfTypeID { return CacheType(); }
- (void)dealloc { CGLReleaseContext(_context); }

/// Runs a block with the cache's context as the thread's.
- (void)perform:(void(NS_NOESCAPE ^)(void))block {
    CGLContextObj old = CGLGetCurrentContext();
    CGLLockContext(_context);
    if (old != _context) CGLSetCurrentContext(_context);
    block();
    if (old != _context) CGLSetCurrentContext(old);
    CGLUnlockContext(_context);
}
@end

HIDDEN @interface CVXOpenGLTexture : CVXImage
@end

@implementation CVXOpenGLTexture {
    @public
    CVXOpenGLTextureCache *_cache;
    CVXPixelBuffer *_source;
    GLuint _name;
    CGRect _clean;
}
+ (CFTypeID)typeID {
    static CFTypeID type;
    return CVXType("CVOpenGLTexture", &type);
}
- (CGSize)encodedSize { return _source.encodedSize; }

- (void)dealloc {
    GLuint name = _name;
    if (name) [_cache perform:^{ glDeleteTextures(1, &name); }];
}
@end

NS_RETURNS_RETAINED static CVXOpenGLTexture *Texture(CVOpenGLTextureRef texture) { return CVXObject(texture, CVXOpenGLTexture.class); }

CFTypeID CVOpenGLTextureGetTypeID(void) { return CVXOpenGLTexture.typeID; }
CVOpenGLTextureRef CVOpenGLTextureRetain(CVOpenGLTextureRef texture) { return CVBufferRetain(texture); }
void CVOpenGLTextureRelease(CVOpenGLTextureRef texture) { CVBufferRelease(texture); }
GLenum CVOpenGLTextureGetTarget(CVOpenGLTextureRef texture) { return Texture(texture) ? GL_TEXTURE_RECTANGLE_ARB : 0; }
Boolean CVOpenGLTextureIsFlipped(CVOpenGLTextureRef texture) { return Texture(texture).isFlipped; }

GLuint CVOpenGLTextureGetName(CVOpenGLTextureRef texture) {
    CVXOpenGLTexture *object = Texture(texture);
    return object ? object->_name : 0;
}

// The corners are in pixels, as the target wants them, and the first row of the texture is the top one.
void CVOpenGLTextureGetCleanTexCoords(CVOpenGLTextureRef texture, GLfloat lowerLeft[2], GLfloat lowerRight[2], GLfloat upperRight[2],
                                      GLfloat upperLeft[2]) {
    CVXOpenGLTexture *object = Texture(texture);
    CGRect clean = object ? object->_clean : CGRectZero;
    CGFloat height = object.encodedSize.height;
    lowerLeft[0] = upperLeft[0] = CGRectGetMinX(clean);
    lowerRight[0] = upperRight[0] = CGRectGetMaxX(clean);
    lowerLeft[1] = lowerRight[1] = height - CGRectGetMinY(clean);
    upperLeft[1] = upperRight[1] = height - CGRectGetMaxY(clean);
}

CFTypeID CVOpenGLTextureCacheGetTypeID(void) { return CacheType(); }

CVOpenGLTextureCacheRef CVOpenGLTextureCacheRetain(CVOpenGLTextureCacheRef cache) { return cache ? (CVOpenGLTextureCacheRef)CFRetain(cache) : NULL; }

void CVOpenGLTextureCacheRelease(CVOpenGLTextureCacheRef cache) {
    if (cache) CFRelease(cache);
}

CVReturn CVOpenGLTextureCacheCreate(CFAllocatorRef allocator, CFDictionaryRef attributes, CGLContextObj context, CGLPixelFormatObj format,
                                    CFDictionaryRef textureAttributes, CVOpenGLTextureCacheRef *out) {
    if (!out || !context) return kCVReturnInvalidArgument;
    CVXOpenGLTextureCache *cache = [CVXOpenGLTextureCache new];
    cache->_context = CGLRetainContext(context);
    *out = (CVOpenGLTextureCacheRef)CFBridgingRetain(cache);
    return kCVReturnSuccess;
}

CVReturn CVOpenGLTextureCacheCreateTextureFromImage(CFAllocatorRef allocator, CVOpenGLTextureCacheRef cache, CVImageBufferRef image,
                                                    CFDictionaryRef attributes, CVOpenGLTextureRef *out) {
    CVXOpenGLTextureCache *object = (__bridge id)cache;
    CVXPixelBuffer *buffer = CVXPixelBufferOf(image);
    if (![object isKindOfClass:CVXOpenGLTextureCache.class] || !buffer || !out) return kCVReturnInvalidArgument;
    *out = NULL;
    NSDictionary *details = [CVXFormat formatForCode:buffer.code].details;
    NSNumber *format = details[(id)kCVPixelFormatOpenGLFormat], *internalFormat = details[(id)kCVPixelFormatOpenGLInternalFormat];
    NSNumber *type = details[(id)kCVPixelFormatOpenGLType], *bits = details[(id)kCVPixelFormatBitsPerBlock];
    if (!format || !internalFormat || !type || buffer.isPlanar) return kCVReturnPixelBufferNotOpenGLCompatible;

    CVXOpenGLTexture *texture = [CVXOpenGLTexture new];
    texture->_cache = object;
    texture->_source = buffer;
    texture->_clean = CVImageBufferGetCleanRect(image);
    // OpenGL can't tell of a texture that has two pixels with colors in common, so those of such pictures are a copy in RGBA.
    BOOL hasPairs = format.unsignedIntValue == GL_YCBCR_422_APPLE;
    GLenum inside = hasPairs ? GL_RGBA8 : internalFormat.unsignedIntValue;
    [object perform:^{
        GLsizei width = (GLsizei)buffer.width, height = (GLsizei)buffer.height;
        GLint bound = 0;
        glGetIntegerv(GL_TEXTURE_BINDING_RECTANGLE_ARB, &bound);
        glGenTextures(1, &texture->_name);
        glBindTexture(GL_TEXTURE_RECTANGLE_ARB, texture->_name);
        BOOL isShared = !hasPairs && buffer.surface && [details[@"IOSurfaceOpenGLTextureCompatibility"] boolValue]
            && CGLTexImageIOSurface2D(object->_context, GL_TEXTURE_RECTANGLE_ARB, inside, width, height, format.unsignedIntValue,
                                      type.unsignedIntValue, buffer.surface, 0) == kCGLNoError;
        if (!isShared && [buffer lock:kCVPixelBufferLock_ReadOnly] == kCVReturnSuccess) {
            // OpenGL gets a copy. A block of two pixels is half as many bytes for one.
            NSInteger blockWidth = MAX([details[(id)kCVPixelFormatBlockWidth] integerValue], 1);
            GLint alignment, length;
            glGetIntegerv(GL_UNPACK_ALIGNMENT, &alignment);
            glGetIntegerv(GL_UNPACK_ROW_LENGTH, &length);
            glPixelStorei(GL_UNPACK_ALIGNMENT, 1);
            glPixelStorei(GL_UNPACK_ROW_LENGTH, (GLint)(buffer.bytesPerRow * 8 * blockWidth / MAX(bits.integerValue, 1)));
            glTexImage2D(GL_TEXTURE_RECTANGLE_ARB, 0, (GLint)inside, width, height, 0, format.unsignedIntValue, type.unsignedIntValue,
                         buffer.base);
            glPixelStorei(GL_UNPACK_ALIGNMENT, alignment);
            glPixelStorei(GL_UNPACK_ROW_LENGTH, length);
            [buffer unlock:kCVPixelBufferLock_ReadOnly];
        }
        // There are no smaller copies of the picture for the standard filter.
        glTexParameteri(GL_TEXTURE_RECTANGLE_ARB, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
        glBindTexture(GL_TEXTURE_RECTANGLE_ARB, (GLuint)bound);
    }];
    *out = (CVOpenGLTextureRef)CFBridgingRetain(texture);
    return kCVReturnSuccess;
}

// Every texture is made when it is asked for, so the cache has nothing to let go.
void CVOpenGLTextureCacheFlush(CVOpenGLTextureCacheRef cache, CVOptionFlags options) {}

#pragma mark Buffers

// QUIRK: there are no OpenGL buffers: creating one fails, alone and from a pool, though a pool can be created. Observed on macOS 27.0;
// testOpenGLBuffers pins it.
CVReturn CVOpenGLBufferCreate(CFAllocatorRef allocator, size_t width, size_t height, CFDictionaryRef attributes, CVOpenGLBufferRef *out) {
    if (!out) return kCVReturnInvalidArgument;
    *out = NULL;
    return kCVReturnError;
}

CFTypeID CVOpenGLBufferGetTypeID(void) {
    static CFTypeID type;
    return CVXType("CVOpenGLBuffer", &type);
}
CFDictionaryRef CVOpenGLBufferGetAttributes(CVOpenGLBufferRef buffer) { return NULL; }
CVReturn CVOpenGLBufferAttach(CVOpenGLBufferRef buffer, CGLContextObj context, GLenum face, GLint level, GLint screen) { return kCVReturnInvalidArgument; }
CVOpenGLBufferRef CVOpenGLBufferRetain(CVOpenGLBufferRef buffer) { return CVBufferRetain(buffer); }
void CVOpenGLBufferRelease(CVOpenGLBufferRef buffer) { CVBufferRelease(buffer); }

static CFTypeID PoolType(void) {
    static CFTypeID type;
    return CVXType("CVOpenGLBufferPool", &type);
}

HIDDEN @interface CVXOpenGLBufferPool : NSObject
@end

@implementation CVXOpenGLBufferPool {
    @public
    NSDictionary *_attributes, *_bufferAttributes;
}
- (CFTypeID)_cfTypeID { return PoolType(); }
@end

NS_RETURNS_RETAINED static CVXOpenGLBufferPool *Pool(CVOpenGLBufferPoolRef pool) { return CVXObject(pool, CVXOpenGLBufferPool.class); }

CFTypeID CVOpenGLBufferPoolGetTypeID(void) { return PoolType(); }
CVOpenGLBufferPoolRef CVOpenGLBufferPoolRetain(CVOpenGLBufferPoolRef pool) { return pool ? (CVOpenGLBufferPoolRef)CFRetain(pool) : NULL; }

void CVOpenGLBufferPoolRelease(CVOpenGLBufferPoolRef pool) {
    if (pool) CFRelease(pool);
}

CVReturn CVOpenGLBufferPoolCreate(CFAllocatorRef allocator, CFDictionaryRef attributes, CFDictionaryRef bufferAttributes, CVOpenGLBufferPoolRef *out) {
    if (!out || !bufferAttributes) return kCVReturnInvalidArgument;
    CVXOpenGLBufferPool *pool = [CVXOpenGLBufferPool new];
    pool->_attributes = [(__bridge NSDictionary *)attributes copy];
    pool->_bufferAttributes = [(__bridge NSDictionary *)bufferAttributes copy];
    *out = (CVOpenGLBufferPoolRef)CFBridgingRetain(pool);
    return kCVReturnSuccess;
}

CFDictionaryRef CVOpenGLBufferPoolGetAttributes(CVOpenGLBufferPoolRef pool) {
    CVXOpenGLBufferPool *object = Pool(pool);
    return object ? (__bridge CFDictionaryRef)object->_attributes : NULL;
}

CFDictionaryRef CVOpenGLBufferPoolGetOpenGLBufferAttributes(CVOpenGLBufferPoolRef pool) {
    CVXOpenGLBufferPool *object = Pool(pool);
    return object ? (__bridge CFDictionaryRef)object->_bufferAttributes : NULL;
}

CVReturn CVOpenGLBufferPoolCreateOpenGLBuffer(CFAllocatorRef allocator, CVOpenGLBufferPoolRef pool, CVOpenGLBufferRef *out) {
    return Pool(pool) ? CVOpenGLBufferCreate(allocator, 0, 0, NULL, out) : kCVReturnInvalidArgument;
}
#endif

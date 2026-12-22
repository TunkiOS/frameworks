#import <TargetConditionals.h>
#if TARGET_OS_OSX
#define GL_SILENCE_DEPRECATION 1
#import <AppKit/AppKit.h>
#import <OpenGL/OpenGL.h>
#import <OpenGL/gl.h>
#import <objc/runtime.h>

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-implementations"
#pragma clang diagnostic ignored "-Wdeprecated-declarations"

NS_ASSUME_NONNULL_BEGIN

@interface NSOpenGLPixelFormat (AppKitOpenGLEntries)
- (void)_appKitForgetFormat;
@end

@interface NSOpenGLPixelBuffer (AppKitOpenGLEntries)
- (void)_appKitSetTextureTarget:(GLenum)target textureInternalFormat:(GLenum)format textureMaxMipMapLevel:(GLint)maxLevel pixelsWide:(GLsizei)pixelsWide pixelsHigh:(GLsizei)pixelsHigh;
@end

@interface NSOpenGLContext (AppKitOpenGLEntries)
+ (nullable NSOpenGLContext *)_appKitContextForCGLContext:(CGLContextObj)context;
- (void)_appKitAdoptCGLContext:(CGLContextObj)context;
@property (nullable, readonly) NSOpenGLPixelBuffer *_appKitPixelBuffer;
@property (readonly) GLenum _appKitPixelBufferFace;
@property (readonly) GLint _appKitPixelBufferLevel;
- (void)_appKitForgetDrawable;
@end

// MARK: Pixel formats

static char AttributeDataKey;

/// The archive's key for the attribute data.
static NSString *const PixelAttributesKey = @"NSPixelAttributes";

/// The attributes in the data, up to and with a zero terminator, which is
/// added when the data has none.
static NSData *TerminatedAttributes(NSData *_Nullable data) {
    NSUInteger count = data.length / sizeof(NSOpenGLPixelFormatAttribute);
    NSMutableData *list = [NSMutableData dataWithBytes:data.bytes length:count * sizeof(NSOpenGLPixelFormatAttribute)];
    const NSOpenGLPixelFormatAttribute *values = list.bytes;
    for (NSUInteger i = 0; i < count; i++) {
        if (values[i] == 0) return [list subdataWithRange:NSMakeRange(0, (i + 1) * sizeof(NSOpenGLPixelFormatAttribute))];
    }
    NSOpenGLPixelFormatAttribute zero = 0;
    [list appendBytes:&zero length:sizeof zero];
    return list;
}

/// The attribute values with their byte order swapped between native and big-endian.
static NSData *SwappedAttributes(NSData *data) {
    NSMutableData *swapped = [data mutableCopy];
    uint32_t *values = swapped.mutableBytes;
    for (NSUInteger i = 0; i < swapped.length / sizeof(uint32_t); i++) values[i] = CFSwapInt32HostToBig(values[i]);
    return swapped;
}

@implementation NSOpenGLPixelFormat (NSOpenGLPixelFormatData)

// QUIRK: attributes no renderer has still make a format, one with no Core
// OpenGL format; nil data asks for no attributes at all (macOS 27.0.1).
// Pinned by OpenGLServicesTests.
- (nullable id)initWithData:(null_unspecified NSData *)attribs {
    NSData *list = TerminatedAttributes(attribs);
    // A failed initializer frees the object, so a second one is made for the
    // format with nothing.
    Class formatClass = [self class];
    NSOpenGLPixelFormat *format = [self initWithAttributes:list.bytes];
    if (format == nil) {
        NSOpenGLPixelFormatAttribute none = 0;
        format = [[formatClass alloc] initWithAttributes:&none];
        [format _appKitForgetFormat];
    }
    [format setAttributes:attribs];
    return format;
}

- (null_unspecified NSData *)attributes {
    return objc_getAssociatedObject(self, &AttributeDataKey);
}

- (void)setAttributes:(null_unspecified NSData *)attribs {
    objc_setAssociatedObject(self, &AttributeDataKey, [attribs copy], OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (void)encodeWithCoder:(NSCoder *)coder {
    NSData *attributes = self.attributes;
    NSData *archived = attributes != nil ? SwappedAttributes(attributes) : nil;
    if (coder.allowsKeyedCoding) {
        [coder encodeObject:archived forKey:PixelAttributesKey];
    } else {
        [coder encodeObject:archived];
    }
}

- (nullable instancetype)initWithCoder:(NSCoder *)coder {
    NSData *archived = coder.allowsKeyedCoding ? [coder decodeObjectOfClass:[NSData class] forKey:PixelAttributesKey] : [coder decodeObject];
    return [self initWithData:archived != nil ? SwappedAttributes(archived) : nil];
}

@end

// MARK: Pixel buffers

/// Holds a Core OpenGL pixel buffer for its owner, releasing it with the owner.
@interface AppKitPixelBufferHolder : NSObject {
@public
    CGLPBufferObj pbuffer;
}
@end

@implementation AppKitPixelBufferHolder
- (void)dealloc {
    if (pbuffer != NULL) CGLReleasePBuffer(pbuffer);
}
@end

static char PixelBufferKey;

@implementation NSOpenGLPixelBuffer (NSOpenGLPixelBufferCGL)

/// Keeps the Core OpenGL pixel buffer, retained, and its description.
- (nullable instancetype)initAdoptingCGLPBuffer:(CGLPBufferObj)pbuffer {
    GLsizei width = 0, height = 0;
    GLenum target = 0, format = 0;
    GLint maxLevel = 0;
    if (CGLDescribePBuffer(pbuffer, &width, &height, &target, &format, &maxLevel) != kCGLNoError) return nil;
    if ((self = [self init])) {
        AppKitPixelBufferHolder *holder = [AppKitPixelBufferHolder new];
        holder->pbuffer = CGLRetainPBuffer(pbuffer);
        objc_setAssociatedObject(self, &PixelBufferKey, holder, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        [self _appKitSetTextureTarget:target textureInternalFormat:format textureMaxMipMapLevel:maxLevel pixelsWide:width pixelsHigh:height];
    }
    return self;
}

- (nullable instancetype)initWithTextureTarget:(GLenum)target textureInternalFormat:(GLenum)format textureMaxMipMapLevel:(GLint)maxLevel pixelsWide:(GLsizei)pixelsWide pixelsHigh:(GLsizei)pixelsHigh {
    CGLPBufferObj made = NULL;
    if (CGLCreatePBuffer(pixelsWide, pixelsHigh, target, format, maxLevel, &made) != kCGLNoError || made == NULL) return nil;
    NSOpenGLPixelBuffer *buffer = [self initAdoptingCGLPBuffer:made];
    CGLReleasePBuffer(made);
    return buffer;
}

- (nullable NSOpenGLPixelBuffer *)initWithCGLPBufferObj:(CGLPBufferObj)pbuffer {
    return pbuffer != NULL ? [self initAdoptingCGLPBuffer:pbuffer] : nil;
}

- (nullable CGLPBufferObj)CGLPBufferObj {
    AppKitPixelBufferHolder *holder = objc_getAssociatedObject(self, &PixelBufferKey);
    return holder->pbuffer;
}

@end

// MARK: Contexts

@implementation NSOpenGLContext (NSOpenGLContextServices)

// QUIRK: a Core OpenGL context that a context already stands for gives back
// that context (macOS 27.0.1). Pinned by OpenGLServicesTests.
- (nullable NSOpenGLContext *)initWithCGLContextObj:(CGLContextObj)context {
    NSOpenGLContext *existing = [NSOpenGLContext _appKitContextForCGLContext:context];
    if (existing != nil) return existing;
    CGLPixelFormatObj cglFormat = CGLGetPixelFormat(context);
    if (cglFormat == NULL) return nil;
    NSOpenGLPixelFormat *format = [[NSOpenGLPixelFormat alloc] initWithCGLPixelFormatObj:cglFormat];
    if (format == nil) return nil;
    NSOpenGLContext *made = [self initWithFormat:format shareContext:nil];
    [made _appKitAdoptCGLContext:context];
    return made;
}

- (void)lock {
    if (self.CGLContextObj != NULL) CGLLockContext(self.CGLContextObj);
}

- (void)unlock {
    if (self.CGLContextObj != NULL) CGLUnlockContext(self.CGLContextObj);
}

- (void)setFullScreen {
}

- (void)setOffScreen:(void *)baseaddr width:(GLsizei)width height:(GLsizei)height rowbytes:(GLint)rowbytes {
    [self _appKitForgetDrawable];
    if (self.CGLContextObj != NULL) CGLSetOffScreen(self.CGLContextObj, width, height, rowbytes, baseaddr);
}

- (void)copyAttributesFromContext:(NSOpenGLContext *)context withMask:(GLbitfield)mask {
    if (context.CGLContextObj != NULL && self.CGLContextObj != NULL) CGLCopyContext(context.CGLContextObj, self.CGLContextObj, mask);
}

- (void)createTexture:(GLenum)target fromView:(NSView *)view internalFormat:(GLenum)format {
    NSRect bounds = view.bounds;
    NSBitmapImageRep *image = [view bitmapImageRepForCachingDisplayInRect:bounds];
    if (image == nil || self.CGLContextObj == NULL) return;
    [view cacheDisplayInRect:bounds toBitmapImageRep:image];
    NSBitmapImageRep *pixels = [[NSBitmapImageRep alloc] initWithBitmapDataPlanes:NULL pixelsWide:image.pixelsWide pixelsHigh:image.pixelsHigh
                                                                     bitsPerSample:8 samplesPerPixel:4 hasAlpha:YES isPlanar:NO
                                                                    colorSpaceName:NSDeviceRGBColorSpace bytesPerRow:image.pixelsWide * 4 bitsPerPixel:32];
    [NSGraphicsContext saveGraphicsState];
    NSGraphicsContext.currentContext = [NSGraphicsContext graphicsContextWithBitmapImageRep:pixels];
    [image drawInRect:NSMakeRect(0, 0, pixels.pixelsWide, pixels.pixelsHigh)];
    [NSGraphicsContext restoreGraphicsState];
    CGLContextObj previous = CGLGetCurrentContext();
    CGLSetCurrentContext(self.CGLContextObj);
    glTexImage2D(target, 0, (GLint)format, (GLsizei)pixels.pixelsWide, (GLsizei)pixels.pixelsHigh, 0, GL_RGBA, GL_UNSIGNED_BYTE, pixels.bitmapData);
    CGLSetCurrentContext(previous);
}

- (nullable NSOpenGLPixelBuffer *)pixelBuffer {
    return self._appKitPixelBuffer;
}

- (GLenum)pixelBufferCubeMapFace {
    return self._appKitPixelBufferFace;
}

- (GLint)pixelBufferMipMapLevel {
    return self._appKitPixelBufferLevel;
}

- (void)setTextureImageToPixelBuffer:(NSOpenGLPixelBuffer *)pixelBuffer colorBuffer:(GLenum)source {
    if (self.CGLContextObj != NULL && pixelBuffer.CGLPBufferObj != NULL) CGLTexImagePBuffer(self.CGLContextObj, pixelBuffer.CGLPBufferObj, source);
}

@end

NS_ASSUME_NONNULL_END

// MARK: Layers

// The layer's methods are outside the nullability region: Core Animation's
// own declarations of the Core OpenGL ones leave the pointers unaudited.

@implementation NSOpenGLLayer

// QUIRK: the format is accelerated, 32-bit color with 8 alpha bits, no
// recovery, offline renderers allowed and the display mask, not double
// buffered; a mask with no renderer gives nil (macOS 27.0.1, read back with
// getValues:). Pinned by OpenGLServicesTests.
- (NSOpenGLPixelFormat *)openGLPixelFormatForDisplayMask:(uint32_t)mask {
    NSOpenGLPixelFormatAttribute attributes[] = {
        NSOpenGLPFAAccelerated, NSOpenGLPFANoRecovery, NSOpenGLPFAColorSize, 32, NSOpenGLPFAAlphaSize, 8,
        NSOpenGLPFAAllowOfflineRenderers, NSOpenGLPFAScreenMask, mask, 0,
    };
    NSOpenGLPixelFormat *format = [[NSOpenGLPixelFormat alloc] initWithAttributes:attributes];
    return format;
}

// QUIRK: the context swaps every display refresh (swap interval 1), and it
// is not kept by the layer (macOS 27.0.1). Pinned by OpenGLServicesTests.
- (NSOpenGLContext *)openGLContextForPixelFormat:(NSOpenGLPixelFormat *)pixelFormat {
    NSOpenGLContext *context = pixelFormat != nil ? [[NSOpenGLContext alloc] initWithFormat:pixelFormat shareContext:nil] : nil;
    GLint interval = 1;
    [context setValues:&interval forParameter:NSOpenGLContextParameterSwapInterval];
    return context;
}

- (BOOL)canDrawInOpenGLContext:(NSOpenGLContext *)context pixelFormat:(NSOpenGLPixelFormat *)pixelFormat forLayerTime:(CFTimeInterval)t displayTime:(const CVTimeStamp *)ts {
    return YES;
}

- (void)drawInOpenGLContext:(NSOpenGLContext *)context pixelFormat:(NSOpenGLPixelFormat *)pixelFormat forLayerTime:(CFTimeInterval)t displayTime:(const CVTimeStamp *)ts {
    if (context.CGLContextObj == NULL) return;
    CGLContextObj previous = CGLGetCurrentContext();
    CGLSetCurrentContext(context.CGLContextObj);
    glFlush();
    CGLSetCurrentContext(previous);
}

// Core Animation asks through the Core OpenGL methods; the layer keeps what
// its own methods give.

- (CGLPixelFormatObj)copyCGLPixelFormatForDisplayMask:(uint32_t)mask {
    self.openGLPixelFormat = [self openGLPixelFormatForDisplayMask:mask];
    CGLPixelFormatObj format = self.openGLPixelFormat.CGLPixelFormatObj;
    return format != NULL ? CGLRetainPixelFormat(format) : NULL;
}

- (CGLContextObj)copyCGLContextForPixelFormat:(CGLPixelFormatObj)pf {
    self.openGLContext = [self openGLContextForPixelFormat:self.openGLPixelFormat];
    CGLContextObj context = self.openGLContext.CGLContextObj;
    return context != NULL ? CGLRetainContext(context) : NULL;
}

- (BOOL)canDrawInCGLContext:(CGLContextObj)ctx pixelFormat:(CGLPixelFormatObj)pf forLayerTime:(CFTimeInterval)t displayTime:(const CVTimeStamp *)ts {
    return [self canDrawInOpenGLContext:self.openGLContext pixelFormat:self.openGLPixelFormat forLayerTime:t displayTime:ts];
}

- (void)drawInCGLContext:(CGLContextObj)ctx pixelFormat:(CGLPixelFormatObj)pf forLayerTime:(CFTimeInterval)t displayTime:(const CVTimeStamp *)ts {
    [self drawInOpenGLContext:self.openGLContext pixelFormat:self.openGLPixelFormat forLayerTime:t displayTime:ts];
}

@end

#pragma clang diagnostic pop
#endif

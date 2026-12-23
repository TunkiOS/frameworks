#define GLES_SILENCE_DEPRECATION 1
#import <CoreGraphics/CoreGraphics.h>
#import <IOSurface/IOSurfaceRef.h>
#import <OpenGLES/EAGLDrawable.h>
#import <OpenGLES/EAGLIOSurface.h>
#import <OpenGLES/ES2/glext.h>
#import <OpenGLES/ES3/gl.h>
#include "Engine.h"

#pragma clang diagnostic ignored "-Wdeprecated-declarations"

// The values that Apple's library holds, read on macOS 27.0, whose Mac Catalyst has it; testApples pins them.
NSString *const kEAGLDrawablePropertyRetainedBacking = @"EAGLDrawablePropertyRetained";
NSString *const kEAGLDrawablePropertyColorFormat = @"EAGLDrawablePropertyColorFormat";
NSString *const kEAGLColorFormatRGBA8 = @"EAGLColorFormat8888";
NSString *const kEAGLColorFormatRGB565 = @"EAGLColorFormat565";
NSString *const kEAGLColorFormatSRGBA8 = @"EAGLColorFormatS8888";

void EAGLGetVersion(unsigned int *major, unsigned int *minor) {
    if (major) *major = EAGL_MAJOR_VERSION;
    if (minor) *minor = EAGL_MINOR_VERSION;
}

/// What a drawable is used for here. `CAEAGLLayer` has it, in a framework above this one.
@protocol GLShowsImages
- (CGRect)bounds;
- (CGFloat)contentsScale;
- (BOOL)isOpaque;
- (void)setContents:(id)contents;
@end

@protocol GLTransactions
+ (void)begin;
+ (void)commit;
+ (void)setDisableActions:(BOOL)disable;
@end

// MARK: - Sharegroups

struct _EAGLSharegroupPrivate {
    /// A context that is never current, and which the group's others share their objects with, so that any of them can go first.
    GLEngineContext *root;
    void *label;
};

@implementation EAGLSharegroup

- (instancetype)init {
    if ((self = [super init])) _private = calloc(1, sizeof *_private);
    return self;
}

- (void)dealloc {
    GLEngineContextDestroy(_private->root);
    if (_private->label) CFRelease(_private->label);
    free(_private);
}

/// QUIRK: a group is for contexts of one version, that of the first, and others get none. Seen through the public initializers on
/// macOS 27.0; testApples pins it.
- (GLEngineContext *)gl_rootForAPI:(int)api {
    @synchronized (self) {
        if (!_private->root) _private->root = GLEngineContextCreate(api, NULL);
        return _private->root && _private->root->api == api ? _private->root : NULL;
    }
}

- (NSString *)debugLabel { @synchronized (self) { return (__bridge NSString *)_private->label; } }

- (void)setDebugLabel:(NSString *)value {
    @synchronized (self) {
        if (_private->label) CFRelease(_private->label);
        _private->label = (void *)CFBridgingRetain([value copy]);
    }
}

@end

// MARK: - Contexts

struct _EAGLContextPrivate {
    GLEngineContext *context;
    void *sharegroup, *label;
    /// The drawables of renderbuffers, by their names.
    void *drawables;
    BOOL isMultiThreaded;
    /// When the last frame was shown.
    double shown;
};

@implementation EAGLContext

- (instancetype)initWithAPI:(EAGLRenderingAPI)api { return [self initWithAPI:api sharegroup:[EAGLSharegroup new]]; }

- (instancetype)initWithAPI:(EAGLRenderingAPI)api sharegroup:(EAGLSharegroup *)sharegroup {
    if (!(self = [super init])) return nil;
    _private = calloc(1, sizeof *_private);
    if (!sharegroup) sharegroup = [EAGLSharegroup new];
    if (api < kEAGLRenderingAPIOpenGLES1 || api > kEAGLRenderingAPIOpenGLES3) return nil;
    GLEngineContext *root = [sharegroup gl_rootForAPI:(int)api];
    _private->context = root ? GLEngineContextCreate((int)api, root) : NULL;
    if (!_private->context) return nil;
    _private->sharegroup = (void *)CFBridgingRetain(sharegroup);
    _private->drawables = (void *)CFBridgingRetain([NSMutableDictionary new]);
    return self;
}

- (void)dealloc {
    if (!_private) return;
    GLEngineContextDestroy(_private->context);
    if (_private->sharegroup) CFRelease(_private->sharegroup);
    if (_private->label) CFRelease(_private->label);
    if (_private->drawables) CFRelease(_private->drawables);
    free(_private);
}

+ (BOOL)setCurrentContext:(EAGLContext *)context {
    GLThreadSetCurrent(context, context ? context->_private->context : NULL);
    return YES;
}

+ (EAGLContext *)currentContext { return (__bridge EAGLContext *)GLThreadCurrent()->current; }

- (EAGLRenderingAPI)API { return (EAGLRenderingAPI)_private->context->api; }
- (EAGLSharegroup *)sharegroup { return (__bridge EAGLSharegroup *)_private->sharegroup; }

- (NSString *)debugLabel { @synchronized (self) { return (__bridge NSString *)_private->label; } }

- (void)setDebugLabel:(NSString *)value {
    @synchronized (self) {
        if (_private->label) CFRelease(_private->label);
        _private->label = (void *)CFBridgingRetain([value copy]);
    }
}

// Kept, and without effect: drawing on another thread is up to the engine.
- (BOOL)isMultiThreaded { return _private->isMultiThreaded; }
- (void)setMultiThreaded:(BOOL)value { _private->isMultiThreaded = value; }

// MARK: Drawables

/// The bound renderbuffer, or 0. This context has to be the thread's.
- (GLuint)gl_boundRenderbuffer {
    GLint name = 0;
    if (EAGLContext.currentContext == self) glGetIntegerv(GL_RENDERBUFFER_BINDING, &name);
    return (GLuint)name;
}

- (BOOL)renderbufferStorage:(NSUInteger)target fromDrawable:(id<EAGLDrawable>)drawable {
    GLuint name = [self gl_boundRenderbuffer];
    if (target != GL_RENDERBUFFER || !name) return NO;
    NSMutableDictionary *drawables = (__bridge NSMutableDictionary *)_private->drawables;
    if (!drawable) {
        [drawables removeObjectForKey:@(name)];
        return YES;
    }
    id<GLShowsImages> layer = (id)drawable;
    if (![(id)layer respondsToSelector:@selector(bounds)] || ![(id)layer respondsToSelector:@selector(setContents:)]) return NO;
    CGFloat scale = [(id)layer respondsToSelector:@selector(contentsScale)] ? layer.contentsScale : 1;
    GLsizei width = (GLsizei)llround(layer.bounds.size.width * scale), height = (GLsizei)llround(layer.bounds.size.height * scale);
    if (width <= 0 || height <= 0) return NO;
    NSString *format = drawable.drawableProperties[kEAGLDrawablePropertyColorFormat];
    GLenum stored = [format isEqual:kEAGLColorFormatRGB565] ? GL_RGB565 : [format isEqual:kEAGLColorFormatSRGBA8] ? GL_SRGB8_ALPHA8 : GL_RGBA8;
    glRenderbufferStorage(GL_RENDERBUFFER, stored, width, height);
    drawables[@(name)] = drawable;
    return YES;
}

/// The renderbuffer's pixels as an image, whose first row is the last one of OpenGL.
- (CGImageRef)gl_newImageOfRenderbuffer:(GLuint)renderbuffer opaque:(BOOL)isOpaque CF_RETURNS_RETAINED {
    BOOL hasReadFramebuffers = _private->context->api >= 3;
    GLenum target = hasReadFramebuffers ? GL_READ_FRAMEBUFFER : GL_FRAMEBUFFER;
    GLint width = 0, height = 0, oldFramebuffer = 0, oldBuffer = 0, alignment = 4;
    glGetRenderbufferParameteriv(GL_RENDERBUFFER, GL_RENDERBUFFER_WIDTH, &width);
    glGetRenderbufferParameteriv(GL_RENDERBUFFER, GL_RENDERBUFFER_HEIGHT, &height);
    if (width <= 0 || height <= 0) return NULL;
    size_t rowBytes = (size_t)width * 4;
    NSMutableData *pixels = [NSMutableData dataWithLength:rowBytes * (size_t)height];
    // A framebuffer of its own, so that the program's stays as it is.
    glGetIntegerv(hasReadFramebuffers ? GL_READ_FRAMEBUFFER_BINDING : GL_FRAMEBUFFER_BINDING, &oldFramebuffer);
    glGetIntegerv(GL_PACK_ALIGNMENT, &alignment);
    if (hasReadFramebuffers) {
        glGetIntegerv(GL_PIXEL_PACK_BUFFER_BINDING, &oldBuffer);
        if (oldBuffer) glBindBuffer(GL_PIXEL_PACK_BUFFER, 0);
    }
    GLuint framebuffer = 0;
    glGenFramebuffers(1, &framebuffer);
    glBindFramebuffer(target, framebuffer);
    glFramebufferRenderbuffer(target, GL_COLOR_ATTACHMENT0, GL_RENDERBUFFER, renderbuffer);
    glPixelStorei(GL_PACK_ALIGNMENT, 4);
    glReadPixels(0, 0, width, height, GL_RGBA, GL_UNSIGNED_BYTE, pixels.mutableBytes);
    glPixelStorei(GL_PACK_ALIGNMENT, alignment);
    glBindFramebuffer(target, (GLuint)oldFramebuffer);
    glDeleteFramebuffers(1, &framebuffer);
    if (oldBuffer) glBindBuffer(GL_PIXEL_PACK_BUFFER, (GLuint)oldBuffer);

    NSMutableData *rows = [NSMutableData dataWithLength:pixels.length];
    for (size_t row = 0; row < (size_t)height; row++)
        memcpy((char *)rows.mutableBytes + row * rowBytes, (const char *)pixels.bytes + ((size_t)height - 1 - row) * rowBytes, rowBytes);
    CGDataProviderRef provider = CGDataProviderCreateWithCFData((__bridge CFDataRef)rows);
    CGColorSpaceRef space = CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
    CGImageRef image = CGImageCreate((size_t)width, (size_t)height, 8, 32, rowBytes, space,
        kCGBitmapByteOrder32Big | (isOpaque ? kCGImageAlphaNoneSkipLast : kCGImageAlphaPremultipliedLast), provider, NULL, false, kCGRenderingIntentDefault);
    CGColorSpaceRelease(space);
    CGDataProviderRelease(provider);
    return image;
}

/// Shows the bound renderbuffer in its layer, no sooner than `time`.
- (BOOL)gl_present:(NSUInteger)target at:(CFTimeInterval)time {
    GLuint name = [self gl_boundRenderbuffer];
    id<GLShowsImages> layer = name ? ((__bridge NSDictionary *)_private->drawables)[@(name)] : nil;
    if (target != GL_RENDERBUFFER || !layer) return NO;
    CGImageRef made = [self gl_newImageOfRenderbuffer:name opaque:[(id)layer respondsToSelector:@selector(isOpaque)] && layer.isOpaque];
    if (!made) return NO;
    id image = CFBridgingRelease(made);
    void (^show)(void) = ^{
        // One of its own, as threads without a run loop never end the one that would begin by itself.
        Class<GLTransactions> transaction = NSClassFromString(@"CATransaction");
        [transaction begin];
        [transaction setDisableActions:YES];
        [layer setContents:image];
        [transaction commit];
    };
    // A program that shares the context with another thread is done with a frame here.
    if (_private->context->users > 1) GLThreadRelease(GLThreadCurrent());
    double now = clock_gettime_nsec_np(CLOCK_UPTIME_RAW) / 1e9;
    if (time > now) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)((time - now) * NSEC_PER_SEC)), dispatch_get_main_queue(), show);
        _private->shown = time;
        return YES;
    }
    show();
    double wait = OpenGLESFrameWait(now, &_private->shown);
    if (wait > 0) [NSThread sleepForTimeInterval:wait];
    return YES;
}

- (BOOL)presentRenderbuffer:(NSUInteger)target { return [self gl_present:target at:0]; }
- (BOOL)presentRenderbuffer:(NSUInteger)target atTime:(CFTimeInterval)presentationTime { return [self gl_present:target at:presentationTime]; }
- (BOOL)presentRenderbuffer:(NSUInteger)target afterMinimumDuration:(CFTimeInterval)duration {
    return [self gl_present:target at:_private->shown ? _private->shown + duration : 0];
}

// MARK: Surfaces

// The texture is a copy of the surface as it is now, where iOS has both share their memory.
- (BOOL)texImageIOSurface:(IOSurfaceRef)ioSurface target:(NSUInteger)target internalFormat:(NSUInteger)internalFormat width:(uint32_t)width height:(uint32_t)height format:(NSUInteger)format type:(NSUInteger)type plane:(uint32_t)plane {
    if (!ioSurface || EAGLContext.currentContext != self || IOSurfaceLock(ioSurface, kIOSurfaceLockReadOnly, NULL) != 0) return NO;
    BOOL hasPlanes = IOSurfaceGetPlaneCount(ioSurface) > 0;
    size_t pixelBytes = hasPlanes ? IOSurfaceGetBytesPerElementOfPlane(ioSurface, plane) : IOSurfaceGetBytesPerElement(ioSurface);
    size_t rowBytes = hasPlanes ? IOSurfaceGetBytesPerRowOfPlane(ioSurface, plane) : IOSurfaceGetBytesPerRow(ioSurface);
    size_t rows = hasPlanes ? IOSurfaceGetHeightOfPlane(ioSurface, plane) : IOSurfaceGetHeight(ioSurface);
    const char *base = hasPlanes ? IOSurfaceGetBaseAddressOfPlane(ioSurface, plane) : IOSurfaceGetBaseAddress(ioSurface);
    BOOL fits = base && (!hasPlanes || plane < IOSurfaceGetPlaneCount(ioSurface)) && height <= rows && width * pixelBytes <= rowBytes;
    if (fits) {
        size_t packed = width * pixelBytes;
        NSMutableData *pixels = [NSMutableData dataWithLength:packed * height];
        for (uint32_t row = 0; row < height; row++) memcpy((char *)pixels.mutableBytes + row * packed, base + row * rowBytes, packed);
        GLint alignment = 4;
        glGetIntegerv(GL_UNPACK_ALIGNMENT, &alignment);
        glPixelStorei(GL_UNPACK_ALIGNMENT, 1);
        glTexImage2D((GLenum)target, 0, (GLint)internalFormat, (GLsizei)width, (GLsizei)height, 0, (GLenum)format, (GLenum)type, pixels.bytes);
        glPixelStorei(GL_UNPACK_ALIGNMENT, alignment);
    }
    IOSurfaceUnlock(ioSurface, kIOSurfaceLockReadOnly, NULL);
    return fits;
}

@end

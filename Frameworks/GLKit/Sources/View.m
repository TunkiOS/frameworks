#import <GLKit/GLKit.h>
#if TARGET_OS_IPHONE
#import <OpenGLES/EAGLDrawable.h>
#import <OpenGLES/ES2/glext.h>
#import <OpenGLES/ES3/gl.h>
#import <QuartzCore/QuartzCore.h>

#pragma clang diagnostic ignored "-Wdeprecated-declarations"

@implementation GLKView {
    EAGLContext *_context;
    __unsafe_unretained id<GLKViewDelegate> _delegate;
    /// What is shown, and with samples also what is drawn into before.
    GLuint _framebuffer, _color, _sampledFramebuffer, _sampledColor, _depth;
    /// In pixels.
    GLint _width, _height;
}

@synthesize context = _context, delegate = _delegate;

+ (Class)layerClass { return NSClassFromString(@"CAEAGLLayer") ?: [CALayer class]; }

- (void)gl_setUp {
    _enableSetNeedsDisplay = YES;
    self.contentScaleFactor = UIScreen.mainScreen.scale;
    self.opaque = YES;
}

- (instancetype)initWithFrame:(CGRect)frame {
    if ((self = [super initWithFrame:frame])) [self gl_setUp];
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) [self gl_setUp];
    return self;
}

- (instancetype)initWithFrame:(CGRect)frame context:(EAGLContext *)context {
    if ((self = [self initWithFrame:frame])) _context = context;
    return self;
}

- (void)dealloc { [self deleteDrawable]; }

// MARK: Settings

- (void)setContext:(EAGLContext *)context {
    if (context == _context) return;
    [self deleteDrawable];
    _context = context;
}

#define SETTING(Name, name, Type) \
    - (void)setDrawable##Name:(Type)value { \
        if (value == _drawable##Name) return; \
        _drawable##Name = value; \
        [self deleteDrawable]; \
    }
SETTING(ColorFormat, colorFormat, GLKViewDrawableColorFormat)
SETTING(DepthFormat, depthFormat, GLKViewDrawableDepthFormat)
SETTING(StencilFormat, stencilFormat, GLKViewDrawableStencilFormat)
SETTING(Multisample, multisample, GLKViewDrawableMultisample)
#undef SETTING

/// What the bounds are in pixels.
- (GLint)gl_pixels:(CGFloat)points { return (GLint)llround(points * self.contentScaleFactor); }

// QUIRK: these are 0 until the view is bound or drawn, and keep the last size after deleteDrawable. Seen through the public
// methods on macOS 27.0, whose Mac Catalyst has the framework; testView pins it.
- (NSInteger)drawableWidth { return _width; }
- (NSInteger)drawableHeight { return _height; }

// MARK: The drawable

static GLuint NewRenderbuffer(void) {
    GLuint name = 0;
    glGenRenderbuffers(1, &name);
    glBindRenderbuffer(GL_RENDERBUFFER, name);
    return name;
}

static GLuint NewFramebuffer(GLuint color) {
    GLuint name = 0;
    glGenFramebuffers(1, &name);
    glBindFramebuffer(GL_FRAMEBUFFER, name);
    glFramebufferRenderbuffer(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_RENDERBUFFER, color);
    return name;
}

/// Room in the bound renderbuffer, with as many samples as the view has.
- (void)gl_store:(GLenum)format {
    if (_drawableMultisample == GLKViewDrawableMultisample4X) glRenderbufferStorageMultisampleAPPLE(GL_RENDERBUFFER, 4, format, _width, _height);
    else glRenderbufferStorage(GL_RENDERBUFFER, format, _width, _height);
}

/// Makes the framebuffers in the current context, for the size that the view has.
- (void)gl_makeDrawable {
    _width = [self gl_pixels:self.bounds.size.width];
    _height = [self gl_pixels:self.bounds.size.height];
    if (_width <= 0 || _height <= 0) return;
    _color = NewRenderbuffer();
    id layer = self.layer;
    NSString *const formats[] = {kEAGLColorFormatRGBA8, kEAGLColorFormatRGB565, kEAGLColorFormatSRGBA8};
    static const GLenum stored[] = {GL_RGBA8, GL_RGB565, GL_SRGB8_ALPHA8};
    if ([layer respondsToSelector:@selector(setDrawableProperties:)])
        [(id<EAGLDrawable>)layer setDrawableProperties:@{kEAGLDrawablePropertyColorFormat: formats[_drawableColorFormat], kEAGLDrawablePropertyRetainedBacking: @NO}];
    // A layer that isn't on EAGL's list has no properties, and the picture is shown all the same.
    if (![layer respondsToSelector:@selector(drawableProperties)] || ![_context renderbufferStorage:GL_RENDERBUFFER fromDrawable:layer])
        glRenderbufferStorage(GL_RENDERBUFFER, stored[_drawableColorFormat], _width, _height);
    _framebuffer = NewFramebuffer(_color);
    if (_drawableMultisample == GLKViewDrawableMultisample4X) {
        _sampledColor = NewRenderbuffer();
        [self gl_store:stored[_drawableColorFormat]];
        _sampledFramebuffer = NewFramebuffer(_sampledColor);
    }
    BOOL hasDepth = _drawableDepthFormat != GLKViewDrawableDepthFormatNone, hasStencil = _drawableStencilFormat != GLKViewDrawableStencilFormatNone;
    if (!hasDepth && !hasStencil) return;
    _depth = NewRenderbuffer();
    // Both go into one buffer, as few engines take two.
    [self gl_store:hasDepth && hasStencil ? GL_DEPTH24_STENCIL8 : hasStencil ? GL_STENCIL_INDEX8 : _drawableDepthFormat == GLKViewDrawableDepthFormat16 ? GL_DEPTH_COMPONENT16 : GL_DEPTH_COMPONENT24];
    if (hasDepth) glFramebufferRenderbuffer(GL_FRAMEBUFFER, GL_DEPTH_ATTACHMENT, GL_RENDERBUFFER, _depth);
    if (hasStencil) glFramebufferRenderbuffer(GL_FRAMEBUFFER, GL_STENCIL_ATTACHMENT, GL_RENDERBUFFER, _depth);
}

- (void)bindDrawable {
    if (!_context || ![EAGLContext setCurrentContext:_context]) return;
    if (_framebuffer && (_width != [self gl_pixels:self.bounds.size.width] || _height != [self gl_pixels:self.bounds.size.height])) [self deleteDrawable];
    if (!_framebuffer) [self gl_makeDrawable];
    if (!_framebuffer) return;
    glBindFramebuffer(GL_FRAMEBUFFER, _sampledFramebuffer ?: _framebuffer);
    // Programs ask the bound renderbuffer for the size.
    glBindRenderbuffer(GL_RENDERBUFFER, _color);
    glViewport(0, 0, _width, _height);
}

- (void)deleteDrawable {
    if (!_framebuffer) return;
    EAGLContext *current = EAGLContext.currentContext;
    [EAGLContext setCurrentContext:_context];
    glBindRenderbuffer(GL_RENDERBUFFER, _color);
    [_context renderbufferStorage:GL_RENDERBUFFER fromDrawable:nil];
    const GLuint framebuffers[] = {_framebuffer, _sampledFramebuffer}, renderbuffers[] = {_color, _sampledColor, _depth};
    // Zeros are left out by OpenGL.
    glDeleteFramebuffers(2, framebuffers);
    glDeleteRenderbuffers(3, renderbuffers);
    _framebuffer = _sampledFramebuffer = _color = _sampledColor = _depth = 0;
    [EAGLContext setCurrentContext:current];
}

// MARK: Drawing

/// Draws, and has the picture in the framebuffer that is shown, which is bound then.
- (BOOL)gl_draw {
    [self bindDrawable];
    if (!_framebuffer) return NO;
    CGRect rect = self.bounds;
    BOOL drawsItself = [self methodForSelector:@selector(drawRect:)] != [GLKView instanceMethodForSelector:@selector(drawRect:)];
    if (drawsItself) [self drawRect:rect];
    else [_delegate glkView:self drawInRect:rect];
    // The program may have made its own context current, or freed the drawable.
    if (!_framebuffer || ![EAGLContext setCurrentContext:_context]) return NO;
    if (_sampledFramebuffer) {
        GLboolean scissor = glIsEnabled(GL_SCISSOR_TEST);
        glDisable(GL_SCISSOR_TEST);
        glBindFramebuffer(GL_READ_FRAMEBUFFER, _sampledFramebuffer);
        glBindFramebuffer(GL_DRAW_FRAMEBUFFER, _framebuffer);
        glResolveMultisampleFramebufferAPPLE();
        if (scissor) glEnable(GL_SCISSOR_TEST);
    }
    glBindFramebuffer(GL_FRAMEBUFFER, _framebuffer);
    glBindRenderbuffer(GL_RENDERBUFFER, _color);
    return YES;
}

- (void)display {
    if (![self gl_draw]) return;
    if (![_context presentRenderbuffer:GL_RENDERBUFFER]) self.layer.contents = (id)[self gl_image].CGImage;
    if (_sampledFramebuffer) glBindFramebuffer(GL_FRAMEBUFFER, _sampledFramebuffer);
}

/// The picture in the bound framebuffer.
- (UIImage *)gl_image {
    size_t rowBytes = (size_t)_width * 4;
    NSMutableData *pixels = [NSMutableData dataWithLength:rowBytes * (size_t)_height], *rows = [NSMutableData dataWithLength:pixels.length];
    GLint alignment = 4;
    glGetIntegerv(GL_PACK_ALIGNMENT, &alignment);
    glPixelStorei(GL_PACK_ALIGNMENT, 4);
    glReadPixels(0, 0, _width, _height, GL_RGBA, GL_UNSIGNED_BYTE, pixels.mutableBytes);
    glPixelStorei(GL_PACK_ALIGNMENT, alignment);
    // OpenGL's first row is the lowest, and red comes first there.
    // QUIRK: the picture has blue first and alpha last, also when the view is opaque. Seen like the size; testView pins it.
    for (size_t row = 0; row < (size_t)_height; row++) {
        const uint8_t *from = (const uint8_t *)pixels.bytes + ((size_t)_height - 1 - row) * rowBytes;
        uint8_t *to = (uint8_t *)rows.mutableBytes + row * rowBytes;
        for (size_t x = 0; x < rowBytes; x += 4) {
            to[x] = from[x + 2];
            to[x + 1] = from[x + 1];
            to[x + 2] = from[x];
            to[x + 3] = from[x + 3];
        }
    }
    CGDataProviderRef provider = CGDataProviderCreateWithCFData((__bridge CFDataRef)rows);
    CGColorSpaceRef space = CGColorSpaceCreateDeviceRGB();
    CGImageRef image = CGImageCreate((size_t)_width, (size_t)_height, 8, 32, rowBytes, space,
        kCGBitmapByteOrder32Little | (CGBitmapInfo)kCGImageAlphaPremultipliedFirst, provider, NULL, false, kCGRenderingIntentDefault);
    UIImage *result = [UIImage imageWithCGImage:image scale:self.contentScaleFactor orientation:UIImageOrientationUp];
    CGImageRelease(image);
    CGColorSpaceRelease(space);
    CGDataProviderRelease(provider);
    return result;
}

// For subclasses. UIKit asks only views that have this to be drawn.
- (void)drawRect:(CGRect)rect {}

- (UIImage *)snapshot { return [self gl_draw] ? [self gl_image] : [UIImage new]; }

- (void)setNeedsDisplay { if (_enableSetNeedsDisplay) [super setNeedsDisplay]; }
- (void)setNeedsDisplayInRect:(CGRect)rect { if (_enableSetNeedsDisplay) [super setNeedsDisplayInRect:rect]; }

// The layer's, whose delegate the view is: this draws in place of UIKit's own way with a bitmap.
- (void)displayLayer:(CALayer *)layer { if (_enableSetNeedsDisplay) [self display]; }

@end
#endif

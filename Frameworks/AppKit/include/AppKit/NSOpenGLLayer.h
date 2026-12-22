#import <Foundation/Foundation.h>
#import <QuartzCore/CAOpenGLLayer.h>
#import <AppKit/NSOpenGL.h>

@class NSView;

NS_ASSUME_NONNULL_BEGIN

/// A Core Animation OpenGL layer that draws through AppKit's OpenGL classes.
API_DEPRECATED("Please use CAMetalLayer instead.", macos(10.6, 10.14)) API_UNAVAILABLE(macCatalyst)
@interface NSOpenGLLayer : CAOpenGLLayer
/// The view the layer belongs to.
@property (nullable, weak) NSView *view;
/// The pixel format the layer draws with, chosen when Core Animation first asks for one.
@property (nullable, strong) NSOpenGLPixelFormat *openGLPixelFormat;
/// The context the layer draws with, made when Core Animation first asks for one.
@property (nullable, strong) NSOpenGLContext *openGLContext;
/// An accelerated 32-bit color format with 8 alpha bits for the displays in the mask; nil when no renderer drives them.
- (NSOpenGLPixelFormat *)openGLPixelFormatForDisplayMask:(uint32_t)mask;
/// A new context of the format, swapping on every display refresh; nil without a format.
- (NSOpenGLContext *)openGLContextForPixelFormat:(NSOpenGLPixelFormat *)pixelFormat;
/// Whether to draw this frame; always yes.
- (BOOL)canDrawInOpenGLContext:(NSOpenGLContext *)context pixelFormat:(NSOpenGLPixelFormat *)pixelFormat forLayerTime:(CFTimeInterval)t displayTime:(const CVTimeStamp *)ts;
/// Draws the frame; this one only flushes what was drawn.
- (void)drawInOpenGLContext:(NSOpenGLContext *)context pixelFormat:(NSOpenGLPixelFormat *)pixelFormat forLayerTime:(CFTimeInterval)t displayTime:(const CVTimeStamp *)ts;
@end

NS_ASSUME_NONNULL_END

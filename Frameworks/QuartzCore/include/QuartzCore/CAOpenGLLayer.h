#import <TargetConditionals.h>
#import <QuartzCore/CALayer.h>

#if __has_include(<OpenGL/OpenGL.h>)

#import <OpenGL/OpenGL.h>
#import <CoreVideo/CVBase.h>

NS_ASSUME_NONNULL_BEGIN

/// A layer that an OpenGL context draws into, on macOS. This class keeps
/// its settings and calls the drawing methods a subclass overrides; there is
/// no OpenGL context behind it, so it makes none and shows nothing.
API_DEPRECATED("OpenGL is deprecated", macos(10.5, 10.14), macCatalyst(13.1, 13.1))
API_UNAVAILABLE(ios, tvos, watchos, visionos)
@interface CAOpenGLLayer : CALayer
{
@private
  struct CAOpenGLLayerPrivate *_glPriv;
}

/// Makes a layer from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder;
/// Archiving is secure.
@property (class, readonly) BOOL supportsSecureCoding;

/// Whether the layer is asked to draw on its own schedule instead of when
/// it is marked as needing display; no at first.
@property (getter=isAsynchronous) BOOL asynchronous;
/// The color space of what is drawn; none at first.
@property (nullable) CGColorSpaceRef colorspace;
/// Whether contents beyond the standard range are wanted; no at first.
@property BOOL wantsExtendedDynamicRangeContent API_DEPRECATED("Deprecated by the platform SDK", macos(10.11, 10.14), macCatalyst(13.1, 13.1));

/// Whether the layer can draw now; yes here. A subclass overrides it to say when a frame is ready.
- (BOOL)canDrawInCGLContext:(CGLContextObj)ctx pixelFormat:(CGLPixelFormatObj)pf forLayerTime:(CFTimeInterval)t displayTime:(nullable const CVTimeStamp *)ts;
/// Draws a frame into the context; a subclass overrides it. This one draws nothing.
- (void)drawInCGLContext:(CGLContextObj)ctx pixelFormat:(CGLPixelFormatObj)pf forLayerTime:(CFTimeInterval)t displayTime:(nullable const CVTimeStamp *)ts;
/// The pixel format to use for the displays in the mask; none here.
- (nullable CGLPixelFormatObj)copyCGLPixelFormatForDisplayMask:(uint32_t)mask;
/// Lets go of a pixel format made by `copyCGLPixelFormatForDisplayMask:`.
- (void)releaseCGLPixelFormat:(CGLPixelFormatObj)pf;
/// A context for the pixel format; none here.
- (nullable CGLContextObj)copyCGLContextForPixelFormat:(CGLPixelFormatObj)pf;
/// Lets go of a context made by `copyCGLContextForPixelFormat:`.
- (void)releaseCGLContext:(CGLContextObj)ctx;

@end

NS_ASSUME_NONNULL_END

#endif

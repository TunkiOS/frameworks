#import <TargetConditionals.h>
#import <QuartzCore/CALayer.h>
#if __has_include(<OpenGLES/EAGLDrawable.h>) && !TARGET_OS_OSX
#import <OpenGLES/EAGLDrawable.h>
#endif

NS_ASSUME_NONNULL_BEGIN

/// A layer that an OpenGL ES context draws into. This class keeps the
/// drawable's properties; there is no context to draw with.
#if __has_include(<OpenGLES/EAGLDrawable.h>) && !TARGET_OS_OSX
API_DEPRECATED("OpenGLES is deprecated", ios(2.0, 12.0), tvos(9.0, 12.0))
API_UNAVAILABLE(macos, watchos, visionos)
@interface CAEAGLLayer : CALayer <EAGLDrawable>
{
@private
  struct _CAEAGLNativeWindow *_win;
}
#else
@interface CAEAGLLayer : CALayer
{
@private
  struct _CAEAGLNativeWindow *_win;
}
#endif

/// Makes a layer from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder;
/// Archiving is secure.
@property (class, readonly) BOOL supportsSecureCoding;

/// How the drawable is made, as a dictionary of keys such as the retained
/// backing and the color format; none at first.
@property (nullable, copy) NSDictionary<NSString *, id> *drawableProperties;

@property BOOL presentsWithTransaction API_AVAILABLE(macos(11.0), ios(9.0), tvos(9.0)) API_UNAVAILABLE(watchos);

@end

NS_ASSUME_NONNULL_END

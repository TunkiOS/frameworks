#import <AppKit/NSView.h>
#import <AppKit/NSOpenGL.h>

NS_ASSUME_NONNULL_BEGIN

/// A view drawn with OpenGL.
@interface NSOpenGLView : NSView
/// A double-buffered format with a depth buffer.
+ (NSOpenGLPixelFormat *)defaultPixelFormat;
/// A view of a frame whose context will have the default format.
- (instancetype)initWithFrame:(NSRect)frameRect NS_DESIGNATED_INITIALIZER;
/// A view read from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// A view of a frame whose context will have the format.
- (nullable instancetype)initWithFrame:(NSRect)frameRect pixelFormat:(nullable NSOpenGLPixelFormat *)format;
/// The view's context, made with its format when first asked for.
@property (nullable, strong) NSOpenGLContext *openGLContext;
/// Lets go of the view's context.
- (void)clearGLContext;
/// Tells the context the view moved or changed size.
- (void)update NS_REQUIRES_SUPER;
/// Called when the view's size changes.
- (void)reshape NS_REQUIRES_SUPER;
/// The format the view's context is made with.
@property (nullable, strong) NSOpenGLPixelFormat *pixelFormat;
/// Called once, before the view first draws.
- (void)prepareOpenGL NS_REQUIRES_SUPER;
@end

NS_ASSUME_NONNULL_END

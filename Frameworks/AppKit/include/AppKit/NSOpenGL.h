#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSView, NSOpenGLPixelBuffer;

NS_ASSUME_NONNULL_BEGIN

/// Sets one of the OpenGL classes' process-wide options.
extern void NSOpenGLSetOption(NSOpenGLGlobalOption pname, GLint param);
/// Reads one of the OpenGL classes' process-wide options.
extern void NSOpenGLGetOption(NSOpenGLGlobalOption pname, GLint *param);
/// The version of the OpenGL classes' interface.
extern void NSOpenGLGetVersion(GLint * _Nullable major, GLint * _Nullable minor);

/// The kind of buffers an OpenGL context draws into.
@interface NSOpenGLPixelFormat : NSObject
/// A format over a Core OpenGL pixel format.
- (nullable NSOpenGLPixelFormat *)initWithCGLPixelFormatObj:(CGLPixelFormatObj)format NS_DESIGNATED_INITIALIZER;
/// The format the attributes ask for, or nil when none has them.
- (nullable instancetype)initWithAttributes:(const NSOpenGLPixelFormatAttribute *)attribs;
/// Reads an attribute of the format for one of its virtual screens.
- (void)getValues:(GLint *)vals forAttribute:(NSOpenGLPixelFormatAttribute)attrib forVirtualScreen:(GLint)screen;
/// How many virtual screens the format has.
@property (readonly) GLint numberOfVirtualScreens;
/// The Core OpenGL pixel format.
@property (nullable, readonly) CGLPixelFormatObj CGLPixelFormatObj NS_RETURNS_INNER_POINTER;
@end

/// An off-screen buffer an OpenGL context can draw into.
@interface NSOpenGLPixelBuffer : NSObject
/// A buffer of a size, for a texture target and format.
- (nullable instancetype)initWithTextureTarget:(GLenum)target textureInternalFormat:(GLenum)format textureMaxMipMapLevel:(GLint)maxLevel pixelsWide:(GLsizei)pixelsWide pixelsHigh:(GLsizei)pixelsHigh;
/// The buffer's width in pixels.
@property (readonly) GLsizei pixelsWide;
/// The buffer's height in pixels.
@property (readonly) GLsizei pixelsHigh;
/// The texture target the buffer is for.
@property (readonly) GLenum textureTarget;
/// The texture format the buffer is for.
@property (readonly) GLenum textureInternalFormat;
/// The highest mipmap level of the buffer.
@property (readonly) GLint textureMaxMipMapLevel;
@end

/// An OpenGL rendering context.
@interface NSOpenGLContext : NSObject
/// A context of the format, sharing objects with another context if one is given.
- (nullable instancetype)initWithFormat:(NSOpenGLPixelFormat *)format shareContext:(nullable NSOpenGLContext *)share;
/// The format the context was made with.
@property (readonly, strong) NSOpenGLPixelFormat *pixelFormat;
/// The view the context draws to.
@property (nullable, weak) NSView *view;
/// Lets go of the view or pixel buffer the context draws to.
- (void)clearDrawable;
/// Follows a change of the drawable's size or place.
- (void)update;
/// Shows what was drawn: swaps a double buffer, or flushes.
- (void)flushBuffer;
/// Makes the context the thread's current one.
- (void)makeCurrentContext;
/// Leaves the thread with no current context.
+ (void)clearCurrentContext;
/// The thread's current context.
@property (class, readonly, nullable, strong) NSOpenGLContext *currentContext;
/// Sets a parameter of the context.
- (void)setValues:(const GLint *)vals forParameter:(NSOpenGLContextParameter)param;
/// Reads a parameter of the context.
- (void)getValues:(GLint *)vals forParameter:(NSOpenGLContextParameter)param;
/// The virtual screen the context renders for.
@property GLint currentVirtualScreen;
/// The Core OpenGL context.
@property (nullable, readonly) CGLContextObj CGLContextObj NS_RETURNS_INNER_POINTER;
@end

/// Drawing into pixel buffers.
@interface NSOpenGLContext (NSOpenGLPixelBuffer)
/// Draws into a face and level of a pixel buffer from now on.
- (void)setPixelBuffer:(NSOpenGLPixelBuffer *)pixelBuffer cubeMapFace:(GLenum)face mipMapLevel:(GLint)level currentVirtualScreen:(GLint)screen;
@end

NS_ASSUME_NONNULL_END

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

/// Formats described by attribute data, and archived formats.
@interface NSOpenGLPixelFormat (NSOpenGLPixelFormatData) <NSCoding>
/// The format a zero-terminated list of attributes in the data asks for; one
/// with no Core OpenGL format when no renderer has them.
- (nullable id)initWithData:(null_unspecified NSData *)attribs API_DEPRECATED("Use -initWithAttributes: instead", macos(10.0,10.6)) API_UNAVAILABLE(macCatalyst);
/// The attribute data given, nil for a format made from an attribute list.
- (null_unspecified NSData *)attributes API_DEPRECATED("", macos(10.0,10.6)) API_UNAVAILABLE(macCatalyst);
/// Keeps attribute data; the Core OpenGL format stays as it is.
- (void)setAttributes:(null_unspecified NSData *)attribs API_DEPRECATED("", macos(10.0,10.6)) API_UNAVAILABLE(macCatalyst);
/// Writes the attribute data, as 32-bit big-endian values.
- (void)encodeWithCoder:(NSCoder *)coder;
/// The format the archived attribute data asks for.
- (nullable instancetype)initWithCoder:(NSCoder *)coder;
@end

/// Pixel buffers over Core OpenGL pixel buffers.
@interface NSOpenGLPixelBuffer (NSOpenGLPixelBufferCGL)
/// A Core OpenGL pixel buffer of the size and texture description; nil when
/// Core OpenGL makes none, as it no longer does on newer Macs.
- (nullable instancetype)initWithTextureTarget:(GLenum)target textureInternalFormat:(GLenum)format textureMaxMipMapLevel:(GLint)maxLevel pixelsWide:(GLsizei)pixelsWide pixelsHigh:(GLsizei)pixelsHigh;
/// A buffer over the Core OpenGL pixel buffer, retained, described as it is.
- (nullable NSOpenGLPixelBuffer *)initWithCGLPBufferObj:(CGLPBufferObj)pbuffer API_DEPRECATED("", macos(10.6,10.7)) API_UNAVAILABLE(macCatalyst);
/// The Core OpenGL pixel buffer.
@property (nullable, readonly) CGLPBufferObj CGLPBufferObj NS_RETURNS_INNER_POINTER API_DEPRECATED("", macos(10.6,10.7)) API_UNAVAILABLE(macCatalyst);
@end

/// Contexts over Core OpenGL contexts, locking, and the older drawables.
@interface NSOpenGLContext (NSOpenGLContextServices) <NSLocking>
/// The context that already stands for the Core OpenGL context, or a new one over it.
- (nullable NSOpenGLContext *)initWithCGLContextObj:(CGLContextObj)context API_UNAVAILABLE(macCatalyst);
/// Locks the Core OpenGL context against other threads.
- (void)lock;
/// Unlocks the Core OpenGL context.
- (void)unlock;
/// Does nothing: full-screen contexts are gone.
- (void)setFullScreen API_DEPRECATED("Use a fullscreen NSOpenGLView instead", macos(10.0,10.7)) API_UNAVAILABLE(macCatalyst);
/// Draws into memory from now on.
- (void)setOffScreen:(void *)baseaddr width:(GLsizei)width height:(GLsizei)height rowbytes:(GLint)rowbytes API_DEPRECATED("", macos(10.0,10.7)) API_UNAVAILABLE(macCatalyst);
/// Copies the state groups in the mask from another context.
- (void)copyAttributesFromContext:(NSOpenGLContext *)context withMask:(GLbitfield)mask API_DEPRECATED("", macos(10.0,10.8)) API_UNAVAILABLE(macCatalyst);
/// Fills the bound texture of the target with an image of the view.
- (void)createTexture:(GLenum)target fromView:(NSView *)view internalFormat:(GLenum)format API_DEPRECATED("", macos(10.2,10.8)) API_UNAVAILABLE(macCatalyst);
/// The pixel buffer drawn into, if any.
- (nullable NSOpenGLPixelBuffer *)pixelBuffer API_DEPRECATED("", macos(10.3,10.7)) API_UNAVAILABLE(macCatalyst);
/// The cube map face of the pixel buffer drawn into.
- (GLenum)pixelBufferCubeMapFace API_DEPRECATED("", macos(10.3,10.7)) API_UNAVAILABLE(macCatalyst);
/// The mipmap level of the pixel buffer drawn into.
- (GLint)pixelBufferMipMapLevel API_DEPRECATED("", macos(10.3,10.7)) API_UNAVAILABLE(macCatalyst);
/// Uses a color buffer of the pixel buffer as the bound texture's image.
- (void)setTextureImageToPixelBuffer:(NSOpenGLPixelBuffer *)pixelBuffer colorBuffer:(GLenum)source API_DEPRECATED("", macos(10.3,10.7)) API_UNAVAILABLE(macCatalyst);
@end

NS_ASSUME_NONNULL_END

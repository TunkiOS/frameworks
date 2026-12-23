#pragma once
#include <TargetConditionals.h>
#if TARGET_OS_OSX || TARGET_OS_MACCATALYST
#include <os/availability.h>
#include <CoreVideo/CVImageBuffer.h>
#include <OpenGL/OpenGL.h>
#include <OpenGL/gltypes.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The width of an OpenGL buffer.
__attribute__((visibility("default"))) extern const CFStringRef kCVOpenGLBufferWidth API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
/// The height of an OpenGL buffer.
__attribute__((visibility("default"))) extern const CFStringRef kCVOpenGLBufferHeight API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
/// The texture target of an OpenGL buffer.
__attribute__((visibility("default"))) extern const CFStringRef kCVOpenGLBufferTarget API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
/// The format in which OpenGL keeps a buffer.
__attribute__((visibility("default"))) extern const CFStringRef kCVOpenGLBufferInternalFormat API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
/// How many smaller pictures an OpenGL buffer has at most.
__attribute__((visibility("default"))) extern const CFStringRef kCVOpenGLBufferMaximumMipmapLevel API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
/// A picture in the memory of the graphics processor, which OpenGL can draw into.
typedef CVImageBufferRef CVOpenGLBufferRef;
/// The Core Foundation type of OpenGL buffers.
__attribute__((visibility("default"))) extern CFTypeID CVOpenGLBufferGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
/// Keeps a buffer, and returns it.
__attribute__((visibility("default"))) extern CVOpenGLBufferRef _Nullable CVOpenGLBufferRetain(CVOpenGLBufferRef _Nullable buffer) API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
/// Lets go of a buffer.
__attribute__((visibility("default"))) extern void CVOpenGLBufferRelease(__attribute__((cf_consumed)) CVOpenGLBufferRef _Nullable buffer) API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
/// Makes an OpenGL buffer. This always fails now.
__attribute__((visibility("default"))) extern CVReturn CVOpenGLBufferCreate(CFAllocatorRef _Nullable allocator, size_t width, size_t height, CFDictionaryRef _Nullable attributes, __attribute__((cf_returns_retained)) CVOpenGLBufferRef _Nullable * _Nonnull bufferOut) API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
/// The attributes a buffer was made with.
__attribute__((visibility("default"))) extern CFDictionaryRef _Nullable CVOpenGLBufferGetAttributes(CVOpenGLBufferRef _Nonnull openGLBuffer) API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
/// Makes an OpenGL context draw into a buffer.
__attribute__((visibility("default"))) extern CVReturn CVOpenGLBufferAttach(CVOpenGLBufferRef _Nonnull openGLBuffer, CGLContextObj _Nonnull cglContext, GLenum face, GLint level, GLint screen) API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);

#ifdef __cplusplus
}
#endif
#endif

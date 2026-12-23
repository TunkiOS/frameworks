#pragma once
#include <TargetConditionals.h>
#if TARGET_OS_OSX || TARGET_OS_MACCATALYST
#include <os/availability.h>
#include <CoreVideo/CVBase.h>
#include <CoreVideo/CVReturn.h>
#include <CoreVideo/CVImageBuffer.h>
#include <OpenGL/OpenGL.h>
#include <OpenGL/gltypes.h>
#include <stddef.h>
#include <stdint.h>

/// An OpenGL texture with a picture.
typedef CVImageBufferRef CVOpenGLTextureRef;

#ifdef __cplusplus
extern "C" {
#endif

/// The Core Foundation type of these textures.
__attribute__((visibility("default"))) extern CFTypeID CVOpenGLTextureGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
/// Keeps a texture, and returns it.
__attribute__((visibility("default"))) extern CVOpenGLTextureRef _Nullable CVOpenGLTextureRetain(CVOpenGLTextureRef _Nullable texture) API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
/// Lets go of a texture.
__attribute__((visibility("default"))) extern void CVOpenGLTextureRelease(__attribute__((cf_consumed)) CVOpenGLTextureRef _Nullable texture) API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
/// The target the texture is bound to, that of rectangles.
__attribute__((visibility("default"))) extern GLenum CVOpenGLTextureGetTarget(CVOpenGLTextureRef _Nonnull image) API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
/// The number OpenGL knows the texture by.
__attribute__((visibility("default"))) extern GLuint CVOpenGLTextureGetName(CVOpenGLTextureRef _Nonnull image) API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
/// Whether the first row of the texture is the top of the picture.
__attribute__((visibility("default"))) extern Boolean CVOpenGLTextureIsFlipped(CVOpenGLTextureRef _Nonnull image) API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
/// Where the corners of the part to be seen are in the texture, in pixels.
__attribute__((visibility("default"))) extern void CVOpenGLTextureGetCleanTexCoords(CVOpenGLTextureRef _Nonnull image, GLfloat lowerLeft[_Nonnull 2], GLfloat lowerRight[_Nonnull 2], GLfloat upperRight[_Nonnull 2], GLfloat upperLeft[_Nonnull 2]) API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);

#ifdef __cplusplus
}
#endif
#endif

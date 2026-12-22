#pragma once
#include <os/availability.h>
#include <CoreVideo/CVBase.h>
#include <CoreVideo/CVReturn.h>
#include <CoreVideo/CVImageBuffer.h>
#include <OpenGL/OpenGL.h>
#include <OpenGL/gltypes.h>
#include <stddef.h>
#include <stdint.h>

typedef CVImageBufferRef CVOpenGLTextureRef;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern CFTypeID CVOpenGLTextureGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
__attribute__((visibility("default"))) extern CVOpenGLTextureRef _Nullable CVOpenGLTextureRetain(CVOpenGLTextureRef _Nullable texture) API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
__attribute__((visibility("default"))) extern void CVOpenGLTextureRelease(__attribute__((cf_consumed)) CVOpenGLTextureRef _Nullable texture) API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
__attribute__((visibility("default"))) extern GLenum CVOpenGLTextureGetTarget(CVOpenGLTextureRef _Nonnull image) API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
__attribute__((visibility("default"))) extern GLuint CVOpenGLTextureGetName(CVOpenGLTextureRef _Nonnull image) API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
__attribute__((visibility("default"))) extern Boolean CVOpenGLTextureIsFlipped(CVOpenGLTextureRef _Nonnull image) API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);
__attribute__((visibility("default"))) extern void CVOpenGLTextureGetCleanTexCoords(CVOpenGLTextureRef _Nonnull image, GLfloat lowerLeft[_Nonnull 2], GLfloat lowerRight[_Nonnull 2], GLfloat upperRight[_Nonnull 2], GLfloat upperLeft[_Nonnull 2]) API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) API_UNAVAILABLE(macCatalyst);

#ifdef __cplusplus
}
#endif

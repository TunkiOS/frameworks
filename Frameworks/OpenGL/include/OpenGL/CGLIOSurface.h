#pragma once
#include <os/availability.h>
#include <AvailabilityMacros.h>
#include <OpenGL/CGLTypes.h>
#include <OpenGL/gltypes.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) __IOSurface;
typedef struct __IOSurface *IOSurfaceRef __attribute__((swift_name("IOSurfaceRef")));
extern CGLError CGLTexImageIOSurface2D(CGLContextObj _Nonnull ctx, GLenum target, GLenum internal_format, GLsizei width, GLsizei height, GLenum format, GLenum type, IOSurfaceRef _Nonnull ioSurface, GLuint plane) API_AVAILABLE(macos(10.6));

#ifdef __cplusplus
}
#endif

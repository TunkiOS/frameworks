#pragma once
#include <os/availability.h>
#include <OpenCL/cl_gl.h>
#include <OpenGL/CGLTypes.h>
#include <OpenGL/CGLDevice.h>

#define CL_CONTEXT_PROPERTY_USE_CGL_SHAREGROUP_APPLE 0x10000000

#ifdef __cplusplus
extern "C" {
#endif

cl_int clGetGLContextInfoAPPLE(cl_context _Nonnull, void * _Nonnull, cl_gl_platform_info, size_t, void * _Nullable, size_t * _Nullable) __attribute__((weak_import)) API_AVAILABLE(macos(10.6));

#define CL_CGL_DEVICE_FOR_CURRENT_VIRTUAL_SCREEN_APPLE 0x10000002
#define CL_CGL_DEVICES_FOR_SUPPORTED_VIRTUAL_SCREENS_APPLE 0x10000003
#define CL_INVALID_GL_CONTEXT_APPLE -1000
#define CL_COMMAND_GL_FENCE_SYNC_OBJECT_KHR 0x200D

extern cl_event _Nullable clCreateEventFromGLsyncKHR(cl_context _Nonnull, cl_GLsync _Nonnull, cl_int * _Nullable) __attribute__((weak_import)) API_AVAILABLE(macos(10.7));
#ifdef __OBJC__
struct __attribute__((objc_bridge(id))) __IOSurface;
typedef struct __IOSurface *IOSurfaceRef __attribute__((swift_name("IOSurfaceRef")));
#else
struct __attribute__((objc_bridge(id))) __IOSurface;
typedef struct __IOSurface *IOSurfaceRef;
#endif
cl_mem _Nullable clCreateImageFromIOSurface2DAPPLE(cl_context _Nonnull, cl_mem_flags, const cl_image_format * _Nonnull, size_t, size_t, IOSurfaceRef _Nonnull, cl_int * _Nullable) __attribute__((weak_import)) API_AVAILABLE(macos(10.7));
typedef intptr_t cl_iosurface_properties_APPLE;

#define CL_IOSURFACE_REF_APPLE 0x10000019
#define CL_IOSURFACE_PLANE_APPLE 0x1000001a

cl_mem _Nullable clCreateImageFromIOSurfaceWithPropertiesAPPLE(cl_context _Nonnull, cl_mem_flags, const cl_image_format * _Nonnull, const cl_image_desc * _Nonnull, cl_iosurface_properties_APPLE * _Nonnull, cl_int * _Nullable) __attribute__((weak_import)) API_AVAILABLE(macos(10.8));

#define CL_IMAGE_IOSURFACE_APPLE 0x1000001b
#define CL_IMAGE_IOSURFACE_PLANE_APPLE 0x1000001c

#ifdef __cplusplus
}
#endif

#pragma once
#include <os/availability.h>
#include <OpenGL/CGLTypes.h>
#include <OpenGL/gltypes.h>

#ifdef __cplusplus
extern "C" {
#endif

struct CGLShareGroupRec;
typedef struct CGLShareGroupRec *CGLShareGroupObj API_AVAILABLE(macos(10.6));
CGLShareGroupObj _Nullable CGLGetShareGroup(CGLContextObj _Nonnull ctx) API_AVAILABLE(macos(10.6));
struct _cl_device_id;
typedef struct _cl_device_id *cl_device_id API_AVAILABLE(macos(10.10));
cl_device_id _Nonnull CGLGetDeviceFromGLRenderer(GLint rendererID) API_AVAILABLE(macos(10.10));

#ifdef __cplusplus
}
#endif

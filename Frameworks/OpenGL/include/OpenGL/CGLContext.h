#pragma once
#include <os/availability.h>
#include <OpenGL/gliContext.h>
#include <OpenGL/gliDispatch.h>

#ifdef __cplusplus
extern "C" {
#endif

struct _CGLPrivateObject;
typedef struct _CGLPrivateObject *CGLPrivateObj;

struct _CGLContextObject {
    GLIContext rend;
    GLIFunctionDispatch disp;
    CGLPrivateObj priv;
    void *stak;
};

#ifdef __cplusplus
}
#endif

#pragma once
#include <os/availability.h>
#include <OpenGL/CGLTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

extern CGLError CGLSetCurrentContext(CGLContextObj _Nullable ctx);
extern CGLContextObj _Nullable CGLGetCurrentContext(void);

#ifdef __cplusplus
}
#endif

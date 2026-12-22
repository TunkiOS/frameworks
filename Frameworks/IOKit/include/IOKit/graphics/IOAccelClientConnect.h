#pragma once
#include <os/availability.h>

#define kIOAcceleratorClassName "IOAccelerator"

#ifdef __cplusplus
extern "C" {
#endif

enum eIOAcceleratorClientTypes {
    kIOAccelSurfaceClientType,
    kIOAccelNumClientTypes,
    kIOAccelSurface2ClientType = 32
};

#ifdef __cplusplus
}
#endif

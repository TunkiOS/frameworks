#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

struct IOGraphicsEngineContext {
    OSSpinLock contextLock;
    IOOptionBits state;
    void *owner;
    UInt32 version;
    IOByteCount structSize;
    UInt32 reserved[8];
};
typedef volatile struct IOGraphicsEngineContext IOGraphicsEngineContext;

enum {
    kIOGraphicsEngineContext = 100
};

enum {
    kIOGraphicsEngineContextVersion = 1
};

#ifdef __cplusplus
}
#endif

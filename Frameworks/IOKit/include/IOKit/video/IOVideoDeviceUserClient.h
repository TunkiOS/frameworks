#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kIOVideoDeviceMethodOpen = 0,
    kIOVideoDeviceMethodClose,
    kIOVideoDeviceMethodGetMode,
    kIOVideoDeviceMethodSetMode,
    kIOVideoDeviceMethodSetControlValue,
    kIOVideoDeviceMethodOpenStream,
    kIOVideoDeviceMethodCloseStream,
    kIOVideoDeviceMethodSetStreamFormat,
    kIOVideoDeviceMethodStartStream,
    kIOVideoDeviceMethodStopStream,
    kIOVideoDeviceMethodSuspendStream,
    kIOVideoDeviceMethodCount
};

#ifdef __cplusplus
}
#endif

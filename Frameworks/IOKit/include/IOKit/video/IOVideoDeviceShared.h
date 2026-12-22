#pragma once
#include <os/availability.h>
#include <sys/cdefs.h>
#include <IOKit/IOTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kIOVideoDevicePortTypeNotification,
    kIOVideoDevicePortTypeOutput,
    kIOVideoDevicePortTypeInput
};

#ifdef __cplusplus
}
#endif

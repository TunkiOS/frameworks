#pragma once
#include <os/availability.h>
#ifdef __OBJC__

typedef enum {
    CMErrorNULL = 100,
    CMErrorDeviceRequiresMovement,
    CMErrorTrueNorthNotAvailable,
    CMErrorUnknown,
    CMErrorMotionActivityNotAvailable,
    CMErrorMotionActivityNotAuthorized,
    CMErrorMotionActivityNotEntitled,
    CMErrorInvalidParameter,
    CMErrorInvalidAction,
    CMErrorNotAvailable,
    CMErrorNotEntitled,
    CMErrorNotAuthorized,
    CMErrorNilData,
    CMErrorSize
} CMError;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
int CMError;
#endif

#ifdef __cplusplus
}
#endif

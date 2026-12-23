#pragma once
#include <os/availability.h>
#ifdef __OBJC__

/// What went wrong.
typedef enum {
    /// Nothing.
    CMErrorNULL = 100,
    /// The device has to be moved first.
    CMErrorDeviceRequiresMovement,
    /// True north isn't known.
    CMErrorTrueNorthNotAvailable,
    /// It isn't known.
    CMErrorUnknown,
    /// This device can't tell what the user does.
    CMErrorMotionActivityNotAvailable,
    /// The user doesn't let the program know what they do.
    CMErrorMotionActivityNotAuthorized,
    /// The program lacks an entitlement for what the user does.
    CMErrorMotionActivityNotEntitled,
    /// An argument makes no sense.
    CMErrorInvalidParameter,
    /// This can't be done now.
    CMErrorInvalidAction,
    /// This device can't do it.
    CMErrorNotAvailable,
    /// The program lacks an entitlement.
    CMErrorNotEntitled,
    /// The user doesn't let the program have this data.
    CMErrorNotAuthorized,
    /// There is no data.
    CMErrorNilData,
    /// There is too much data.
    CMErrorSize
} CMError;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
/// The number of an error.
int CMError;
#endif

#ifdef __cplusplus
}
#endif

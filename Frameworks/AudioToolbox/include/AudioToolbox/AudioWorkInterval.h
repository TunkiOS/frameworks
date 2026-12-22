#pragma once
#include <os/availability.h>
#include <CoreFoundation/CFBase.h>
#include <os/workgroup.h>

#ifdef __cplusplus
extern "C" {
#endif

os_workgroup_interval_t _Nonnull AudioWorkIntervalCreate(const char * _Nonnull name, os_clockid_t clock, os_workgroup_attr_t _Nullable attr) API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));

#ifdef __cplusplus
}
#endif

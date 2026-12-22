#pragma once
#include <os/availability.h>
#include <mach/port.h>
#include <IOKit/hidsystem/IOLLEvent.h>
#include <IOKit/hidsystem/IOHIDTypes.h>
#include <AvailabilityMacros.h>
#include <IOKit/IOKitLib.h>

typedef mach_port_t NXEventHandle;

#ifdef __cplusplus
extern "C" {
#endif

NXEventHandle NXOpenEventStatus(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.12));
void NXCloseEventStatus(NXEventHandle handle) API_DEPRECATED("No longer supported.", macos(10.0, 10.12));
extern NXEventSystemInfoType NXEventSystemInfo(NXEventHandle handle, char *flavor, int *evs_info, unsigned int *evs_info_cnt) __attribute__((deprecated("No longer supported.")));
extern void NXSetKeyRepeatInterval(NXEventHandle handle, double seconds) API_DEPRECATED("No longer supported.", macos(10.0, 10.12));
extern double NXKeyRepeatInterval(NXEventHandle handle) API_DEPRECATED("No longer supported.", macos(10.0, 10.12));
extern void NXSetKeyRepeatThreshold(NXEventHandle handle, double threshold) API_DEPRECATED("No longer supported.", macos(10.0, 10.12));
extern double NXKeyRepeatThreshold(NXEventHandle handle) API_DEPRECATED("No longer supported.", macos(10.0, 10.12));
extern void NXResetKeyboard(NXEventHandle handle) __attribute__((deprecated("No longer supported.")));
extern void NXSetClickTime(NXEventHandle handle, double seconds) API_DEPRECATED("No longer supported.", macos(10.0, 10.12));
extern double NXClickTime(NXEventHandle handle) API_DEPRECATED("No longer supported.", macos(10.0, 10.12));
extern void NXSetClickSpace(NXEventHandle handle, NXSize *area) API_DEPRECATED("No longer supported.", macos(10.0, 10.12));
extern void NXGetClickSpace(NXEventHandle handle, NXSize *area) API_DEPRECATED("No longer supported.", macos(10.0, 10.12));
extern void NXResetMouse(NXEventHandle handle) __attribute__((deprecated("No longer supported.")));

#ifdef __cplusplus
}
#endif

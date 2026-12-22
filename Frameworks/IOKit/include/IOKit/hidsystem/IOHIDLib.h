#pragma once
#include <os/availability.h>
#include <IOKit/hidsystem/IOHIDShared.h>
#include <sys/cdefs.h>

#ifdef __cplusplus
extern "C" {
#endif

extern kern_return_t IOHIDCreateSharedMemory(io_connect_t connect, unsigned int version);
extern kern_return_t IOHIDSetEventsEnable(io_connect_t connect, boolean_t enable);
extern kern_return_t IOHIDSetCursorEnable(io_connect_t connect, boolean_t enable) API_DEPRECATED("No longer supported.", macos(11.0, 11.0));

enum {
    kIOHIDSetGlobalEventFlags = 1,
    kIOHIDSetCursorPosition = 2,
    kIOHIDSetRelativeCursorPosition = 4,
    kIOHIDPostHIDManagerEvent = 8
};

#define HIDPostEventDeprecatedMsg "Use CGSEventTap for posting HID events, IOHIDUserDevice for simulating HID device, IOPMAssertionDeclareUserActivity for reporting user activity"

extern kern_return_t IOHIDPostEvent(io_connect_t connect, UInt32 eventType, IOGPoint location, const NXEventData *eventData, UInt32 eventDataVersion, IOOptionBits eventFlags, IOOptionBits options) API_DEPRECATED("No longer supported.", macos(11.0, 11.0));
extern kern_return_t IOHIDSetMouseLocation(io_connect_t connect, int x, int y) API_DEPRECATED("No longer supported.", macos(11.0, 11.0));
extern kern_return_t IOHIDGetButtonEventNum(io_connect_t connect, NXMouseButton button, int *eventNum) __attribute__((deprecated("No longer supported.")));
extern kern_return_t IOHIDGetScrollAcceleration(io_connect_t handle, double *acceleration) API_DEPRECATED("No longer supported.", macos(10.0, 10.12));
extern kern_return_t IOHIDSetScrollAcceleration(io_connect_t handle, double acceleration) API_DEPRECATED("No longer supported.", macos(10.0, 10.12));
extern kern_return_t IOHIDGetMouseAcceleration(io_connect_t handle, double *acceleration) API_DEPRECATED("No longer supported.", macos(10.0, 10.12));
extern kern_return_t IOHIDSetMouseAcceleration(io_connect_t handle, double acceleration) API_DEPRECATED("No longer supported.", macos(10.0, 10.12));
extern kern_return_t IOHIDGetMouseButtonMode(io_connect_t handle, int *mode) API_DEPRECATED("No longer supported.", macos(11.0, 11.0));
extern kern_return_t IOHIDSetMouseButtonMode(io_connect_t handle, int mode) API_DEPRECATED("No longer supported.", macos(10.0, 10.12));
extern kern_return_t IOHIDGetAccelerationWithKey(io_connect_t handle, CFStringRef key, double *acceleration) API_DEPRECATED("No longer supported.", macos(10.0, 10.12));
extern kern_return_t IOHIDSetAccelerationWithKey(io_connect_t handle, CFStringRef key, double acceleration) API_DEPRECATED("No longer supported.", macos(10.0, 10.12));
extern kern_return_t IOHIDGetParameter(io_connect_t handle, CFStringRef key, IOByteCount maxSize, void *bytes, IOByteCount *actualSize) API_DEPRECATED("No longer supported.", macos(10.0, 10.12));
extern kern_return_t IOHIDSetParameter(io_connect_t handle, CFStringRef key, const void *bytes, IOByteCount size) API_DEPRECATED("No longer supported.", macos(10.0, 10.12));
extern kern_return_t IOHIDCopyCFTypeParameter(io_connect_t handle, CFStringRef key, CFTypeRef *parameter);
extern kern_return_t IOHIDSetCFTypeParameter(io_connect_t handle, CFStringRef key, CFTypeRef parameter);
extern kern_return_t IOHIDGetStateForSelector(io_connect_t handle, int selector, UInt32 *state);
extern kern_return_t IOHIDSetStateForSelector(io_connect_t handle, int selector, UInt32 state);
extern kern_return_t IOHIDGetModifierLockState(io_connect_t handle, int selector, bool *state);
extern kern_return_t IOHIDSetModifierLockState(io_connect_t handle, int selector, bool state);
extern kern_return_t IOHIDRegisterVirtualDisplay(io_connect_t handle, UInt32 *display_token) API_DEPRECATED("No longer supported.", macos(10.0, 11.0));
extern kern_return_t IOHIDUnregisterVirtualDisplay(io_connect_t handle, UInt32 display_token) API_DEPRECATED("No longer supported.", macos(10.0, 11.0));
extern kern_return_t IOHIDSetVirtualDisplayBounds(io_connect_t handle, UInt32 display_token, const IOGBounds *bounds) API_DEPRECATED("No longer supported.", macos(10.0, 11.0));
extern kern_return_t IOHIDGetActivityState(io_connect_t handle, bool *hidActivityIdle) API_DEPRECATED("No longer supported.", macos(11.0, 11.0));

typedef enum {
    kIOHIDRequestTypePostEvent,
    kIOHIDRequestTypeListenEvent
} IOHIDRequestType;

typedef enum {
    kIOHIDAccessTypeGranted,
    kIOHIDAccessTypeDenied,
    kIOHIDAccessTypeUnknown
} IOHIDAccessType;
IOHIDAccessType IOHIDCheckAccess(IOHIDRequestType requestType) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
bool IOHIDRequestAccess(IOHIDRequestType requestType) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
bool IOHIDAccessCheckAuditToken(IOHIDRequestType requestType, audit_token_t token) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));

#ifdef __cplusplus
}
#endif

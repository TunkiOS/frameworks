#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __DRNotificationCenter;
typedef struct __DRNotificationCenter *DRNotificationCenterRef;
typedef void (*DRNotificationCallback)(DRNotificationCenterRef, void *, CFStringRef, DRTypeRef, CFDictionaryRef);
extern CFTypeID DRNotificationCenterGetTypeID(void) API_AVAILABLE(macos(10.2));
extern DRNotificationCenterRef DRNotificationCenterCreate(void) API_AVAILABLE(macos(10.2));
extern CFRunLoopSourceRef DRNotificationCenterCreateRunLoopSource(DRNotificationCenterRef center) API_AVAILABLE(macos(10.2));
extern void DRNotificationCenterAddObserver(DRNotificationCenterRef center, const void *observer, DRNotificationCallback callback, CFStringRef name, DRTypeRef object) API_AVAILABLE(macos(10.2));
extern void DRNotificationCenterRemoveObserver(DRNotificationCenterRef center, const void *observer, CFStringRef name, DRTypeRef object) API_AVAILABLE(macos(10.2));

#ifdef __cplusplus
}
#endif

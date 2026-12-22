#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __DRErase;
typedef struct __DRErase *DREraseRef;
extern CFTypeID DREraseGetTypeID(void) API_AVAILABLE(macos(10.2));
extern DREraseRef DREraseCreate(DRDeviceRef device) API_AVAILABLE(macos(10.2));
extern OSStatus DREraseStart(DREraseRef erase) API_AVAILABLE(macos(10.2));
extern CFDictionaryRef DREraseCopyStatus(DREraseRef erase) API_AVAILABLE(macos(10.2));
extern const CFStringRef kDREraseStatusChangedNotification API_AVAILABLE(macos(10.2));
extern DRDeviceRef DREraseGetDevice(DREraseRef erase) API_AVAILABLE(macos(10.2));
extern void DREraseSetProperties(DREraseRef erase, CFDictionaryRef properties) API_AVAILABLE(macos(10.2));
extern CFDictionaryRef DREraseGetProperties(DREraseRef erase) API_AVAILABLE(macos(10.2));
extern const CFStringRef kDREraseTypeKey API_AVAILABLE(macos(10.2));
extern const CFStringRef kDREraseTypeQuick API_AVAILABLE(macos(10.2));
extern const CFStringRef kDREraseTypeComplete API_AVAILABLE(macos(10.2));

#ifdef __cplusplus
}
#endif

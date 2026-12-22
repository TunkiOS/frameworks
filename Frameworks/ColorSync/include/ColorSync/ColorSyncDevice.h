#pragma once
#include <os/availability.h>
#include <ColorSync/ColorSyncProfile.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern CFStringRef kColorSyncDeviceID API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFStringRef kColorSyncDeviceClass API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFStringRef kColorSyncCameraDeviceClass API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFStringRef kColorSyncDisplayDeviceClass API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFStringRef kColorSyncPrinterDeviceClass API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFStringRef kColorSyncScannerDeviceClass API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFStringRef kColorSyncDeviceProfileURL API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFStringRef kColorSyncDeviceDescription API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFStringRef kColorSyncDeviceDescriptions API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFStringRef kColorSyncFactoryProfiles API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFStringRef kColorSyncCustomProfiles API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFStringRef kColorSyncDeviceModeDescription API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFStringRef kColorSyncDeviceModeDescriptions API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFStringRef kColorSyncDeviceDefaultProfileID API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFStringRef kColorSyncDeviceHostScope API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFStringRef kColorSyncDeviceUserScope API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFStringRef kColorSyncProfileHostScope API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFStringRef kColorSyncProfileUserScope API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFStringRef kColorSyncDeviceProfileIsFactory API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFStringRef kColorSyncDeviceProfileIsDefault API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFStringRef kColorSyncDeviceProfileIsCurrent API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFStringRef kColorSyncDeviceProfileID API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFStringRef kColorSyncDeviceRegisteredNotification API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFStringRef kColorSyncDeviceUnregisteredNotification API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFStringRef kColorSyncDeviceProfilesNotification API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFStringRef kColorSyncDisplayDeviceProfilesNotification API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFStringRef kColorSyncProfileRepositoryChangeNotification API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFStringRef kColorSyncRegistrationUpdateWindowServer API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern bool ColorSyncRegisterDevice(CFStringRef _Nonnull deviceClass, CFUUIDRef _Nonnull deviceID, CFDictionaryRef _Nonnull deviceInfo) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern bool ColorSyncUnregisterDevice(CFStringRef _Nonnull deviceClass, CFUUIDRef _Nonnull deviceID) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern bool ColorSyncDeviceSetCustomProfiles(CFStringRef _Nonnull deviceClass, CFUUIDRef _Nonnull deviceID, CFDictionaryRef _Nonnull profileInfo) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFDictionaryRef _Nullable ColorSyncDeviceCopyDeviceInfo(CFStringRef _Nonnull deviceClass, CFUUIDRef _Nonnull devID) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
typedef bool (*ColorSyncDeviceProfileIterateCallback)(CFDictionaryRef _Nonnull, void * _Nullable) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern void ColorSyncIterateDeviceProfiles(ColorSyncDeviceProfileIterateCallback _Nonnull callBack, void * _Nullable userInfo) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFUUIDRef _Nonnull CGDisplayCreateUUIDFromDisplayID(uint32_t displayID) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern uint32_t CGDisplayGetDisplayIDFromUUID(CFUUIDRef _Nonnull uuid) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);

#ifdef __cplusplus
}
#endif

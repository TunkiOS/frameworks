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
__attribute__((visibility("default"))) extern bool ColorSyncRegisterDevice(CFStringRef COLORSYNC_NONNULL deviceClass, CFUUIDRef COLORSYNC_NONNULL deviceID, CFDictionaryRef COLORSYNC_NONNULL deviceInfo) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern bool ColorSyncUnregisterDevice(CFStringRef COLORSYNC_NONNULL deviceClass, CFUUIDRef COLORSYNC_NONNULL deviceID) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern bool ColorSyncDeviceSetCustomProfiles(CFStringRef COLORSYNC_NONNULL deviceClass, CFUUIDRef COLORSYNC_NONNULL deviceID, CFDictionaryRef COLORSYNC_NONNULL profileInfo) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFDictionaryRef _Nullable ColorSyncDeviceCopyDeviceInfo(CFStringRef COLORSYNC_NONNULL deviceClass, CFUUIDRef COLORSYNC_NONNULL devID) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
typedef bool (*ColorSyncDeviceProfileIterateCallback)(CFDictionaryRef COLORSYNC_NONNULL, void * _Nullable) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern void ColorSyncIterateDeviceProfiles(ColorSyncDeviceProfileIterateCallback COLORSYNC_NONNULL callBack, void * _Nullable userInfo) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFUUIDRef COLORSYNC_NONNULL CGDisplayCreateUUIDFromDisplayID(uint32_t displayID) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern uint32_t CGDisplayGetDisplayIDFromUUID(CFUUIDRef COLORSYNC_NONNULL uuid) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);

#ifdef __cplusplus
}
#endif

#pragma once
#include <os/availability.h>
#include <MediaAccessibility/MADefinitions.h>
#include <AvailabilityMacros.h>
#include <CoreFoundation/CoreFoundation.h>
#include <CoreFoundation/CFBase.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kMAAudibleMediaSettingsChangedNotification;
__attribute__((visibility("default"))) extern const CFStringRef MAMediaCharacteristicDescribesVideoForAccessibility API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern CFArrayRef _Nonnull MAAudibleMediaCopyPreferredCharacteristics(void) API_AVAILABLE(macos(10.10));

#ifdef __cplusplus
}
#endif

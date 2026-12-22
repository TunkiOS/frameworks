#pragma once
#include <os/availability.h>
#include <MediaAccessibility/MADefinitions.h>
#include <CoreFoundation/CoreFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern bool MADimFlashingLightsEnabled(void) API_AVAILABLE(macos(13.3));
__attribute__((visibility("default"))) extern const CFStringRef kMADimFlashingLightsChangedNotification API_AVAILABLE(macos(13.3));

#ifdef __cplusplus
}
#endif

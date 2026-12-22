#pragma once
#include <os/availability.h>
#include <AvailabilityMacros.h>
#include <MediaAccessibility/MADefinitions.h>
#include <CoreFoundation/CoreFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern CFStringRef _Nullable MAImageCaptioningCopyCaption(CFURLRef _Nonnull url, __attribute__((cf_returns_retained)) CFErrorRef _Nullable *error) API_AVAILABLE(ios(13.0), watchos(6.0), tvos(13.0), macos(10.15)) __attribute__((cf_returns_retained));
__attribute__((visibility("default"))) extern bool MAImageCaptioningSetCaption(CFURLRef _Nonnull url, CFStringRef _Nullable string, __attribute__((cf_returns_retained)) CFErrorRef _Nullable *error) API_AVAILABLE(ios(13.0), watchos(6.0), tvos(13.0), macos(10.15));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull MAImageCaptioningCopyMetadataTagPath(void) API_AVAILABLE(ios(13.0), watchos(6.0), tvos(13.0), macos(10.15)) __attribute__((cf_returns_retained));

#ifdef __cplusplus
}
#endif

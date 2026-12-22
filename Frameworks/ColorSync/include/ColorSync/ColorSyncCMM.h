#pragma once
#include <os/availability.h>
#include <ColorSync/ColorSyncProfile.h>
#include <ColorSync/ColorSyncTransform.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) ColorSyncCMM;
typedef struct ColorSyncCMM *ColorSyncCMMRef;
__attribute__((visibility("default"))) extern CFTypeID ColorSyncCMMGetTypeID(void) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern ColorSyncCMMRef _Nullable ColorSyncCMMCreate(CFBundleRef _Nonnull cmmBundle) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFBundleRef _Nullable ColorSyncCMMGetBundle(ColorSyncCMMRef _Nonnull) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFStringRef _Nullable ColorSyncCMMCopyLocalizedName(ColorSyncCMMRef _Nonnull) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFStringRef _Nullable ColorSyncCMMCopyCMMIdentifier(ColorSyncCMMRef _Nonnull) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
typedef bool (*ColorSyncCMMIterateCallback)(ColorSyncCMMRef _Nonnull, void * _Nonnull) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern void ColorSyncIterateInstalledCMMs(ColorSyncCMMIterateCallback _Nonnull callBack, void * _Nullable userInfo) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
typedef bool (*CMMInitializeLinkProfileProc)(ColorSyncMutableProfileRef _Nonnull, CFArrayRef _Nonnull, CFDictionaryRef _Nullable);
typedef bool (*CMMInitializeTransformProc)(ColorSyncTransformRef _Nonnull, CFArrayRef _Nonnull, CFDictionaryRef _Nullable);
typedef bool (*CMMApplyTransformProc)(ColorSyncTransformRef _Nonnull, size_t, size_t, size_t, void * _Nonnull * _Nonnull, ColorSyncDataDepth, ColorSyncDataLayout, size_t, size_t, const void * _Nonnull * _Nonnull, ColorSyncDataDepth, ColorSyncDataLayout, size_t, CFDictionaryRef _Nullable);
typedef CFTypeRef _Nullable (*CMMCreateTransformPropertyProc)(ColorSyncTransformRef _Nullable, CFTypeRef _Nonnull, CFDictionaryRef _Nullable);
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kCMMInitializeLinkProfileProcName API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kCMMInitializeTransformProcName API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kCMMApplyTransformProcName API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kCMMCreateTransformPropertyProcName API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);

#ifdef __cplusplus
}
#endif

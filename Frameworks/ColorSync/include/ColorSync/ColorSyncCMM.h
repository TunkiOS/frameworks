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
__attribute__((visibility("default"))) extern ColorSyncCMMRef _Nullable ColorSyncCMMCreate(CFBundleRef COLORSYNC_NONNULL cmmBundle) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFBundleRef _Nullable ColorSyncCMMGetBundle(ColorSyncCMMRef COLORSYNC_NONNULL) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFStringRef _Nullable ColorSyncCMMCopyLocalizedName(ColorSyncCMMRef COLORSYNC_NONNULL) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFStringRef _Nullable ColorSyncCMMCopyCMMIdentifier(ColorSyncCMMRef COLORSYNC_NONNULL) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
typedef bool (*ColorSyncCMMIterateCallback)(ColorSyncCMMRef COLORSYNC_NONNULL, void * COLORSYNC_NONNULL) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern void ColorSyncIterateInstalledCMMs(ColorSyncCMMIterateCallback COLORSYNC_NONNULL callBack, void * _Nullable userInfo) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
typedef bool (*CMMInitializeLinkProfileProc)(ColorSyncMutableProfileRef COLORSYNC_NONNULL, CFArrayRef COLORSYNC_NONNULL, CFDictionaryRef _Nullable);
typedef bool (*CMMInitializeTransformProc)(ColorSyncTransformRef COLORSYNC_NONNULL, CFArrayRef COLORSYNC_NONNULL, CFDictionaryRef _Nullable);
typedef bool (*CMMApplyTransformProc)(ColorSyncTransformRef COLORSYNC_NONNULL, size_t, size_t, size_t, void * _Nonnull * _Nonnull, ColorSyncDataDepth, ColorSyncDataLayout, size_t, size_t, const void * _Nonnull * _Nonnull, ColorSyncDataDepth, ColorSyncDataLayout, size_t, CFDictionaryRef _Nullable);
typedef CFTypeRef _Nullable (*CMMCreateTransformPropertyProc)(ColorSyncTransformRef _Nullable, CFTypeRef COLORSYNC_NONNULL, CFDictionaryRef _Nullable);
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kCMMInitializeLinkProfileProcName API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kCMMInitializeTransformProcName API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kCMMApplyTransformProcName API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kCMMCreateTransformPropertyProcName API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);

#ifdef __cplusplus
}
#endif

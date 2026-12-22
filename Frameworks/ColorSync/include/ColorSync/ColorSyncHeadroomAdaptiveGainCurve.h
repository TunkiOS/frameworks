#pragma once
#include <os/availability.h>
#include <ColorSync/ColorSyncBase.h>
#include <ColorSync/ColorSyncProfile.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) extern ColorSyncProfileRef _Nullable ColorSyncProfileCreateCopyWithHeadroomAdaptiveGainCurveMetadata(ColorSyncProfileRef _Nonnull profile, CFDataRef _Nonnull data, CFDictionaryRef _Nullable options) __attribute__((swift_private)) __attribute__((cf_returns_retained));
__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) extern CFDataRef _Nullable ColorSyncProfileCopyHeadroomAdaptiveGainCurveMetadata(ColorSyncProfileRef _Nonnull profile) __attribute__((swift_private)) __attribute__((cf_returns_retained));
__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) extern ColorSyncProfileRef _Nullable ColorSyncProfileCreateCopyWithHeadroomAdaptiveGainCurveInfoDictionary(ColorSyncProfileRef _Nonnull profile, CFDictionaryRef _Nonnull info) __attribute__((swift_private)) __attribute__((cf_returns_retained));
__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) extern CFDictionaryRef _Nullable ColorSyncProfileCopyHeadroomAdaptiveGainCurveInfoDictionary(ColorSyncProfileRef _Nonnull profile) __attribute__((swift_private)) __attribute__((cf_returns_retained));
__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) extern bool ColorSyncProfileContainsHeadroomAdaptiveGainCurve(ColorSyncProfileRef _Nonnull profile);
__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) extern CFStringRef _Nonnull kColorSyncHeadroomAdaptiveGainCurveApplicationVersion;
__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) extern CFStringRef _Nonnull kColorSyncHeadroomAdaptiveGainCurveColorVolumeTransform;
__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) extern CFStringRef _Nonnull kColorSyncCustomHDRReferenceWhite;
__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) extern CFStringRef _Nonnull kColorSyncHeadroomAdaptiveToneMappingInfo;
__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) extern CFStringRef _Nonnull kColorSyncBaselineHeadroomStops;
__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) extern CFStringRef _Nonnull kColorSyncHeadroomAdaptiveGainCurveInfo;
__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) extern CFStringRef _Nonnull kColorSyncAlternateCurveCount;
__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) extern CFStringRef _Nonnull kColorSyncAlternateGainCurveInfo;
__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) extern CFStringRef _Nonnull kColorSyncGainCurveChromaticities;
__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) extern CFStringRef _Nonnull kColorSyncCommonComponentMixing;
__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) extern CFStringRef _Nonnull kColorSyncCommonCurveParameters;
__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) extern CFStringRef _Nonnull kColorSyncAlternateCurveHeadroomStops;
__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) extern CFStringRef _Nonnull kColorSyncComponentMix;
__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) extern CFStringRef _Nonnull kColorSyncComponentCoefficients;
__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) extern CFStringRef _Nonnull kColorSyncCoefficientRed;
__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) extern CFStringRef _Nonnull kColorSyncCoefficientGreen;
__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) extern CFStringRef _Nonnull kColorSyncCoefficientBlue;
__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) extern CFStringRef _Nonnull kColorSyncCoefficientMaxRGB;
__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) extern CFStringRef _Nonnull kColorSyncCoefficientMinRGB;
__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) extern CFStringRef _Nonnull kColorSyncCoefficientComponent;
__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) extern CFStringRef _Nonnull kColorSyncMaxControlPointIndex;
__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) extern CFStringRef _Nonnull kColorSyncInterpolateSlopes;
__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) extern CFStringRef _Nonnull kColorSyncControlPointsX;
__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) extern CFStringRef _Nonnull kColorSyncControlPointsY;
__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) extern CFStringRef _Nonnull kColorSyncControlPointSlopes;

#ifdef __cplusplus
}
#endif

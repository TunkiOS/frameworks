#pragma once
#include <os/availability.h>
#include <ColorSync/ColorSyncBase.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) ColorSyncTransform;
typedef struct ColorSyncTransform *ColorSyncTransformRef;
__attribute__((visibility("default"))) extern CFTypeID ColorSyncTransformGetTypeID(void) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern ColorSyncTransformRef _Nullable ColorSyncTransformCreate(CFArrayRef _Nullable profileSequence, CFDictionaryRef _Nullable options) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFTypeRef _Nullable ColorSyncTransformCopyProperty(ColorSyncTransformRef COLORSYNC_NONNULL transform, CFTypeRef COLORSYNC_NONNULL key, CFDictionaryRef _Nullable options) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern void ColorSyncTransformSetProperty(ColorSyncTransformRef COLORSYNC_NONNULL transform, CFTypeRef COLORSYNC_NONNULL key, CFTypeRef _Nullable property) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFArrayRef _Nullable ColorSyncTransformGetProfileSequence(ColorSyncTransformRef COLORSYNC_NONNULL transform) API_AVAILABLE(macos(11.0), ios(16.0));

enum ColorSyncDataDepth {
    kColorSync1BitGamut = 1,
    kColorSync8BitInteger = 2,
    kColorSync16BitInteger = 3,
    kColorSync16BitFloat = 4,
    kColorSync32BitInteger = 5,
    kColorSync32BitNamedColorIndex = 6,
    kColorSync32BitFloat = 7,
    kColorSync10BitInteger = 8
};
typedef enum ColorSyncDataDepth ColorSyncDataDepth;

enum ColorSyncAlphaInfo {
    kColorSyncAlphaNone,
    kColorSyncAlphaPremultipliedLast,
    kColorSyncAlphaPremultipliedFirst,
    kColorSyncAlphaLast,
    kColorSyncAlphaFirst,
    kColorSyncAlphaNoneSkipLast,
    kColorSyncAlphaNoneSkipFirst
};
typedef enum ColorSyncAlphaInfo ColorSyncAlphaInfo;

enum {
    kColorSyncAlphaInfoMask = 31,
    kColorSyncByteOrderMask = 28672,
    kColorSyncByteOrderDefault = (0 << 12),
    kColorSyncByteOrder16Little = (1 << 12),
    kColorSyncByteOrder32Little = (2 << 12),
    kColorSyncByteOrder16Big = (3 << 12),
    kColorSyncByteOrder32Big = (4 << 12)
};
typedef uint32_t ColorSyncDataLayout;
__attribute__((visibility("default"))) extern bool ColorSyncTransformConvert(ColorSyncTransformRef COLORSYNC_NONNULL transform, size_t width, size_t height, void * COLORSYNC_NONNULL dst, ColorSyncDataDepth dstDepth, ColorSyncDataLayout dstLayout, size_t dstBytesPerRow, const void * COLORSYNC_NONNULL src, ColorSyncDataDepth srcDepth, ColorSyncDataLayout srcLayout, size_t srcBytesPerRow, CFDictionaryRef _Nullable options) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncProfile API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncRenderingIntent API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncRenderingIntentPerceptual API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncRenderingIntentRelative API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncRenderingIntentSaturation API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncRenderingIntentAbsolute API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncRenderingIntentUseProfileHeader API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncTransformTag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncTransformDeviceToPCS API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncTransformPCSToPCS API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncTransformPCSToDevice API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncTransformDeviceToDevice API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncTransformGamutCheck API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncBlackPointCompensation API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncExtendedRange API_AVAILABLE(macos(11.0), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncHDRDerivative API_AVAILABLE(macos(14.0), ios(17.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncPQDerivative API_AVAILABLE(macos(14.0), ios(17.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncHLGDerivative API_AVAILABLE(macos(14.0), ios(17.0));
__attribute__((visibility("default"))) extern CFStringRef kColorSyncPreferredCMM API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncConvertQuality API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncBestQuality API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncNormalQuality API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncDraftQuality API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncConvertUseExtendedRange API_AVAILABLE(macos(11.0), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncTransformInfo API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncTransformCreator API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncTransformSrcSpace API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncTransformDstSpace API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncTransformCodeFragmentType API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncTransformCodeFragmentMD5 API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncTransformFullConversionData API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncTransformSimplifiedConversionData API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncTransformParametricConversionData API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncTransformProfileSequnce API_AVAILABLE(macos(11.0), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncTransformUseITU709OETF API_AVAILABLE(macos(15.0), ios(18.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncConversionMatrix API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncConversionParamCurve0 API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncConversionParamCurve1 API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncConversionParamCurve2 API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncConversionParamCurve3 API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncConversionParamCurve4 API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncConversion1DLut API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncConversionGridPoints API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncConversionChannelID API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncConversion3DLut API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncConversionNDLut API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncConversionInpChan API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncConversionOutChan API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncConversionBPC API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef COLORSYNC_NONNULL kColorSyncFixedPointRange API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFTypeRef COLORSYNC_NONNULL ColorSyncCreateCodeFragment(CFArrayRef COLORSYNC_NONNULL profileSequence, CFDictionaryRef COLORSYNC_NONNULL options) API_AVAILABLE(macos(10.4), ios(16.0));

#ifdef __cplusplus
}
#endif

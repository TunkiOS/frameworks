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
__attribute__((visibility("default"))) extern CFTypeRef _Nullable ColorSyncTransformCopyProperty(ColorSyncTransformRef _Nonnull transform, CFTypeRef _Nonnull key, CFDictionaryRef _Nullable options) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern void ColorSyncTransformSetProperty(ColorSyncTransformRef _Nonnull transform, CFTypeRef _Nonnull key, CFTypeRef _Nullable property) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFArrayRef _Nullable ColorSyncTransformGetProfileSequence(ColorSyncTransformRef _Nonnull transform) API_AVAILABLE(macos(11.0), ios(16.0));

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
__attribute__((visibility("default"))) extern bool ColorSyncTransformConvert(ColorSyncTransformRef _Nonnull transform, size_t width, size_t height, void * _Nonnull dst, ColorSyncDataDepth dstDepth, ColorSyncDataLayout dstLayout, size_t dstBytesPerRow, const void * _Nonnull src, ColorSyncDataDepth srcDepth, ColorSyncDataLayout srcLayout, size_t srcBytesPerRow, CFDictionaryRef _Nullable options) API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncProfile API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncRenderingIntent API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncRenderingIntentPerceptual API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncRenderingIntentRelative API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncRenderingIntentSaturation API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncRenderingIntentAbsolute API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncRenderingIntentUseProfileHeader API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncTransformTag API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncTransformDeviceToPCS API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncTransformPCSToPCS API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncTransformPCSToDevice API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncTransformDeviceToDevice API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncTransformGamutCheck API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncBlackPointCompensation API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncExtendedRange API_AVAILABLE(macos(11.0), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncHDRDerivative API_AVAILABLE(macos(14.0), ios(17.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncPQDerivative API_AVAILABLE(macos(14.0), ios(17.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncHLGDerivative API_AVAILABLE(macos(14.0), ios(17.0));
__attribute__((visibility("default"))) extern CFStringRef kColorSyncPreferredCMM API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncConvertQuality API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncBestQuality API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncNormalQuality API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncDraftQuality API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncConvertUseExtendedRange API_AVAILABLE(macos(11.0), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncTransformInfo API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncTransformCreator API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncTransformSrcSpace API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncTransformDstSpace API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncTransformCodeFragmentType API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncTransformCodeFragmentMD5 API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncTransformFullConversionData API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncTransformSimplifiedConversionData API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncTransformParametricConversionData API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncTransformProfileSequnce API_AVAILABLE(macos(11.0), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncTransformUseITU709OETF API_AVAILABLE(macos(15.0), ios(18.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncConversionMatrix API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncConversionParamCurve0 API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncConversionParamCurve1 API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncConversionParamCurve2 API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncConversionParamCurve3 API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncConversionParamCurve4 API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncConversion1DLut API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncConversionGridPoints API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncConversionChannelID API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncConversion3DLut API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncConversionNDLut API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncConversionInpChan API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncConversionOutChan API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncConversionBPC API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull kColorSyncFixedPointRange API_AVAILABLE(macos(10.4), ios(16.0));
__attribute__((visibility("default"))) extern CFTypeRef _Nonnull ColorSyncCreateCodeFragment(CFArrayRef _Nonnull profileSequence, CFDictionaryRef _Nonnull options) API_AVAILABLE(macos(10.4), ios(16.0));

#ifdef __cplusplus
}
#endif

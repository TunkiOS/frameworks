#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>
#include <Availability.h>
#include <AvailabilityMacros.h>
#include <CoreVideo/CVImageBuffer.h>
#include <CoreFoundation/CFArray.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum : OSType {
    kCVPixelFormatType_1Monochrome = 1,
    kCVPixelFormatType_2Indexed = 2,
    kCVPixelFormatType_4Indexed = 4,
    kCVPixelFormatType_8Indexed = 8,
    kCVPixelFormatType_1IndexedGray_WhiteIsZero = 33,
    kCVPixelFormatType_2IndexedGray_WhiteIsZero = 34,
    kCVPixelFormatType_4IndexedGray_WhiteIsZero = 36,
    kCVPixelFormatType_8IndexedGray_WhiteIsZero = 40,
    kCVPixelFormatType_16BE555 = 16,
    kCVPixelFormatType_16LE555 = 'L555',
    kCVPixelFormatType_16LE5551 = '5551',
    kCVPixelFormatType_16BE565 = 'B565',
    kCVPixelFormatType_16LE565 = 'L565',
    kCVPixelFormatType_24RGB = 24,
    kCVPixelFormatType_24BGR = '24BG',
    kCVPixelFormatType_32ARGB = 32,
    kCVPixelFormatType_32BGRA = 'BGRA',
    kCVPixelFormatType_32ABGR = 'ABGR',
    kCVPixelFormatType_32RGBA = 'RGBA',
    kCVPixelFormatType_64ARGB = 'b64a',
    kCVPixelFormatType_64RGBALE = 'l64r',
    kCVPixelFormatType_48RGB = 'b48r',
    kCVPixelFormatType_32AlphaGray = 'b32a',
    kCVPixelFormatType_16Gray = 'b16g',
    kCVPixelFormatType_30RGB = 'R10k',
    kCVPixelFormatType_30RGB_r210 = 'r210',
    kCVPixelFormatType_422YpCbCr8 = '2vuy',
    kCVPixelFormatType_4444YpCbCrA8 = 'v408',
    kCVPixelFormatType_4444YpCbCrA8R = 'r408',
    kCVPixelFormatType_4444AYpCbCr8 = 'y408',
    kCVPixelFormatType_4444AYpCbCr16 = 'y416',
    kCVPixelFormatType_4444AYpCbCrFloat = 'r4fl',
    kCVPixelFormatType_444YpCbCr8 = 'v308',
    kCVPixelFormatType_422YpCbCr16 = 'v216',
    kCVPixelFormatType_422YpCbCr10 = 'v210',
    kCVPixelFormatType_444YpCbCr10 = 'v410',
    kCVPixelFormatType_420YpCbCr8Planar = 'y420',
    kCVPixelFormatType_420YpCbCr8PlanarFullRange = 'f420',
    kCVPixelFormatType_422YpCbCr_4A_8BiPlanar = 'a2vy',
    kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange = '420v',
    kCVPixelFormatType_420YpCbCr8BiPlanarFullRange = '420f',
    kCVPixelFormatType_422YpCbCr8BiPlanarVideoRange = '422v',
    kCVPixelFormatType_422YpCbCr8BiPlanarFullRange = '422f',
    kCVPixelFormatType_444YpCbCr8BiPlanarVideoRange = '444v',
    kCVPixelFormatType_444YpCbCr8BiPlanarFullRange = '444f',
    kCVPixelFormatType_422YpCbCr8_yuvs = 'yuvs',
    kCVPixelFormatType_422YpCbCr8FullRange = 'yuvf',
    kCVPixelFormatType_OneComponent8 = 'L008',
    kCVPixelFormatType_TwoComponent8 = '2C08',
    kCVPixelFormatType_30RGBLEPackedWideGamut = 'w30r',
    kCVPixelFormatType_ARGB2101010LEPacked = 'l10r',
    kCVPixelFormatType_40ARGBLEWideGamut = 'w40a',
    kCVPixelFormatType_40ARGBLEWideGamutPremultiplied = 'w40m',
    kCVPixelFormatType_OneComponent10 = 'L010',
    kCVPixelFormatType_OneComponent12 = 'L012',
    kCVPixelFormatType_OneComponent16 = 'L016',
    kCVPixelFormatType_TwoComponent16 = '2C16',
    kCVPixelFormatType_OneComponent16Half = 'L00h',
    kCVPixelFormatType_OneComponent32Float = 'L00f',
    kCVPixelFormatType_TwoComponent16Half = '2C0h',
    kCVPixelFormatType_TwoComponent32Float = '2C0f',
    kCVPixelFormatType_64RGBAHalf = 'RGhA',
    kCVPixelFormatType_128RGBAFloat = 'RGfA',
    kCVPixelFormatType_14Bayer_GRBG = 'grb4',
    kCVPixelFormatType_14Bayer_RGGB = 'rgg4',
    kCVPixelFormatType_14Bayer_BGGR = 'bgg4',
    kCVPixelFormatType_14Bayer_GBRG = 'gbr4',
    kCVPixelFormatType_DisparityFloat16 = 'hdis',
    kCVPixelFormatType_DisparityFloat32 = 'fdis',
    kCVPixelFormatType_DepthFloat16 = 'hdep',
    kCVPixelFormatType_DepthFloat32 = 'fdep',
    kCVPixelFormatType_420YpCbCr10BiPlanarVideoRange = 'x420',
    kCVPixelFormatType_422YpCbCr10BiPlanarVideoRange = 'x422',
    kCVPixelFormatType_444YpCbCr10BiPlanarVideoRange = 'x444',
    kCVPixelFormatType_420YpCbCr10BiPlanarFullRange = 'xf20',
    kCVPixelFormatType_422YpCbCr10BiPlanarFullRange = 'xf22',
    kCVPixelFormatType_444YpCbCr10BiPlanarFullRange = 'xf44',
    kCVPixelFormatType_420YpCbCr8VideoRange_8A_TriPlanar = 'v0a8',
    kCVPixelFormatType_16VersatileBayer = 'bp16',
    kCVPixelFormatType_96VersatileBayerPacked12 = 'btp2',
    kCVPixelFormatType_64RGBA_DownscaledProResRAW = 'bp64',
    kCVPixelFormatType_422YpCbCr16BiPlanarVideoRange = 'sv22',
    kCVPixelFormatType_444YpCbCr16BiPlanarVideoRange = 'sv44',
    kCVPixelFormatType_444YpCbCr16VideoRange_16A_TriPlanar = 's4as',
    kCVPixelFormatType_30RGBLE_8A_BiPlanar = 'b3a8'
};
#else

enum {
    kCVPixelFormatType_1Monochrome = 1,
    kCVPixelFormatType_2Indexed = 2,
    kCVPixelFormatType_4Indexed = 4,
    kCVPixelFormatType_8Indexed = 8,
    kCVPixelFormatType_1IndexedGray_WhiteIsZero = 33,
    kCVPixelFormatType_2IndexedGray_WhiteIsZero = 34,
    kCVPixelFormatType_4IndexedGray_WhiteIsZero = 36,
    kCVPixelFormatType_8IndexedGray_WhiteIsZero = 40,
    kCVPixelFormatType_16BE555 = 16,
    kCVPixelFormatType_16LE555 = 'L555',
    kCVPixelFormatType_16LE5551 = '5551',
    kCVPixelFormatType_16BE565 = 'B565',
    kCVPixelFormatType_16LE565 = 'L565',
    kCVPixelFormatType_24RGB = 24,
    kCVPixelFormatType_24BGR = '24BG',
    kCVPixelFormatType_32ARGB = 32,
    kCVPixelFormatType_32BGRA = 'BGRA',
    kCVPixelFormatType_32ABGR = 'ABGR',
    kCVPixelFormatType_32RGBA = 'RGBA',
    kCVPixelFormatType_64ARGB = 'b64a',
    kCVPixelFormatType_64RGBALE = 'l64r',
    kCVPixelFormatType_48RGB = 'b48r',
    kCVPixelFormatType_32AlphaGray = 'b32a',
    kCVPixelFormatType_16Gray = 'b16g',
    kCVPixelFormatType_30RGB = 'R10k',
    kCVPixelFormatType_30RGB_r210 = 'r210',
    kCVPixelFormatType_422YpCbCr8 = '2vuy',
    kCVPixelFormatType_4444YpCbCrA8 = 'v408',
    kCVPixelFormatType_4444YpCbCrA8R = 'r408',
    kCVPixelFormatType_4444AYpCbCr8 = 'y408',
    kCVPixelFormatType_4444AYpCbCr16 = 'y416',
    kCVPixelFormatType_4444AYpCbCrFloat = 'r4fl',
    kCVPixelFormatType_444YpCbCr8 = 'v308',
    kCVPixelFormatType_422YpCbCr16 = 'v216',
    kCVPixelFormatType_422YpCbCr10 = 'v210',
    kCVPixelFormatType_444YpCbCr10 = 'v410',
    kCVPixelFormatType_420YpCbCr8Planar = 'y420',
    kCVPixelFormatType_420YpCbCr8PlanarFullRange = 'f420',
    kCVPixelFormatType_422YpCbCr_4A_8BiPlanar = 'a2vy',
    kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange = '420v',
    kCVPixelFormatType_420YpCbCr8BiPlanarFullRange = '420f',
    kCVPixelFormatType_422YpCbCr8BiPlanarVideoRange = '422v',
    kCVPixelFormatType_422YpCbCr8BiPlanarFullRange = '422f',
    kCVPixelFormatType_444YpCbCr8BiPlanarVideoRange = '444v',
    kCVPixelFormatType_444YpCbCr8BiPlanarFullRange = '444f',
    kCVPixelFormatType_422YpCbCr8_yuvs = 'yuvs',
    kCVPixelFormatType_422YpCbCr8FullRange = 'yuvf',
    kCVPixelFormatType_OneComponent8 = 'L008',
    kCVPixelFormatType_TwoComponent8 = '2C08',
    kCVPixelFormatType_30RGBLEPackedWideGamut = 'w30r',
    kCVPixelFormatType_ARGB2101010LEPacked = 'l10r',
    kCVPixelFormatType_40ARGBLEWideGamut = 'w40a',
    kCVPixelFormatType_40ARGBLEWideGamutPremultiplied = 'w40m',
    kCVPixelFormatType_OneComponent10 = 'L010',
    kCVPixelFormatType_OneComponent12 = 'L012',
    kCVPixelFormatType_OneComponent16 = 'L016',
    kCVPixelFormatType_TwoComponent16 = '2C16',
    kCVPixelFormatType_OneComponent16Half = 'L00h',
    kCVPixelFormatType_OneComponent32Float = 'L00f',
    kCVPixelFormatType_TwoComponent16Half = '2C0h',
    kCVPixelFormatType_TwoComponent32Float = '2C0f',
    kCVPixelFormatType_64RGBAHalf = 'RGhA',
    kCVPixelFormatType_128RGBAFloat = 'RGfA',
    kCVPixelFormatType_14Bayer_GRBG = 'grb4',
    kCVPixelFormatType_14Bayer_RGGB = 'rgg4',
    kCVPixelFormatType_14Bayer_BGGR = 'bgg4',
    kCVPixelFormatType_14Bayer_GBRG = 'gbr4',
    kCVPixelFormatType_DisparityFloat16 = 'hdis',
    kCVPixelFormatType_DisparityFloat32 = 'fdis',
    kCVPixelFormatType_DepthFloat16 = 'hdep',
    kCVPixelFormatType_DepthFloat32 = 'fdep',
    kCVPixelFormatType_420YpCbCr10BiPlanarVideoRange = 'x420',
    kCVPixelFormatType_422YpCbCr10BiPlanarVideoRange = 'x422',
    kCVPixelFormatType_444YpCbCr10BiPlanarVideoRange = 'x444',
    kCVPixelFormatType_420YpCbCr10BiPlanarFullRange = 'xf20',
    kCVPixelFormatType_422YpCbCr10BiPlanarFullRange = 'xf22',
    kCVPixelFormatType_444YpCbCr10BiPlanarFullRange = 'xf44',
    kCVPixelFormatType_420YpCbCr8VideoRange_8A_TriPlanar = 'v0a8',
    kCVPixelFormatType_16VersatileBayer = 'bp16',
    kCVPixelFormatType_96VersatileBayerPacked12 = 'btp2',
    kCVPixelFormatType_64RGBA_DownscaledProResRAW = 'bp64',
    kCVPixelFormatType_422YpCbCr16BiPlanarVideoRange = 'sv22',
    kCVPixelFormatType_444YpCbCr16BiPlanarVideoRange = 'sv44',
    kCVPixelFormatType_444YpCbCr16VideoRange_16A_TriPlanar = 's4as',
    kCVPixelFormatType_30RGBLE_8A_BiPlanar = 'b3a8'
};
#endif
#ifdef __OBJC__

enum : OSType {
    kCVPixelFormatType_Lossless_32BGRA = '&BGA',
    kCVPixelFormatType_Lossless_64RGBAHalf = '&RhA',
    kCVPixelFormatType_Lossless_420YpCbCr8BiPlanarVideoRange = '&8v0',
    kCVPixelFormatType_Lossless_420YpCbCr8BiPlanarFullRange = '&8f0',
    kCVPixelFormatType_Lossless_420YpCbCr10PackedBiPlanarVideoRange = '&xv0',
    kCVPixelFormatType_Lossless_422YpCbCr10PackedBiPlanarVideoRange = '&xv2',
    kCVPixelFormatType_Lossless_420YpCbCr10PackedBiPlanarFullRange = '&xf0',
    kCVPixelFormatType_Lossless_30RGBLE_8A_BiPlanar = '&b38',
    kCVPixelFormatType_Lossless_30RGBLEPackedWideGamut = '&w3r'
};
#else

enum {
    kCVPixelFormatType_Lossless_32BGRA = '&BGA',
    kCVPixelFormatType_Lossless_64RGBAHalf = '&RhA',
    kCVPixelFormatType_Lossless_420YpCbCr8BiPlanarVideoRange = '&8v0',
    kCVPixelFormatType_Lossless_420YpCbCr8BiPlanarFullRange = '&8f0',
    kCVPixelFormatType_Lossless_420YpCbCr10PackedBiPlanarVideoRange = '&xv0',
    kCVPixelFormatType_Lossless_422YpCbCr10PackedBiPlanarVideoRange = '&xv2',
    kCVPixelFormatType_Lossless_420YpCbCr10PackedBiPlanarFullRange = '&xf0',
    kCVPixelFormatType_Lossless_30RGBLE_8A_BiPlanar = '&b38',
    kCVPixelFormatType_Lossless_30RGBLEPackedWideGamut = '&w3r'
};
#endif
#ifdef __OBJC__

enum : OSType {
    kCVPixelFormatType_Lossy_32BGRA = '-BGA',
    kCVPixelFormatType_Lossy_420YpCbCr8BiPlanarVideoRange = '-8v0',
    kCVPixelFormatType_Lossy_420YpCbCr8BiPlanarFullRange = '-8f0',
    kCVPixelFormatType_Lossy_420YpCbCr10PackedBiPlanarVideoRange = '-xv0',
    kCVPixelFormatType_Lossy_422YpCbCr10PackedBiPlanarVideoRange = '-xv2'
};
#else

enum {
    kCVPixelFormatType_Lossy_32BGRA = '-BGA',
    kCVPixelFormatType_Lossy_420YpCbCr8BiPlanarVideoRange = '-8v0',
    kCVPixelFormatType_Lossy_420YpCbCr8BiPlanarFullRange = '-8f0',
    kCVPixelFormatType_Lossy_420YpCbCr10PackedBiPlanarVideoRange = '-xv0',
    kCVPixelFormatType_Lossy_422YpCbCr10PackedBiPlanarVideoRange = '-xv2'
};
#endif
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) CVPixelBufferLockFlags : CVOptionFlags;
typedef enum CVPixelBufferLockFlags CVPixelBufferLockFlags;

enum CVPixelBufferLockFlags : CVOptionFlags {
    kCVPixelBufferLock_ReadOnly = 1
};
#else
typedef CVOptionFlags CVPixelBufferLockFlags;

enum {
    kCVPixelBufferLock_ReadOnly = 1
};
#endif

struct CVPlanarComponentInfo {
    int32_t offset;
    uint32_t rowBytes;
};
typedef struct CVPlanarComponentInfo CVPlanarComponentInfo;

struct CVPlanarPixelBufferInfo {
    CVPlanarComponentInfo componentInfo[1];
};
typedef struct CVPlanarPixelBufferInfo CVPlanarPixelBufferInfo;

struct CVPlanarPixelBufferInfo_YCbCrPlanar {
    CVPlanarComponentInfo componentInfoY;
    CVPlanarComponentInfo componentInfoCb;
    CVPlanarComponentInfo componentInfoCr;
};
typedef struct CVPlanarPixelBufferInfo_YCbCrPlanar CVPlanarPixelBufferInfo_YCbCrPlanar;

struct CVPlanarPixelBufferInfo_YCbCrBiPlanar {
    CVPlanarComponentInfo componentInfoY;
    CVPlanarComponentInfo componentInfoCbCr;
};
typedef struct CVPlanarPixelBufferInfo_YCbCrBiPlanar CVPlanarPixelBufferInfo_YCbCrBiPlanar;
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVPixelBufferPixelFormatTypeKey API_AVAILABLE(macos(10.4), ios(4.0), tvos(9.0), watchos(4.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVPixelBufferMemoryAllocatorKey API_AVAILABLE(macos(10.4), ios(4.0), tvos(9.0), watchos(4.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVPixelBufferWidthKey API_AVAILABLE(macos(10.4), ios(4.0), tvos(9.0), watchos(4.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVPixelBufferHeightKey API_AVAILABLE(macos(10.4), ios(4.0), tvos(9.0), watchos(4.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVPixelBufferExtendedPixelsLeftKey API_AVAILABLE(macos(10.4), ios(4.0), tvos(9.0), watchos(4.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVPixelBufferExtendedPixelsTopKey API_AVAILABLE(macos(10.4), ios(4.0), tvos(9.0), watchos(4.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVPixelBufferExtendedPixelsRightKey API_AVAILABLE(macos(10.4), ios(4.0), tvos(9.0), watchos(4.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVPixelBufferExtendedPixelsBottomKey API_AVAILABLE(macos(10.4), ios(4.0), tvos(9.0), watchos(4.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVPixelBufferBytesPerRowAlignmentKey API_AVAILABLE(macos(10.4), ios(4.0), tvos(9.0), watchos(4.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVPixelBufferCGBitmapContextCompatibilityKey API_AVAILABLE(macos(10.4), ios(4.0), tvos(9.0), watchos(4.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVPixelBufferCGImageCompatibilityKey API_AVAILABLE(macos(10.4), ios(4.0), tvos(9.0), watchos(4.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVPixelBufferOpenGLCompatibilityKey API_AVAILABLE(macos(10.4), ios(4.0), tvos(9.0), watchos(4.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVPixelBufferPlaneAlignmentKey API_AVAILABLE(macos(10.6), ios(4.0), tvos(9.0), watchos(4.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVPixelBufferIOSurfacePropertiesKey API_AVAILABLE(macos(10.6), ios(4.0), tvos(9.0), watchos(4.0));
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelBufferOpenGLESCompatibilityKey API_AVAILABLE(ios(6.0), tvos(9.0)) API_UNAVAILABLE(macos, macCatalyst, visionos, watchos);
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVPixelBufferMetalCompatibilityKey API_AVAILABLE(macos(10.11), ios(8.0), tvos(9.0), watchos(4.0));
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelBufferOpenGLTextureCacheCompatibilityKey API_AVAILABLE(macos(10.11)) API_UNAVAILABLE(ios, tvos, watchos);
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelBufferOpenGLESTextureCacheCompatibilityKey API_AVAILABLE(ios(9.0), tvos(9.0)) API_UNAVAILABLE(macos, macCatalyst, visionos, watchos);
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelBufferVersatileBayerKey_BayerPattern API_AVAILABLE(ios(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos);

enum {
    kCVVersatileBayer_BayerPattern_RGGB = 0,
    kCVVersatileBayer_BayerPattern_GRBG = 1,
    kCVVersatileBayer_BayerPattern_GBRG = 2,
    kCVVersatileBayer_BayerPattern_BGGR = 3
};
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelBufferProResRAWKey_SenselSitingOffsets API_AVAILABLE(ios(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos);
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelBufferProResRAWKey_BlackLevel API_AVAILABLE(ios(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos);
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelBufferProResRAWKey_WhiteLevel API_AVAILABLE(ios(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos);
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelBufferProResRAWKey_WhiteBalanceCCT API_AVAILABLE(ios(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos);
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelBufferProResRAWKey_WhiteBalanceRedFactor API_AVAILABLE(ios(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos);
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelBufferProResRAWKey_WhiteBalanceBlueFactor API_AVAILABLE(ios(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos);
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelBufferProResRAWKey_ColorMatrix API_AVAILABLE(ios(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos);
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelBufferProResRAWKey_GainFactor API_AVAILABLE(ios(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos);
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelBufferProResRAWKey_RecommendedCrop API_AVAILABLE(ios(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos);
__attribute__((visibility("default"))) extern const CFStringRef kCVPixelBufferProResRAWKey_MetadataExtension API_AVAILABLE(ios(15.0), macos(12.0)) API_UNAVAILABLE(tvos, watchos);
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVPixelBufferIOSurfacePurgeableKey API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(26.0));
typedef CVImageBufferRef CVPixelBufferRef;
__attribute__((visibility("default"))) extern CFTypeID CVPixelBufferGetTypeID(void) API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern CVPixelBufferRef _Nullable CVPixelBufferRetain(CVPixelBufferRef _Nullable texture) API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern void CVPixelBufferRelease(__attribute__((cf_consumed)) CVPixelBufferRef _Nullable texture) API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern CVReturn CVPixelBufferCreateResolvedAttributesDictionary(CFAllocatorRef _Nullable allocator, CFArrayRef _Nullable attributes, __attribute__((cf_returns_retained)) CFDictionaryRef _Nullable * _Nonnull resolvedDictionaryOut) API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern CVReturn CVPixelBufferCreate(CFAllocatorRef _Nullable allocator, size_t width, size_t height, OSType pixelFormatType, CFDictionaryRef _Nullable pixelBufferAttributes, __attribute__((cf_returns_retained)) CVPixelBufferRef _Nullable * _Nonnull pixelBufferOut) API_AVAILABLE(macos(10.4));
typedef void (*CVPixelBufferReleaseBytesCallback)(void * _Nullable, const void * _Nullable);
__attribute__((visibility("default"))) extern CVReturn CVPixelBufferCreateWithBytes(CFAllocatorRef _Nullable allocator, size_t width, size_t height, OSType pixelFormatType, void * _Nonnull baseAddress, size_t bytesPerRow, CVPixelBufferReleaseBytesCallback _Nullable releaseCallback, void * _Nullable releaseRefCon, CFDictionaryRef _Nullable pixelBufferAttributes, __attribute__((cf_returns_retained)) CVPixelBufferRef _Nullable * _Nonnull pixelBufferOut) API_AVAILABLE(macos(10.4));
typedef void (*CVPixelBufferReleasePlanarBytesCallback)(void * _Nullable, const void * _Nullable, size_t, size_t, const void * _Nullable * _Nullable);
__attribute__((visibility("default"))) extern CVReturn CVPixelBufferCreateWithPlanarBytes(CFAllocatorRef _Nullable allocator, size_t width, size_t height, OSType pixelFormatType, void * _Nullable dataPtr, size_t dataSize, size_t numberOfPlanes, void * _Nullable planeBaseAddress[_Nonnull], size_t planeWidth[_Nonnull], size_t planeHeight[_Nonnull], size_t planeBytesPerRow[_Nonnull], CVPixelBufferReleasePlanarBytesCallback _Nullable releaseCallback, void * _Nullable releaseRefCon, CFDictionaryRef _Nullable pixelBufferAttributes, __attribute__((cf_returns_retained)) CVPixelBufferRef _Nullable * _Nonnull pixelBufferOut) API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern CVReturn CVPixelBufferLockBaseAddress(CVPixelBufferRef _Nonnull pixelBuffer, CVPixelBufferLockFlags lockFlags) API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern CVReturn CVPixelBufferUnlockBaseAddress(CVPixelBufferRef _Nonnull pixelBuffer, CVPixelBufferLockFlags unlockFlags) API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern size_t CVPixelBufferGetWidth(CVPixelBufferRef _Nonnull pixelBuffer) API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern size_t CVPixelBufferGetHeight(CVPixelBufferRef _Nonnull pixelBuffer) API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern OSType CVPixelBufferGetPixelFormatType(CVPixelBufferRef _Nonnull pixelBuffer) API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern void * _Nullable CVPixelBufferGetBaseAddress(CVPixelBufferRef _Nonnull pixelBuffer) API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern size_t CVPixelBufferGetBytesPerRow(CVPixelBufferRef _Nonnull pixelBuffer) API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern size_t CVPixelBufferGetDataSize(CVPixelBufferRef _Nonnull pixelBuffer) API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern Boolean CVPixelBufferIsPlanar(CVPixelBufferRef _Nonnull pixelBuffer) API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern size_t CVPixelBufferGetPlaneCount(CVPixelBufferRef _Nonnull pixelBuffer) API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern size_t CVPixelBufferGetWidthOfPlane(CVPixelBufferRef _Nonnull pixelBuffer, size_t planeIndex) API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern size_t CVPixelBufferGetHeightOfPlane(CVPixelBufferRef _Nonnull pixelBuffer, size_t planeIndex) API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern void * _Nullable CVPixelBufferGetBaseAddressOfPlane(CVPixelBufferRef _Nonnull pixelBuffer, size_t planeIndex) API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern size_t CVPixelBufferGetBytesPerRowOfPlane(CVPixelBufferRef _Nonnull pixelBuffer, size_t planeIndex) API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern void CVPixelBufferGetExtendedPixels(CVPixelBufferRef _Nonnull pixelBuffer, size_t * _Nullable extraColumnsOnLeft, size_t * _Nullable extraColumnsOnRight, size_t * _Nullable extraRowsOnTop, size_t * _Nullable extraRowsOnBottom) API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern CVReturn CVPixelBufferFillExtendedPixels(CVPixelBufferRef _Nonnull pixelBuffer) API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern CFDictionaryRef _Nonnull CVPixelBufferCopyCreationAttributes(CVPixelBufferRef _Nonnull pixelBuffer) __attribute__((cf_returns_retained)) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0));
__attribute__((visibility("default"))) extern Boolean CVPixelBufferIsCompatibleWithAttributes(CVPixelBufferRef _Nonnull pixelBuffer, CFDictionaryRef _Nullable attributes) API_AVAILABLE(macos(10.4), ios(4.0), tvos(4.0), watchos(1.0), visionos(1.0));

#ifdef __cplusplus
}
#endif

#include <CoreVideo/CVPixelBufferIOSurface.h>

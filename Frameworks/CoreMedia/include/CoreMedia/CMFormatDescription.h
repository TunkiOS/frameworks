#pragma once
#include <os/availability.h>
#include <CoreMedia/CMBase.h>
#include <CoreMedia/CMTime.h>
#include <CoreFoundation/CoreFoundation.h>
#include <CoreAudio/CoreAudioTypes.h>
#include <CoreGraphics/CGBase.h>
#include <CoreGraphics/CGGeometry.h>
#include <CoreVideo/CoreVideo.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) : OSStatus {
    kCMFormatDescriptionError_InvalidParameter = -12710,
    kCMFormatDescriptionError_AllocationFailed = -12711,
    kCMFormatDescriptionError_ValueNotAvailable = -12718
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    kCMFormatDescriptionError_InvalidParameter = -12710,
    kCMFormatDescriptionError_AllocationFailed = -12711,
    kCMFormatDescriptionError_ValueNotAvailable = -12718
};
#endif
struct __attribute__((objc_bridge(id))) opaqueCMFormatDescription;
typedef const struct opaqueCMFormatDescription *CMFormatDescriptionRef API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
typedef FourCharCode CMMediaType API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) : CMMediaType {
    kCMMediaType_Video = 'vide',
    kCMMediaType_Audio = 'soun',
    kCMMediaType_Muxed = 'muxx',
    kCMMediaType_Text = 'text',
    kCMMediaType_ClosedCaption = 'clcp',
    kCMMediaType_Subtitle = 'sbtl',
    kCMMediaType_TimeCode = 'tmcd',
    kCMMediaType_Metadata = 'meta',
    kCMMediaType_TaggedBufferGroup = 'tbgr'
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    kCMMediaType_Video = 'vide',
    kCMMediaType_Audio = 'soun',
    kCMMediaType_Muxed = 'muxx',
    kCMMediaType_Text = 'text',
    kCMMediaType_ClosedCaption = 'clcp',
    kCMMediaType_Subtitle = 'sbtl',
    kCMMediaType_TimeCode = 'tmcd',
    kCMMediaType_Metadata = 'meta',
    kCMMediaType_TaggedBufferGroup = 'tbgr'
};
#endif
#ifdef __OBJC__

enum : CMMediaType {
    kCMMediaType_AuxiliaryPicture = 'auxv'
};
#else

enum {
    kCMMediaType_AuxiliaryPicture = 'auxv'
};
#endif
extern OSStatus CMFormatDescriptionCreate(CFAllocatorRef _Nullable allocator, CMMediaType mediaType, FourCharCode mediaSubType, CFDictionaryRef _Nullable extensions, __attribute__((cf_returns_retained)) CMFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CFTypeID CMFormatDescriptionGetTypeID(void) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern Boolean CMFormatDescriptionEqual(CMFormatDescriptionRef _Nullable formatDescription, CMFormatDescriptionRef _Nullable otherFormatDescription) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern Boolean CMFormatDescriptionEqualIgnoringExtensionKeys(CMFormatDescriptionRef _Nullable formatDescription, CMFormatDescriptionRef _Nullable otherFormatDescription, CFTypeRef _Nullable formatDescriptionExtensionKeysToIgnore, CFTypeRef _Nullable sampleDescriptionExtensionAtomKeysToIgnore) API_AVAILABLE(macos(10.7), ios(4.3), tvos(9.0), watchos(6.0), visionos(1.0));
extern CMMediaType CMFormatDescriptionGetMediaType(CMFormatDescriptionRef _Nonnull desc) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern FourCharCode CMFormatDescriptionGetMediaSubType(CMFormatDescriptionRef _Nonnull desc) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CFDictionaryRef _Nullable CMFormatDescriptionGetExtensions(CMFormatDescriptionRef _Nonnull desc) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_OriginalCompressionSettings API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_SampleDescriptionExtensionAtoms API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_VerbatimSampleDescription API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_VerbatimISOSampleEntry API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CFPropertyListRef _Nullable CMFormatDescriptionGetExtension(CMFormatDescriptionRef _Nonnull desc, CFStringRef _Nonnull extensionKey) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
typedef FourCharCode CMAudioCodecType API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) : CMAudioCodecType {
    kCMAudioCodecType_AAC_LCProtected = 'paac',
    kCMAudioCodecType_AAC_AudibleProtected = 'aaac'
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    kCMAudioCodecType_AAC_LCProtected = 'paac',
    kCMAudioCodecType_AAC_AudibleProtected = 'aaac'
};
#endif
typedef CMFormatDescriptionRef CMAudioFormatDescriptionRef API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMAudioFormatDescriptionCreate(CFAllocatorRef _Nullable allocator, const AudioStreamBasicDescription * _Nonnull asbd, size_t layoutSize, const AudioChannelLayout * _Nullable layout, size_t magicCookieSize, const void * _Nullable magicCookie, CFDictionaryRef _Nullable extensions, __attribute__((cf_returns_retained)) CMAudioFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const AudioStreamBasicDescription * _Nullable CMAudioFormatDescriptionGetStreamBasicDescription(CMAudioFormatDescriptionRef _Nonnull desc) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const void * _Nullable CMAudioFormatDescriptionGetMagicCookie(CMAudioFormatDescriptionRef _Nonnull desc, size_t * _Nullable sizeOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const AudioChannelLayout * _Nullable CMAudioFormatDescriptionGetChannelLayout(CMAudioFormatDescriptionRef _Nonnull desc, size_t * _Nullable sizeOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const AudioFormatListItem * _Nullable CMAudioFormatDescriptionGetFormatList(CMAudioFormatDescriptionRef _Nonnull desc, size_t * _Nullable sizeOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const AudioFormatListItem * _Nullable CMAudioFormatDescriptionGetRichestDecodableFormat(CMAudioFormatDescriptionRef _Nonnull desc) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const AudioFormatListItem * _Nullable CMAudioFormatDescriptionGetMostCompatibleFormat(CMAudioFormatDescriptionRef _Nonnull desc) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMAudioFormatDescriptionCreateSummary(CFAllocatorRef _Nullable allocator, CFArrayRef _Nonnull formatDescriptionArray, uint32_t flags, __attribute__((cf_returns_retained)) CMAudioFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
typedef uint32_t CMAudioFormatDescriptionMask API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) : CMAudioFormatDescriptionMask {
    kCMAudioFormatDescriptionMask_StreamBasicDescription = (1 << 0),
    kCMAudioFormatDescriptionMask_MagicCookie = (1 << 1),
    kCMAudioFormatDescriptionMask_ChannelLayout = (1 << 2),
    kCMAudioFormatDescriptionMask_Extensions = (1 << 3),
    kCMAudioFormatDescriptionMask_All = kCMAudioFormatDescriptionMask_StreamBasicDescription | kCMAudioFormatDescriptionMask_MagicCookie | kCMAudioFormatDescriptionMask_ChannelLayout | kCMAudioFormatDescriptionMask_Extensions
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    kCMAudioFormatDescriptionMask_StreamBasicDescription = (1 << 0),
    kCMAudioFormatDescriptionMask_MagicCookie = (1 << 1),
    kCMAudioFormatDescriptionMask_ChannelLayout = (1 << 2),
    kCMAudioFormatDescriptionMask_Extensions = (1 << 3),
    kCMAudioFormatDescriptionMask_All = kCMAudioFormatDescriptionMask_StreamBasicDescription | kCMAudioFormatDescriptionMask_MagicCookie | kCMAudioFormatDescriptionMask_ChannelLayout | kCMAudioFormatDescriptionMask_Extensions
};
#endif
extern Boolean CMAudioFormatDescriptionEqual(CMAudioFormatDescriptionRef _Nonnull formatDescription, CMAudioFormatDescriptionRef _Nonnull otherFormatDescription, CMAudioFormatDescriptionMask equalityMask, CMAudioFormatDescriptionMask * _Nullable equalityMaskOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
typedef CMFormatDescriptionRef CMVideoFormatDescriptionRef API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
typedef FourCharCode CMPixelFormatType API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) : CMPixelFormatType {
    kCMPixelFormat_32ARGB = 32,
    kCMPixelFormat_32BGRA = 'BGRA',
    kCMPixelFormat_24RGB = 24,
    kCMPixelFormat_16BE555 = 16,
    kCMPixelFormat_16BE565 = 'B565',
    kCMPixelFormat_16LE555 = 'L555',
    kCMPixelFormat_16LE565 = 'L565',
    kCMPixelFormat_16LE5551 = '5551',
    kCMPixelFormat_422YpCbCr8 = '2vuy',
    kCMPixelFormat_422YpCbCr8_yuvs = 'yuvs',
    kCMPixelFormat_444YpCbCr8 = 'v308',
    kCMPixelFormat_4444YpCbCrA8 = 'v408',
    kCMPixelFormat_422YpCbCr16 = 'v216',
    kCMPixelFormat_422YpCbCr10 = 'v210',
    kCMPixelFormat_444YpCbCr10 = 'v410',
    kCMPixelFormat_8IndexedGray_WhiteIsZero = 40
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    kCMPixelFormat_32ARGB = 32,
    kCMPixelFormat_32BGRA = 'BGRA',
    kCMPixelFormat_24RGB = 24,
    kCMPixelFormat_16BE555 = 16,
    kCMPixelFormat_16BE565 = 'B565',
    kCMPixelFormat_16LE555 = 'L555',
    kCMPixelFormat_16LE565 = 'L565',
    kCMPixelFormat_16LE5551 = '5551',
    kCMPixelFormat_422YpCbCr8 = '2vuy',
    kCMPixelFormat_422YpCbCr8_yuvs = 'yuvs',
    kCMPixelFormat_444YpCbCr8 = 'v308',
    kCMPixelFormat_4444YpCbCrA8 = 'v408',
    kCMPixelFormat_422YpCbCr16 = 'v216',
    kCMPixelFormat_422YpCbCr10 = 'v210',
    kCMPixelFormat_444YpCbCr10 = 'v410',
    kCMPixelFormat_8IndexedGray_WhiteIsZero = 40
};
#endif
typedef FourCharCode CMVideoCodecType API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) : CMVideoCodecType {
    kCMVideoCodecType_422YpCbCr8 = kCMPixelFormat_422YpCbCr8,
    kCMVideoCodecType_Animation = 'rle ',
    kCMVideoCodecType_Cinepak = 'cvid',
    kCMVideoCodecType_JPEG = 'jpeg',
    kCMVideoCodecType_JPEG_OpenDML = 'dmb1',
    kCMVideoCodecType_JPEG_XL = 'jxlc',
    kCMVideoCodecType_SorensonVideo = 'SVQ1',
    kCMVideoCodecType_SorensonVideo3 = 'SVQ3',
    kCMVideoCodecType_H263 = 'h263',
    kCMVideoCodecType_H264 = 'avc1',
    kCMVideoCodecType_HEVC = 'hvc1',
    kCMVideoCodecType_HEVCWithAlpha = 'muxa',
    kCMVideoCodecType_DolbyVisionHEVC = 'dvh1',
    kCMVideoCodecType_MPEG4Video = 'mp4v',
    kCMVideoCodecType_MPEG2Video = 'mp2v',
    kCMVideoCodecType_MPEG1Video = 'mp1v',
    kCMVideoCodecType_VP9 = 'vp09',
    kCMVideoCodecType_DVCNTSC = 'dvc ',
    kCMVideoCodecType_DVCPAL = 'dvcp',
    kCMVideoCodecType_DVCProPAL = 'dvpp',
    kCMVideoCodecType_DVCPro50NTSC = 'dv5n',
    kCMVideoCodecType_DVCPro50PAL = 'dv5p',
    kCMVideoCodecType_DVCPROHD720p60 = 'dvhp',
    kCMVideoCodecType_DVCPROHD720p50 = 'dvhq',
    kCMVideoCodecType_DVCPROHD1080i60 = 'dvh6',
    kCMVideoCodecType_DVCPROHD1080i50 = 'dvh5',
    kCMVideoCodecType_DVCPROHD1080p30 = 'dvh3',
    kCMVideoCodecType_DVCPROHD1080p25 = 'dvh2',
    kCMVideoCodecType_AppleProRes4444XQ = 'ap4x',
    kCMVideoCodecType_AppleProRes4444 = 'ap4h',
    kCMVideoCodecType_AppleProRes422HQ = 'apch',
    kCMVideoCodecType_AppleProRes422 = 'apcn',
    kCMVideoCodecType_AppleProRes422LT = 'apcs',
    kCMVideoCodecType_AppleProRes422Proxy = 'apco',
    kCMVideoCodecType_AppleProResRAW = 'aprn',
    kCMVideoCodecType_AppleProResRAWHQ = 'aprh',
    kCMVideoCodecType_DisparityHEVC = 'dish',
    kCMVideoCodecType_DepthHEVC = 'deph',
    kCMVideoCodecType_AV1 = 'av01'
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    kCMVideoCodecType_422YpCbCr8 = kCMPixelFormat_422YpCbCr8,
    kCMVideoCodecType_Animation = 'rle ',
    kCMVideoCodecType_Cinepak = 'cvid',
    kCMVideoCodecType_JPEG = 'jpeg',
    kCMVideoCodecType_JPEG_OpenDML = 'dmb1',
    kCMVideoCodecType_JPEG_XL = 'jxlc',
    kCMVideoCodecType_SorensonVideo = 'SVQ1',
    kCMVideoCodecType_SorensonVideo3 = 'SVQ3',
    kCMVideoCodecType_H263 = 'h263',
    kCMVideoCodecType_H264 = 'avc1',
    kCMVideoCodecType_HEVC = 'hvc1',
    kCMVideoCodecType_HEVCWithAlpha = 'muxa',
    kCMVideoCodecType_DolbyVisionHEVC = 'dvh1',
    kCMVideoCodecType_MPEG4Video = 'mp4v',
    kCMVideoCodecType_MPEG2Video = 'mp2v',
    kCMVideoCodecType_MPEG1Video = 'mp1v',
    kCMVideoCodecType_VP9 = 'vp09',
    kCMVideoCodecType_DVCNTSC = 'dvc ',
    kCMVideoCodecType_DVCPAL = 'dvcp',
    kCMVideoCodecType_DVCProPAL = 'dvpp',
    kCMVideoCodecType_DVCPro50NTSC = 'dv5n',
    kCMVideoCodecType_DVCPro50PAL = 'dv5p',
    kCMVideoCodecType_DVCPROHD720p60 = 'dvhp',
    kCMVideoCodecType_DVCPROHD720p50 = 'dvhq',
    kCMVideoCodecType_DVCPROHD1080i60 = 'dvh6',
    kCMVideoCodecType_DVCPROHD1080i50 = 'dvh5',
    kCMVideoCodecType_DVCPROHD1080p30 = 'dvh3',
    kCMVideoCodecType_DVCPROHD1080p25 = 'dvh2',
    kCMVideoCodecType_AppleProRes4444XQ = 'ap4x',
    kCMVideoCodecType_AppleProRes4444 = 'ap4h',
    kCMVideoCodecType_AppleProRes422HQ = 'apch',
    kCMVideoCodecType_AppleProRes422 = 'apcn',
    kCMVideoCodecType_AppleProRes422LT = 'apcs',
    kCMVideoCodecType_AppleProRes422Proxy = 'apco',
    kCMVideoCodecType_AppleProResRAW = 'aprn',
    kCMVideoCodecType_AppleProResRAWHQ = 'aprh',
    kCMVideoCodecType_DisparityHEVC = 'dish',
    kCMVideoCodecType_DepthHEVC = 'deph',
    kCMVideoCodecType_AV1 = 'av01'
};
#endif

typedef struct {
    int32_t width;
    int32_t height;
} CMVideoDimensions API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_FormatName API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_Depth API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_CleanAperture API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionKey_CleanApertureWidth API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionKey_CleanApertureHeight API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionKey_CleanApertureHorizontalOffset API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionKey_CleanApertureVerticalOffset API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionKey_CleanApertureWidthRational API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionKey_CleanApertureHeightRational API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionKey_CleanApertureHorizontalOffsetRational API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionKey_CleanApertureVerticalOffsetRational API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_FieldCount API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_FieldDetail API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionFieldDetail_TemporalTopFirst API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionFieldDetail_TemporalBottomFirst API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionFieldDetail_SpatialFirstLineEarly API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionFieldDetail_SpatialFirstLineLate API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_PixelAspectRatio API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionKey_PixelAspectRatioHorizontalSpacing API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionKey_PixelAspectRatioVerticalSpacing API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_ColorPrimaries API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionColorPrimaries_ITU_R_709_2 API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionColorPrimaries_EBU_3213 API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionColorPrimaries_SMPTE_C API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionColorPrimaries_DCI_P3 API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionColorPrimaries_P3_D65 API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionColorPrimaries_ITU_R_2020 API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionColorPrimaries_P22 API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_TransferFunction API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionTransferFunction_ITU_R_709_2 API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionTransferFunction_SMPTE_240M_1995 API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionTransferFunction_UseGamma API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionTransferFunction_ITU_R_2020 API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionTransferFunction_SMPTE_ST_428_1 API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionTransferFunction_SMPTE_ST_2084_PQ API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionTransferFunction_ITU_R_2100_HLG API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionTransferFunction_Linear API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionTransferFunction_sRGB API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_GammaLevel API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_YCbCrMatrix API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionYCbCrMatrix_ITU_R_709_2 API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionYCbCrMatrix_ITU_R_601_4 API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionYCbCrMatrix_SMPTE_240M_1995 API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionYCbCrMatrix_ITU_R_2020 API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_FullRangeVideo API_AVAILABLE(macos(10.7), ios(4.3), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_ICCProfile API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_BytesPerRow API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_ChromaLocationTopField API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_ChromaLocationBottomField API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionChromaLocation_Left API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionChromaLocation_Center API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionChromaLocation_TopLeft API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionChromaLocation_Top API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionChromaLocation_BottomLeft API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionChromaLocation_Bottom API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionChromaLocation_DV420 API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionConformsToMPEG2VideoProfile API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_ProtectedContentOriginalFormat API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0), watchos(7.0), visionos(1.0));
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) : int32_t {
    kCMMPEG2VideoProfile_HDV_720p30 = 'hdv1',
    kCMMPEG2VideoProfile_HDV_1080i60 = 'hdv2',
    kCMMPEG2VideoProfile_HDV_1080i50 = 'hdv3',
    kCMMPEG2VideoProfile_HDV_720p24 = 'hdv4',
    kCMMPEG2VideoProfile_HDV_720p25 = 'hdv5',
    kCMMPEG2VideoProfile_HDV_1080p24 = 'hdv6',
    kCMMPEG2VideoProfile_HDV_1080p25 = 'hdv7',
    kCMMPEG2VideoProfile_HDV_1080p30 = 'hdv8',
    kCMMPEG2VideoProfile_HDV_720p60 = 'hdv9',
    kCMMPEG2VideoProfile_HDV_720p50 = 'hdva',
    kCMMPEG2VideoProfile_XDCAM_HD_1080i60_VBR35 = 'xdv2',
    kCMMPEG2VideoProfile_XDCAM_HD_1080i50_VBR35 = 'xdv3',
    kCMMPEG2VideoProfile_XDCAM_HD_1080p24_VBR35 = 'xdv6',
    kCMMPEG2VideoProfile_XDCAM_HD_1080p25_VBR35 = 'xdv7',
    kCMMPEG2VideoProfile_XDCAM_HD_1080p30_VBR35 = 'xdv8',
    kCMMPEG2VideoProfile_XDCAM_EX_720p24_VBR35 = 'xdv4',
    kCMMPEG2VideoProfile_XDCAM_EX_720p25_VBR35 = 'xdv5',
    kCMMPEG2VideoProfile_XDCAM_EX_720p30_VBR35 = 'xdv1',
    kCMMPEG2VideoProfile_XDCAM_EX_720p50_VBR35 = 'xdva',
    kCMMPEG2VideoProfile_XDCAM_EX_720p60_VBR35 = 'xdv9',
    kCMMPEG2VideoProfile_XDCAM_EX_1080i60_VBR35 = 'xdvb',
    kCMMPEG2VideoProfile_XDCAM_EX_1080i50_VBR35 = 'xdvc',
    kCMMPEG2VideoProfile_XDCAM_EX_1080p24_VBR35 = 'xdvd',
    kCMMPEG2VideoProfile_XDCAM_EX_1080p25_VBR35 = 'xdve',
    kCMMPEG2VideoProfile_XDCAM_EX_1080p30_VBR35 = 'xdvf',
    kCMMPEG2VideoProfile_XDCAM_HD422_720p50_CBR50 = 'xd5a',
    kCMMPEG2VideoProfile_XDCAM_HD422_720p60_CBR50 = 'xd59',
    kCMMPEG2VideoProfile_XDCAM_HD422_1080i60_CBR50 = 'xd5b',
    kCMMPEG2VideoProfile_XDCAM_HD422_1080i50_CBR50 = 'xd5c',
    kCMMPEG2VideoProfile_XDCAM_HD422_1080p24_CBR50 = 'xd5d',
    kCMMPEG2VideoProfile_XDCAM_HD422_1080p25_CBR50 = 'xd5e',
    kCMMPEG2VideoProfile_XDCAM_HD422_1080p30_CBR50 = 'xd5f',
    kCMMPEG2VideoProfile_XDCAM_HD_540p = 'xdhd',
    kCMMPEG2VideoProfile_XDCAM_HD422_540p = 'xdh2',
    kCMMPEG2VideoProfile_XDCAM_HD422_720p24_CBR50 = 'xd54',
    kCMMPEG2VideoProfile_XDCAM_HD422_720p25_CBR50 = 'xd55',
    kCMMPEG2VideoProfile_XDCAM_HD422_720p30_CBR50 = 'xd51',
    kCMMPEG2VideoProfile_XF = 'xfz1'
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    kCMMPEG2VideoProfile_HDV_720p30 = 'hdv1',
    kCMMPEG2VideoProfile_HDV_1080i60 = 'hdv2',
    kCMMPEG2VideoProfile_HDV_1080i50 = 'hdv3',
    kCMMPEG2VideoProfile_HDV_720p24 = 'hdv4',
    kCMMPEG2VideoProfile_HDV_720p25 = 'hdv5',
    kCMMPEG2VideoProfile_HDV_1080p24 = 'hdv6',
    kCMMPEG2VideoProfile_HDV_1080p25 = 'hdv7',
    kCMMPEG2VideoProfile_HDV_1080p30 = 'hdv8',
    kCMMPEG2VideoProfile_HDV_720p60 = 'hdv9',
    kCMMPEG2VideoProfile_HDV_720p50 = 'hdva',
    kCMMPEG2VideoProfile_XDCAM_HD_1080i60_VBR35 = 'xdv2',
    kCMMPEG2VideoProfile_XDCAM_HD_1080i50_VBR35 = 'xdv3',
    kCMMPEG2VideoProfile_XDCAM_HD_1080p24_VBR35 = 'xdv6',
    kCMMPEG2VideoProfile_XDCAM_HD_1080p25_VBR35 = 'xdv7',
    kCMMPEG2VideoProfile_XDCAM_HD_1080p30_VBR35 = 'xdv8',
    kCMMPEG2VideoProfile_XDCAM_EX_720p24_VBR35 = 'xdv4',
    kCMMPEG2VideoProfile_XDCAM_EX_720p25_VBR35 = 'xdv5',
    kCMMPEG2VideoProfile_XDCAM_EX_720p30_VBR35 = 'xdv1',
    kCMMPEG2VideoProfile_XDCAM_EX_720p50_VBR35 = 'xdva',
    kCMMPEG2VideoProfile_XDCAM_EX_720p60_VBR35 = 'xdv9',
    kCMMPEG2VideoProfile_XDCAM_EX_1080i60_VBR35 = 'xdvb',
    kCMMPEG2VideoProfile_XDCAM_EX_1080i50_VBR35 = 'xdvc',
    kCMMPEG2VideoProfile_XDCAM_EX_1080p24_VBR35 = 'xdvd',
    kCMMPEG2VideoProfile_XDCAM_EX_1080p25_VBR35 = 'xdve',
    kCMMPEG2VideoProfile_XDCAM_EX_1080p30_VBR35 = 'xdvf',
    kCMMPEG2VideoProfile_XDCAM_HD422_720p50_CBR50 = 'xd5a',
    kCMMPEG2VideoProfile_XDCAM_HD422_720p60_CBR50 = 'xd59',
    kCMMPEG2VideoProfile_XDCAM_HD422_1080i60_CBR50 = 'xd5b',
    kCMMPEG2VideoProfile_XDCAM_HD422_1080i50_CBR50 = 'xd5c',
    kCMMPEG2VideoProfile_XDCAM_HD422_1080p24_CBR50 = 'xd5d',
    kCMMPEG2VideoProfile_XDCAM_HD422_1080p25_CBR50 = 'xd5e',
    kCMMPEG2VideoProfile_XDCAM_HD422_1080p30_CBR50 = 'xd5f',
    kCMMPEG2VideoProfile_XDCAM_HD_540p = 'xdhd',
    kCMMPEG2VideoProfile_XDCAM_HD422_540p = 'xdh2',
    kCMMPEG2VideoProfile_XDCAM_HD422_720p24_CBR50 = 'xd54',
    kCMMPEG2VideoProfile_XDCAM_HD422_720p25_CBR50 = 'xd55',
    kCMMPEG2VideoProfile_XDCAM_HD422_720p30_CBR50 = 'xd51',
    kCMMPEG2VideoProfile_XF = 'xfz1'
};
#endif
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_TemporalQuality API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_SpatialQuality API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_VerbatimImageDescription API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_Version API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_RevisionLevel API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_Vendor API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionVendor_Apple API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_MasteringDisplayColorVolume API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_ContentLightLevelInfo API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_ContentColorVolume API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_AlternativeTransferCharacteristics API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_AuxiliaryTypeInfo API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_AlphaChannelMode API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionAlphaChannelMode_StraightAlpha API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionAlphaChannelMode_PremultipliedAlpha API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_ContainsAlphaChannel API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_BitsPerComponent API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_HorizontalFieldOfView API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_LogTransferFunction API_AVAILABLE(macos(14.2), ios(17.2), tvos(17.2), watchos(10.2), visionos(1.1));
extern const CFStringRef _Nonnull kCMFormatDescriptionLogTransferFunction_AppleLog API_AVAILABLE(macos(14.2), ios(17.2), tvos(17.2), watchos(10.2), visionos(1.1));
extern const CFStringRef _Nonnull kCMFormatDescriptionLogTransferFunction_AppleLog2 API_AVAILABLE(macos(27), ios(27), tvos(27), watchos(27), visionos(27));
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_HeroEye API_AVAILABLE(macos(14.0), ios(17.0), visionos(1.0), tvos(17.0), watchos(10.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionHeroEye_Left API_AVAILABLE(macos(14.0), ios(17.0), visionos(1.0), tvos(17.0), watchos(10.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionHeroEye_Right API_AVAILABLE(macos(14.0), ios(17.0), visionos(1.0), tvos(17.0), watchos(10.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_StereoCameraBaseline API_AVAILABLE(macos(14.0), ios(17.0), visionos(1.0), tvos(17.0), watchos(10.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_HorizontalDisparityAdjustment API_AVAILABLE(macos(14.0), ios(17.0), visionos(1.0), tvos(17.0), watchos(10.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_HasLeftStereoEyeView API_AVAILABLE(macos(14.0), ios(17.0), visionos(1.0), tvos(17.0), watchos(10.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_HasRightStereoEyeView API_AVAILABLE(macos(14.0), ios(17.0), visionos(1.0), tvos(17.0), watchos(10.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_HasAdditionalViews API_AVAILABLE(macos(14.0), ios(17.0), visionos(1.0), tvos(17.0), watchos(10.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_ProjectionKind API_AVAILABLE(macos(15.0), ios(18.0), visionos(2.0), tvos(18.0), watchos(11.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionProjectionKind_Rectilinear API_AVAILABLE(macos(15.0), ios(18.0), visionos(2.0), tvos(18.0), watchos(11.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionProjectionKind_Equirectangular API_AVAILABLE(macos(15.0), ios(18.0), visionos(2.0), tvos(18.0), watchos(11.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionProjectionKind_HalfEquirectangular API_AVAILABLE(macos(15.0), ios(18.0), visionos(2.0), tvos(18.0), watchos(11.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionProjectionKind_ParametricImmersive API_AVAILABLE(macos(26.0), ios(26.0), visionos(26.0), tvos(26.0), watchos(26.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionProjectionKind_AppleImmersiveVideo API_AVAILABLE(macos(26.0), ios(26.0), visionos(26.0), tvos(26.0), watchos(26.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_ViewPackingKind API_AVAILABLE(macos(15.0), ios(18.0), visionos(2.0), tvos(18.0), watchos(11.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionViewPackingKind_SideBySide API_AVAILABLE(macos(15.0), ios(18.0), visionos(2.0), tvos(18.0), watchos(11.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionViewPackingKind_OverUnder API_AVAILABLE(macos(15.0), ios(18.0), visionos(2.0), tvos(18.0), watchos(11.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_CameraCalibrationDataLensCollection API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionCameraCalibration_LensAlgorithmKind API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionCameraCalibrationLensAlgorithmKind_ParametricLens API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionCameraCalibration_LensDomain API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionCameraCalibrationLensDomain_Color API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionCameraCalibration_LensIdentifier API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionCameraCalibration_LensRole API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionCameraCalibrationLensRole_Mono API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionCameraCalibrationLensRole_Left API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionCameraCalibrationLensRole_Right API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionCameraCalibration_LensDistortions API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionCameraCalibration_LensFrameAdjustmentsPolynomialX API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionCameraCalibration_LensFrameAdjustmentsPolynomialY API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionCameraCalibration_RadialAngleLimit API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionCameraCalibration_IntrinsicMatrix API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionCameraCalibration_IntrinsicMatrixProjectionOffset API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionCameraCalibration_IntrinsicMatrixReferenceDimensions API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionCameraCalibration_ExtrinsicOriginSource API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionCameraCalibrationExtrinsicOriginSource_StereoCameraSystemBaseline API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionCameraCalibration_ExtrinsicOrientationQuaternion API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_ConvertedFromExternalSphericalTags API_AVAILABLE(macos(26.0), ios(26.0), visionos(26.0), tvos(26.0), watchos(26.0));
extern OSStatus CMVideoFormatDescriptionCreate(CFAllocatorRef _Nullable allocator, CMVideoCodecType codecType, int32_t width, int32_t height, CFDictionaryRef _Nullable extensions, __attribute__((cf_returns_retained)) CMVideoFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMVideoFormatDescriptionCreateForImageBuffer(CFAllocatorRef _Nullable allocator, CVImageBufferRef _Nonnull imageBuffer, __attribute__((cf_returns_retained)) CMVideoFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMVideoFormatDescriptionCreateFromH264ParameterSets(CFAllocatorRef _Nullable allocator, size_t parameterSetCount, const uint8_t *const _Nonnull * _Nonnull parameterSetPointers, const size_t * _Nonnull parameterSetSizes, int NALUnitHeaderLength, __attribute__((cf_returns_retained)) CMFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMVideoFormatDescriptionCreateFromHEVCParameterSets(CFAllocatorRef _Nullable allocator, size_t parameterSetCount, const uint8_t *const _Nonnull * _Nonnull parameterSetPointers, const size_t * _Nonnull parameterSetSizes, int NALUnitHeaderLength, CFDictionaryRef _Nullable extensions, __attribute__((cf_returns_retained)) CMFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(6.0), visionos(1.0));
extern OSStatus CMVideoFormatDescriptionGetH264ParameterSetAtIndex(CMFormatDescriptionRef _Nonnull videoDesc, size_t parameterSetIndex, const uint8_t * _Nullable * _Nullable parameterSetPointerOut, size_t * _Nullable parameterSetSizeOut, size_t * _Nullable parameterSetCountOut, int * _Nullable NALUnitHeaderLengthOut) API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMVideoFormatDescriptionGetHEVCParameterSetAtIndex(CMFormatDescriptionRef _Nonnull videoDesc, size_t parameterSetIndex, const uint8_t * _Nullable * _Nullable parameterSetPointerOut, size_t * _Nullable parameterSetSizeOut, size_t * _Nullable parameterSetCountOut, int * _Nullable NALUnitHeaderLengthOut) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(6.0), visionos(1.0));
extern CMVideoDimensions CMVideoFormatDescriptionGetDimensions(CMVideoFormatDescriptionRef _Nonnull videoDesc) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CGSize CMVideoFormatDescriptionGetPresentationDimensions(CMVideoFormatDescriptionRef _Nonnull videoDesc, Boolean usePixelAspectRatio, Boolean useCleanAperture) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CGRect CMVideoFormatDescriptionGetCleanAperture(CMVideoFormatDescriptionRef _Nonnull videoDesc, Boolean originIsAtTopLeft) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CFArrayRef _Nonnull CMVideoFormatDescriptionGetExtensionKeysCommonWithImageBuffers(void) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern Boolean CMVideoFormatDescriptionMatchesImageBuffer(CMVideoFormatDescriptionRef _Nonnull desc, CVImageBufferRef _Nonnull imageBuffer) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMVideoFormatDescriptionCopyTagCollectionArray(CMVideoFormatDescriptionRef _Nonnull formatDescription, __attribute__((cf_returns_retained)) CFArrayRef _Nullable * _Nullable tagCollectionsOut) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
typedef CMFormatDescriptionRef CMTaggedBufferGroupFormatDescriptionRef;
typedef FourCharCode CMTaggedBufferGroupFormatType;
#ifdef __OBJC__

enum __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) : CMTaggedBufferGroupFormatType {
    kCMTaggedBufferGroupFormatType_TaggedBufferGroup = 'tbgr'
};
#else

enum __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) {
    kCMTaggedBufferGroupFormatType_TaggedBufferGroup = 'tbgr'
};
#endif
typedef CMFormatDescriptionRef CMMuxedFormatDescriptionRef API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
typedef FourCharCode CMMuxedStreamType API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) : CMMuxedStreamType {
    kCMMuxedStreamType_MPEG1System = 'mp1s',
    kCMMuxedStreamType_MPEG2Transport = 'mp2t',
    kCMMuxedStreamType_MPEG2Program = 'mp2p',
    kCMMuxedStreamType_DV = 'dv  ',
    kCMMuxedStreamType_EmbeddedDeviceScreenRecording API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) = 'isr '
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    kCMMuxedStreamType_MPEG1System = 'mp1s',
    kCMMuxedStreamType_MPEG2Transport = 'mp2t',
    kCMMuxedStreamType_MPEG2Program = 'mp2p',
    kCMMuxedStreamType_DV = 'dv  ',
    kCMMuxedStreamType_EmbeddedDeviceScreenRecording API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) = 'isr '
};
#endif
extern OSStatus CMMuxedFormatDescriptionCreate(CFAllocatorRef _Nullable allocator, CMMuxedStreamType muxType, CFDictionaryRef _Nullable extensions, __attribute__((cf_returns_retained)) CMMuxedFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
typedef CMFormatDescriptionRef CMClosedCaptionFormatDescriptionRef API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
typedef FourCharCode CMClosedCaptionFormatType API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) : CMClosedCaptionFormatType {
    kCMClosedCaptionFormatType_CEA608 = 'c608',
    kCMClosedCaptionFormatType_CEA708 = 'c708',
    kCMClosedCaptionFormatType_ATSC = 'atcc'
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    kCMClosedCaptionFormatType_CEA608 = 'c608',
    kCMClosedCaptionFormatType_CEA708 = 'c708',
    kCMClosedCaptionFormatType_ATSC = 'atcc'
};
#endif
typedef CMFormatDescriptionRef CMTextFormatDescriptionRef API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
typedef FourCharCode CMTextFormatType API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) : CMTextFormatType {
    kCMTextFormatType_QTText = 'text',
    kCMTextFormatType_3GText = 'tx3g'
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    kCMTextFormatType_QTText = 'text',
    kCMTextFormatType_3GText = 'tx3g'
};
#endif
typedef uint32_t CMTextDisplayFlags API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) : CMTextDisplayFlags {
    kCMTextDisplayFlag_scrollIn = 32,
    kCMTextDisplayFlag_scrollOut = 64,
    kCMTextDisplayFlag_scrollDirectionMask = 384,
    kCMTextDisplayFlag_scrollDirection_bottomToTop = 0,
    kCMTextDisplayFlag_scrollDirection_rightToLeft = 128,
    kCMTextDisplayFlag_scrollDirection_topToBottom = 256,
    kCMTextDisplayFlag_scrollDirection_leftToRight = 384,
    kCMTextDisplayFlag_continuousKaraoke = 2048,
    kCMTextDisplayFlag_writeTextVertically = 131072,
    kCMTextDisplayFlag_fillTextRegion = 262144,
    kCMTextDisplayFlag_obeySubtitleFormatting = 536870912,
    kCMTextDisplayFlag_forcedSubtitlesPresent = 1073741824,
    kCMTextDisplayFlag_allSubtitlesForced = 2147483648U
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    kCMTextDisplayFlag_scrollIn = 32,
    kCMTextDisplayFlag_scrollOut = 64,
    kCMTextDisplayFlag_scrollDirectionMask = 384,
    kCMTextDisplayFlag_scrollDirection_bottomToTop = 0,
    kCMTextDisplayFlag_scrollDirection_rightToLeft = 128,
    kCMTextDisplayFlag_scrollDirection_topToBottom = 256,
    kCMTextDisplayFlag_scrollDirection_leftToRight = 384,
    kCMTextDisplayFlag_continuousKaraoke = 2048,
    kCMTextDisplayFlag_writeTextVertically = 131072,
    kCMTextDisplayFlag_fillTextRegion = 262144,
    kCMTextDisplayFlag_obeySubtitleFormatting = 536870912,
    kCMTextDisplayFlag_forcedSubtitlesPresent = 1073741824,
    kCMTextDisplayFlag_allSubtitlesForced = 2147483648U
};
#endif
typedef int8_t CMTextJustificationValue API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) : CMTextJustificationValue {
    kCMTextJustification_left_top = 0,
    kCMTextJustification_centered = 1,
    kCMTextJustification_bottom_right = -1
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    kCMTextJustification_left_top = 0,
    kCMTextJustification_centered = 1,
    kCMTextJustification_bottom_right = -1
};
#endif
extern const CFStringRef _Nonnull kCMTextFormatDescriptionExtension_DisplayFlags API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMTextFormatDescriptionExtension_BackgroundColor API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMTextFormatDescriptionColor_Red API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMTextFormatDescriptionColor_Green API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMTextFormatDescriptionColor_Blue API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMTextFormatDescriptionColor_Alpha API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMTextFormatDescriptionExtension_DefaultTextBox API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMTextFormatDescriptionRect_Top API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMTextFormatDescriptionRect_Left API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMTextFormatDescriptionRect_Bottom API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMTextFormatDescriptionRect_Right API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMTextFormatDescriptionExtension_DefaultStyle API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMTextFormatDescriptionStyle_StartChar API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMTextFormatDescriptionStyle_Font API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMTextFormatDescriptionStyle_FontFace API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMTextFormatDescriptionStyle_ForegroundColor API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMTextFormatDescriptionStyle_FontSize API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMTextFormatDescriptionExtension_HorizontalJustification API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMTextFormatDescriptionExtension_VerticalJustification API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMTextFormatDescriptionStyle_EndChar API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMTextFormatDescriptionExtension_FontTable API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMTextFormatDescriptionExtension_TextJustification API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMTextFormatDescriptionStyle_Height API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMTextFormatDescriptionStyle_Ascent API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMTextFormatDescriptionExtension_DefaultFontName API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CFStringRef _Nonnull const kCMFormatDescriptionExtension_AmbientViewingEnvironment API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
extern OSStatus CMTextFormatDescriptionGetDisplayFlags(CMFormatDescriptionRef _Nonnull desc, CMTextDisplayFlags * _Nonnull displayFlagsOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMTextFormatDescriptionGetJustification(CMFormatDescriptionRef _Nonnull desc, CMTextJustificationValue * _Nullable horizontaJustificationlOut, CMTextJustificationValue * _Nullable verticalJustificationOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMTextFormatDescriptionGetDefaultTextBox(CMFormatDescriptionRef _Nonnull desc, Boolean originIsAtTopLeft, CGFloat heightOfTextTrack, CGRect * _Nonnull defaultTextBoxOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMTextFormatDescriptionGetDefaultStyle(CMFormatDescriptionRef _Nonnull desc, uint16_t * _Nullable localFontIDOut, Boolean * _Nullable boldOut, Boolean * _Nullable italicOut, Boolean * _Nullable underlineOut, CGFloat * _Nullable fontSizeOut, CGFloat colorComponentsOut[_Nullable 4]) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMTextFormatDescriptionGetFontName(CMFormatDescriptionRef _Nonnull desc, uint16_t localFontID, __attribute__((cf_returns_not_retained)) CFStringRef _Nullable * _Nonnull fontNameOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
typedef FourCharCode CMSubtitleFormatType API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) : CMSubtitleFormatType {
    kCMSubtitleFormatType_3GText = 'tx3g',
    kCMSubtitleFormatType_WebVTT = 'wvtt'
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    kCMSubtitleFormatType_3GText = 'tx3g',
    kCMSubtitleFormatType_WebVTT = 'wvtt'
};
#endif
typedef CMFormatDescriptionRef CMTimeCodeFormatDescriptionRef API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
typedef FourCharCode CMTimeCodeFormatType API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) : CMTimeCodeFormatType {
    kCMTimeCodeFormatType_TimeCode32 = 'tmcd',
    kCMTimeCodeFormatType_TimeCode64 = 'tc64',
    kCMTimeCodeFormatType_Counter32 = 'cn32',
    kCMTimeCodeFormatType_Counter64 = 'cn64'
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    kCMTimeCodeFormatType_TimeCode32 = 'tmcd',
    kCMTimeCodeFormatType_TimeCode64 = 'tc64',
    kCMTimeCodeFormatType_Counter32 = 'cn32',
    kCMTimeCodeFormatType_Counter64 = 'cn64'
};
#endif
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) : uint32_t {
    kCMTimeCodeFlag_DropFrame = 1 << 0,
    kCMTimeCodeFlag_24HourMax = 1 << 1,
    kCMTimeCodeFlag_NegTimesOK = 1 << 2
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    kCMTimeCodeFlag_DropFrame = 1 << 0,
    kCMTimeCodeFlag_24HourMax = 1 << 1,
    kCMTimeCodeFlag_NegTimesOK = 1 << 2
};
#endif
extern OSStatus CMTimeCodeFormatDescriptionCreate(CFAllocatorRef _Nullable allocator, CMTimeCodeFormatType timeCodeFormatType, CMTime frameDuration, uint32_t frameQuanta, uint32_t flags, CFDictionaryRef _Nullable extensions, __attribute__((cf_returns_retained)) CMTimeCodeFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CMTime CMTimeCodeFormatDescriptionGetFrameDuration(CMTimeCodeFormatDescriptionRef _Nonnull timeCodeFormatDescription) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern uint32_t CMTimeCodeFormatDescriptionGetFrameQuanta(CMTimeCodeFormatDescriptionRef _Nonnull timeCodeFormatDescription) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern uint32_t CMTimeCodeFormatDescriptionGetTimeCodeFlags(CMTimeCodeFormatDescriptionRef _Nonnull desc) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMTimeCodeFormatDescriptionExtension_SourceReferenceName API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMTimeCodeFormatDescriptionKey_Value API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMTimeCodeFormatDescriptionKey_LangCode API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
typedef CMFormatDescriptionRef CMMetadataFormatDescriptionRef API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
typedef FourCharCode CMMetadataFormatType API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) : CMMetadataFormatType {
    kCMMetadataFormatType_ICY = 'icy ',
    kCMMetadataFormatType_ID3 = 'id3 ',
    kCMMetadataFormatType_Boxed = 'mebx',
    kCMMetadataFormatType_EMSG = 'emsg'
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    kCMMetadataFormatType_ICY = 'icy ',
    kCMMetadataFormatType_ID3 = 'id3 ',
    kCMMetadataFormatType_Boxed = 'mebx',
    kCMMetadataFormatType_EMSG = 'emsg'
};
#endif
extern const CFStringRef _Nonnull kCMFormatDescriptionExtensionKey_MetadataKeyTable API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataFormatDescriptionKey_Namespace API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataFormatDescriptionKey_Value API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataFormatDescriptionKey_LocalID API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataFormatDescriptionKey_DataType API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataFormatDescriptionKey_DataTypeNamespace API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataFormatDescriptionKey_ConformingDataTypes API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataFormatDescriptionKey_LanguageTag API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataFormatDescriptionKey_StructuralDependency API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataFormatDescriptionKey_SetupData API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataFormatDescriptionKey_HumanReadableString API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0));
extern const CFStringRef _Nonnull kCMMetadataFormatDescription_StructuralDependencyKey_DependencyIsInvalidFlag API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataFormatDescriptionMetadataSpecificationKey_Identifier API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataFormatDescriptionMetadataSpecificationKey_DataType API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataFormatDescriptionMetadataSpecificationKey_ExtendedLanguageTag API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataFormatDescriptionMetadataSpecificationKey_StructuralDependency API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataFormatDescriptionMetadataSpecificationKey_SetupData API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMMetadataFormatDescriptionMetadataSpecificationKey_HumanReadableString API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0));
extern OSStatus CMMetadataFormatDescriptionCreateWithKeys(CFAllocatorRef _Nullable allocator, CMMetadataFormatType metadataType, CFArrayRef _Nullable keys, __attribute__((cf_returns_retained)) CMMetadataFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMMetadataFormatDescriptionCreateWithMetadataSpecifications(CFAllocatorRef _Nullable allocator, CMMetadataFormatType metadataType, CFArrayRef _Nonnull metadataSpecifications, __attribute__((cf_returns_retained)) CMMetadataFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMMetadataFormatDescriptionCreateWithMetadataFormatDescriptionAndMetadataSpecifications(CFAllocatorRef _Nullable allocator, CMMetadataFormatDescriptionRef _Nonnull sourceDescription, CFArrayRef _Nonnull metadataSpecifications, __attribute__((cf_returns_retained)) CMMetadataFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMMetadataFormatDescriptionCreateByMergingMetadataFormatDescriptions(CFAllocatorRef _Nullable allocator, CMMetadataFormatDescriptionRef _Nonnull sourceDescription, CMMetadataFormatDescriptionRef _Nonnull otherSourceDescription, __attribute__((cf_returns_retained)) CMMetadataFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CFDictionaryRef _Nullable CMMetadataFormatDescriptionGetKeyWithLocalID(CMMetadataFormatDescriptionRef _Nonnull desc, OSType localKeyID) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CFArrayRef _Nullable CMMetadataFormatDescriptionGetIdentifiers(CMMetadataFormatDescriptionRef _Nonnull desc) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));

#ifdef __cplusplus
}
#endif

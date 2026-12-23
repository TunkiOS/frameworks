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
    /// An argument makes no sense.
    kCMFormatDescriptionError_InvalidParameter = -12710,
    /// There wasn't enough memory.
    kCMFormatDescriptionError_AllocationFailed = -12711,
    /// What was asked for isn't there.
    kCMFormatDescriptionError_ValueNotAvailable = -12718
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    /// An argument makes no sense.
    kCMFormatDescriptionError_InvalidParameter = -12710,
    /// There wasn't enough memory.
    kCMFormatDescriptionError_AllocationFailed = -12711,
    /// What was asked for isn't there.
    kCMFormatDescriptionError_ValueNotAvailable = -12718
};
#endif
struct __attribute__((objc_bridge(id))) opaqueCMFormatDescription;
/// What media is like: its kind, its coding, and more under names.
typedef const struct opaqueCMFormatDescription *CMFormatDescriptionRef API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// A kind of media.
typedef FourCharCode CMMediaType API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) : CMMediaType {
    /// Media of the kind video.
    kCMMediaType_Video = 'vide',
    /// Media of the kind audio.
    kCMMediaType_Audio = 'soun',
    /// Media of the kind muxed.
    kCMMediaType_Muxed = 'muxx',
    /// Media of the kind text.
    kCMMediaType_Text = 'text',
    /// Media of the kind closed caption.
    kCMMediaType_ClosedCaption = 'clcp',
    /// Media of the kind subtitle.
    kCMMediaType_Subtitle = 'sbtl',
    /// Media of the kind time code.
    kCMMediaType_TimeCode = 'tmcd',
    /// Media of the kind metadata.
    kCMMediaType_Metadata = 'meta',
    /// Media of the kind tagged buffer group.
    kCMMediaType_TaggedBufferGroup = 'tbgr'
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    /// Media of the kind video.
    kCMMediaType_Video = 'vide',
    /// Media of the kind audio.
    kCMMediaType_Audio = 'soun',
    /// Media of the kind muxed.
    kCMMediaType_Muxed = 'muxx',
    /// Media of the kind text.
    kCMMediaType_Text = 'text',
    /// Media of the kind closed caption.
    kCMMediaType_ClosedCaption = 'clcp',
    /// Media of the kind subtitle.
    kCMMediaType_Subtitle = 'sbtl',
    /// Media of the kind time code.
    kCMMediaType_TimeCode = 'tmcd',
    /// Media of the kind metadata.
    kCMMediaType_Metadata = 'meta',
    /// Media of the kind tagged buffer group.
    kCMMediaType_TaggedBufferGroup = 'tbgr'
};
#endif
#ifdef __OBJC__

enum : CMMediaType {
    /// Media of the kind auxiliary picture.
    kCMMediaType_AuxiliaryPicture = 'auxv'
};
#else

enum {
    /// Media of the kind auxiliary picture.
    kCMMediaType_AuxiliaryPicture = 'auxv'
};
#endif
/// Makes a description of any kind of media.
extern OSStatus CMFormatDescriptionCreate(CFAllocatorRef _Nullable allocator, CMMediaType mediaType, FourCharCode mediaSubType, CFDictionaryRef _Nullable extensions, __attribute__((cf_returns_retained)) CMFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The Core Foundation type of format descriptions.
extern CFTypeID CMFormatDescriptionGetTypeID(void) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Whether two descriptions say the same.
extern Boolean CMFormatDescriptionEqual(CMFormatDescriptionRef _Nullable formatDescription, CMFormatDescriptionRef _Nullable otherFormatDescription) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Whether two descriptions say the same but for what is under some names.
extern Boolean CMFormatDescriptionEqualIgnoringExtensionKeys(CMFormatDescriptionRef _Nullable formatDescription, CMFormatDescriptionRef _Nullable otherFormatDescription, CFTypeRef _Nullable formatDescriptionExtensionKeysToIgnore, CFTypeRef _Nullable sampleDescriptionExtensionAtomKeysToIgnore) API_AVAILABLE(macos(10.7), ios(4.3), tvos(9.0), watchos(6.0), visionos(1.0));
/// The kind of media.
extern CMMediaType CMFormatDescriptionGetMediaType(CMFormatDescriptionRef _Nonnull desc) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// How the media is coded.
extern FourCharCode CMFormatDescriptionGetMediaSubType(CMFormatDescriptionRef _Nonnull desc) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// All that a description has under names.
extern CFDictionaryRef _Nullable CMFormatDescriptionGetExtensions(CMFormatDescriptionRef _Nonnull desc) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the original compression settings in a description.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_OriginalCompressionSettings API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the sample description extension atoms in a description.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_SampleDescriptionExtensionAtoms API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the verbatim sample description in a description.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_VerbatimSampleDescription API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the verbatim ISO sample entry in a description.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_VerbatimISOSampleEntry API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// What a description has under one name.
extern CFPropertyListRef _Nullable CMFormatDescriptionGetExtension(CMFormatDescriptionRef _Nonnull desc, CFStringRef _Nonnull extensionKey) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// How audio is coded.
typedef FourCharCode CMAudioCodecType API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) : CMAudioCodecType {
    /// AAC LCProtected audio.
    kCMAudioCodecType_AAC_LCProtected = 'paac',
    /// AAC AudibleProtected audio.
    kCMAudioCodecType_AAC_AudibleProtected = 'aaac'
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    /// AAC LCProtected audio.
    kCMAudioCodecType_AAC_LCProtected = 'paac',
    /// AAC AudibleProtected audio.
    kCMAudioCodecType_AAC_AudibleProtected = 'aaac'
};
#endif
/// A description of audio.
typedef CMFormatDescriptionRef CMAudioFormatDescriptionRef API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Makes a description of audio.
extern OSStatus CMAudioFormatDescriptionCreate(CFAllocatorRef _Nullable allocator, const AudioStreamBasicDescription * _Nonnull asbd, size_t layoutSize, const AudioChannelLayout * _Nullable layout, size_t magicCookieSize, const void * _Nullable magicCookie, CFDictionaryRef _Nullable extensions, __attribute__((cf_returns_retained)) CMAudioFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The rate, packets and channels of audio.
extern const AudioStreamBasicDescription * _Nullable CMAudioFormatDescriptionGetStreamBasicDescription(CMAudioFormatDescriptionRef _Nonnull desc) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// What a decoder has to know, which only it understands.
extern const void * _Nullable CMAudioFormatDescriptionGetMagicCookie(CMAudioFormatDescriptionRef _Nonnull desc, size_t * _Nullable sizeOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Which channel is for which speaker.
extern const AudioChannelLayout * _Nullable CMAudioFormatDescriptionGetChannelLayout(CMAudioFormatDescriptionRef _Nonnull desc, size_t * _Nullable sizeOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// All formats in which the audio can be decoded.
extern const AudioFormatListItem * _Nullable CMAudioFormatDescriptionGetFormatList(CMAudioFormatDescriptionRef _Nonnull desc, size_t * _Nullable sizeOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The format with the most in it.
extern const AudioFormatListItem * _Nullable CMAudioFormatDescriptionGetRichestDecodableFormat(CMAudioFormatDescriptionRef _Nonnull desc) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The format that most decoders know.
extern const AudioFormatListItem * _Nullable CMAudioFormatDescriptionGetMostCompatibleFormat(CMAudioFormatDescriptionRef _Nonnull desc) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMAudioFormatDescriptionCreateSummary(CFAllocatorRef _Nullable allocator, CFArrayRef _Nonnull formatDescriptionArray, uint32_t flags, __attribute__((cf_returns_retained)) CMAudioFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Parts of a description of audio.
typedef uint32_t CMAudioFormatDescriptionMask API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) : CMAudioFormatDescriptionMask {
    /// The stream basic description.
    kCMAudioFormatDescriptionMask_StreamBasicDescription = (1 << 0),
    /// The magic cookie.
    kCMAudioFormatDescriptionMask_MagicCookie = (1 << 1),
    /// The channel layout.
    kCMAudioFormatDescriptionMask_ChannelLayout = (1 << 2),
    /// The extensions.
    kCMAudioFormatDescriptionMask_Extensions = (1 << 3),
    /// All parts.
    kCMAudioFormatDescriptionMask_All = kCMAudioFormatDescriptionMask_StreamBasicDescription | kCMAudioFormatDescriptionMask_MagicCookie | kCMAudioFormatDescriptionMask_ChannelLayout | kCMAudioFormatDescriptionMask_Extensions
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    /// The stream basic description.
    kCMAudioFormatDescriptionMask_StreamBasicDescription = (1 << 0),
    /// The magic cookie.
    kCMAudioFormatDescriptionMask_MagicCookie = (1 << 1),
    /// The channel layout.
    kCMAudioFormatDescriptionMask_ChannelLayout = (1 << 2),
    /// The extensions.
    kCMAudioFormatDescriptionMask_Extensions = (1 << 3),
    /// All parts.
    kCMAudioFormatDescriptionMask_All = kCMAudioFormatDescriptionMask_StreamBasicDescription | kCMAudioFormatDescriptionMask_MagicCookie | kCMAudioFormatDescriptionMask_ChannelLayout | kCMAudioFormatDescriptionMask_Extensions
};
#endif
/// Whether some parts of two descriptions are the same, and which of them are.
extern Boolean CMAudioFormatDescriptionEqual(CMAudioFormatDescriptionRef _Nonnull formatDescription, CMAudioFormatDescriptionRef _Nonnull otherFormatDescription, CMAudioFormatDescriptionMask equalityMask, CMAudioFormatDescriptionMask * _Nullable equalityMaskOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// A description of video.
typedef CMFormatDescriptionRef CMVideoFormatDescriptionRef API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// How the pixels of a picture are laid out.
typedef FourCharCode CMPixelFormatType API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) : CMPixelFormatType {
    /// Pixels in the layout 32ARGB.
    kCMPixelFormat_32ARGB = 32,
    /// Pixels in the layout 32BGRA.
    kCMPixelFormat_32BGRA = 'BGRA',
    /// Pixels in the layout 24RGB.
    kCMPixelFormat_24RGB = 24,
    /// Pixels in the layout 16BE555.
    kCMPixelFormat_16BE555 = 16,
    /// Pixels in the layout 16BE565.
    kCMPixelFormat_16BE565 = 'B565',
    /// Pixels in the layout 16LE555.
    kCMPixelFormat_16LE555 = 'L555',
    /// Pixels in the layout 16LE565.
    kCMPixelFormat_16LE565 = 'L565',
    /// Pixels in the layout 16LE5551.
    kCMPixelFormat_16LE5551 = '5551',
    /// Pixels in the layout 422YpCbCr8.
    kCMPixelFormat_422YpCbCr8 = '2vuy',
    /// Pixels in the layout 422YpCbCr8 yuvs.
    kCMPixelFormat_422YpCbCr8_yuvs = 'yuvs',
    /// Pixels in the layout 444YpCbCr8.
    kCMPixelFormat_444YpCbCr8 = 'v308',
    /// Pixels in the layout 4444YpCbCrA8.
    kCMPixelFormat_4444YpCbCrA8 = 'v408',
    /// Pixels in the layout 422YpCbCr16.
    kCMPixelFormat_422YpCbCr16 = 'v216',
    /// Pixels in the layout 422YpCbCr10.
    kCMPixelFormat_422YpCbCr10 = 'v210',
    /// Pixels in the layout 444YpCbCr10.
    kCMPixelFormat_444YpCbCr10 = 'v410',
    /// Pixels in the layout 8IndexedGray WhiteIsZero.
    kCMPixelFormat_8IndexedGray_WhiteIsZero = 40
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    /// Pixels in the layout 32ARGB.
    kCMPixelFormat_32ARGB = 32,
    /// Pixels in the layout 32BGRA.
    kCMPixelFormat_32BGRA = 'BGRA',
    /// Pixels in the layout 24RGB.
    kCMPixelFormat_24RGB = 24,
    /// Pixels in the layout 16BE555.
    kCMPixelFormat_16BE555 = 16,
    /// Pixels in the layout 16BE565.
    kCMPixelFormat_16BE565 = 'B565',
    /// Pixels in the layout 16LE555.
    kCMPixelFormat_16LE555 = 'L555',
    /// Pixels in the layout 16LE565.
    kCMPixelFormat_16LE565 = 'L565',
    /// Pixels in the layout 16LE5551.
    kCMPixelFormat_16LE5551 = '5551',
    /// Pixels in the layout 422YpCbCr8.
    kCMPixelFormat_422YpCbCr8 = '2vuy',
    /// Pixels in the layout 422YpCbCr8 yuvs.
    kCMPixelFormat_422YpCbCr8_yuvs = 'yuvs',
    /// Pixels in the layout 444YpCbCr8.
    kCMPixelFormat_444YpCbCr8 = 'v308',
    /// Pixels in the layout 4444YpCbCrA8.
    kCMPixelFormat_4444YpCbCrA8 = 'v408',
    /// Pixels in the layout 422YpCbCr16.
    kCMPixelFormat_422YpCbCr16 = 'v216',
    /// Pixels in the layout 422YpCbCr10.
    kCMPixelFormat_422YpCbCr10 = 'v210',
    /// Pixels in the layout 444YpCbCr10.
    kCMPixelFormat_444YpCbCr10 = 'v410',
    /// Pixels in the layout 8IndexedGray WhiteIsZero.
    kCMPixelFormat_8IndexedGray_WhiteIsZero = 40
};
#endif
/// How video is coded.
typedef FourCharCode CMVideoCodecType API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) : CMVideoCodecType {
    /// 422YpCbCr8 video.
    kCMVideoCodecType_422YpCbCr8 = kCMPixelFormat_422YpCbCr8,
    /// Animation video.
    kCMVideoCodecType_Animation = 'rle ',
    /// Cinepak video.
    kCMVideoCodecType_Cinepak = 'cvid',
    /// JPEG video.
    kCMVideoCodecType_JPEG = 'jpeg',
    /// JPEG OpenDML video.
    kCMVideoCodecType_JPEG_OpenDML = 'dmb1',
    /// JPEG XL video.
    kCMVideoCodecType_JPEG_XL = 'jxlc',
    /// SorensonVideo video.
    kCMVideoCodecType_SorensonVideo = 'SVQ1',
    /// SorensonVideo3 video.
    kCMVideoCodecType_SorensonVideo3 = 'SVQ3',
    /// H263 video.
    kCMVideoCodecType_H263 = 'h263',
    /// H264 video.
    kCMVideoCodecType_H264 = 'avc1',
    /// HEVC video.
    kCMVideoCodecType_HEVC = 'hvc1',
    /// HEVCWithAlpha video.
    kCMVideoCodecType_HEVCWithAlpha = 'muxa',
    /// DolbyVisionHEVC video.
    kCMVideoCodecType_DolbyVisionHEVC = 'dvh1',
    /// MPEG4Video video.
    kCMVideoCodecType_MPEG4Video = 'mp4v',
    /// MPEG2Video video.
    kCMVideoCodecType_MPEG2Video = 'mp2v',
    /// MPEG1Video video.
    kCMVideoCodecType_MPEG1Video = 'mp1v',
    /// VP9 video.
    kCMVideoCodecType_VP9 = 'vp09',
    /// DVCNTSC video.
    kCMVideoCodecType_DVCNTSC = 'dvc ',
    /// DVCPAL video.
    kCMVideoCodecType_DVCPAL = 'dvcp',
    /// DVCProPAL video.
    kCMVideoCodecType_DVCProPAL = 'dvpp',
    /// DVCPro50NTSC video.
    kCMVideoCodecType_DVCPro50NTSC = 'dv5n',
    /// DVCPro50PAL video.
    kCMVideoCodecType_DVCPro50PAL = 'dv5p',
    /// DVCPROHD720p60 video.
    kCMVideoCodecType_DVCPROHD720p60 = 'dvhp',
    /// DVCPROHD720p50 video.
    kCMVideoCodecType_DVCPROHD720p50 = 'dvhq',
    /// DVCPROHD1080i60 video.
    kCMVideoCodecType_DVCPROHD1080i60 = 'dvh6',
    /// DVCPROHD1080i50 video.
    kCMVideoCodecType_DVCPROHD1080i50 = 'dvh5',
    /// DVCPROHD1080p30 video.
    kCMVideoCodecType_DVCPROHD1080p30 = 'dvh3',
    /// DVCPROHD1080p25 video.
    kCMVideoCodecType_DVCPROHD1080p25 = 'dvh2',
    /// AppleProRes4444XQ video.
    kCMVideoCodecType_AppleProRes4444XQ = 'ap4x',
    /// AppleProRes4444 video.
    kCMVideoCodecType_AppleProRes4444 = 'ap4h',
    /// AppleProRes422HQ video.
    kCMVideoCodecType_AppleProRes422HQ = 'apch',
    /// AppleProRes422 video.
    kCMVideoCodecType_AppleProRes422 = 'apcn',
    /// AppleProRes422LT video.
    kCMVideoCodecType_AppleProRes422LT = 'apcs',
    /// AppleProRes422Proxy video.
    kCMVideoCodecType_AppleProRes422Proxy = 'apco',
    /// AppleProResRAW video.
    kCMVideoCodecType_AppleProResRAW = 'aprn',
    /// AppleProResRAWHQ video.
    kCMVideoCodecType_AppleProResRAWHQ = 'aprh',
    /// DisparityHEVC video.
    kCMVideoCodecType_DisparityHEVC = 'dish',
    /// DepthHEVC video.
    kCMVideoCodecType_DepthHEVC = 'deph',
    /// AV1 video.
    kCMVideoCodecType_AV1 = 'av01'
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    /// 422YpCbCr8 video.
    kCMVideoCodecType_422YpCbCr8 = kCMPixelFormat_422YpCbCr8,
    /// Animation video.
    kCMVideoCodecType_Animation = 'rle ',
    /// Cinepak video.
    kCMVideoCodecType_Cinepak = 'cvid',
    /// JPEG video.
    kCMVideoCodecType_JPEG = 'jpeg',
    /// JPEG OpenDML video.
    kCMVideoCodecType_JPEG_OpenDML = 'dmb1',
    /// JPEG XL video.
    kCMVideoCodecType_JPEG_XL = 'jxlc',
    /// SorensonVideo video.
    kCMVideoCodecType_SorensonVideo = 'SVQ1',
    /// SorensonVideo3 video.
    kCMVideoCodecType_SorensonVideo3 = 'SVQ3',
    /// H263 video.
    kCMVideoCodecType_H263 = 'h263',
    /// H264 video.
    kCMVideoCodecType_H264 = 'avc1',
    /// HEVC video.
    kCMVideoCodecType_HEVC = 'hvc1',
    /// HEVCWithAlpha video.
    kCMVideoCodecType_HEVCWithAlpha = 'muxa',
    /// DolbyVisionHEVC video.
    kCMVideoCodecType_DolbyVisionHEVC = 'dvh1',
    /// MPEG4Video video.
    kCMVideoCodecType_MPEG4Video = 'mp4v',
    /// MPEG2Video video.
    kCMVideoCodecType_MPEG2Video = 'mp2v',
    /// MPEG1Video video.
    kCMVideoCodecType_MPEG1Video = 'mp1v',
    /// VP9 video.
    kCMVideoCodecType_VP9 = 'vp09',
    /// DVCNTSC video.
    kCMVideoCodecType_DVCNTSC = 'dvc ',
    /// DVCPAL video.
    kCMVideoCodecType_DVCPAL = 'dvcp',
    /// DVCProPAL video.
    kCMVideoCodecType_DVCProPAL = 'dvpp',
    /// DVCPro50NTSC video.
    kCMVideoCodecType_DVCPro50NTSC = 'dv5n',
    /// DVCPro50PAL video.
    kCMVideoCodecType_DVCPro50PAL = 'dv5p',
    /// DVCPROHD720p60 video.
    kCMVideoCodecType_DVCPROHD720p60 = 'dvhp',
    /// DVCPROHD720p50 video.
    kCMVideoCodecType_DVCPROHD720p50 = 'dvhq',
    /// DVCPROHD1080i60 video.
    kCMVideoCodecType_DVCPROHD1080i60 = 'dvh6',
    /// DVCPROHD1080i50 video.
    kCMVideoCodecType_DVCPROHD1080i50 = 'dvh5',
    /// DVCPROHD1080p30 video.
    kCMVideoCodecType_DVCPROHD1080p30 = 'dvh3',
    /// DVCPROHD1080p25 video.
    kCMVideoCodecType_DVCPROHD1080p25 = 'dvh2',
    /// AppleProRes4444XQ video.
    kCMVideoCodecType_AppleProRes4444XQ = 'ap4x',
    /// AppleProRes4444 video.
    kCMVideoCodecType_AppleProRes4444 = 'ap4h',
    /// AppleProRes422HQ video.
    kCMVideoCodecType_AppleProRes422HQ = 'apch',
    /// AppleProRes422 video.
    kCMVideoCodecType_AppleProRes422 = 'apcn',
    /// AppleProRes422LT video.
    kCMVideoCodecType_AppleProRes422LT = 'apcs',
    /// AppleProRes422Proxy video.
    kCMVideoCodecType_AppleProRes422Proxy = 'apco',
    /// AppleProResRAW video.
    kCMVideoCodecType_AppleProResRAW = 'aprn',
    /// AppleProResRAWHQ video.
    kCMVideoCodecType_AppleProResRAWHQ = 'aprh',
    /// DisparityHEVC video.
    kCMVideoCodecType_DisparityHEVC = 'dish',
    /// DepthHEVC video.
    kCMVideoCodecType_DepthHEVC = 'deph',
    /// AV1 video.
    kCMVideoCodecType_AV1 = 'av01'
};
#endif

/// The size of a picture in pixels.
typedef struct {
    int32_t width;
    int32_t height;
} CMVideoDimensions API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the format name in a description.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_FormatName API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the depth in a description.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_Depth API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the clean aperture in a description.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_CleanAperture API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the width in a clean aperture.
extern const CFStringRef _Nonnull kCMFormatDescriptionKey_CleanApertureWidth API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the height in a clean aperture.
extern const CFStringRef _Nonnull kCMFormatDescriptionKey_CleanApertureHeight API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the horizontal offset in a clean aperture.
extern const CFStringRef _Nonnull kCMFormatDescriptionKey_CleanApertureHorizontalOffset API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the vertical offset in a clean aperture.
extern const CFStringRef _Nonnull kCMFormatDescriptionKey_CleanApertureVerticalOffset API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the width rational in a clean aperture.
extern const CFStringRef _Nonnull kCMFormatDescriptionKey_CleanApertureWidthRational API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the height rational in a clean aperture.
extern const CFStringRef _Nonnull kCMFormatDescriptionKey_CleanApertureHeightRational API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the horizontal offset rational in a clean aperture.
extern const CFStringRef _Nonnull kCMFormatDescriptionKey_CleanApertureHorizontalOffsetRational API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the vertical offset rational in a clean aperture.
extern const CFStringRef _Nonnull kCMFormatDescriptionKey_CleanApertureVerticalOffsetRational API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the field count in a description.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_FieldCount API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the field detail in a description.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_FieldDetail API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The field detail temporal top first.
extern const CFStringRef _Nonnull kCMFormatDescriptionFieldDetail_TemporalTopFirst API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The field detail temporal bottom first.
extern const CFStringRef _Nonnull kCMFormatDescriptionFieldDetail_TemporalBottomFirst API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The field detail spatial first line early.
extern const CFStringRef _Nonnull kCMFormatDescriptionFieldDetail_SpatialFirstLineEarly API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The field detail spatial first line late.
extern const CFStringRef _Nonnull kCMFormatDescriptionFieldDetail_SpatialFirstLineLate API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the pixel aspect ratio in a description.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_PixelAspectRatio API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the horizontal spacing in a pixel aspect ratio.
extern const CFStringRef _Nonnull kCMFormatDescriptionKey_PixelAspectRatioHorizontalSpacing API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the vertical spacing in a pixel aspect ratio.
extern const CFStringRef _Nonnull kCMFormatDescriptionKey_PixelAspectRatioVerticalSpacing API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the color primaries in a description.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_ColorPrimaries API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The color primaries of ITU R 709 2.
extern const CFStringRef _Nonnull kCMFormatDescriptionColorPrimaries_ITU_R_709_2 API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The color primaries of EBU 3213.
extern const CFStringRef _Nonnull kCMFormatDescriptionColorPrimaries_EBU_3213 API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The color primaries of SMPTE C.
extern const CFStringRef _Nonnull kCMFormatDescriptionColorPrimaries_SMPTE_C API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The color primaries of DCI P3.
extern const CFStringRef _Nonnull kCMFormatDescriptionColorPrimaries_DCI_P3 API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The color primaries of P3 D65.
extern const CFStringRef _Nonnull kCMFormatDescriptionColorPrimaries_P3_D65 API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The color primaries of ITU R 2020.
extern const CFStringRef _Nonnull kCMFormatDescriptionColorPrimaries_ITU_R_2020 API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The color primaries of P22.
extern const CFStringRef _Nonnull kCMFormatDescriptionColorPrimaries_P22 API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the transfer function in a description.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_TransferFunction API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The transfer function of ITU R 709 2.
extern const CFStringRef _Nonnull kCMFormatDescriptionTransferFunction_ITU_R_709_2 API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The transfer function of SMPTE 240M 1995.
extern const CFStringRef _Nonnull kCMFormatDescriptionTransferFunction_SMPTE_240M_1995 API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The transfer function of UseGamma.
extern const CFStringRef _Nonnull kCMFormatDescriptionTransferFunction_UseGamma API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The transfer function of ITU R 2020.
extern const CFStringRef _Nonnull kCMFormatDescriptionTransferFunction_ITU_R_2020 API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The transfer function of SMPTE ST 428 1.
extern const CFStringRef _Nonnull kCMFormatDescriptionTransferFunction_SMPTE_ST_428_1 API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(6.0), visionos(1.0));
/// The transfer function of SMPTE ST 2084 PQ.
extern const CFStringRef _Nonnull kCMFormatDescriptionTransferFunction_SMPTE_ST_2084_PQ API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(6.0), visionos(1.0));
/// The transfer function of ITU R 2100 HLG.
extern const CFStringRef _Nonnull kCMFormatDescriptionTransferFunction_ITU_R_2100_HLG API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(6.0), visionos(1.0));
/// The transfer function of Linear.
extern const CFStringRef _Nonnull kCMFormatDescriptionTransferFunction_Linear API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0), watchos(6.0), visionos(1.0));
/// The transfer function of sRGB.
extern const CFStringRef _Nonnull kCMFormatDescriptionTransferFunction_sRGB API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0), visionos(1.0));
/// The name of the gamma level in a description.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_GammaLevel API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the y cb cr matrix in a description.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_YCbCrMatrix API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The YCbCr matrix of ITU R 709 2.
extern const CFStringRef _Nonnull kCMFormatDescriptionYCbCrMatrix_ITU_R_709_2 API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The YCbCr matrix of ITU R 601 4.
extern const CFStringRef _Nonnull kCMFormatDescriptionYCbCrMatrix_ITU_R_601_4 API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The YCbCr matrix of SMPTE 240M 1995.
extern const CFStringRef _Nonnull kCMFormatDescriptionYCbCrMatrix_SMPTE_240M_1995 API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The YCbCr matrix of ITU R 2020.
extern const CFStringRef _Nonnull kCMFormatDescriptionYCbCrMatrix_ITU_R_2020 API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the full range video in a description.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_FullRangeVideo API_AVAILABLE(macos(10.7), ios(4.3), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the ICC profile in a description.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_ICCProfile API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the bytes per row in a description.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_BytesPerRow API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the chroma location top field in a description.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_ChromaLocationTopField API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the chroma location bottom field in a description.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_ChromaLocationBottomField API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The chroma location left.
extern const CFStringRef _Nonnull kCMFormatDescriptionChromaLocation_Left API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The chroma location center.
extern const CFStringRef _Nonnull kCMFormatDescriptionChromaLocation_Center API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The chroma location top left.
extern const CFStringRef _Nonnull kCMFormatDescriptionChromaLocation_TopLeft API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The chroma location top.
extern const CFStringRef _Nonnull kCMFormatDescriptionChromaLocation_Top API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The chroma location bottom left.
extern const CFStringRef _Nonnull kCMFormatDescriptionChromaLocation_BottomLeft API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The chroma location bottom.
extern const CFStringRef _Nonnull kCMFormatDescriptionChromaLocation_Bottom API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The chroma location DV420.
extern const CFStringRef _Nonnull kCMFormatDescriptionChromaLocation_DV420 API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the MPEG-2 profile a video keeps to.
extern const CFStringRef _Nonnull kCMFormatDescriptionConformsToMPEG2VideoProfile API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the protected content original format in a description.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_ProtectedContentOriginalFormat API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0), watchos(7.0), visionos(1.0));
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) : int32_t {
    /// HDV 720p30.
    kCMMPEG2VideoProfile_HDV_720p30 = 'hdv1',
    /// HDV 1080i60.
    kCMMPEG2VideoProfile_HDV_1080i60 = 'hdv2',
    /// HDV 1080i50.
    kCMMPEG2VideoProfile_HDV_1080i50 = 'hdv3',
    /// HDV 720p24.
    kCMMPEG2VideoProfile_HDV_720p24 = 'hdv4',
    /// HDV 720p25.
    kCMMPEG2VideoProfile_HDV_720p25 = 'hdv5',
    /// HDV 1080p24.
    kCMMPEG2VideoProfile_HDV_1080p24 = 'hdv6',
    /// HDV 1080p25.
    kCMMPEG2VideoProfile_HDV_1080p25 = 'hdv7',
    /// HDV 1080p30.
    kCMMPEG2VideoProfile_HDV_1080p30 = 'hdv8',
    /// HDV 720p60.
    kCMMPEG2VideoProfile_HDV_720p60 = 'hdv9',
    /// HDV 720p50.
    kCMMPEG2VideoProfile_HDV_720p50 = 'hdva',
    /// XDCAM HD 1080i60 VBR35.
    kCMMPEG2VideoProfile_XDCAM_HD_1080i60_VBR35 = 'xdv2',
    /// XDCAM HD 1080i50 VBR35.
    kCMMPEG2VideoProfile_XDCAM_HD_1080i50_VBR35 = 'xdv3',
    /// XDCAM HD 1080p24 VBR35.
    kCMMPEG2VideoProfile_XDCAM_HD_1080p24_VBR35 = 'xdv6',
    /// XDCAM HD 1080p25 VBR35.
    kCMMPEG2VideoProfile_XDCAM_HD_1080p25_VBR35 = 'xdv7',
    /// XDCAM HD 1080p30 VBR35.
    kCMMPEG2VideoProfile_XDCAM_HD_1080p30_VBR35 = 'xdv8',
    /// XDCAM EX 720p24 VBR35.
    kCMMPEG2VideoProfile_XDCAM_EX_720p24_VBR35 = 'xdv4',
    /// XDCAM EX 720p25 VBR35.
    kCMMPEG2VideoProfile_XDCAM_EX_720p25_VBR35 = 'xdv5',
    /// XDCAM EX 720p30 VBR35.
    kCMMPEG2VideoProfile_XDCAM_EX_720p30_VBR35 = 'xdv1',
    /// XDCAM EX 720p50 VBR35.
    kCMMPEG2VideoProfile_XDCAM_EX_720p50_VBR35 = 'xdva',
    /// XDCAM EX 720p60 VBR35.
    kCMMPEG2VideoProfile_XDCAM_EX_720p60_VBR35 = 'xdv9',
    /// XDCAM EX 1080i60 VBR35.
    kCMMPEG2VideoProfile_XDCAM_EX_1080i60_VBR35 = 'xdvb',
    /// XDCAM EX 1080i50 VBR35.
    kCMMPEG2VideoProfile_XDCAM_EX_1080i50_VBR35 = 'xdvc',
    /// XDCAM EX 1080p24 VBR35.
    kCMMPEG2VideoProfile_XDCAM_EX_1080p24_VBR35 = 'xdvd',
    /// XDCAM EX 1080p25 VBR35.
    kCMMPEG2VideoProfile_XDCAM_EX_1080p25_VBR35 = 'xdve',
    /// XDCAM EX 1080p30 VBR35.
    kCMMPEG2VideoProfile_XDCAM_EX_1080p30_VBR35 = 'xdvf',
    /// XDCAM HD422 720p50 CBR50.
    kCMMPEG2VideoProfile_XDCAM_HD422_720p50_CBR50 = 'xd5a',
    /// XDCAM HD422 720p60 CBR50.
    kCMMPEG2VideoProfile_XDCAM_HD422_720p60_CBR50 = 'xd59',
    /// XDCAM HD422 1080i60 CBR50.
    kCMMPEG2VideoProfile_XDCAM_HD422_1080i60_CBR50 = 'xd5b',
    /// XDCAM HD422 1080i50 CBR50.
    kCMMPEG2VideoProfile_XDCAM_HD422_1080i50_CBR50 = 'xd5c',
    /// XDCAM HD422 1080p24 CBR50.
    kCMMPEG2VideoProfile_XDCAM_HD422_1080p24_CBR50 = 'xd5d',
    /// XDCAM HD422 1080p25 CBR50.
    kCMMPEG2VideoProfile_XDCAM_HD422_1080p25_CBR50 = 'xd5e',
    /// XDCAM HD422 1080p30 CBR50.
    kCMMPEG2VideoProfile_XDCAM_HD422_1080p30_CBR50 = 'xd5f',
    /// XDCAM HD 540p.
    kCMMPEG2VideoProfile_XDCAM_HD_540p = 'xdhd',
    /// XDCAM HD422 540p.
    kCMMPEG2VideoProfile_XDCAM_HD422_540p = 'xdh2',
    /// XDCAM HD422 720p24 CBR50.
    kCMMPEG2VideoProfile_XDCAM_HD422_720p24_CBR50 = 'xd54',
    /// XDCAM HD422 720p25 CBR50.
    kCMMPEG2VideoProfile_XDCAM_HD422_720p25_CBR50 = 'xd55',
    /// XDCAM HD422 720p30 CBR50.
    kCMMPEG2VideoProfile_XDCAM_HD422_720p30_CBR50 = 'xd51',
    /// Canon XF.
    kCMMPEG2VideoProfile_XF = 'xfz1'
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    /// HDV 720p30.
    kCMMPEG2VideoProfile_HDV_720p30 = 'hdv1',
    /// HDV 1080i60.
    kCMMPEG2VideoProfile_HDV_1080i60 = 'hdv2',
    /// HDV 1080i50.
    kCMMPEG2VideoProfile_HDV_1080i50 = 'hdv3',
    /// HDV 720p24.
    kCMMPEG2VideoProfile_HDV_720p24 = 'hdv4',
    /// HDV 720p25.
    kCMMPEG2VideoProfile_HDV_720p25 = 'hdv5',
    /// HDV 1080p24.
    kCMMPEG2VideoProfile_HDV_1080p24 = 'hdv6',
    /// HDV 1080p25.
    kCMMPEG2VideoProfile_HDV_1080p25 = 'hdv7',
    /// HDV 1080p30.
    kCMMPEG2VideoProfile_HDV_1080p30 = 'hdv8',
    /// HDV 720p60.
    kCMMPEG2VideoProfile_HDV_720p60 = 'hdv9',
    /// HDV 720p50.
    kCMMPEG2VideoProfile_HDV_720p50 = 'hdva',
    /// XDCAM HD 1080i60 VBR35.
    kCMMPEG2VideoProfile_XDCAM_HD_1080i60_VBR35 = 'xdv2',
    /// XDCAM HD 1080i50 VBR35.
    kCMMPEG2VideoProfile_XDCAM_HD_1080i50_VBR35 = 'xdv3',
    /// XDCAM HD 1080p24 VBR35.
    kCMMPEG2VideoProfile_XDCAM_HD_1080p24_VBR35 = 'xdv6',
    /// XDCAM HD 1080p25 VBR35.
    kCMMPEG2VideoProfile_XDCAM_HD_1080p25_VBR35 = 'xdv7',
    /// XDCAM HD 1080p30 VBR35.
    kCMMPEG2VideoProfile_XDCAM_HD_1080p30_VBR35 = 'xdv8',
    /// XDCAM EX 720p24 VBR35.
    kCMMPEG2VideoProfile_XDCAM_EX_720p24_VBR35 = 'xdv4',
    /// XDCAM EX 720p25 VBR35.
    kCMMPEG2VideoProfile_XDCAM_EX_720p25_VBR35 = 'xdv5',
    /// XDCAM EX 720p30 VBR35.
    kCMMPEG2VideoProfile_XDCAM_EX_720p30_VBR35 = 'xdv1',
    /// XDCAM EX 720p50 VBR35.
    kCMMPEG2VideoProfile_XDCAM_EX_720p50_VBR35 = 'xdva',
    /// XDCAM EX 720p60 VBR35.
    kCMMPEG2VideoProfile_XDCAM_EX_720p60_VBR35 = 'xdv9',
    /// XDCAM EX 1080i60 VBR35.
    kCMMPEG2VideoProfile_XDCAM_EX_1080i60_VBR35 = 'xdvb',
    /// XDCAM EX 1080i50 VBR35.
    kCMMPEG2VideoProfile_XDCAM_EX_1080i50_VBR35 = 'xdvc',
    /// XDCAM EX 1080p24 VBR35.
    kCMMPEG2VideoProfile_XDCAM_EX_1080p24_VBR35 = 'xdvd',
    /// XDCAM EX 1080p25 VBR35.
    kCMMPEG2VideoProfile_XDCAM_EX_1080p25_VBR35 = 'xdve',
    /// XDCAM EX 1080p30 VBR35.
    kCMMPEG2VideoProfile_XDCAM_EX_1080p30_VBR35 = 'xdvf',
    /// XDCAM HD422 720p50 CBR50.
    kCMMPEG2VideoProfile_XDCAM_HD422_720p50_CBR50 = 'xd5a',
    /// XDCAM HD422 720p60 CBR50.
    kCMMPEG2VideoProfile_XDCAM_HD422_720p60_CBR50 = 'xd59',
    /// XDCAM HD422 1080i60 CBR50.
    kCMMPEG2VideoProfile_XDCAM_HD422_1080i60_CBR50 = 'xd5b',
    /// XDCAM HD422 1080i50 CBR50.
    kCMMPEG2VideoProfile_XDCAM_HD422_1080i50_CBR50 = 'xd5c',
    /// XDCAM HD422 1080p24 CBR50.
    kCMMPEG2VideoProfile_XDCAM_HD422_1080p24_CBR50 = 'xd5d',
    /// XDCAM HD422 1080p25 CBR50.
    kCMMPEG2VideoProfile_XDCAM_HD422_1080p25_CBR50 = 'xd5e',
    /// XDCAM HD422 1080p30 CBR50.
    kCMMPEG2VideoProfile_XDCAM_HD422_1080p30_CBR50 = 'xd5f',
    /// XDCAM HD 540p.
    kCMMPEG2VideoProfile_XDCAM_HD_540p = 'xdhd',
    /// XDCAM HD422 540p.
    kCMMPEG2VideoProfile_XDCAM_HD422_540p = 'xdh2',
    /// XDCAM HD422 720p24 CBR50.
    kCMMPEG2VideoProfile_XDCAM_HD422_720p24_CBR50 = 'xd54',
    /// XDCAM HD422 720p25 CBR50.
    kCMMPEG2VideoProfile_XDCAM_HD422_720p25_CBR50 = 'xd55',
    /// XDCAM HD422 720p30 CBR50.
    kCMMPEG2VideoProfile_XDCAM_HD422_720p30_CBR50 = 'xd51',
    /// Canon XF.
    kCMMPEG2VideoProfile_XF = 'xfz1'
};
#endif
/// The name of the temporal quality in a description.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_TemporalQuality API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the spatial quality in a description.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_SpatialQuality API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the verbatim image description in a description.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_VerbatimImageDescription API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the version in a description.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_Version API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the revision level in a description.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_RevisionLevel API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the vendor in a description.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_Vendor API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The vendor apple.
extern const CFStringRef _Nonnull kCMFormatDescriptionVendor_Apple API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the mastering display color volume in a description.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_MasteringDisplayColorVolume API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(6.0), visionos(1.0));
/// The name of the content light level info in a description.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_ContentLightLevelInfo API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(6.0), visionos(1.0));
/// The name of the content color volume in a description.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_ContentColorVolume API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// The name of the alternative transfer characteristics in a description.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_AlternativeTransferCharacteristics API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0), watchos(6.0), visionos(1.0));
/// The name of the auxiliary type info in a description.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_AuxiliaryTypeInfo API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0), visionos(1.0));
/// The name of the alpha channel mode in a description.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_AlphaChannelMode API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0), visionos(1.0));
/// The alpha channel mode straight alpha.
extern const CFStringRef _Nonnull kCMFormatDescriptionAlphaChannelMode_StraightAlpha API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0), visionos(1.0));
/// The alpha channel mode premultiplied alpha.
extern const CFStringRef _Nonnull kCMFormatDescriptionAlphaChannelMode_PremultipliedAlpha API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0), visionos(1.0));
/// The name of whether a video contains alpha channel.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_ContainsAlphaChannel API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0), visionos(1.0));
/// The name of the bits per component in a description.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_BitsPerComponent API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
/// The name of the horizontal field of view in a description.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_HorizontalFieldOfView API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
/// The name of the log transfer function in a description.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_LogTransferFunction API_AVAILABLE(macos(14.2), ios(17.2), tvos(17.2), watchos(10.2), visionos(1.1));
/// The log transfer function apple log.
extern const CFStringRef _Nonnull kCMFormatDescriptionLogTransferFunction_AppleLog API_AVAILABLE(macos(14.2), ios(17.2), tvos(17.2), watchos(10.2), visionos(1.1));
/// The log transfer function apple log2.
extern const CFStringRef _Nonnull kCMFormatDescriptionLogTransferFunction_AppleLog2 API_AVAILABLE(macos(27), ios(27), tvos(27), watchos(27), visionos(27));
/// The name of the hero eye in a description.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_HeroEye API_AVAILABLE(macos(14.0), ios(17.0), visionos(1.0), tvos(17.0), watchos(10.0));
/// The hero eye left.
extern const CFStringRef _Nonnull kCMFormatDescriptionHeroEye_Left API_AVAILABLE(macos(14.0), ios(17.0), visionos(1.0), tvos(17.0), watchos(10.0));
/// The hero eye right.
extern const CFStringRef _Nonnull kCMFormatDescriptionHeroEye_Right API_AVAILABLE(macos(14.0), ios(17.0), visionos(1.0), tvos(17.0), watchos(10.0));
/// The name of the stereo camera baseline in a description.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_StereoCameraBaseline API_AVAILABLE(macos(14.0), ios(17.0), visionos(1.0), tvos(17.0), watchos(10.0));
/// The name of the horizontal disparity adjustment in a description.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_HorizontalDisparityAdjustment API_AVAILABLE(macos(14.0), ios(17.0), visionos(1.0), tvos(17.0), watchos(10.0));
/// The name of whether a video has left stereo eye view.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_HasLeftStereoEyeView API_AVAILABLE(macos(14.0), ios(17.0), visionos(1.0), tvos(17.0), watchos(10.0));
/// The name of whether a video has right stereo eye view.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_HasRightStereoEyeView API_AVAILABLE(macos(14.0), ios(17.0), visionos(1.0), tvos(17.0), watchos(10.0));
/// The name of whether a video has additional views.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_HasAdditionalViews API_AVAILABLE(macos(14.0), ios(17.0), visionos(1.0), tvos(17.0), watchos(10.0));
/// The name of the projection kind in a description.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_ProjectionKind API_AVAILABLE(macos(15.0), ios(18.0), visionos(2.0), tvos(18.0), watchos(11.0));
/// The projection kind rectilinear.
extern const CFStringRef _Nonnull kCMFormatDescriptionProjectionKind_Rectilinear API_AVAILABLE(macos(15.0), ios(18.0), visionos(2.0), tvos(18.0), watchos(11.0));
/// The projection kind equirectangular.
extern const CFStringRef _Nonnull kCMFormatDescriptionProjectionKind_Equirectangular API_AVAILABLE(macos(15.0), ios(18.0), visionos(2.0), tvos(18.0), watchos(11.0));
/// The projection kind half equirectangular.
extern const CFStringRef _Nonnull kCMFormatDescriptionProjectionKind_HalfEquirectangular API_AVAILABLE(macos(15.0), ios(18.0), visionos(2.0), tvos(18.0), watchos(11.0));
/// The projection kind parametric immersive.
extern const CFStringRef _Nonnull kCMFormatDescriptionProjectionKind_ParametricImmersive API_AVAILABLE(macos(26.0), ios(26.0), visionos(26.0), tvos(26.0), watchos(26.0));
/// The projection kind apple immersive video.
extern const CFStringRef _Nonnull kCMFormatDescriptionProjectionKind_AppleImmersiveVideo API_AVAILABLE(macos(26.0), ios(26.0), visionos(26.0), tvos(26.0), watchos(26.0));
/// The name of the view packing kind in a description.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_ViewPackingKind API_AVAILABLE(macos(15.0), ios(18.0), visionos(2.0), tvos(18.0), watchos(11.0));
/// The view packing kind side by side.
extern const CFStringRef _Nonnull kCMFormatDescriptionViewPackingKind_SideBySide API_AVAILABLE(macos(15.0), ios(18.0), visionos(2.0), tvos(18.0), watchos(11.0));
/// The view packing kind over under.
extern const CFStringRef _Nonnull kCMFormatDescriptionViewPackingKind_OverUnder API_AVAILABLE(macos(15.0), ios(18.0), visionos(2.0), tvos(18.0), watchos(11.0));
/// The name of the camera calibration data lens collection in a description.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_CameraCalibrationDataLensCollection API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The name of the lens algorithm kind in the calibration of a camera.
extern const CFStringRef _Nonnull kCMFormatDescriptionCameraCalibration_LensAlgorithmKind API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The lens algorithm kind parametric lens.
extern const CFStringRef _Nonnull kCMFormatDescriptionCameraCalibrationLensAlgorithmKind_ParametricLens API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The name of the lens domain in the calibration of a camera.
extern const CFStringRef _Nonnull kCMFormatDescriptionCameraCalibration_LensDomain API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The lens domain color.
extern const CFStringRef _Nonnull kCMFormatDescriptionCameraCalibrationLensDomain_Color API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The name of the lens identifier in the calibration of a camera.
extern const CFStringRef _Nonnull kCMFormatDescriptionCameraCalibration_LensIdentifier API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The name of the lens role in the calibration of a camera.
extern const CFStringRef _Nonnull kCMFormatDescriptionCameraCalibration_LensRole API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The lens role mono.
extern const CFStringRef _Nonnull kCMFormatDescriptionCameraCalibrationLensRole_Mono API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The lens role left.
extern const CFStringRef _Nonnull kCMFormatDescriptionCameraCalibrationLensRole_Left API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The lens role right.
extern const CFStringRef _Nonnull kCMFormatDescriptionCameraCalibrationLensRole_Right API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The name of the lens distortions in the calibration of a camera.
extern const CFStringRef _Nonnull kCMFormatDescriptionCameraCalibration_LensDistortions API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The name of the lens frame adjustments polynomial x in the calibration of a camera.
extern const CFStringRef _Nonnull kCMFormatDescriptionCameraCalibration_LensFrameAdjustmentsPolynomialX API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The name of the lens frame adjustments polynomial y in the calibration of a camera.
extern const CFStringRef _Nonnull kCMFormatDescriptionCameraCalibration_LensFrameAdjustmentsPolynomialY API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The name of the radial angle limit in the calibration of a camera.
extern const CFStringRef _Nonnull kCMFormatDescriptionCameraCalibration_RadialAngleLimit API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The name of the intrinsic matrix in the calibration of a camera.
extern const CFStringRef _Nonnull kCMFormatDescriptionCameraCalibration_IntrinsicMatrix API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The name of the intrinsic matrix projection offset in the calibration of a camera.
extern const CFStringRef _Nonnull kCMFormatDescriptionCameraCalibration_IntrinsicMatrixProjectionOffset API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The name of the intrinsic matrix reference dimensions in the calibration of a camera.
extern const CFStringRef _Nonnull kCMFormatDescriptionCameraCalibration_IntrinsicMatrixReferenceDimensions API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The name of the extrinsic origin source in the calibration of a camera.
extern const CFStringRef _Nonnull kCMFormatDescriptionCameraCalibration_ExtrinsicOriginSource API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The extrinsic origin source stereo camera system baseline.
extern const CFStringRef _Nonnull kCMFormatDescriptionCameraCalibrationExtrinsicOriginSource_StereoCameraSystemBaseline API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The name of the extrinsic orientation quaternion in the calibration of a camera.
extern const CFStringRef _Nonnull kCMFormatDescriptionCameraCalibration_ExtrinsicOrientationQuaternion API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The name of the converted from external spherical tags in a description.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtension_ConvertedFromExternalSphericalTags API_AVAILABLE(macos(26.0), ios(26.0), visionos(26.0), tvos(26.0), watchos(26.0));
/// Makes a description of video.
extern OSStatus CMVideoFormatDescriptionCreate(CFAllocatorRef _Nullable allocator, CMVideoCodecType codecType, int32_t width, int32_t height, CFDictionaryRef _Nullable extensions, __attribute__((cf_returns_retained)) CMVideoFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Makes a description that fits a picture.
extern OSStatus CMVideoFormatDescriptionCreateForImageBuffer(CFAllocatorRef _Nullable allocator, CVImageBufferRef _Nonnull imageBuffer, __attribute__((cf_returns_retained)) CMVideoFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Makes a description of H.264 video from its parameter sets.
extern OSStatus CMVideoFormatDescriptionCreateFromH264ParameterSets(CFAllocatorRef _Nullable allocator, size_t parameterSetCount, const uint8_t *const _Nonnull * _Nonnull parameterSetPointers, const size_t * _Nonnull parameterSetSizes, int NALUnitHeaderLength, __attribute__((cf_returns_retained)) CMFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Makes a description of HEVC video from its parameter sets.
extern OSStatus CMVideoFormatDescriptionCreateFromHEVCParameterSets(CFAllocatorRef _Nullable allocator, size_t parameterSetCount, const uint8_t *const _Nonnull * _Nonnull parameterSetPointers, const size_t * _Nonnull parameterSetSizes, int NALUnitHeaderLength, CFDictionaryRef _Nullable extensions, __attribute__((cf_returns_retained)) CMFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(6.0), visionos(1.0));
/// One of the parameter sets in a description of H.264 video.
extern OSStatus CMVideoFormatDescriptionGetH264ParameterSetAtIndex(CMFormatDescriptionRef _Nonnull videoDesc, size_t parameterSetIndex, const uint8_t * _Nullable * _Nullable parameterSetPointerOut, size_t * _Nullable parameterSetSizeOut, size_t * _Nullable parameterSetCountOut, int * _Nullable NALUnitHeaderLengthOut) API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// One of the parameter sets in a description of HEVC video.
extern OSStatus CMVideoFormatDescriptionGetHEVCParameterSetAtIndex(CMFormatDescriptionRef _Nonnull videoDesc, size_t parameterSetIndex, const uint8_t * _Nullable * _Nullable parameterSetPointerOut, size_t * _Nullable parameterSetSizeOut, size_t * _Nullable parameterSetCountOut, int * _Nullable NALUnitHeaderLengthOut) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(6.0), visionos(1.0));
/// The size of the coded picture.
extern CMVideoDimensions CMVideoFormatDescriptionGetDimensions(CMVideoFormatDescriptionRef _Nonnull videoDesc) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The size at which a picture is shown.
extern CGSize CMVideoFormatDescriptionGetPresentationDimensions(CMVideoFormatDescriptionRef _Nonnull videoDesc, Boolean usePixelAspectRatio, Boolean useCleanAperture) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The part of the picture that is meant to be seen.
extern CGRect CMVideoFormatDescriptionGetCleanAperture(CMVideoFormatDescriptionRef _Nonnull videoDesc, Boolean originIsAtTopLeft) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The names that mean the same in a description and on a picture.
extern CFArrayRef _Nonnull CMVideoFormatDescriptionGetExtensionKeysCommonWithImageBuffers(void) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Whether a description fits a picture.
extern Boolean CMVideoFormatDescriptionMatchesImageBuffer(CMVideoFormatDescriptionRef _Nonnull desc, CVImageBufferRef _Nonnull imageBuffer) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The tags of each layer of a video with several.
extern OSStatus CMVideoFormatDescriptionCopyTagCollectionArray(CMVideoFormatDescriptionRef _Nonnull formatDescription, __attribute__((cf_returns_retained)) CFArrayRef _Nullable * _Nullable tagCollectionsOut) __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// A description of groups of buffers with tags.
typedef CMFormatDescriptionRef CMTaggedBufferGroupFormatDescriptionRef;
/// A kind of group.
typedef FourCharCode CMTaggedBufferGroupFormatType;
#ifdef __OBJC__

enum __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) : CMTaggedBufferGroupFormatType {
    /// A group of buffers with tags.
    kCMTaggedBufferGroupFormatType_TaggedBufferGroup = 'tbgr'
};
#else

enum __attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) {
    /// A group of buffers with tags.
    kCMTaggedBufferGroupFormatType_TaggedBufferGroup = 'tbgr'
};
#endif
/// A description of streams that are mixed into one.
typedef CMFormatDescriptionRef CMMuxedFormatDescriptionRef API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// How streams are mixed.
typedef FourCharCode CMMuxedStreamType API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) : CMMuxedStreamType {
    /// MPEG1System streams.
    kCMMuxedStreamType_MPEG1System = 'mp1s',
    /// MPEG2Transport streams.
    kCMMuxedStreamType_MPEG2Transport = 'mp2t',
    /// MPEG2Program streams.
    kCMMuxedStreamType_MPEG2Program = 'mp2p',
    /// DV streams.
    kCMMuxedStreamType_DV = 'dv  ',
    kCMMuxedStreamType_EmbeddedDeviceScreenRecording API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) = 'isr '
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    /// MPEG1System streams.
    kCMMuxedStreamType_MPEG1System = 'mp1s',
    /// MPEG2Transport streams.
    kCMMuxedStreamType_MPEG2Transport = 'mp2t',
    /// MPEG2Program streams.
    kCMMuxedStreamType_MPEG2Program = 'mp2p',
    /// DV streams.
    kCMMuxedStreamType_DV = 'dv  ',
    kCMMuxedStreamType_EmbeddedDeviceScreenRecording API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0)) = 'isr '
};
#endif
/// Makes a description of mixed streams.
extern OSStatus CMMuxedFormatDescriptionCreate(CFAllocatorRef _Nullable allocator, CMMuxedStreamType muxType, CFDictionaryRef _Nullable extensions, __attribute__((cf_returns_retained)) CMMuxedFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// A description of closed captions.
typedef CMFormatDescriptionRef CMClosedCaptionFormatDescriptionRef API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// How closed captions are coded.
typedef FourCharCode CMClosedCaptionFormatType API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) : CMClosedCaptionFormatType {
    /// Closed captions in the format CEA608.
    kCMClosedCaptionFormatType_CEA608 = 'c608',
    /// Closed captions in the format CEA708.
    kCMClosedCaptionFormatType_CEA708 = 'c708',
    /// Closed captions in the format ATSC.
    kCMClosedCaptionFormatType_ATSC = 'atcc'
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    /// Closed captions in the format CEA608.
    kCMClosedCaptionFormatType_CEA608 = 'c608',
    /// Closed captions in the format CEA708.
    kCMClosedCaptionFormatType_CEA708 = 'c708',
    /// Closed captions in the format ATSC.
    kCMClosedCaptionFormatType_ATSC = 'atcc'
};
#endif
/// A description of text.
typedef CMFormatDescriptionRef CMTextFormatDescriptionRef API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// How text is coded.
typedef FourCharCode CMTextFormatType API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) : CMTextFormatType {
    /// Text in the format QTText.
    kCMTextFormatType_QTText = 'text',
    /// Text in the format 3GText.
    kCMTextFormatType_3GText = 'tx3g'
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    /// Text in the format QTText.
    kCMTextFormatType_QTText = 'text',
    /// Text in the format 3GText.
    kCMTextFormatType_3GText = 'tx3g'
};
#endif
/// How text moves and is shown.
typedef uint32_t CMTextDisplayFlags API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) : CMTextDisplayFlags {
    /// Text scrolls in.
    kCMTextDisplayFlag_scrollIn = 32,
    /// Text scrolls out.
    kCMTextDisplayFlag_scrollOut = 64,
    /// The bits that say where text scrolls to.
    kCMTextDisplayFlag_scrollDirectionMask = 384,
    /// Text scrolls from bottomto to p.
    kCMTextDisplayFlag_scrollDirection_bottomToTop = 0,
    /// Text scrolls from right to left.
    kCMTextDisplayFlag_scrollDirection_rightToLeft = 128,
    /// Text scrolls from top to bottom.
    kCMTextDisplayFlag_scrollDirection_topToBottom = 256,
    /// Text scrolls from left to right.
    kCMTextDisplayFlag_scrollDirection_leftToRight = 384,
    /// Text lights up as it is sung.
    kCMTextDisplayFlag_continuousKaraoke = 2048,
    /// Text is written down the page.
    kCMTextDisplayFlag_writeTextVertically = 131072,
    /// The whole box has the background color.
    kCMTextDisplayFlag_fillTextRegion = 262144,
    /// The style of the text counts more than what the viewer prefers.
    kCMTextDisplayFlag_obeySubtitleFormatting = 536870912,
    /// Some samples are shown even without subtitles.
    kCMTextDisplayFlag_forcedSubtitlesPresent = 1073741824,
    /// All samples are shown even without subtitles.
    kCMTextDisplayFlag_allSubtitlesForced = 2147483648U
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    /// Text scrolls in.
    kCMTextDisplayFlag_scrollIn = 32,
    /// Text scrolls out.
    kCMTextDisplayFlag_scrollOut = 64,
    /// The bits that say where text scrolls to.
    kCMTextDisplayFlag_scrollDirectionMask = 384,
    /// Text scrolls from bottomto to p.
    kCMTextDisplayFlag_scrollDirection_bottomToTop = 0,
    /// Text scrolls from right to left.
    kCMTextDisplayFlag_scrollDirection_rightToLeft = 128,
    /// Text scrolls from top to bottom.
    kCMTextDisplayFlag_scrollDirection_topToBottom = 256,
    /// Text scrolls from left to right.
    kCMTextDisplayFlag_scrollDirection_leftToRight = 384,
    /// Text lights up as it is sung.
    kCMTextDisplayFlag_continuousKaraoke = 2048,
    /// Text is written down the page.
    kCMTextDisplayFlag_writeTextVertically = 131072,
    /// The whole box has the background color.
    kCMTextDisplayFlag_fillTextRegion = 262144,
    /// The style of the text counts more than what the viewer prefers.
    kCMTextDisplayFlag_obeySubtitleFormatting = 536870912,
    /// Some samples are shown even without subtitles.
    kCMTextDisplayFlag_forcedSubtitlesPresent = 1073741824,
    /// All samples are shown even without subtitles.
    kCMTextDisplayFlag_allSubtitlesForced = 2147483648U
};
#endif
/// Where text is in its box.
typedef int8_t CMTextJustificationValue API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) : CMTextJustificationValue {
    /// At the left or the top.
    kCMTextJustification_left_top = 0,
    /// In the middle.
    kCMTextJustification_centered = 1,
    /// At the right or the bottom.
    kCMTextJustification_bottom_right = -1
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    /// At the left or the top.
    kCMTextJustification_left_top = 0,
    /// In the middle.
    kCMTextJustification_centered = 1,
    /// At the right or the bottom.
    kCMTextJustification_bottom_right = -1
};
#endif
/// The name of the display flags in a description of text.
extern const CFStringRef _Nonnull kCMTextFormatDescriptionExtension_DisplayFlags API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the background color in a description of text.
extern const CFStringRef _Nonnull kCMTextFormatDescriptionExtension_BackgroundColor API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the red in a color of text.
extern const CFStringRef _Nonnull kCMTextFormatDescriptionColor_Red API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the green in a color of text.
extern const CFStringRef _Nonnull kCMTextFormatDescriptionColor_Green API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the blue in a color of text.
extern const CFStringRef _Nonnull kCMTextFormatDescriptionColor_Blue API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the alpha in a color of text.
extern const CFStringRef _Nonnull kCMTextFormatDescriptionColor_Alpha API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the default text box in a description of text.
extern const CFStringRef _Nonnull kCMTextFormatDescriptionExtension_DefaultTextBox API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the top in a box for text.
extern const CFStringRef _Nonnull kCMTextFormatDescriptionRect_Top API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the left in a box for text.
extern const CFStringRef _Nonnull kCMTextFormatDescriptionRect_Left API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the bottom in a box for text.
extern const CFStringRef _Nonnull kCMTextFormatDescriptionRect_Bottom API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the right in a box for text.
extern const CFStringRef _Nonnull kCMTextFormatDescriptionRect_Right API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the default style in a description of text.
extern const CFStringRef _Nonnull kCMTextFormatDescriptionExtension_DefaultStyle API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the start char in a style of text.
extern const CFStringRef _Nonnull kCMTextFormatDescriptionStyle_StartChar API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the font in a style of text.
extern const CFStringRef _Nonnull kCMTextFormatDescriptionStyle_Font API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the font face in a style of text.
extern const CFStringRef _Nonnull kCMTextFormatDescriptionStyle_FontFace API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the foreground color in a style of text.
extern const CFStringRef _Nonnull kCMTextFormatDescriptionStyle_ForegroundColor API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the font size in a style of text.
extern const CFStringRef _Nonnull kCMTextFormatDescriptionStyle_FontSize API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the horizontal justification in a description of text.
extern const CFStringRef _Nonnull kCMTextFormatDescriptionExtension_HorizontalJustification API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the vertical justification in a description of text.
extern const CFStringRef _Nonnull kCMTextFormatDescriptionExtension_VerticalJustification API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the end char in a style of text.
extern const CFStringRef _Nonnull kCMTextFormatDescriptionStyle_EndChar API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the font table in a description of text.
extern const CFStringRef _Nonnull kCMTextFormatDescriptionExtension_FontTable API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the text justification in a description of text.
extern const CFStringRef _Nonnull kCMTextFormatDescriptionExtension_TextJustification API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the height in a style of text.
extern const CFStringRef _Nonnull kCMTextFormatDescriptionStyle_Height API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the ascent in a style of text.
extern const CFStringRef _Nonnull kCMTextFormatDescriptionStyle_Ascent API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the default font name in a description of text.
extern const CFStringRef _Nonnull kCMTextFormatDescriptionExtension_DefaultFontName API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CFStringRef _Nonnull const kCMFormatDescriptionExtension_AmbientViewingEnvironment API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
/// How the text moves and is shown.
extern OSStatus CMTextFormatDescriptionGetDisplayFlags(CMFormatDescriptionRef _Nonnull desc, CMTextDisplayFlags * _Nonnull displayFlagsOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Where the text is in its box.
extern OSStatus CMTextFormatDescriptionGetJustification(CMFormatDescriptionRef _Nonnull desc, CMTextJustificationValue * _Nullable horizontaJustificationlOut, CMTextJustificationValue * _Nullable verticalJustificationOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The box for text that has none of its own.
extern OSStatus CMTextFormatDescriptionGetDefaultTextBox(CMFormatDescriptionRef _Nonnull desc, Boolean originIsAtTopLeft, CGFloat heightOfTextTrack, CGRect * _Nonnull defaultTextBoxOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The style of text that has none of its own.
extern OSStatus CMTextFormatDescriptionGetDefaultStyle(CMFormatDescriptionRef _Nonnull desc, uint16_t * _Nullable localFontIDOut, Boolean * _Nullable boldOut, Boolean * _Nullable italicOut, Boolean * _Nullable underlineOut, CGFloat * _Nullable fontSizeOut, CGFloat colorComponentsOut[_Nullable 4]) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of a font that the text knows by a number.
extern OSStatus CMTextFormatDescriptionGetFontName(CMFormatDescriptionRef _Nonnull desc, uint16_t localFontID, __attribute__((cf_returns_not_retained)) CFStringRef _Nullable * _Nonnull fontNameOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// How subtitles are coded.
typedef FourCharCode CMSubtitleFormatType API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) : CMSubtitleFormatType {
    /// Subtitles in the format 3GText.
    kCMSubtitleFormatType_3GText = 'tx3g',
    /// Subtitles in the format WebVTT.
    kCMSubtitleFormatType_WebVTT = 'wvtt'
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    /// Subtitles in the format 3GText.
    kCMSubtitleFormatType_3GText = 'tx3g',
    /// Subtitles in the format WebVTT.
    kCMSubtitleFormatType_WebVTT = 'wvtt'
};
#endif
/// A description of time codes.
typedef CMFormatDescriptionRef CMTimeCodeFormatDescriptionRef API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// How time codes are coded.
typedef FourCharCode CMTimeCodeFormatType API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) : CMTimeCodeFormatType {
    /// Time codes in the format TimeCode32.
    kCMTimeCodeFormatType_TimeCode32 = 'tmcd',
    /// Time codes in the format TimeCode64.
    kCMTimeCodeFormatType_TimeCode64 = 'tc64',
    /// Time codes in the format Counter32.
    kCMTimeCodeFormatType_Counter32 = 'cn32',
    /// Time codes in the format Counter64.
    kCMTimeCodeFormatType_Counter64 = 'cn64'
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    /// Time codes in the format TimeCode32.
    kCMTimeCodeFormatType_TimeCode32 = 'tmcd',
    /// Time codes in the format TimeCode64.
    kCMTimeCodeFormatType_TimeCode64 = 'tc64',
    /// Time codes in the format Counter32.
    kCMTimeCodeFormatType_Counter32 = 'cn32',
    /// Time codes in the format Counter64.
    kCMTimeCodeFormatType_Counter64 = 'cn64'
};
#endif
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) : uint32_t {
    /// Some numbers are left out, to keep up with the time of day.
    kCMTimeCodeFlag_DropFrame = 1 << 0,
    /// After 24 hours the count starts again.
    kCMTimeCodeFlag_24HourMax = 1 << 1,
    /// Times can be below 0.
    kCMTimeCodeFlag_NegTimesOK = 1 << 2
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    /// Some numbers are left out, to keep up with the time of day.
    kCMTimeCodeFlag_DropFrame = 1 << 0,
    /// After 24 hours the count starts again.
    kCMTimeCodeFlag_24HourMax = 1 << 1,
    /// Times can be below 0.
    kCMTimeCodeFlag_NegTimesOK = 1 << 2
};
#endif
/// Makes a description of time codes.
extern OSStatus CMTimeCodeFormatDescriptionCreate(CFAllocatorRef _Nullable allocator, CMTimeCodeFormatType timeCodeFormatType, CMTime frameDuration, uint32_t frameQuanta, uint32_t flags, CFDictionaryRef _Nullable extensions, __attribute__((cf_returns_retained)) CMTimeCodeFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// How long a frame lasts.
extern CMTime CMTimeCodeFormatDescriptionGetFrameDuration(CMTimeCodeFormatDescriptionRef _Nonnull timeCodeFormatDescription) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// How many frames a second the time code counts.
extern uint32_t CMTimeCodeFormatDescriptionGetFrameQuanta(CMTimeCodeFormatDescriptionRef _Nonnull timeCodeFormatDescription) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// How the time code counts.
extern uint32_t CMTimeCodeFormatDescriptionGetTimeCodeFlags(CMTimeCodeFormatDescriptionRef _Nonnull desc) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the source reference name in a description of time codes.
extern const CFStringRef _Nonnull kCMTimeCodeFormatDescriptionExtension_SourceReferenceName API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the value in the name of a source.
extern const CFStringRef _Nonnull kCMTimeCodeFormatDescriptionKey_Value API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the lang code in the name of a source.
extern const CFStringRef _Nonnull kCMTimeCodeFormatDescriptionKey_LangCode API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// A description of metadata with times.
typedef CMFormatDescriptionRef CMMetadataFormatDescriptionRef API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// How metadata is coded.
typedef FourCharCode CMMetadataFormatType API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) : CMMetadataFormatType {
    /// Metadata in the format ICY.
    kCMMetadataFormatType_ICY = 'icy ',
    /// Metadata in the format ID3.
    kCMMetadataFormatType_ID3 = 'id3 ',
    /// Metadata in the format Boxed.
    kCMMetadataFormatType_Boxed = 'mebx',
    /// Metadata in the format EMSG.
    kCMMetadataFormatType_EMSG = 'emsg'
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    /// Metadata in the format ICY.
    kCMMetadataFormatType_ICY = 'icy ',
    /// Metadata in the format ID3.
    kCMMetadataFormatType_ID3 = 'id3 ',
    /// Metadata in the format Boxed.
    kCMMetadataFormatType_Boxed = 'mebx',
    /// Metadata in the format EMSG.
    kCMMetadataFormatType_EMSG = 'emsg'
};
#endif
/// The name of the keys of metadata, by number.
extern const CFStringRef _Nonnull kCMFormatDescriptionExtensionKey_MetadataKeyTable API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the namespace in a key of metadata.
extern const CFStringRef _Nonnull kCMMetadataFormatDescriptionKey_Namespace API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the value in a key of metadata.
extern const CFStringRef _Nonnull kCMMetadataFormatDescriptionKey_Value API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the local ID in a key of metadata.
extern const CFStringRef _Nonnull kCMMetadataFormatDescriptionKey_LocalID API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the data type in a key of metadata.
extern const CFStringRef _Nonnull kCMMetadataFormatDescriptionKey_DataType API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the data type namespace in a key of metadata.
extern const CFStringRef _Nonnull kCMMetadataFormatDescriptionKey_DataTypeNamespace API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the conforming data types in a key of metadata.
extern const CFStringRef _Nonnull kCMMetadataFormatDescriptionKey_ConformingDataTypes API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the language tag in a key of metadata.
extern const CFStringRef _Nonnull kCMMetadataFormatDescriptionKey_LanguageTag API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the structural dependency in a key of metadata.
extern const CFStringRef _Nonnull kCMMetadataFormatDescriptionKey_StructuralDependency API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the setup data in a key of metadata.
extern const CFStringRef _Nonnull kCMMetadataFormatDescriptionKey_SetupData API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the human readable string in a key of metadata.
extern const CFStringRef _Nonnull kCMMetadataFormatDescriptionKey_HumanReadableString API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0));
/// The name of whether a dependency doesn't count.
extern const CFStringRef _Nonnull kCMMetadataFormatDescription_StructuralDependencyKey_DependencyIsInvalidFlag API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the identifier in a specification of metadata.
extern const CFStringRef _Nonnull kCMMetadataFormatDescriptionMetadataSpecificationKey_Identifier API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the data type in a specification of metadata.
extern const CFStringRef _Nonnull kCMMetadataFormatDescriptionMetadataSpecificationKey_DataType API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the extended language tag in a specification of metadata.
extern const CFStringRef _Nonnull kCMMetadataFormatDescriptionMetadataSpecificationKey_ExtendedLanguageTag API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the structural dependency in a specification of metadata.
extern const CFStringRef _Nonnull kCMMetadataFormatDescriptionMetadataSpecificationKey_StructuralDependency API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the setup data in a specification of metadata.
extern const CFStringRef _Nonnull kCMMetadataFormatDescriptionMetadataSpecificationKey_SetupData API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the human readable string in a specification of metadata.
extern const CFStringRef _Nonnull kCMMetadataFormatDescriptionMetadataSpecificationKey_HumanReadableString API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0));
/// Makes a description of metadata with keys as they are in a file.
extern OSStatus CMMetadataFormatDescriptionCreateWithKeys(CFAllocatorRef _Nullable allocator, CMMetadataFormatType metadataType, CFArrayRef _Nullable keys, __attribute__((cf_returns_retained)) CMMetadataFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Makes a description of metadata with some identifiers and types.
extern OSStatus CMMetadataFormatDescriptionCreateWithMetadataSpecifications(CFAllocatorRef _Nullable allocator, CMMetadataFormatType metadataType, CFArrayRef _Nonnull metadataSpecifications, __attribute__((cf_returns_retained)) CMMetadataFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Makes a description with more identifiers than another has.
extern OSStatus CMMetadataFormatDescriptionCreateWithMetadataFormatDescriptionAndMetadataSpecifications(CFAllocatorRef _Nullable allocator, CMMetadataFormatDescriptionRef _Nonnull sourceDescription, CFArrayRef _Nonnull metadataSpecifications, __attribute__((cf_returns_retained)) CMMetadataFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Makes a description with the keys of two.
extern OSStatus CMMetadataFormatDescriptionCreateByMergingMetadataFormatDescriptions(CFAllocatorRef _Nullable allocator, CMMetadataFormatDescriptionRef _Nonnull sourceDescription, CMMetadataFormatDescriptionRef _Nonnull otherSourceDescription, __attribute__((cf_returns_retained)) CMMetadataFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The key that the samples know by a number.
extern CFDictionaryRef _Nullable CMMetadataFormatDescriptionGetKeyWithLocalID(CMMetadataFormatDescriptionRef _Nonnull desc, OSType localKeyID) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The identifiers of all keys.
extern CFArrayRef _Nullable CMMetadataFormatDescriptionGetIdentifiers(CMMetadataFormatDescriptionRef _Nonnull desc) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));

/// How video is coded.
#define CMVideoFormatDescriptionGetCodecType(desc) CMFormatDescriptionGetMediaSubType(desc)
/// How streams are mixed.
#define CMMuxedFormatDescriptionGetStreamType(desc) CMFormatDescriptionGetMediaSubType(desc)
/// How closed captions are coded.
#define CMClosedCaptionFormatDescriptionGetFormatType(desc) CMFormatDescriptionGetMediaSubType(desc)
/// How subtitles are coded.
#define CMSubtitleFormatDescriptionGetFormatType(desc) CMFormatDescriptionGetMediaSubType(desc)
/// How time codes are coded.
#define CMTimeCodeFormatDescriptionGetFormatType(desc) CMFormatDescriptionGetMediaSubType(desc)

#ifdef __cplusplus
}
#endif

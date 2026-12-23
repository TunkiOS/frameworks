#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>

/// What kind of media something is.
typedef NSString *AVMediaType __attribute__((swift_wrapper(struct)));

#ifdef __cplusplus
extern "C" {
#endif

/// Media of this kind: video.
extern const AVMediaType _Nonnull AVMediaTypeVideo API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Media of this kind: audio.
extern const AVMediaType _Nonnull AVMediaTypeAudio API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Media of this kind: text.
extern const AVMediaType _Nonnull AVMediaTypeText API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Media of this kind: closed caption.
extern const AVMediaType _Nonnull AVMediaTypeClosedCaption API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Media of this kind: subtitle.
extern const AVMediaType _Nonnull AVMediaTypeSubtitle API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Media of this kind: timecode.
extern const AVMediaType _Nonnull AVMediaTypeTimecode API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Media of this kind: metadata.
extern const AVMediaType _Nonnull AVMediaTypeMetadata API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Media of this kind: muxed.
extern const AVMediaType _Nonnull AVMediaTypeMuxed API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Media of this kind: haptic.
extern const AVMediaType _Nonnull AVMediaTypeHaptic API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0), visionos(1.0));
/// How bright pictures can get.
typedef NSString *AVVideoRange __attribute__((swift_wrapper(enum)));
/// The range that SDR has.
extern const AVVideoRange _Nonnull AVVideoRangeSDR API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
/// The range that HLG has.
extern const AVVideoRange _Nonnull AVVideoRangeHLG API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
/// The range that PQ has.
extern const AVVideoRange _Nonnull AVVideoRangePQ API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
/// Media of this kind: metadata object.
extern const AVMediaType _Nonnull AVMediaTypeMetadataObject API_AVAILABLE(ios(9.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(macos, watchos);
/// Media of this kind: depth data.
extern const AVMediaType _Nonnull AVMediaTypeDepthData API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Media of this kind: auxiliary picture.
extern const AVMediaType _Nonnull AVMediaTypeAuxiliaryPicture API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0), watchos(7.0), visionos(1.0));
/// What media can be like.
typedef NSString *AVMediaCharacteristic __attribute__((swift_wrapper(struct)));
/// It is seen.
extern const AVMediaCharacteristic _Nonnull AVMediaCharacteristicVisual API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// It is heard.
extern const AVMediaCharacteristic _Nonnull AVMediaCharacteristicAudible API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// It is read.
extern const AVMediaCharacteristic _Nonnull AVMediaCharacteristicLegible API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// It has frames that are counted.
extern const AVMediaCharacteristic _Nonnull AVMediaCharacteristicFrameBased API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Media with this characteristic: uses wide gamut color space.
extern const AVMediaCharacteristic _Nonnull AVMediaCharacteristicUsesWideGamutColorSpace API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0), visionos(1.0));
/// Media with this characteristic: contains HDR video.
extern const AVMediaCharacteristic _Nonnull AVMediaCharacteristicContainsHDRVideo API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Media with this characteristic: contains alpha channel.
extern const AVMediaCharacteristic _Nonnull AVMediaCharacteristicContainsAlphaChannel API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Media with this characteristic: is main program content.
extern const AVMediaCharacteristic _Nonnull AVMediaCharacteristicIsMainProgramContent API_AVAILABLE(macos(10.8), ios(5.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Media with this characteristic: is auxiliary content.
extern const AVMediaCharacteristic _Nonnull AVMediaCharacteristicIsAuxiliaryContent API_AVAILABLE(macos(10.8), ios(5.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Media with this characteristic: is original content.
extern const AVMediaCharacteristic _Nonnull AVMediaCharacteristicIsOriginalContent API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0), watchos(5.0), visionos(1.0));
/// Media with this characteristic: contains only forced subtitles.
extern const AVMediaCharacteristic _Nonnull AVMediaCharacteristicContainsOnlyForcedSubtitles API_AVAILABLE(macos(10.8), ios(5.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Media with this characteristic: transcribes spoken dialog for accessibility.
extern const AVMediaCharacteristic _Nonnull AVMediaCharacteristicTranscribesSpokenDialogForAccessibility API_AVAILABLE(macos(10.8), ios(5.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Media with this characteristic: describes music and sound for accessibility.
extern const AVMediaCharacteristic _Nonnull AVMediaCharacteristicDescribesMusicAndSoundForAccessibility API_AVAILABLE(macos(10.8), ios(5.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Media with this characteristic: enhances speech intelligibility.
extern const AVMediaCharacteristic _Nonnull AVMediaCharacteristicEnhancesSpeechIntelligibility API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// Media with this characteristic: easy to read.
extern const AVMediaCharacteristic _Nonnull AVMediaCharacteristicEasyToRead API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Media with this characteristic: describes video for accessibility.
extern const AVMediaCharacteristic _Nonnull AVMediaCharacteristicDescribesVideoForAccessibility API_AVAILABLE(macos(10.8), ios(5.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Media with this characteristic: sign language interpretation for accessibility.
extern const AVMediaCharacteristic _Nonnull AVMediaCharacteristicSignLanguageInterpretationForAccessibility API_AVAILABLE(anyappleos(27.1));
/// Media with this characteristic: language translation.
extern const AVMediaCharacteristic _Nonnull AVMediaCharacteristicLanguageTranslation API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// Media with this characteristic: dubbed translation.
extern const AVMediaCharacteristic _Nonnull AVMediaCharacteristicDubbedTranslation API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// Media with this characteristic: voice over translation.
extern const AVMediaCharacteristic _Nonnull AVMediaCharacteristicVoiceOverTranslation API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// Media with this characteristic: tactile minimal.
extern const AVMediaCharacteristic _Nonnull AVMediaCharacteristicTactileMinimal API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// Media with this characteristic: contains stereo multiview video.
extern const AVMediaCharacteristic _Nonnull AVMediaCharacteristicContainsStereoMultiviewVideo API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Media with this characteristic: carries video stereo metadata.
extern const AVMediaCharacteristic _Nonnull AVMediaCharacteristicCarriesVideoStereoMetadata API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Media with this characteristic: indicates horizontal field of view.
extern const AVMediaCharacteristic _Nonnull AVMediaCharacteristicIndicatesHorizontalFieldOfView API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Media with this characteristic: indicates non rectilinear projection.
extern const AVMediaCharacteristic _Nonnull AVMediaCharacteristicIndicatesNonRectilinearProjection API_AVAILABLE(macos(26.0), ios(26.0), visionos(26.0)) API_UNAVAILABLE(tvos, watchos);
/// Media with this characteristic: machine generated.
extern const AVMediaCharacteristic _Nonnull AVMediaCharacteristicMachineGenerated API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// What kind of file something is, as a type identifier.
typedef NSString *AVFileType __attribute__((swift_wrapper(struct)));
/// Files of this kind: QuickTimeMovie.
extern const AVFileType _Nonnull AVFileTypeQuickTimeMovie API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Files of this kind: QuickTimeAudio.
extern const AVFileType _Nonnull AVFileTypeQuickTimeAudio API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Files of this kind: MPEG4.
extern const AVFileType _Nonnull AVFileTypeMPEG4 API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Files of this kind: AppleM4V.
extern const AVFileType _Nonnull AVFileTypeAppleM4V API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Files of this kind: AppleM4A.
extern const AVFileType _Nonnull AVFileTypeAppleM4A API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Files of this kind: 3GPP.
extern const AVFileType _Nonnull AVFileType3GPP API_AVAILABLE(macos(10.11), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Files of this kind: 3GPP2.
extern const AVFileType _Nonnull AVFileType3GPP2 API_AVAILABLE(macos(10.11), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Files of this kind: CoreAudioFormat.
extern const AVFileType _Nonnull AVFileTypeCoreAudioFormat API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Files of this kind: WAVE.
extern const AVFileType _Nonnull AVFileTypeWAVE API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Files of this kind: AIFF.
extern const AVFileType _Nonnull AVFileTypeAIFF API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Files of this kind: AIFC.
extern const AVFileType _Nonnull AVFileTypeAIFC API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Files of this kind: AMR.
extern const AVFileType _Nonnull AVFileTypeAMR API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Files of this kind: MPEGLayer3.
extern const AVFileType _Nonnull AVFileTypeMPEGLayer3 API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Files of this kind: SunAU.
extern const AVFileType _Nonnull AVFileTypeSunAU API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Files of this kind: AC3.
extern const AVFileType _Nonnull AVFileTypeAC3 API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Files of this kind: EnhancedAC3.
extern const AVFileType _Nonnull AVFileTypeEnhancedAC3 API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// Files of this kind: JPEG.
extern const AVFileType _Nonnull AVFileTypeJPEG API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0), visionos(1.0));
/// Files of this kind: DNG.
extern const AVFileType _Nonnull AVFileTypeDNG API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0), visionos(1.0));
/// Files of this kind: HEIC.
extern const AVFileType _Nonnull AVFileTypeHEIC API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0), visionos(1.0));
/// Files of this kind: AVCI.
extern const AVFileType _Nonnull AVFileTypeAVCI API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0), visionos(1.0));
/// Files of this kind: HEIF.
extern const AVFileType _Nonnull AVFileTypeHEIF API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0), visionos(1.0));
/// Files of this kind: TIFF.
extern const AVFileType _Nonnull AVFileTypeTIFF API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0), visionos(1.0));
/// Files of this kind: AppleiTT.
extern const AVFileType _Nonnull AVFileTypeAppleiTT API_AVAILABLE(macos(12.0), ios(18.0), macCatalyst(15.0)) API_UNAVAILABLE(tvos, watchos, visionos);
/// Files of this kind: SCC.
extern const AVFileType _Nonnull AVFileTypeSCC API_AVAILABLE(macos(12.0), ios(18.0), macCatalyst(15.0)) API_UNAVAILABLE(tvos, watchos, visionos);
/// Files of this kind: AHAP.
extern const AVFileType _Nonnull AVFileTypeAHAP API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// Files of this kind: DICOM.
extern const AVFileType _Nonnull AVFileTypeDICOM API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The type of a key for a protected stream.
extern NSString *const _Nonnull AVStreamingKeyDeliveryContentKeyType API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// The type of such a key that can be kept.
extern NSString *const _Nonnull AVStreamingKeyDeliveryPersistentContentKeyType API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// Which rules a file follows besides those of its kind.
typedef NSString *AVFileTypeProfile __attribute__((swift_wrapper(enum)));
/// Those for live streams over HTTP.
extern const AVFileTypeProfile _Nonnull AVFileTypeProfileMPEG4AppleHLS API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0), watchos(7.0), visionos(1.0));
/// Those of the Common Media Application Format.
extern const AVFileTypeProfile _Nonnull AVFileTypeProfileMPEG4CMAFCompliant API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0), watchos(7.0), visionos(1.0));

#ifdef __cplusplus
}
#endif

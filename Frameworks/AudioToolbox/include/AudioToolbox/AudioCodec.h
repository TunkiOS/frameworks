#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>
#include <Availability.h>
#include <AudioToolbox/AudioComponent.h>

typedef AudioComponentInstance AudioCodec;
typedef UInt32 AudioCodecPropertyID;

#ifdef __cplusplus
extern "C" {
#endif

struct AudioCodecMagicCookieInfo {
    UInt32 mMagicCookieSize;
    const void * _Nullable mMagicCookie;
};
typedef struct AudioCodecMagicCookieInfo AudioCodecMagicCookieInfo;
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    kAudioDecoderComponentType = 'adec',
    kAudioEncoderComponentType = 'aenc',
    kAudioUnityCodecComponentType = 'acdc'
};
#else

enum {
    kAudioDecoderComponentType = 'adec',
    kAudioEncoderComponentType = 'aenc',
    kAudioUnityCodecComponentType = 'acdc'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioCodecPropertyID {
    kAudioCodecPropertySupportedInputFormats = 'ifm#',
    kAudioCodecPropertySupportedOutputFormats = 'ofm#',
    kAudioCodecPropertyAvailableInputSampleRates = 'aisr',
    kAudioCodecPropertyAvailableOutputSampleRates = 'aosr',
    kAudioCodecPropertyAvailableBitRateRange = 'abrt',
    kAudioCodecPropertyMinimumNumberInputPackets = 'mnip',
    kAudioCodecPropertyMinimumNumberOutputPackets = 'mnop',
    kAudioCodecPropertyAvailableNumberChannels = 'cmnc',
    kAudioCodecPropertyDoesSampleRateConversion = 'lmrc',
    kAudioCodecPropertyAvailableInputChannelLayoutTags = 'aicl',
    kAudioCodecPropertyAvailableOutputChannelLayoutTags = 'aocl',
    kAudioCodecPropertyInputFormatsForOutputFormat = 'if4o',
    kAudioCodecPropertyOutputFormatsForInputFormat = 'of4i',
    kAudioCodecPropertyFormatInfo = 'acfi'
};
#else

enum {
    kAudioCodecPropertySupportedInputFormats = 'ifm#',
    kAudioCodecPropertySupportedOutputFormats = 'ofm#',
    kAudioCodecPropertyAvailableInputSampleRates = 'aisr',
    kAudioCodecPropertyAvailableOutputSampleRates = 'aosr',
    kAudioCodecPropertyAvailableBitRateRange = 'abrt',
    kAudioCodecPropertyMinimumNumberInputPackets = 'mnip',
    kAudioCodecPropertyMinimumNumberOutputPackets = 'mnop',
    kAudioCodecPropertyAvailableNumberChannels = 'cmnc',
    kAudioCodecPropertyDoesSampleRateConversion = 'lmrc',
    kAudioCodecPropertyAvailableInputChannelLayoutTags = 'aicl',
    kAudioCodecPropertyAvailableOutputChannelLayoutTags = 'aocl',
    kAudioCodecPropertyInputFormatsForOutputFormat = 'if4o',
    kAudioCodecPropertyOutputFormatsForInputFormat = 'of4i',
    kAudioCodecPropertyFormatInfo = 'acfi'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioCodecPropertyID {
    kAudioCodecPropertyInputBufferSize = 'tbuf',
    kAudioCodecPropertyPacketFrameSize = 'pakf',
    kAudioCodecPropertyHasVariablePacketByteSizes = 0x76706b3f,
    kAudioCodecPropertyEmploysDependentPackets = 0x64706b3f,
    kAudioCodecPropertyMaximumPacketByteSize = 'pakb',
    kAudioCodecPropertyPacketSizeLimitForVBR = 'pakl',
    kAudioCodecPropertyCurrentInputFormat = 'ifmt',
    kAudioCodecPropertyCurrentOutputFormat = 'ofmt',
    kAudioCodecPropertyMagicCookie = 'kuki',
    kAudioCodecPropertyUsedInputBufferSize = 'ubuf',
    kAudioCodecPropertyIsInitialized = 'init',
    kAudioCodecPropertyCurrentTargetBitRate = 'brat',
    kAudioCodecPropertyCurrentInputSampleRate = 'cisr',
    kAudioCodecPropertyCurrentOutputSampleRate = 'cosr',
    kAudioCodecPropertyQualitySetting = 'srcq',
    kAudioCodecPropertyApplicableBitRateRange = 'brta',
    kAudioCodecPropertyRecommendedBitRateRange = 'brtr',
    kAudioCodecPropertyApplicableInputSampleRates = 'isra',
    kAudioCodecPropertyApplicableOutputSampleRates = 'osra',
    kAudioCodecPropertyPaddedZeros = 'pad0',
    kAudioCodecPropertyPrimeMethod = 'prmm',
    kAudioCodecPropertyPrimeInfo = 'prim',
    kAudioCodecPropertyCurrentInputChannelLayout = 'icl ',
    kAudioCodecPropertyCurrentOutputChannelLayout = 'ocl ',
    kAudioCodecPropertySettings = 'acs ',
    kAudioCodecPropertyFormatList = 'acfl',
    kAudioCodecPropertyBitRateControlMode = 'acbf',
    kAudioCodecPropertySoundQualityForVBR = 'vbrq',
    kAudioCodecPropertyBitRateForVBR = 'vbrb',
    kAudioCodecPropertyDelayMode = 'dmod',
    kAudioCodecPropertyAdjustLocalQuality = '^qal',
    kAudioCodecPropertyDynamicRangeControlMode = 'mdrc',
    kAudioCodecPropertyAdjustCompressionProfile = '^pro',
    kAudioCodecPropertyProgramTargetLevelConstant = 'ptlc',
    kAudioCodecPropertyAdjustTargetLevelConstant = '^tlc',
    kAudioCodecPropertyProgramTargetLevel = 'pptl',
    kAudioCodecPropertyAdjustTargetLevel = '^ptl',
    kAudioCodecPropertyDynamicRangeControlConfiguration = 'cdrc',
    kAudioCodecPropertyContentSource = 'csrc',
    kAudioCodecPropertyASPFrequency = 'aspf'
};
#else

enum {
    kAudioCodecPropertyInputBufferSize = 'tbuf',
    kAudioCodecPropertyPacketFrameSize = 'pakf',
    kAudioCodecPropertyHasVariablePacketByteSizes = 0x76706b3f,
    kAudioCodecPropertyEmploysDependentPackets = 0x64706b3f,
    kAudioCodecPropertyMaximumPacketByteSize = 'pakb',
    kAudioCodecPropertyPacketSizeLimitForVBR = 'pakl',
    kAudioCodecPropertyCurrentInputFormat = 'ifmt',
    kAudioCodecPropertyCurrentOutputFormat = 'ofmt',
    kAudioCodecPropertyMagicCookie = 'kuki',
    kAudioCodecPropertyUsedInputBufferSize = 'ubuf',
    kAudioCodecPropertyIsInitialized = 'init',
    kAudioCodecPropertyCurrentTargetBitRate = 'brat',
    kAudioCodecPropertyCurrentInputSampleRate = 'cisr',
    kAudioCodecPropertyCurrentOutputSampleRate = 'cosr',
    kAudioCodecPropertyQualitySetting = 'srcq',
    kAudioCodecPropertyApplicableBitRateRange = 'brta',
    kAudioCodecPropertyRecommendedBitRateRange = 'brtr',
    kAudioCodecPropertyApplicableInputSampleRates = 'isra',
    kAudioCodecPropertyApplicableOutputSampleRates = 'osra',
    kAudioCodecPropertyPaddedZeros = 'pad0',
    kAudioCodecPropertyPrimeMethod = 'prmm',
    kAudioCodecPropertyPrimeInfo = 'prim',
    kAudioCodecPropertyCurrentInputChannelLayout = 'icl ',
    kAudioCodecPropertyCurrentOutputChannelLayout = 'ocl ',
    kAudioCodecPropertySettings = 'acs ',
    kAudioCodecPropertyFormatList = 'acfl',
    kAudioCodecPropertyBitRateControlMode = 'acbf',
    kAudioCodecPropertySoundQualityForVBR = 'vbrq',
    kAudioCodecPropertyBitRateForVBR = 'vbrb',
    kAudioCodecPropertyDelayMode = 'dmod',
    kAudioCodecPropertyAdjustLocalQuality = '^qal',
    kAudioCodecPropertyDynamicRangeControlMode = 'mdrc',
    kAudioCodecPropertyAdjustCompressionProfile = '^pro',
    kAudioCodecPropertyProgramTargetLevelConstant = 'ptlc',
    kAudioCodecPropertyAdjustTargetLevelConstant = '^tlc',
    kAudioCodecPropertyProgramTargetLevel = 'pptl',
    kAudioCodecPropertyAdjustTargetLevel = '^ptl',
    kAudioCodecPropertyDynamicRangeControlConfiguration = 'cdrc',
    kAudioCodecPropertyContentSource = 'csrc',
    kAudioCodecPropertyASPFrequency = 'aspf'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    kAudioCodecQuality_Max = 127,
    kAudioCodecQuality_High = 96,
    kAudioCodecQuality_Medium = 64,
    kAudioCodecQuality_Low = 32,
    kAudioCodecQuality_Min = 0
};
#else

enum {
    kAudioCodecQuality_Max = 127,
    kAudioCodecQuality_High = 96,
    kAudioCodecQuality_Medium = 64,
    kAudioCodecQuality_Low = 32,
    kAudioCodecQuality_Min = 0
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    kAudioCodecPrimeMethod_Pre = 0,
    kAudioCodecPrimeMethod_Normal = 1,
    kAudioCodecPrimeMethod_None = 2
};
#else

enum {
    kAudioCodecPrimeMethod_Pre = 0,
    kAudioCodecPrimeMethod_Normal = 1,
    kAudioCodecPrimeMethod_None = 2
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    kAudioCodecBitRateControlMode_Constant = 0,
    kAudioCodecBitRateControlMode_LongTermAverage = 1,
    kAudioCodecBitRateControlMode_VariableConstrained = 2,
    kAudioCodecBitRateControlMode_Variable = 3
};
#else

enum {
    kAudioCodecBitRateControlMode_Constant = 0,
    kAudioCodecBitRateControlMode_LongTermAverage = 1,
    kAudioCodecBitRateControlMode_VariableConstrained = 2,
    kAudioCodecBitRateControlMode_Variable = 3
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    kAudioCodecDelayMode_Compatibility = 0,
    kAudioCodecDelayMode_Minimum = 1,
    kAudioCodecDelayMode_Optimal = 2
};
#else

enum {
    kAudioCodecDelayMode_Compatibility = 0,
    kAudioCodecDelayMode_Minimum = 1,
    kAudioCodecDelayMode_Optimal = 2
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    kProgramTargetLevel_None = 0,
    kProgramTargetLevel_Minus31dB = 1,
    kProgramTargetLevel_Minus23dB = 2,
    kProgramTargetLevel_Minus20dB = 3
};
#else

enum {
    kProgramTargetLevel_None = 0,
    kProgramTargetLevel_Minus31dB = 1,
    kProgramTargetLevel_Minus23dB = 2,
    kProgramTargetLevel_Minus20dB = 3
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    kDynamicRangeControlMode_None = 0,
    kDynamicRangeControlMode_Light = 1,
    kDynamicRangeControlMode_Heavy = 2
};
#else

enum {
    kDynamicRangeControlMode_None = 0,
    kDynamicRangeControlMode_Light = 1,
    kDynamicRangeControlMode_Heavy = 2
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    kDynamicRangeCompressionProfile_None = 0,
    kDynamicRangeCompressionProfile_LateNight = 1,
    kDynamicRangeCompressionProfile_NoisyEnvironment = 2,
    kDynamicRangeCompressionProfile_LimitedPlaybackRange = 3,
    kDynamicRangeCompressionProfile_GeneralCompression = 6
};
#else

enum {
    kDynamicRangeCompressionProfile_None = 0,
    kDynamicRangeCompressionProfile_LateNight = 1,
    kDynamicRangeCompressionProfile_NoisyEnvironment = 2,
    kDynamicRangeCompressionProfile_LimitedPlaybackRange = 3,
    kDynamicRangeCompressionProfile_GeneralCompression = 6
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    kAudioCodecDynamicRangeControlConfiguration_None = 0,
    kAudioCodecDynamicRangeControlConfiguration_Music = 1,
    kAudioCodecDynamicRangeControlConfiguration_Speech = 2,
    kAudioCodecDynamicRangeControlConfiguration_Movie = 3,
    kAudioCodecDynamicRangeControlConfiguration_Capture = 4
};
#else

enum {
    kAudioCodecDynamicRangeControlConfiguration_None = 0,
    kAudioCodecDynamicRangeControlConfiguration_Music = 1,
    kAudioCodecDynamicRangeControlConfiguration_Speech = 2,
    kAudioCodecDynamicRangeControlConfiguration_Movie = 3,
    kAudioCodecDynamicRangeControlConfiguration_Capture = 4
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : SInt32 {
    kAudioCodecContentSource_Unspecified = -1,
    kAudioCodecContentSource_Reserved = 0,
    kAudioCodecContentSource_AppleCapture_Traditional = 1,
    kAudioCodecContentSource_AppleCapture_Spatial = 2,
    kAudioCodecContentSource_AppleCapture_Spatial_Enhanced = 3,
    kAudioCodecContentSource_AppleMusic_Traditional = 4,
    kAudioCodecContentSource_AppleMusic_Spatial = 5,
    kAudioCodecContentSource_AppleAV_Traditional_Offline = 6,
    kAudioCodecContentSource_AppleAV_Spatial_Offline = 7,
    kAudioCodecContentSource_AppleAV_Traditional_Live = 8,
    kAudioCodecContentSource_AppleAV_Spatial_Live = 9,
    kAudioCodecContentSource_ApplePassthrough = 10,
    kAudioCodecContentSource_Capture_Traditional = 33,
    kAudioCodecContentSource_Capture_Spatial = 34,
    kAudioCodecContentSource_Capture_Spatial_Enhanced = 35,
    kAudioCodecContentSource_Music_Traditional = 36,
    kAudioCodecContentSource_Music_Spatial = 37,
    kAudioCodecContentSource_AV_Traditional_Offline = 38,
    kAudioCodecContentSource_AV_Spatial_Offline = 39,
    kAudioCodecContentSource_AV_Traditional_Live = 40,
    kAudioCodecContentSource_AV_Spatial_Live = 41,
    kAudioCodecContentSource_Passthrough = 42,
    kAudioCodecContentSource_Podcast_Audiobook_Traditional API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3), visionos(27.3)) = 43,
    kAudioCodecContentSource_Podcast_Audiobook_Spatial API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3), visionos(27.3)) = 44,
    kAudioCodecContentSource_Alarm_Traditional API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3), visionos(27.3)) = 45,
    kAudioCodecContentSource_Alarm_Spatial API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3), visionos(27.3)) = 46,
    kAudioCodecContentSource_Ringtone_Traditional API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3), visionos(27.3)) = 47,
    kAudioCodecContentSource_Ringtone_Spatial API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3), visionos(27.3)) = 48,
    kAudioCodecContentSource_SpokenResponse_Traditional API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3), visionos(27.3)) = 49,
    kAudioCodecContentSource_SpokenResponse_Spatial API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3), visionos(27.3)) = 50,
    kAudioCodecContentSource_FeedbackSound_Traditional API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3), visionos(27.3)) = 51,
    kAudioCodecContentSource_FeedbackSound_Spatial API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3), visionos(27.3)) = 52,
    kAudioCodecContentSource_OtherSystemSound_Traditional API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3), visionos(27.3)) = 53,
    kAudioCodecContentSource_OtherSystemSound_Spatial API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3), visionos(27.3)) = 54
};
#else

enum {
    kAudioCodecContentSource_Unspecified = -1,
    kAudioCodecContentSource_Reserved = 0,
    kAudioCodecContentSource_AppleCapture_Traditional = 1,
    kAudioCodecContentSource_AppleCapture_Spatial = 2,
    kAudioCodecContentSource_AppleCapture_Spatial_Enhanced = 3,
    kAudioCodecContentSource_AppleMusic_Traditional = 4,
    kAudioCodecContentSource_AppleMusic_Spatial = 5,
    kAudioCodecContentSource_AppleAV_Traditional_Offline = 6,
    kAudioCodecContentSource_AppleAV_Spatial_Offline = 7,
    kAudioCodecContentSource_AppleAV_Traditional_Live = 8,
    kAudioCodecContentSource_AppleAV_Spatial_Live = 9,
    kAudioCodecContentSource_ApplePassthrough = 10,
    kAudioCodecContentSource_Capture_Traditional = 33,
    kAudioCodecContentSource_Capture_Spatial = 34,
    kAudioCodecContentSource_Capture_Spatial_Enhanced = 35,
    kAudioCodecContentSource_Music_Traditional = 36,
    kAudioCodecContentSource_Music_Spatial = 37,
    kAudioCodecContentSource_AV_Traditional_Offline = 38,
    kAudioCodecContentSource_AV_Spatial_Offline = 39,
    kAudioCodecContentSource_AV_Traditional_Live = 40,
    kAudioCodecContentSource_AV_Spatial_Live = 41,
    kAudioCodecContentSource_Passthrough = 42,
    kAudioCodecContentSource_Podcast_Audiobook_Traditional API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3), visionos(27.3)) = 43,
    kAudioCodecContentSource_Podcast_Audiobook_Spatial API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3), visionos(27.3)) = 44,
    kAudioCodecContentSource_Alarm_Traditional API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3), visionos(27.3)) = 45,
    kAudioCodecContentSource_Alarm_Spatial API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3), visionos(27.3)) = 46,
    kAudioCodecContentSource_Ringtone_Traditional API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3), visionos(27.3)) = 47,
    kAudioCodecContentSource_Ringtone_Spatial API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3), visionos(27.3)) = 48,
    kAudioCodecContentSource_SpokenResponse_Traditional API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3), visionos(27.3)) = 49,
    kAudioCodecContentSource_SpokenResponse_Spatial API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3), visionos(27.3)) = 50,
    kAudioCodecContentSource_FeedbackSound_Traditional API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3), visionos(27.3)) = 51,
    kAudioCodecContentSource_FeedbackSound_Spatial API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3), visionos(27.3)) = 52,
    kAudioCodecContentSource_OtherSystemSound_Traditional API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3), visionos(27.3)) = 53,
    kAudioCodecContentSource_OtherSystemSound_Spatial API_AVAILABLE(macos(27.3), ios(27.3), watchos(27.3), tvos(27.3), visionos(27.3)) = 54
};
#endif

struct AudioCodecPrimeInfo {
    UInt32 leadingFrames;
    UInt32 trailingFrames;
};
typedef struct AudioCodecPrimeInfo AudioCodecPrimeInfo;

#define kAudioSettings_TopLevelKey "name"
#define kAudioSettings_Version "version"
#define kAudioSettings_Parameters "parameters"
#define kAudioSettings_SettingKey "key"
#define kAudioSettings_SettingName "name"
#define kAudioSettings_ValueType "value type"
#define kAudioSettings_AvailableValues "available values"
#define kAudioSettings_LimitedValues "limited values"
#define kAudioSettings_CurrentValue "current value"
#define kAudioSettings_Summary "summary"
#define kAudioSettings_Hint "hint"
#define kAudioSettings_Unit "unit"
#ifdef __OBJC__

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AudioSettingsFlags : UInt32;
typedef enum AudioSettingsFlags AudioSettingsFlags;

enum AudioSettingsFlags : UInt32 {
    kAudioSettingsFlags_ExpertParameter = (1L << 0),
    kAudioSettingsFlags_InvisibleParameter = (1L << 1),
    kAudioSettingsFlags_MetaParameter = (1L << 2),
    kAudioSettingsFlags_UserInterfaceParameter = (1L << 3)
};
#else
typedef UInt32 AudioSettingsFlags;

enum {
    kAudioSettingsFlags_ExpertParameter = (1L << 0),
    kAudioSettingsFlags_InvisibleParameter = (1L << 1),
    kAudioSettingsFlags_MetaParameter = (1L << 2),
    kAudioSettingsFlags_UserInterfaceParameter = (1L << 3)
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    kAudioCodecProduceOutputPacketFailure = 1,
    kAudioCodecProduceOutputPacketSuccess = 2,
    kAudioCodecProduceOutputPacketSuccessHasMore = 3,
    kAudioCodecProduceOutputPacketNeedsMoreInputData = 4,
    kAudioCodecProduceOutputPacketAtEOF = 5,
    kAudioCodecProduceOutputPacketSuccessConcealed = 6
};
#else

enum {
    kAudioCodecProduceOutputPacketFailure = 1,
    kAudioCodecProduceOutputPacketSuccess = 2,
    kAudioCodecProduceOutputPacketSuccessHasMore = 3,
    kAudioCodecProduceOutputPacketNeedsMoreInputData = 4,
    kAudioCodecProduceOutputPacketAtEOF = 5,
    kAudioCodecProduceOutputPacketSuccessConcealed = 6
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    kAudioCodecGetPropertyInfoSelect = 1,
    kAudioCodecGetPropertySelect = 2,
    kAudioCodecSetPropertySelect = 3,
    kAudioCodecInitializeSelect = 4,
    kAudioCodecUninitializeSelect = 5,
    kAudioCodecAppendInputDataSelect = 6,
    kAudioCodecProduceOutputDataSelect = 7,
    kAudioCodecResetSelect = 8,
    kAudioCodecAppendInputBufferListSelect = 9,
    kAudioCodecProduceOutputBufferListSelect = 10
};
#else

enum {
    kAudioCodecGetPropertyInfoSelect = 1,
    kAudioCodecGetPropertySelect = 2,
    kAudioCodecSetPropertySelect = 3,
    kAudioCodecInitializeSelect = 4,
    kAudioCodecUninitializeSelect = 5,
    kAudioCodecAppendInputDataSelect = 6,
    kAudioCodecProduceOutputDataSelect = 7,
    kAudioCodecResetSelect = 8,
    kAudioCodecAppendInputBufferListSelect = 9,
    kAudioCodecProduceOutputBufferListSelect = 10
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSStatus {
    kAudioCodecNoError = 0,
    kAudioCodecUnspecifiedError = 'what',
    kAudioCodecUnknownPropertyError = 0x77686f3f,
    kAudioCodecBadPropertySizeError = '!siz',
    kAudioCodecIllegalOperationError = 'nope',
    kAudioCodecUnsupportedFormatError = '!dat',
    kAudioCodecStateError = '!stt',
    kAudioCodecNotEnoughBufferSpaceError = '!buf',
    kAudioCodecBadDataError = 'bada'
};
#else

enum {
    kAudioCodecNoError = 0,
    kAudioCodecUnspecifiedError = 'what',
    kAudioCodecUnknownPropertyError = 0x77686f3f,
    kAudioCodecBadPropertySizeError = '!siz',
    kAudioCodecIllegalOperationError = 'nope',
    kAudioCodecUnsupportedFormatError = '!dat',
    kAudioCodecStateError = '!stt',
    kAudioCodecNotEnoughBufferSpaceError = '!buf',
    kAudioCodecBadDataError = 'bada'
};
#endif
extern OSStatus AudioCodecGetPropertyInfo(AudioCodec _Nonnull inCodec, AudioCodecPropertyID inPropertyID, UInt32 * _Nullable outSize, Boolean * _Nullable outWritable) API_AVAILABLE(macos(10.2), ios(2.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioCodecGetProperty(AudioCodec _Nonnull inCodec, AudioCodecPropertyID inPropertyID, UInt32 * _Nonnull ioPropertyDataSize, void * _Nonnull outPropertyData) API_AVAILABLE(macos(10.2), ios(2.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioCodecSetProperty(AudioCodec _Nonnull inCodec, AudioCodecPropertyID inPropertyID, UInt32 inPropertyDataSize, const void * _Nonnull inPropertyData) API_AVAILABLE(macos(10.2), ios(2.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioCodecInitialize(AudioCodec _Nonnull inCodec, const AudioStreamBasicDescription * _Nullable inInputFormat, const AudioStreamBasicDescription * _Nullable inOutputFormat, const void * _Nullable inMagicCookie, UInt32 inMagicCookieByteSize) API_AVAILABLE(macos(10.2), ios(2.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioCodecUninitialize(AudioCodec _Nonnull inCodec) API_AVAILABLE(macos(10.2), ios(2.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioCodecAppendInputData(AudioCodec _Nonnull inCodec, const void * _Nonnull inInputData, UInt32 * _Nonnull ioInputDataByteSize, UInt32 * _Nonnull ioNumberPackets, const AudioStreamPacketDescription * _Nullable inPacketDescription) API_AVAILABLE(macos(10.2), ios(2.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioCodecProduceOutputPackets(AudioCodec _Nonnull inCodec, void * _Nonnull outOutputData, UInt32 * _Nonnull ioOutputDataByteSize, UInt32 * _Nonnull ioNumberPackets, AudioStreamPacketDescription * _Nullable outPacketDescription, UInt32 * _Nonnull outStatus) API_AVAILABLE(macos(10.2), ios(2.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioCodecAppendInputBufferList(AudioCodec _Nonnull inCodec, const AudioBufferList * _Nonnull inBufferList, UInt32 * _Nonnull ioNumberPackets, const AudioStreamPacketDescription * _Nullable inPacketDescription, UInt32 * _Nonnull outBytesConsumed) API_AVAILABLE(macos(10.7), ios(4.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioCodecProduceOutputBufferList(AudioCodec _Nonnull inCodec, AudioBufferList * _Nonnull ioBufferList, UInt32 * _Nonnull ioNumberPackets, AudioStreamPacketDescription * _Nullable outPacketDescription, UInt32 * _Nonnull outStatus) API_AVAILABLE(macos(10.7), ios(4.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioCodecReset(AudioCodec _Nonnull inCodec) API_AVAILABLE(macos(10.2), ios(2.0), watchos(2.0), tvos(9.0));
typedef OSStatus (*AudioCodecGetPropertyInfoProc)(void * _Nonnull, AudioCodecPropertyID, UInt32 * _Nullable, Boolean * _Nullable);
typedef OSStatus (*AudioCodecGetPropertyProc)(void * _Nonnull, AudioCodecPropertyID, UInt32 * _Nonnull, void * _Nonnull);
typedef OSStatus (*AudioCodecSetPropertyProc)(void * _Nonnull, AudioCodecPropertyID, UInt32, const void * _Nonnull);
typedef OSStatus (*AudioCodecInitializeProc)(void * _Nonnull, const AudioStreamBasicDescription * _Nullable, const AudioStreamBasicDescription * _Nullable, const void * _Nullable, UInt32);
typedef OSStatus (*AudioCodecUninitializeProc)(void * _Nonnull);
typedef OSStatus (*AudioCodecAppendInputDataProc)(void * _Nonnull, const void * _Nonnull, UInt32 * _Nonnull, UInt32 * _Nonnull, const AudioStreamPacketDescription * _Nullable);
typedef OSStatus (*AudioCodecProduceOutputPacketsProc)(void * _Nonnull, void * _Nonnull, UInt32 * _Nonnull, UInt32 * _Nonnull, AudioStreamPacketDescription * _Nullable, UInt32 * _Nonnull);
typedef OSStatus (*AudioCodecResetProc)(void * _Nonnull);
typedef OSStatus (*AudioCodecAppendInputBufferListProc)(void * _Nonnull, const AudioBufferList * _Nonnull, UInt32 * _Nonnull, const AudioStreamPacketDescription * _Nullable, UInt32 * _Nonnull);
typedef OSStatus (*AudioCodecProduceOutputBufferListProc)(void * _Nonnull, AudioBufferList * _Nonnull, UInt32 * _Nonnull, AudioStreamPacketDescription * _Nullable, UInt32 * _Nonnull);
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioCodecPropertyID {
    kAudioCodecPropertyMinimumDelayMode = 'mdel'
};
#else

enum {
    kAudioCodecPropertyMinimumDelayMode = 'mdel'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioCodecPropertyID {
    kAudioCodecPropertyNameCFString = 'lnam',
    kAudioCodecPropertyManufacturerCFString = 'lmak',
    kAudioCodecPropertyFormatCFString = 'lfor'
};
#else

enum {
    kAudioCodecPropertyNameCFString = 'lnam',
    kAudioCodecPropertyManufacturerCFString = 'lmak',
    kAudioCodecPropertyFormatCFString = 'lfor'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioCodecPropertyID {
    kAudioCodecPropertyRequiresPacketDescription = 'pakd',
    kAudioCodecPropertyAvailableBitRates = 'brt#',
    kAudioCodecExtendFrequencies = 'acef',
    kAudioCodecUseRecommendedSampleRate = 'ursr',
    kAudioCodecOutputPrecedence = 'oppr',
    kAudioCodecBitRateFormat = kAudioCodecPropertyBitRateControlMode,
    kAudioCodecDoesSampleRateConversion = kAudioCodecPropertyDoesSampleRateConversion,
    kAudioCodecInputFormatsForOutputFormat = kAudioCodecPropertyInputFormatsForOutputFormat,
    kAudioCodecOutputFormatsForInputFormat = kAudioCodecPropertyOutputFormatsForInputFormat,
    kAudioCodecPropertyInputChannelLayout = kAudioCodecPropertyCurrentInputChannelLayout,
    kAudioCodecPropertyOutputChannelLayout = kAudioCodecPropertyCurrentOutputChannelLayout,
    kAudioCodecPropertyAvailableInputChannelLayouts = kAudioCodecPropertyAvailableInputChannelLayoutTags,
    kAudioCodecPropertyAvailableOutputChannelLayouts = kAudioCodecPropertyAvailableOutputChannelLayoutTags,
    kAudioCodecPropertyZeroFramesPadded = kAudioCodecPropertyPaddedZeros
};
#else

enum {
    kAudioCodecPropertyRequiresPacketDescription = 'pakd',
    kAudioCodecPropertyAvailableBitRates = 'brt#',
    kAudioCodecExtendFrequencies = 'acef',
    kAudioCodecUseRecommendedSampleRate = 'ursr',
    kAudioCodecOutputPrecedence = 'oppr',
    kAudioCodecBitRateFormat = kAudioCodecPropertyBitRateControlMode,
    kAudioCodecDoesSampleRateConversion = kAudioCodecPropertyDoesSampleRateConversion,
    kAudioCodecInputFormatsForOutputFormat = kAudioCodecPropertyInputFormatsForOutputFormat,
    kAudioCodecOutputFormatsForInputFormat = kAudioCodecPropertyOutputFormatsForInputFormat,
    kAudioCodecPropertyInputChannelLayout = kAudioCodecPropertyCurrentInputChannelLayout,
    kAudioCodecPropertyOutputChannelLayout = kAudioCodecPropertyCurrentOutputChannelLayout,
    kAudioCodecPropertyAvailableInputChannelLayouts = kAudioCodecPropertyAvailableInputChannelLayoutTags,
    kAudioCodecPropertyAvailableOutputChannelLayouts = kAudioCodecPropertyAvailableOutputChannelLayoutTags,
    kAudioCodecPropertyZeroFramesPadded = kAudioCodecPropertyPaddedZeros
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    kAudioCodecBitRateFormat_CBR = kAudioCodecBitRateControlMode_Constant,
    kAudioCodecBitRateFormat_ABR = kAudioCodecBitRateControlMode_LongTermAverage,
    kAudioCodecBitRateFormat_VBR = kAudioCodecBitRateControlMode_VariableConstrained
};
#else

enum {
    kAudioCodecBitRateFormat_CBR = kAudioCodecBitRateControlMode_Constant,
    kAudioCodecBitRateFormat_ABR = kAudioCodecBitRateControlMode_LongTermAverage,
    kAudioCodecBitRateFormat_VBR = kAudioCodecBitRateControlMode_VariableConstrained
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    kAudioCodecOutputPrecedenceNone = 0,
    kAudioCodecOutputPrecedenceBitRate = 1,
    kAudioCodecOutputPrecedenceSampleRate = 2
};
#else

enum {
    kAudioCodecOutputPrecedenceNone = 0,
    kAudioCodecOutputPrecedenceBitRate = 1,
    kAudioCodecOutputPrecedenceSampleRate = 2
};
#endif
typedef struct AudioCodecMagicCookieInfo MagicCookieInfo __attribute__((deprecated("No longer supported.")));
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    kHintBasic = 0,
    kHintAdvanced = 1,
    kHintHidden = 2
};
#else

enum {
    kHintBasic = 0,
    kHintAdvanced = 1,
    kHintHidden = 2
};
#endif

#ifdef __cplusplus
}
#endif

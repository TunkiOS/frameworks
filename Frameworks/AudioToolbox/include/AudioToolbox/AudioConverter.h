#pragma once
#include <os/availability.h>
#include <Availability.h>
#include <CoreAudioTypes/CoreAudioTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

struct OpaqueAudioConverter;
typedef struct OpaqueAudioConverter *AudioConverterRef;
typedef UInt32 AudioConverterPropertyID;
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioConverterPropertyID {
    kAudioConverterPropertyMinimumInputBufferSize = 'mibs',
    kAudioConverterPropertyMinimumOutputBufferSize = 'mobs',
    kAudioConverterPropertyMaximumInputPacketSize = 'xips',
    kAudioConverterPropertyMaximumOutputPacketSize = 'xops',
    kAudioConverterPropertyCalculateInputBufferSize = 'cibs',
    kAudioConverterPropertyCalculateOutputBufferSize = 'cobs',
    kAudioConverterPropertyInputCodecParameters = 'icdp',
    kAudioConverterPropertyOutputCodecParameters = 'ocdp',
    kAudioConverterSampleRateConverterComplexity = 'srca',
    kAudioConverterSampleRateConverterQuality = 'srcq',
    kAudioConverterSampleRateConverterInitialPhase = 'srcp',
    kAudioConverterCodecQuality = 'cdqu',
    kAudioConverterPrimeMethod = 'prmm',
    kAudioConverterPrimeInfo = 'prim',
    kAudioConverterChannelMap = 'chmp',
    kAudioConverterDecompressionMagicCookie = 'dmgc',
    kAudioConverterCompressionMagicCookie = 'cmgc',
    kAudioConverterEncodeBitRate = 'brat',
    kAudioConverterEncodeAdjustableSampleRate = 'ajsr',
    kAudioConverterInputChannelLayout = 'icl ',
    kAudioConverterOutputChannelLayout = 'ocl ',
    kAudioConverterApplicableEncodeBitRates = 'aebr',
    kAudioConverterAvailableEncodeBitRates = 'vebr',
    kAudioConverterApplicableEncodeSampleRates = 'aesr',
    kAudioConverterAvailableEncodeSampleRates = 'vesr',
    kAudioConverterAvailableEncodeChannelLayoutTags = 'aecl',
    kAudioConverterCurrentOutputStreamDescription = 'acod',
    kAudioConverterCurrentInputStreamDescription = 'acid',
    kAudioConverterPropertySettings = 'acps',
    kAudioConverterPropertyBitDepthHint = 'acbd',
    kAudioConverterPropertyFormatList = 'flst',
    kAudioConverterPropertyPerformDownmix = 'dmix',
    kAudioConverterPropertyChannelMixMap = 'mmap'
};
#else

enum {
    kAudioConverterPropertyMinimumInputBufferSize = 'mibs',
    kAudioConverterPropertyMinimumOutputBufferSize = 'mobs',
    kAudioConverterPropertyMaximumInputPacketSize = 'xips',
    kAudioConverterPropertyMaximumOutputPacketSize = 'xops',
    kAudioConverterPropertyCalculateInputBufferSize = 'cibs',
    kAudioConverterPropertyCalculateOutputBufferSize = 'cobs',
    kAudioConverterPropertyInputCodecParameters = 'icdp',
    kAudioConverterPropertyOutputCodecParameters = 'ocdp',
    kAudioConverterSampleRateConverterComplexity = 'srca',
    kAudioConverterSampleRateConverterQuality = 'srcq',
    kAudioConverterSampleRateConverterInitialPhase = 'srcp',
    kAudioConverterCodecQuality = 'cdqu',
    kAudioConverterPrimeMethod = 'prmm',
    kAudioConverterPrimeInfo = 'prim',
    kAudioConverterChannelMap = 'chmp',
    kAudioConverterDecompressionMagicCookie = 'dmgc',
    kAudioConverterCompressionMagicCookie = 'cmgc',
    kAudioConverterEncodeBitRate = 'brat',
    kAudioConverterEncodeAdjustableSampleRate = 'ajsr',
    kAudioConverterInputChannelLayout = 'icl ',
    kAudioConverterOutputChannelLayout = 'ocl ',
    kAudioConverterApplicableEncodeBitRates = 'aebr',
    kAudioConverterAvailableEncodeBitRates = 'vebr',
    kAudioConverterApplicableEncodeSampleRates = 'aesr',
    kAudioConverterAvailableEncodeSampleRates = 'vesr',
    kAudioConverterAvailableEncodeChannelLayoutTags = 'aecl',
    kAudioConverterCurrentOutputStreamDescription = 'acod',
    kAudioConverterCurrentInputStreamDescription = 'acid',
    kAudioConverterPropertySettings = 'acps',
    kAudioConverterPropertyBitDepthHint = 'acbd',
    kAudioConverterPropertyFormatList = 'flst',
    kAudioConverterPropertyPerformDownmix = 'dmix',
    kAudioConverterPropertyChannelMixMap = 'mmap'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioConverterPropertyID {
    kAudioConverterPropertyDithering = 'dith',
    kAudioConverterPropertyDitherBitDepth = 'dbit'
};
#else

enum {
    kAudioConverterPropertyDithering = 'dith',
    kAudioConverterPropertyDitherBitDepth = 'dbit'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    kDitherAlgorithm_TPDF = 1,
    kDitherAlgorithm_NoiseShaping = 2
};
#else

enum {
    kDitherAlgorithm_TPDF = 1,
    kDitherAlgorithm_NoiseShaping = 2
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    kAudioConverterQuality_Max = 127,
    kAudioConverterQuality_High = 96,
    kAudioConverterQuality_Medium = 64,
    kAudioConverterQuality_Low = 32,
    kAudioConverterQuality_Min = 0
};
#else

enum {
    kAudioConverterQuality_Max = 127,
    kAudioConverterQuality_High = 96,
    kAudioConverterQuality_Medium = 64,
    kAudioConverterQuality_Low = 32,
    kAudioConverterQuality_Min = 0
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    kAudioConverterSampleRateConverterComplexity_Linear = 'line',
    kAudioConverterSampleRateConverterComplexity_Normal = 'norm',
    kAudioConverterSampleRateConverterComplexity_Mastering = 'bats',
    kAudioConverterSampleRateConverterComplexity_MinimumPhase = 'minp'
};
#else

enum {
    kAudioConverterSampleRateConverterComplexity_Linear = 'line',
    kAudioConverterSampleRateConverterComplexity_Normal = 'norm',
    kAudioConverterSampleRateConverterComplexity_Mastering = 'bats',
    kAudioConverterSampleRateConverterComplexity_MinimumPhase = 'minp'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    kConverterPrimeMethod_Pre = 0,
    kConverterPrimeMethod_Normal = 1,
    kConverterPrimeMethod_None = 2
};
#else

enum {
    kConverterPrimeMethod_Pre = 0,
    kConverterPrimeMethod_Normal = 1,
    kConverterPrimeMethod_None = 2
};
#endif

struct AudioConverterPrimeInfo {
    UInt32 leadingFrames;
    UInt32 trailingFrames;
};
typedef struct AudioConverterPrimeInfo AudioConverterPrimeInfo;
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AudioConverterOptions : UInt32;
typedef enum AudioConverterOptions AudioConverterOptions;

enum AudioConverterOptions : UInt32 {
    kAudioConverterOption_Unbuffered = (1 << 16)
};
#else
typedef UInt32 AudioConverterOptions;

enum {
    kAudioConverterOption_Unbuffered = (1 << 16)
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSStatus {
    kAudioConverterErr_FormatNotSupported = 0x666d743f,
    kAudioConverterErr_OperationNotSupported = 1869627199,
    kAudioConverterErr_PropertyNotSupported = 'prop',
    kAudioConverterErr_InvalidInputSize = 'insz',
    kAudioConverterErr_InvalidOutputSize = 'otsz',
    kAudioConverterErr_UnspecifiedError = 'what',
    kAudioConverterErr_BadPropertySizeError = '!siz',
    kAudioConverterErr_RequiresPacketDescriptionsError = '!pkd',
    kAudioConverterErr_InputSampleRateOutOfRange = '!isr',
    kAudioConverterErr_OutputSampleRateOutOfRange = '!osr'
};
#else

enum {
    kAudioConverterErr_FormatNotSupported = 0x666d743f,
    kAudioConverterErr_OperationNotSupported = 1869627199,
    kAudioConverterErr_PropertyNotSupported = 'prop',
    kAudioConverterErr_InvalidInputSize = 'insz',
    kAudioConverterErr_InvalidOutputSize = 'otsz',
    kAudioConverterErr_UnspecifiedError = 'what',
    kAudioConverterErr_BadPropertySizeError = '!siz',
    kAudioConverterErr_RequiresPacketDescriptionsError = '!pkd',
    kAudioConverterErr_InputSampleRateOutOfRange = '!isr',
    kAudioConverterErr_OutputSampleRateOutOfRange = '!osr'
};
#endif
extern void AudioConverterPrepare(UInt32 inFlags, void * _Nullable ioReserved, void (^ _Nullable inCompletionBlock)(OSStatus)) API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0));
extern OSStatus AudioConverterNew(const AudioStreamBasicDescription * _Nonnull inSourceFormat, const AudioStreamBasicDescription * _Nonnull inDestinationFormat, AudioConverterRef _Nullable * _Nonnull outAudioConverter) API_AVAILABLE(macos(10.1), ios(2.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioConverterNewSpecific(const AudioStreamBasicDescription * _Nonnull inSourceFormat, const AudioStreamBasicDescription * _Nonnull inDestinationFormat, UInt32 inNumberClassDescriptions, const AudioClassDescription * _Nonnull inClassDescriptions, AudioConverterRef _Nullable * _Nonnull outAudioConverter) API_AVAILABLE(macos(10.4), ios(2.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioConverterNewWithOptions(const AudioStreamBasicDescription * _Nonnull inSourceFormat, const AudioStreamBasicDescription * _Nonnull inDestinationFormat, AudioConverterOptions inOptions, AudioConverterRef _Nullable * _Nonnull outAudioConverter) API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0));
extern OSStatus AudioConverterDispose(AudioConverterRef _Nonnull inAudioConverter) API_AVAILABLE(macos(10.1), ios(2.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioConverterReset(AudioConverterRef _Nonnull inAudioConverter) API_AVAILABLE(macos(10.1), ios(2.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioConverterGetPropertyInfo(AudioConverterRef _Nonnull inAudioConverter, AudioConverterPropertyID inPropertyID, UInt32 * _Nullable outSize, Boolean * _Nullable outWritable) API_AVAILABLE(macos(10.1), ios(2.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioConverterGetProperty(AudioConverterRef _Nonnull inAudioConverter, AudioConverterPropertyID inPropertyID, UInt32 * _Nonnull ioPropertyDataSize, void * _Nonnull outPropertyData) API_AVAILABLE(macos(10.1), ios(2.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioConverterSetProperty(AudioConverterRef _Nonnull inAudioConverter, AudioConverterPropertyID inPropertyID, UInt32 inPropertyDataSize, const void * _Nonnull inPropertyData) API_AVAILABLE(macos(10.1), ios(2.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioConverterConvertBuffer(AudioConverterRef _Nonnull inAudioConverter, UInt32 inInputDataSize, const void * _Nonnull inInputData, UInt32 * _Nonnull ioOutputDataSize, void * _Nonnull outOutputData) API_AVAILABLE(macos(10.1), ios(2.0), watchos(2.0), tvos(9.0));
typedef OSStatus (*AudioConverterComplexInputDataProc)(AudioConverterRef _Nonnull, UInt32 * _Nonnull, AudioBufferList * _Nonnull, AudioStreamPacketDescription * _Nullable * _Nullable, void * _Nullable);
typedef OSStatus (*AudioConverterComplexInputDataProcRealtimeSafe)(AudioConverterRef _Nonnull, UInt32 * _Nonnull, AudioBufferList * _Nonnull, AudioStreamPacketDescription * _Nullable * _Nullable, void * _Nullable) __attribute__((nonblocking));
extern OSStatus AudioConverterFillComplexBuffer(AudioConverterRef _Nonnull inAudioConverter, AudioConverterComplexInputDataProc _Nonnull inInputDataProc, void * _Nullable inInputDataProcUserData, UInt32 * _Nonnull ioOutputDataPacketSize, AudioBufferList * _Nonnull outOutputData, AudioStreamPacketDescription * _Nullable outPacketDescription) API_AVAILABLE(macos(10.2), ios(2.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioConverterFillComplexBufferRealtimeSafe(AudioConverterRef _Nonnull inAudioConverter, AudioConverterComplexInputDataProcRealtimeSafe _Nonnull inInputDataProc, void * _Nullable inInputDataProcUserData, UInt32 * _Nonnull ioOutputDataPacketSize, AudioBufferList * _Nonnull outOutputData, AudioStreamPacketDescription * _Nullable outPacketDescription) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0));
OSStatus AudioConverterFillComplexBufferWithPacketDependencies(AudioConverterRef _Nonnull inAudioConverter, AudioConverterComplexInputDataProc _Nonnull inInputDataProc, void * _Nullable inInputDataProcUserData, UInt32 * _Nonnull ioOutputDataPacketSize, AudioBufferList * _Nonnull outOutputData, AudioStreamPacketDescription * _Nullable outPacketDescriptions, AudioStreamPacketDependencyDescription * _Nonnull outPacketDependencies) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0));
extern OSStatus AudioConverterConvertComplexBuffer(AudioConverterRef _Nonnull inAudioConverter, UInt32 inNumberPCMFrames, const AudioBufferList * _Nonnull inInputData, AudioBufferList * _Nonnull outOutputData) API_AVAILABLE(macos(10.7), ios(5.0), watchos(2.0), tvos(9.0));
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioConverterPropertyID {
    kAudioConverterPropertyMaximumInputBufferSize = 'xibs',
    kAudioConverterSampleRateConverterAlgorithm = 'srci'
};
#else

enum {
    kAudioConverterPropertyMaximumInputBufferSize = 'xibs',
    kAudioConverterSampleRateConverterAlgorithm = 'srci'
};
#endif
typedef OSStatus (*AudioConverterInputDataProc)(AudioConverterRef _Nonnull, UInt32 * _Nonnull, void * _Nonnull * _Nonnull, void * _Nullable);
extern OSStatus AudioConverterFillBuffer(AudioConverterRef _Nonnull inAudioConverter, AudioConverterInputDataProc _Nonnull inInputDataProc, void * _Nullable inInputDataProcUserData, UInt32 * _Nonnull ioOutputDataSize, void * _Nonnull outOutputData) API_DEPRECATED("No longer supported.", macos(10.1, 10.5)) API_UNAVAILABLE(ios, watchos, tvos);

#ifdef __cplusplus
}
#endif

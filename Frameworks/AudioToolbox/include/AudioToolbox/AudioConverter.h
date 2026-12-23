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
    /// The fewest bytes that can go in at once.
    kAudioConverterPropertyMinimumInputBufferSize = 'mibs',
    /// The fewest bytes to have room for when something is taken out.
    kAudioConverterPropertyMinimumOutputBufferSize = 'mobs',
    /// The bytes in the largest packet that goes in.
    kAudioConverterPropertyMaximumInputPacketSize = 'xips',
    /// The bytes in the largest packet that comes out.
    kAudioConverterPropertyMaximumOutputPacketSize = 'xops',
    /// Turns a number of bytes that should come out into the number that has to go in.
    kAudioConverterPropertyCalculateInputBufferSize = 'cibs',
    /// Turns a number of bytes that go in into the number that comes out.
    kAudioConverterPropertyCalculateOutputBufferSize = 'cobs',
    kAudioConverterPropertyInputCodecParameters = 'icdp',
    kAudioConverterPropertyOutputCodecParameters = 'ocdp',
    /// Which method changes the sample rate. It is kept, and there is one method.
    kAudioConverterSampleRateConverterComplexity = 'srca',
    /// How well the sample rate is changed. It is kept, and there is one quality.
    kAudioConverterSampleRateConverterQuality = 'srcq',
    kAudioConverterSampleRateConverterInitialPhase = 'srcp',
    /// How much care the encoder takes.
    kAudioConverterCodecQuality = 'cdqu',
    /// What is done about the frames that a change of rate needs before the first and after the last.
    kAudioConverterPrimeMethod = 'prmm',
    /// How many extra frames come before and after the sound.
    kAudioConverterPrimeInfo = 'prim',
    /// Which channel that goes in each one that comes out is taken from; below zero for none.
    kAudioConverterChannelMap = 'chmp',
    /// What a decoder needs to know beyond the format.
    kAudioConverterDecompressionMagicCookie = 'dmgc',
    /// What a decoder will need to know of the sound that is encoded here.
    kAudioConverterCompressionMagicCookie = 'cmgc',
    /// How many bits a second of encoded sound should take.
    kAudioConverterEncodeBitRate = 'brat',
    kAudioConverterEncodeAdjustableSampleRate = 'ajsr',
    /// Which channels go in.
    kAudioConverterInputChannelLayout = 'icl ',
    /// Which channels come out.
    kAudioConverterOutputChannelLayout = 'ocl ',
    /// The bit rates that go with the present format.
    kAudioConverterApplicableEncodeBitRates = 'aebr',
    /// All the bit rates of the encoder.
    kAudioConverterAvailableEncodeBitRates = 'vebr',
    /// The sample rates that go with the present format.
    kAudioConverterApplicableEncodeSampleRates = 'aesr',
    /// All the sample rates of the encoder.
    kAudioConverterAvailableEncodeSampleRates = 'vesr',
    kAudioConverterAvailableEncodeChannelLayoutTags = 'aecl',
    /// The complete format of what comes out.
    kAudioConverterCurrentOutputStreamDescription = 'acod',
    /// The complete format of what goes in.
    kAudioConverterCurrentInputStreamDescription = 'acid',
    kAudioConverterPropertySettings = 'acps',
    kAudioConverterPropertyBitDepthHint = 'acbd',
    /// The formats that what comes out can be played as.
    kAudioConverterPropertyFormatList = 'flst',
    kAudioConverterPropertyPerformDownmix = 'dmix',
    kAudioConverterPropertyChannelMixMap = 'mmap'
};
#else

enum {
    /// The fewest bytes that can go in at once.
    kAudioConverterPropertyMinimumInputBufferSize = 'mibs',
    /// The fewest bytes to have room for when something is taken out.
    kAudioConverterPropertyMinimumOutputBufferSize = 'mobs',
    /// The bytes in the largest packet that goes in.
    kAudioConverterPropertyMaximumInputPacketSize = 'xips',
    /// The bytes in the largest packet that comes out.
    kAudioConverterPropertyMaximumOutputPacketSize = 'xops',
    /// Turns a number of bytes that should come out into the number that has to go in.
    kAudioConverterPropertyCalculateInputBufferSize = 'cibs',
    /// Turns a number of bytes that go in into the number that comes out.
    kAudioConverterPropertyCalculateOutputBufferSize = 'cobs',
    kAudioConverterPropertyInputCodecParameters = 'icdp',
    kAudioConverterPropertyOutputCodecParameters = 'ocdp',
    /// Which method changes the sample rate. It is kept, and there is one method.
    kAudioConverterSampleRateConverterComplexity = 'srca',
    /// How well the sample rate is changed. It is kept, and there is one quality.
    kAudioConverterSampleRateConverterQuality = 'srcq',
    kAudioConverterSampleRateConverterInitialPhase = 'srcp',
    /// How much care the encoder takes.
    kAudioConverterCodecQuality = 'cdqu',
    /// What is done about the frames that a change of rate needs before the first and after the last.
    kAudioConverterPrimeMethod = 'prmm',
    /// How many extra frames come before and after the sound.
    kAudioConverterPrimeInfo = 'prim',
    /// Which channel that goes in each one that comes out is taken from; below zero for none.
    kAudioConverterChannelMap = 'chmp',
    /// What a decoder needs to know beyond the format.
    kAudioConverterDecompressionMagicCookie = 'dmgc',
    /// What a decoder will need to know of the sound that is encoded here.
    kAudioConverterCompressionMagicCookie = 'cmgc',
    /// How many bits a second of encoded sound should take.
    kAudioConverterEncodeBitRate = 'brat',
    kAudioConverterEncodeAdjustableSampleRate = 'ajsr',
    /// Which channels go in.
    kAudioConverterInputChannelLayout = 'icl ',
    /// Which channels come out.
    kAudioConverterOutputChannelLayout = 'ocl ',
    /// The bit rates that go with the present format.
    kAudioConverterApplicableEncodeBitRates = 'aebr',
    /// All the bit rates of the encoder.
    kAudioConverterAvailableEncodeBitRates = 'vebr',
    /// The sample rates that go with the present format.
    kAudioConverterApplicableEncodeSampleRates = 'aesr',
    /// All the sample rates of the encoder.
    kAudioConverterAvailableEncodeSampleRates = 'vesr',
    kAudioConverterAvailableEncodeChannelLayoutTags = 'aecl',
    /// The complete format of what comes out.
    kAudioConverterCurrentOutputStreamDescription = 'acod',
    /// The complete format of what goes in.
    kAudioConverterCurrentInputStreamDescription = 'acid',
    kAudioConverterPropertySettings = 'acps',
    kAudioConverterPropertyBitDepthHint = 'acbd',
    /// The formats that what comes out can be played as.
    kAudioConverterPropertyFormatList = 'flst',
    kAudioConverterPropertyPerformDownmix = 'dmix',
    kAudioConverterPropertyChannelMixMap = 'mmap'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioConverterPropertyID {
    /// How noise hides the steps of fewer bits. It is kept without effect.
    kAudioConverterPropertyDithering = 'dith',
    kAudioConverterPropertyDitherBitDepth = 'dbit'
};
#else

enum {
    /// How noise hides the steps of fewer bits. It is kept without effect.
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
    /// The usual method.
    kAudioConverterSampleRateConverterComplexity_Normal = 'norm',
    kAudioConverterSampleRateConverterComplexity_Mastering = 'bats',
    kAudioConverterSampleRateConverterComplexity_MinimumPhase = 'minp'
};
#else

enum {
    kAudioConverterSampleRateConverterComplexity_Linear = 'line',
    /// The usual method.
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

/// Extra frames before and after the sound.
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
    /// Nothing here turns the one format into the other.
    kAudioConverterErr_FormatNotSupported = 0x666d743f,
    kAudioConverterErr_OperationNotSupported = 1869627199,
    /// The converter has no such property.
    kAudioConverterErr_PropertyNotSupported = 'prop',
    /// The bytes that went in are no whole number of packets.
    kAudioConverterErr_InvalidInputSize = 'insz',
    /// There is no room for even one packet.
    kAudioConverterErr_InvalidOutputSize = 'otsz',
    /// Something else went wrong.
    kAudioConverterErr_UnspecifiedError = 'what',
    /// The property takes another number of bytes.
    kAudioConverterErr_BadPropertySizeError = '!siz',
    /// Packets of different sizes went in without a word on where each one is.
    kAudioConverterErr_RequiresPacketDescriptionsError = '!pkd',
    kAudioConverterErr_InputSampleRateOutOfRange = '!isr',
    kAudioConverterErr_OutputSampleRateOutOfRange = '!osr'
};
#else

enum {
    /// Nothing here turns the one format into the other.
    kAudioConverterErr_FormatNotSupported = 0x666d743f,
    kAudioConverterErr_OperationNotSupported = 1869627199,
    /// The converter has no such property.
    kAudioConverterErr_PropertyNotSupported = 'prop',
    /// The bytes that went in are no whole number of packets.
    kAudioConverterErr_InvalidInputSize = 'insz',
    /// There is no room for even one packet.
    kAudioConverterErr_InvalidOutputSize = 'otsz',
    /// Something else went wrong.
    kAudioConverterErr_UnspecifiedError = 'what',
    /// The property takes another number of bytes.
    kAudioConverterErr_BadPropertySizeError = '!siz',
    /// Packets of different sizes went in without a word on where each one is.
    kAudioConverterErr_RequiresPacketDescriptionsError = '!pkd',
    kAudioConverterErr_InputSampleRateOutOfRange = '!isr',
    kAudioConverterErr_OutputSampleRateOutOfRange = '!osr'
};
#endif
/// Would load codecs ahead of time. All of them are here already, so it only tells the block.
extern void AudioConverterPrepare(UInt32 inFlags, void * _Nullable ioReserved, void (^ _Nullable inCompletionBlock)(OSStatus)) API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0));
/// Makes a converter from one format to another.
extern OSStatus AudioConverterNew(const AudioStreamBasicDescription * _Nonnull inSourceFormat, const AudioStreamBasicDescription * _Nonnull inDestinationFormat, AudioConverterRef _Nullable * _Nonnull outAudioConverter) API_AVAILABLE(macos(10.1), ios(2.0), watchos(2.0), tvos(9.0));
/// Makes a converter that uses one of the given codecs.
extern OSStatus AudioConverterNewSpecific(const AudioStreamBasicDescription * _Nonnull inSourceFormat, const AudioStreamBasicDescription * _Nonnull inDestinationFormat, UInt32 inNumberClassDescriptions, const AudioClassDescription * _Nonnull inClassDescriptions, AudioConverterRef _Nullable * _Nonnull outAudioConverter) API_AVAILABLE(macos(10.4), ios(2.0), watchos(2.0), tvos(9.0));
/// Makes a converter with options for how it works.
extern OSStatus AudioConverterNewWithOptions(const AudioStreamBasicDescription * _Nonnull inSourceFormat, const AudioStreamBasicDescription * _Nonnull inDestinationFormat, AudioConverterOptions inOptions, AudioConverterRef _Nullable * _Nonnull outAudioConverter) API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0));
/// Gets rid of a converter.
extern OSStatus AudioConverterDispose(AudioConverterRef _Nonnull inAudioConverter) API_AVAILABLE(macos(10.1), ios(2.0), watchos(2.0), tvos(9.0));
/// Forgets the sound under way, so that another can begin.
extern OSStatus AudioConverterReset(AudioConverterRef _Nonnull inAudioConverter) API_AVAILABLE(macos(10.1), ios(2.0), watchos(2.0), tvos(9.0));
/// How many bytes a property takes, and whether it can be set.
extern OSStatus AudioConverterGetPropertyInfo(AudioConverterRef _Nonnull inAudioConverter, AudioConverterPropertyID inPropertyID, UInt32 * _Nullable outSize, Boolean * _Nullable outWritable) API_AVAILABLE(macos(10.1), ios(2.0), watchos(2.0), tvos(9.0));
/// Copies the value of a property out.
extern OSStatus AudioConverterGetProperty(AudioConverterRef _Nonnull inAudioConverter, AudioConverterPropertyID inPropertyID, UInt32 * _Nonnull ioPropertyDataSize, void * _Nonnull outPropertyData) API_AVAILABLE(macos(10.1), ios(2.0), watchos(2.0), tvos(9.0));
/// Gives a property a value.
extern OSStatus AudioConverterSetProperty(AudioConverterRef _Nonnull inAudioConverter, AudioConverterPropertyID inPropertyID, UInt32 inPropertyDataSize, const void * _Nonnull inPropertyData) API_AVAILABLE(macos(10.1), ios(2.0), watchos(2.0), tvos(9.0));
/// Turns a buffer into another, where the number of frames stays the same.
extern OSStatus AudioConverterConvertBuffer(AudioConverterRef _Nonnull inAudioConverter, UInt32 inInputDataSize, const void * _Nonnull inInputData, UInt32 * _Nonnull ioOutputDataSize, void * _Nonnull outOutputData) API_AVAILABLE(macos(10.1), ios(2.0), watchos(2.0), tvos(9.0));
/// Gives a converter more packets. No packets mean that there is nothing more.
typedef OSStatus (*AudioConverterComplexInputDataProc)(AudioConverterRef _Nonnull, UInt32 * _Nonnull, AudioBufferList * _Nonnull, AudioStreamPacketDescription * _Nullable * _Nullable, void * _Nullable);
typedef OSStatus (*AudioConverterComplexInputDataProcRealtimeSafe)(AudioConverterRef _Nonnull, UInt32 * _Nonnull, AudioBufferList * _Nonnull, AudioStreamPacketDescription * _Nullable * _Nullable, void * _Nullable) __attribute__((nonblocking));
/// Fills buffers with packets, asking a function for what goes in.
extern OSStatus AudioConverterFillComplexBuffer(AudioConverterRef _Nonnull inAudioConverter, AudioConverterComplexInputDataProc _Nonnull inInputDataProc, void * _Nullable inInputDataProcUserData, UInt32 * _Nonnull ioOutputDataPacketSize, AudioBufferList * _Nonnull outOutputData, AudioStreamPacketDescription * _Nullable outPacketDescription) API_AVAILABLE(macos(10.2), ios(2.0), watchos(2.0), tvos(9.0));
/// As AudioConverterFillComplexBuffer, for a thread that has to keep time.
extern OSStatus AudioConverterFillComplexBufferRealtimeSafe(AudioConverterRef _Nonnull inAudioConverter, AudioConverterComplexInputDataProcRealtimeSafe _Nonnull inInputDataProc, void * _Nullable inInputDataProcUserData, UInt32 * _Nonnull ioOutputDataPacketSize, AudioBufferList * _Nonnull outOutputData, AudioStreamPacketDescription * _Nullable outPacketDescription) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0));
/// As AudioConverterFillComplexBuffer, and says which packets need others.
OSStatus AudioConverterFillComplexBufferWithPacketDependencies(AudioConverterRef _Nonnull inAudioConverter, AudioConverterComplexInputDataProc _Nonnull inInputDataProc, void * _Nullable inInputDataProcUserData, UInt32 * _Nonnull ioOutputDataPacketSize, AudioBufferList * _Nonnull outOutputData, AudioStreamPacketDescription * _Nullable outPacketDescriptions, AudioStreamPacketDependencyDescription * _Nonnull outPacketDependencies) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0));
/// Turns some frames into another format in one go, at the same rate.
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
/// Gives a converter more bytes.
typedef OSStatus (*AudioConverterInputDataProc)(AudioConverterRef _Nonnull, UInt32 * _Nonnull, void * _Nonnull * _Nonnull, void * _Nullable);
/// Fills one buffer. AudioConverterFillComplexBuffer is its successor.
extern OSStatus AudioConverterFillBuffer(AudioConverterRef _Nonnull inAudioConverter, AudioConverterInputDataProc _Nonnull inInputDataProc, void * _Nullable inInputDataProcUserData, UInt32 * _Nonnull ioOutputDataSize, void * _Nonnull outOutputData) API_DEPRECATED("No longer supported.", macos(10.1, 10.5)) API_UNAVAILABLE(ios, watchos, tvos);

#ifdef __cplusplus
}
#endif

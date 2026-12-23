#pragma once
#include <os/availability.h>
#include <Availability.h>
#include <CoreAudioTypes/CoreAudioTypes.h>
#include <CoreFoundation/CoreFoundation.h>
#include <dispatch/dispatch.h>

typedef UInt32 AudioQueuePropertyID;
typedef UInt32 AudioQueueParameterID;
typedef Float32 AudioQueueParameterValue;

#ifdef __cplusplus
extern "C" {
#endif

struct OpaqueAudioQueue;
typedef struct OpaqueAudioQueue *AudioQueueRef;
struct OpaqueAudioQueueTimeline;
typedef struct OpaqueAudioQueueTimeline *AudioQueueTimelineRef;
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSStatus {
    kAudioQueueErr_InvalidBuffer = -66687,
    kAudioQueueErr_BufferEmpty = -66686,
    kAudioQueueErr_DisposalPending = -66685,
    kAudioQueueErr_InvalidProperty = -66684,
    kAudioQueueErr_InvalidPropertySize = -66683,
    kAudioQueueErr_InvalidParameter = -66682,
    kAudioQueueErr_CannotStart = -66681,
    kAudioQueueErr_InvalidDevice = -66680,
    kAudioQueueErr_BufferInQueue = -66679,
    kAudioQueueErr_InvalidRunState = -66678,
    kAudioQueueErr_InvalidQueueType = -66677,
    kAudioQueueErr_Permissions = -66676,
    kAudioQueueErr_InvalidPropertyValue = -66675,
    kAudioQueueErr_PrimeTimedOut = -66674,
    kAudioQueueErr_CodecNotFound = -66673,
    kAudioQueueErr_InvalidCodecAccess = -66672,
    kAudioQueueErr_QueueInvalidated = -66671,
    kAudioQueueErr_TooManyTaps = -66670,
    kAudioQueueErr_InvalidTapContext = -66669,
    kAudioQueueErr_RecordUnderrun = -66668,
    kAudioQueueErr_InvalidTapType = -66667,
    kAudioQueueErr_BufferEnqueuedTwice = -66666,
    kAudioQueueErr_CannotStartYet = -66665,
    kAudioQueueErr_EnqueueDuringReset = -66632,
    kAudioQueueErr_InvalidOfflineMode = -66626
};
#else

enum {
    kAudioQueueErr_InvalidBuffer = -66687,
    kAudioQueueErr_BufferEmpty = -66686,
    kAudioQueueErr_DisposalPending = -66685,
    kAudioQueueErr_InvalidProperty = -66684,
    kAudioQueueErr_InvalidPropertySize = -66683,
    kAudioQueueErr_InvalidParameter = -66682,
    kAudioQueueErr_CannotStart = -66681,
    kAudioQueueErr_InvalidDevice = -66680,
    kAudioQueueErr_BufferInQueue = -66679,
    kAudioQueueErr_InvalidRunState = -66678,
    kAudioQueueErr_InvalidQueueType = -66677,
    kAudioQueueErr_Permissions = -66676,
    kAudioQueueErr_InvalidPropertyValue = -66675,
    kAudioQueueErr_PrimeTimedOut = -66674,
    kAudioQueueErr_CodecNotFound = -66673,
    kAudioQueueErr_InvalidCodecAccess = -66672,
    kAudioQueueErr_QueueInvalidated = -66671,
    kAudioQueueErr_TooManyTaps = -66670,
    kAudioQueueErr_InvalidTapContext = -66669,
    kAudioQueueErr_RecordUnderrun = -66668,
    kAudioQueueErr_InvalidTapType = -66667,
    kAudioQueueErr_BufferEnqueuedTwice = -66666,
    kAudioQueueErr_CannotStartYet = -66665,
    kAudioQueueErr_EnqueueDuringReset = -66632,
    kAudioQueueErr_InvalidOfflineMode = -66626
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioQueuePropertyID {
    /// Whether the queue plays or records at the moment.
    kAudioQueueProperty_IsRunning = 'aqrn',
    /// The sample rate of the device.
    kAudioQueueDeviceProperty_SampleRate = 'aqsr',
    /// How many channels the device has.
    kAudioQueueDeviceProperty_NumberChannels = 'aqdc',
    /// The identifier of the device that the queue uses.
    kAudioQueueProperty_CurrentDevice = 'aqcd',
    /// What a decoder needs to know beyond the format.
    kAudioQueueProperty_MagicCookie = 'aqmc',
    /// The bytes in the largest packet that is recorded.
    kAudioQueueProperty_MaximumOutputPacketSize = 'xops',
    /// The complete format of the queue.
    kAudioQueueProperty_StreamDescription = 'aqft',
    /// Which channels the queue has.
    kAudioQueueProperty_ChannelLayout = 'aqcl',
    /// Whether the queue measures how loud it is.
    kAudioQueueProperty_EnableLevelMetering = 'aqme',
    /// How loud each channel is, from 0 to 1.
    kAudioQueueProperty_CurrentLevelMeter = 'aqmv',
    /// How loud each channel is, in decibels.
    kAudioQueueProperty_CurrentLevelMeterDB = 'aqmd',
    /// How many frames are decoded ahead.
    kAudioQueueProperty_DecodeBufferSizeFrames = 'dcbf',
    /// What last went wrong while the sound was encoded or decoded.
    kAudioQueueProperty_ConverterError = 'qcve',
    /// Whether the speed and the pitch can be changed.
    kAudioQueueProperty_EnableTimePitch = 'q_tp',
    /// How the speed and the pitch are changed.
    kAudioQueueProperty_TimePitchAlgorithm = 'qtpa',
    /// Whether the change of speed and pitch is left out for now.
    kAudioQueueProperty_TimePitchBypass = 'qtpb',
    kAudioQueueProperty_IntendedSpatialExperience API_AVAILABLE(visionos(26.0)) API_UNAVAILABLE(ios, watchos, tvos, macos) __attribute__((swift_private)) = 'iseo'
};
#else

enum {
    /// Whether the queue plays or records at the moment.
    kAudioQueueProperty_IsRunning = 'aqrn',
    /// The sample rate of the device.
    kAudioQueueDeviceProperty_SampleRate = 'aqsr',
    /// How many channels the device has.
    kAudioQueueDeviceProperty_NumberChannels = 'aqdc',
    /// The identifier of the device that the queue uses.
    kAudioQueueProperty_CurrentDevice = 'aqcd',
    /// What a decoder needs to know beyond the format.
    kAudioQueueProperty_MagicCookie = 'aqmc',
    /// The bytes in the largest packet that is recorded.
    kAudioQueueProperty_MaximumOutputPacketSize = 'xops',
    /// The complete format of the queue.
    kAudioQueueProperty_StreamDescription = 'aqft',
    /// Which channels the queue has.
    kAudioQueueProperty_ChannelLayout = 'aqcl',
    /// Whether the queue measures how loud it is.
    kAudioQueueProperty_EnableLevelMetering = 'aqme',
    /// How loud each channel is, from 0 to 1.
    kAudioQueueProperty_CurrentLevelMeter = 'aqmv',
    /// How loud each channel is, in decibels.
    kAudioQueueProperty_CurrentLevelMeterDB = 'aqmd',
    /// How many frames are decoded ahead.
    kAudioQueueProperty_DecodeBufferSizeFrames = 'dcbf',
    /// What last went wrong while the sound was encoded or decoded.
    kAudioQueueProperty_ConverterError = 'qcve',
    /// Whether the speed and the pitch can be changed.
    kAudioQueueProperty_EnableTimePitch = 'q_tp',
    /// How the speed and the pitch are changed.
    kAudioQueueProperty_TimePitchAlgorithm = 'qtpa',
    /// Whether the change of speed and pitch is left out for now.
    kAudioQueueProperty_TimePitchBypass = 'qtpb',
    kAudioQueueProperty_IntendedSpatialExperience API_AVAILABLE(visionos(26.0)) API_UNAVAILABLE(ios, watchos, tvos, macos) __attribute__((swift_private)) = 'iseo'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    /// Keeps the pitch at any speed. Here it's the same as the method for speech.
    kAudioQueueTimePitchAlgorithm_Spectral = 'spec',
    /// Keeps the pitch at any speed, by leaving out or repeating short pieces.
    kAudioQueueTimePitchAlgorithm_TimeDomain = 'tido',
    /// Lets the pitch go with the speed.
    kAudioQueueTimePitchAlgorithm_Varispeed = 'vspd'
};
#else

enum {
    /// Keeps the pitch at any speed. Here it's the same as the method for speech.
    kAudioQueueTimePitchAlgorithm_Spectral = 'spec',
    /// Keeps the pitch at any speed, by leaving out or repeating short pieces.
    kAudioQueueTimePitchAlgorithm_TimeDomain = 'tido',
    /// Lets the pitch go with the speed.
    kAudioQueueTimePitchAlgorithm_Varispeed = 'vspd'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) API_AVAILABLE(ios(9.0), watchos(2.0), tvos(9.0), macos(10.15)) : AudioQueuePropertyID {
    /// Which channels of which device the queue's channels go to.
    kAudioQueueProperty_ChannelAssignments = 'aqca'
};
#else

enum API_AVAILABLE(ios(9.0), watchos(2.0), tvos(9.0), macos(10.15)) {
    /// Which channels of which device the queue's channels go to.
    kAudioQueueProperty_ChannelAssignments = 'aqca'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioQueueParameterID {
    kAudioQueueParam_Volume = 1,
    kAudioQueueParam_PlayRate = 2,
    kAudioQueueParam_Pitch = 3,
    kAudioQueueParam_VolumeRampTime = 4,
    kAudioQueueParam_Pan = 13
};
#else

enum {
    kAudioQueueParam_Volume = 1,
    kAudioQueueParam_PlayRate = 2,
    kAudioQueueParam_Pitch = 3,
    kAudioQueueParam_VolumeRampTime = 4,
    kAudioQueueParam_Pan = 13
};
#endif
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AudioQueueProcessingTapFlags : UInt32;
typedef enum AudioQueueProcessingTapFlags AudioQueueProcessingTapFlags;

enum AudioQueueProcessingTapFlags : UInt32 {
    kAudioQueueProcessingTap_PreEffects = (1 << 0),
    kAudioQueueProcessingTap_PostEffects = (1 << 1),
    kAudioQueueProcessingTap_Siphon = (1 << 2),
    kAudioQueueProcessingTap_StartOfStream = (1 << 8),
    kAudioQueueProcessingTap_EndOfStream = (1 << 9)
};
#else
typedef UInt32 AudioQueueProcessingTapFlags;

enum {
    kAudioQueueProcessingTap_PreEffects = (1 << 0),
    kAudioQueueProcessingTap_PostEffects = (1 << 1),
    kAudioQueueProcessingTap_Siphon = (1 << 2),
    kAudioQueueProcessingTap_StartOfStream = (1 << 8),
    kAudioQueueProcessingTap_EndOfStream = (1 << 9)
};
#endif

/// Room for sound, with what is in it.
struct AudioQueueBuffer {
    const UInt32 mAudioDataBytesCapacity;
    void *const _Nonnull mAudioData;
    UInt32 mAudioDataByteSize;
    void * _Nullable mUserData;
    const UInt32 mPacketDescriptionCapacity;
    AudioStreamPacketDescription *const _Nullable mPacketDescriptions;
    UInt32 mPacketDescriptionCount;
};
typedef struct AudioQueueBuffer AudioQueueBuffer;
typedef AudioQueueBuffer *AudioQueueBufferRef;

/// A value for a parameter that begins with a buffer.
struct AudioQueueParameterEvent {
    AudioQueueParameterID mID;
    AudioQueueParameterValue mValue;
};
typedef struct AudioQueueParameterEvent AudioQueueParameterEvent;

/// How loud a channel is on average, and at most.
struct AudioQueueLevelMeterState {
    Float32 mAveragePower;
    Float32 mPeakPower;
};
typedef struct AudioQueueLevelMeterState AudioQueueLevelMeterState;
struct OpaqueAudioQueueProcessingTap;
typedef struct OpaqueAudioQueueProcessingTap *AudioQueueProcessingTapRef;

/// A channel of a device.
struct AudioQueueChannelAssignment {
    CFStringRef _Nonnull mDeviceUID;
    UInt32 mChannelNumber;
};
typedef struct AudioQueueChannelAssignment AudioQueueChannelAssignment;
/// Gets a buffer back that was played.
typedef void (^AudioQueueOutputCallbackBlock)(AudioQueueRef _Nonnull, AudioQueueBufferRef _Nonnull);
/// Gets a buffer with recorded sound.
typedef void (^AudioQueueInputCallbackBlock)(AudioQueueRef _Nonnull, AudioQueueBufferRef _Nonnull, const AudioTimeStamp * _Nonnull, UInt32, const AudioStreamPacketDescription * _Nullable);
/// Gets a buffer back that was played.
typedef void (*AudioQueueOutputCallback)(void * _Nullable, AudioQueueRef _Nonnull, AudioQueueBufferRef _Nonnull);
/// Gets a buffer with recorded sound.
typedef void (*AudioQueueInputCallback)(void * _Nullable, AudioQueueRef _Nonnull, AudioQueueBufferRef _Nonnull, const AudioTimeStamp * _Nonnull, UInt32, const AudioStreamPacketDescription * _Nullable);
/// Is told that a property of a queue has changed.
typedef void (*AudioQueuePropertyListenerProc)(void * _Nullable, AudioQueueRef _Nonnull, AudioQueuePropertyID);
/// Changes the sound on its way through a queue.
typedef void (*AudioQueueProcessingTapCallback)(void * _Nonnull, AudioQueueProcessingTapRef _Nonnull, UInt32, AudioTimeStamp * _Nonnull, AudioQueueProcessingTapFlags * _Nonnull, UInt32 * _Nonnull, AudioBufferList * _Nonnull);
/// Makes a queue that plays, and calls a function on a run loop.
extern OSStatus AudioQueueNewOutput(const AudioStreamBasicDescription * _Nonnull inFormat, AudioQueueOutputCallback _Nonnull inCallbackProc, void * _Nullable inUserData, CFRunLoopRef _Nullable inCallbackRunLoop, CFStringRef _Nullable inCallbackRunLoopMode, UInt32 inFlags, AudioQueueRef _Nullable * _Nonnull outAQ) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// Makes a queue that records, and calls a function on a run loop.
extern OSStatus AudioQueueNewInput(const AudioStreamBasicDescription * _Nonnull inFormat, AudioQueueInputCallback _Nonnull inCallbackProc, void * _Nullable inUserData, CFRunLoopRef _Nullable inCallbackRunLoop, CFStringRef _Nullable inCallbackRunLoopMode, UInt32 inFlags, AudioQueueRef _Nullable * _Nonnull outAQ) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// Makes a queue that plays, and calls a block on a dispatch queue.
extern OSStatus AudioQueueNewOutputWithDispatchQueue(AudioQueueRef _Nullable * _Nonnull outAQ, const AudioStreamBasicDescription * _Nonnull inFormat, UInt32 inFlags, dispatch_queue_t _Nonnull inCallbackDispatchQueue, AudioQueueOutputCallbackBlock _Nonnull inCallbackBlock) API_AVAILABLE(macos(10.6), ios(10.0), watchos(3.0), tvos(10.0));
/// Makes a queue that records, and calls a block on a dispatch queue.
extern OSStatus AudioQueueNewInputWithDispatchQueue(AudioQueueRef _Nullable * _Nonnull outAQ, const AudioStreamBasicDescription * _Nonnull inFormat, UInt32 inFlags, dispatch_queue_t _Nonnull inCallbackDispatchQueue, AudioQueueInputCallbackBlock _Nonnull inCallbackBlock) API_AVAILABLE(macos(10.6), ios(10.0), watchos(3.0), tvos(10.0));
/// Gets rid of a queue with its buffers, at once or when everything was played.
extern OSStatus AudioQueueDispose(AudioQueueRef _Nonnull inAQ, Boolean inImmediate) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// Makes a buffer for a queue.
extern OSStatus AudioQueueAllocateBuffer(AudioQueueRef _Nonnull inAQ, UInt32 inBufferByteSize, AudioQueueBufferRef _Nullable * _Nonnull outBuffer) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// Makes a buffer with room to say where each packet is.
extern OSStatus AudioQueueAllocateBufferWithPacketDescriptions(AudioQueueRef _Nonnull inAQ, UInt32 inBufferByteSize, UInt32 inNumberPacketDescriptions, AudioQueueBufferRef _Nullable * _Nonnull outBuffer) API_AVAILABLE(macos(10.6), ios(2.0), watchos(2.0), tvos(9.0));
/// Gets rid of a buffer that isn't waiting.
extern OSStatus AudioQueueFreeBuffer(AudioQueueRef _Nonnull inAQ, AudioQueueBufferRef _Nonnull inBuffer) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// Puts a buffer in line to be played, or to be filled.
extern OSStatus AudioQueueEnqueueBuffer(AudioQueueRef _Nonnull inAQ, AudioQueueBufferRef _Nonnull inBuffer, UInt32 inNumPacketDescs, const AudioStreamPacketDescription * _Nullable inPacketDescs) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// Puts a buffer in line, to be played from some moment on, in part, and with values for parameters.
extern OSStatus AudioQueueEnqueueBufferWithParameters(AudioQueueRef _Nonnull inAQ, AudioQueueBufferRef _Nonnull inBuffer, UInt32 inNumPacketDescs, const AudioStreamPacketDescription * _Nullable inPacketDescs, UInt32 inTrimFramesAtStart, UInt32 inTrimFramesAtEnd, UInt32 inNumParamValues, const AudioQueueParameterEvent * _Nullable inParamValues, const AudioTimeStamp * _Nullable inStartTime, AudioTimeStamp * _Nullable outActualStartTime) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// Starts a queue at once or at a certain time.
extern OSStatus AudioQueueStart(AudioQueueRef _Nonnull inAQ, const AudioTimeStamp * _Nullable inStartTime) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// Decodes some of the sound ahead, so that starting takes no time.
extern OSStatus AudioQueuePrime(AudioQueueRef _Nonnull inAQ, UInt32 inNumberOfFramesToPrepare, UInt32 * _Nullable outNumberOfFramesPrepared) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// Stops a queue at once, or when everything in line was played.
extern OSStatus AudioQueueStop(AudioQueueRef _Nonnull inAQ, Boolean inImmediate) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// Halts a queue, which goes on from there when it is started.
extern OSStatus AudioQueuePause(AudioQueueRef _Nonnull inAQ) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// Makes sure that the end of the last buffer is heard, too.
extern OSStatus AudioQueueFlush(AudioQueueRef _Nonnull inAQ) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// Takes all buffers out of the line and gives them back.
extern OSStatus AudioQueueReset(AudioQueueRef _Nonnull inAQ) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// What a parameter is at the moment.
extern OSStatus AudioQueueGetParameter(AudioQueueRef _Nonnull inAQ, AudioQueueParameterID inParamID, AudioQueueParameterValue * _Nonnull outValue) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// Sets a parameter from now on.
extern OSStatus AudioQueueSetParameter(AudioQueueRef _Nonnull inAQ, AudioQueueParameterID inParamID, AudioQueueParameterValue inValue) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// Copies the value of a property out.
extern OSStatus AudioQueueGetProperty(AudioQueueRef _Nonnull inAQ, AudioQueuePropertyID inID, void * _Nonnull outData, UInt32 * _Nonnull ioDataSize) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// Gives a property a value.
extern OSStatus AudioQueueSetProperty(AudioQueueRef _Nonnull inAQ, AudioQueuePropertyID inID, const void * _Nonnull inData, UInt32 inDataSize) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// How many bytes a property takes.
extern OSStatus AudioQueueGetPropertySize(AudioQueueRef _Nonnull inAQ, AudioQueuePropertyID inID, UInt32 * _Nonnull outDataSize) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// Has a function told whenever a property changes.
extern OSStatus AudioQueueAddPropertyListener(AudioQueueRef _Nonnull inAQ, AudioQueuePropertyID inID, AudioQueuePropertyListenerProc _Nonnull inProc, void * _Nullable inUserData) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// Stops telling a function about a property.
extern OSStatus AudioQueueRemovePropertyListener(AudioQueueRef _Nonnull inAQ, AudioQueuePropertyID inID, AudioQueuePropertyListenerProc _Nonnull inProc, void * _Nullable inUserData) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// Makes something that remembers gaps in the time of a queue.
extern OSStatus AudioQueueCreateTimeline(AudioQueueRef _Nonnull inAQ, AudioQueueTimelineRef _Nullable * _Nonnull outTimeline) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// Gets rid of a timeline.
extern OSStatus AudioQueueDisposeTimeline(AudioQueueRef _Nonnull inAQ, AudioQueueTimelineRef _Nonnull inTimeline) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// How many frames the queue has played since it was started.
extern OSStatus AudioQueueGetCurrentTime(AudioQueueRef _Nonnull inAQ, AudioQueueTimelineRef _Nullable inTimeline, AudioTimeStamp * _Nullable outTimeStamp, Boolean * _Nullable outTimelineDiscontinuity) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// The time of the queue's device.
extern OSStatus AudioQueueDeviceGetCurrentTime(AudioQueueRef _Nonnull inAQ, AudioTimeStamp * _Nonnull outTimeStamp) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// Turns a time of the device into other ways of counting it.
extern OSStatus AudioQueueDeviceTranslateTime(AudioQueueRef _Nonnull inAQ, const AudioTimeStamp * _Nonnull inTime, AudioTimeStamp * _Nonnull outTime) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// A time close to another at which the device can begin.
extern OSStatus AudioQueueDeviceGetNearestStartTime(AudioQueueRef _Nonnull inAQ, AudioTimeStamp * _Nonnull ioRequestedStartTime, UInt32 inFlags) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// Has a queue give its sound to the program and not to a device.
extern OSStatus AudioQueueSetOfflineRenderFormat(AudioQueueRef _Nonnull inAQ, const AudioStreamBasicDescription * _Nullable inFormat, const AudioChannelLayout * _Nullable inLayout) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// Takes the next sound out of a queue that has no device.
extern OSStatus AudioQueueOfflineRender(AudioQueueRef _Nonnull inAQ, const AudioTimeStamp * _Nonnull inTimestamp, AudioQueueBufferRef _Nonnull ioBuffer, UInt32 inNumberFrames) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// Puts a function into the way of a queue's sound.
extern OSStatus AudioQueueProcessingTapNew(AudioQueueRef _Nonnull inAQ, AudioQueueProcessingTapCallback _Nonnull inCallback, void * _Nullable inClientData, AudioQueueProcessingTapFlags inFlags, UInt32 * _Nonnull outMaxFrames, AudioStreamBasicDescription * _Nonnull outProcessingFormat, AudioQueueProcessingTapRef _Nullable * _Nonnull outAQTap) API_AVAILABLE(macos(10.7), ios(6.0), watchos(2.0), tvos(9.0));
/// Takes such a function out again.
extern OSStatus AudioQueueProcessingTapDispose(AudioQueueProcessingTapRef _Nonnull inAQTap) API_AVAILABLE(macos(10.7), ios(6.0), watchos(2.0), tvos(9.0));
/// Gets the sound that such a function is to change.
extern OSStatus AudioQueueProcessingTapGetSourceAudio(AudioQueueProcessingTapRef _Nonnull inAQTap, UInt32 inNumberFrames, AudioTimeStamp * _Nonnull ioTimeStamp, AudioQueueProcessingTapFlags * _Nonnull outFlags, UInt32 * _Nonnull outNumberFrames, AudioBufferList * _Nonnull ioData) API_AVAILABLE(macos(10.7), ios(6.0), watchos(2.0), tvos(9.0));
/// The time of the queue for the sound that such a function gets next.
extern OSStatus AudioQueueProcessingTapGetQueueTime(AudioQueueProcessingTapRef _Nonnull inAQTap, Float64 * _Nonnull outQueueSampleTime, UInt32 * _Nonnull outQueueFrameCount) API_AVAILABLE(macos(10.8), ios(6.0), watchos(2.0), tvos(9.0));

#ifdef __cplusplus
}
#endif

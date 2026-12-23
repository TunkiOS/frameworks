#pragma once
#include <os/availability.h>
#include <CoreMedia/CMBase.h>
#include <CoreFoundation/CoreFoundation.h>
#include <CoreMedia/CMTime.h>
#include <CoreMedia/CMBlockBuffer.h>
#include <CoreMedia/CMFormatDescription.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) : OSStatus {
    /// There wasn't enough memory.
    kCMSampleBufferError_AllocationFailed = -12730,
    /// Something that is needed was not given.
    kCMSampleBufferError_RequiredParameterMissing = -12731,
    /// The error: already has data buffer.
    kCMSampleBufferError_AlreadyHasDataBuffer = -12732,
    /// The error: buffer not ready.
    kCMSampleBufferError_BufferNotReady = -12733,
    /// The error: sample index out of range.
    kCMSampleBufferError_SampleIndexOutOfRange = -12734,
    /// The error: buffer has no sample sizes.
    kCMSampleBufferError_BufferHasNoSampleSizes = -12735,
    /// The error: buffer has no sample timing info.
    kCMSampleBufferError_BufferHasNoSampleTimingInfo = -12736,
    /// The error: array too small.
    kCMSampleBufferError_ArrayTooSmall = -12737,
    /// The error: invalid entry count.
    kCMSampleBufferError_InvalidEntryCount = -12738,
    /// The error: cannot subdivide.
    kCMSampleBufferError_CannotSubdivide = -12739,
    /// The error: sample timing info invalid.
    kCMSampleBufferError_SampleTimingInfoInvalid = -12740,
    /// The error: invalid media type for operation.
    kCMSampleBufferError_InvalidMediaTypeForOperation = -12741,
    /// The error: invalid sample data.
    kCMSampleBufferError_InvalidSampleData = -12742,
    /// The error: invalid media format.
    kCMSampleBufferError_InvalidMediaFormat = -12743,
    /// The error: invalidated.
    kCMSampleBufferError_Invalidated = -12744,
    /// The error: data failed.
    kCMSampleBufferError_DataFailed = -16750,
    /// The error: data canceled.
    kCMSampleBufferError_DataCanceled = -16751
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    /// There wasn't enough memory.
    kCMSampleBufferError_AllocationFailed = -12730,
    /// Something that is needed was not given.
    kCMSampleBufferError_RequiredParameterMissing = -12731,
    /// The error: already has data buffer.
    kCMSampleBufferError_AlreadyHasDataBuffer = -12732,
    /// The error: buffer not ready.
    kCMSampleBufferError_BufferNotReady = -12733,
    /// The error: sample index out of range.
    kCMSampleBufferError_SampleIndexOutOfRange = -12734,
    /// The error: buffer has no sample sizes.
    kCMSampleBufferError_BufferHasNoSampleSizes = -12735,
    /// The error: buffer has no sample timing info.
    kCMSampleBufferError_BufferHasNoSampleTimingInfo = -12736,
    /// The error: array too small.
    kCMSampleBufferError_ArrayTooSmall = -12737,
    /// The error: invalid entry count.
    kCMSampleBufferError_InvalidEntryCount = -12738,
    /// The error: cannot subdivide.
    kCMSampleBufferError_CannotSubdivide = -12739,
    /// The error: sample timing info invalid.
    kCMSampleBufferError_SampleTimingInfoInvalid = -12740,
    /// The error: invalid media type for operation.
    kCMSampleBufferError_InvalidMediaTypeForOperation = -12741,
    /// The error: invalid sample data.
    kCMSampleBufferError_InvalidSampleData = -12742,
    /// The error: invalid media format.
    kCMSampleBufferError_InvalidMediaFormat = -12743,
    /// The error: invalidated.
    kCMSampleBufferError_Invalidated = -12744,
    /// The error: data failed.
    kCMSampleBufferError_DataFailed = -16750,
    /// The error: data canceled.
    kCMSampleBufferError_DataCanceled = -16751
};
#endif
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) : uint32_t {
    /// The audio starts at a multiple of 16 bytes.
    kCMSampleBufferFlag_AudioBufferList_Assure16ByteAlignment = (1L << 0)
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    /// The audio starts at a multiple of 16 bytes.
    kCMSampleBufferFlag_AudioBufferList_Assure16ByteAlignment = (1L << 0)
};
#endif
struct __attribute__((objc_bridge(id))) opaqueCMSampleBuffer;
/// Samples of media with their times, sizes and format.
typedef struct opaqueCMSampleBuffer *CMSampleBufferRef API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));

#pragma pack(push, 4)
/// When a sample is decoded and shown, and for how long.
typedef struct {
    CMTime duration;
    CMTime presentationTimeStamp;
    CMTime decodeTimeStamp;
} CMSampleTimingInfo API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
#pragma pack(pop)
/// Times that say nothing.
extern const CMSampleTimingInfo kCMTimingInfoInvalid API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Gets the data of a buffer that has none yet.
typedef OSStatus (*CMSampleBufferMakeDataReadyCallback)(CMSampleBufferRef _Nonnull, void * _Nullable) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Gets the data of a buffer that has none yet.
typedef OSStatus (^CMSampleBufferMakeDataReadyHandler)(CMSampleBufferRef _Nonnull) API_AVAILABLE(macos(10.14.4), ios(12.2), tvos(12.2), watchos(6.0), visionos(1.0));
/// Makes a buffer of samples, whose data a function can bring later.
extern OSStatus CMSampleBufferCreate(CFAllocatorRef _Nullable allocator, CMBlockBufferRef _Nullable dataBuffer, Boolean dataReady, CMSampleBufferMakeDataReadyCallback _Nullable makeDataReadyCallback, void * _Nullable makeDataReadyRefcon, CMFormatDescriptionRef _Nullable formatDescription, CMItemCount numSamples, CMItemCount numSampleTimingEntries, const CMSampleTimingInfo * _Nullable sampleTimingArray, CMItemCount numSampleSizeEntries, const size_t * _Nullable sampleSizeArray, __attribute__((cf_returns_retained)) CMSampleBufferRef _Nullable * _Nonnull sampleBufferOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Makes a buffer of samples, whose data a block can bring later.
OSStatus CMSampleBufferCreateWithMakeDataReadyHandler(CFAllocatorRef _Nullable allocator, CMBlockBufferRef _Nullable dataBuffer, Boolean dataReady, CMFormatDescriptionRef _Nullable formatDescription, CMItemCount numSamples, CMItemCount numSampleTimingEntries, const CMSampleTimingInfo * _Nullable sampleTimingArray, CMItemCount numSampleSizeEntries, const size_t * _Nullable sampleSizeArray, __attribute__((cf_returns_retained)) CMSampleBufferRef _Nullable * _Nonnull sampleBufferOut, CMSampleBufferMakeDataReadyHandler _Nullable makeDataReadyHandler) API_AVAILABLE(macos(10.14.4), ios(12.2), tvos(12.2), watchos(6.0), visionos(1.0));
/// Makes a buffer of samples whose data is there.
extern OSStatus CMSampleBufferCreateReady(CFAllocatorRef _Nullable allocator, CMBlockBufferRef _Nullable dataBuffer, CMFormatDescriptionRef _Nullable formatDescription, CMItemCount numSamples, CMItemCount numSampleTimingEntries, const CMSampleTimingInfo * _Nullable sampleTimingArray, CMItemCount numSampleSizeEntries, const size_t * _Nullable sampleSizeArray, __attribute__((cf_returns_retained)) CMSampleBufferRef _Nullable * _Nonnull sampleBufferOut) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Makes a buffer of packets of audio, whose data a function can bring later.
extern OSStatus CMAudioSampleBufferCreateWithPacketDescriptions(CFAllocatorRef _Nullable allocator, CMBlockBufferRef _Nullable dataBuffer, Boolean dataReady, CMSampleBufferMakeDataReadyCallback _Nullable makeDataReadyCallback, void * _Nullable makeDataReadyRefcon, CMFormatDescriptionRef _Nonnull formatDescription, CMItemCount numSamples, CMTime presentationTimeStamp, const AudioStreamPacketDescription * _Nullable packetDescriptions, __attribute__((cf_returns_retained)) CMSampleBufferRef _Nullable * _Nonnull sampleBufferOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Makes a buffer of packets of audio, whose data a block can bring later.
extern OSStatus CMAudioSampleBufferCreateWithPacketDescriptionsAndMakeDataReadyHandler(CFAllocatorRef _Nullable allocator, CMBlockBufferRef _Nullable dataBuffer, Boolean dataReady, CMFormatDescriptionRef _Nonnull formatDescription, CMItemCount numSamples, CMTime presentationTimeStamp, const AudioStreamPacketDescription * _Nullable packetDescriptions, __attribute__((cf_returns_retained)) CMSampleBufferRef _Nullable * _Nonnull sampleBufferOut, CMSampleBufferMakeDataReadyHandler _Nullable makeDataReadyHandler) API_AVAILABLE(macos(10.14.4), ios(12.2), tvos(12.2), watchos(6.0), visionos(1.0));
/// Makes a buffer of packets of audio whose data is there.
extern OSStatus CMAudioSampleBufferCreateReadyWithPacketDescriptions(CFAllocatorRef _Nullable allocator, CMBlockBufferRef _Nonnull dataBuffer, CMFormatDescriptionRef _Nonnull formatDescription, CMItemCount numSamples, CMTime presentationTimeStamp, const AudioStreamPacketDescription * _Nullable packetDescriptions, __attribute__((cf_returns_retained)) CMSampleBufferRef _Nullable * _Nonnull sampleBufferOut) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Makes a buffer of one picture, which a function can fill later.
extern OSStatus CMSampleBufferCreateForImageBuffer(CFAllocatorRef _Nullable allocator, CVImageBufferRef _Nonnull imageBuffer, Boolean dataReady, CMSampleBufferMakeDataReadyCallback _Nullable makeDataReadyCallback, void * _Nullable makeDataReadyRefcon, CMVideoFormatDescriptionRef _Nonnull formatDescription, const CMSampleTimingInfo * _Nonnull sampleTiming, __attribute__((cf_returns_retained)) CMSampleBufferRef _Nullable * _Nonnull sampleBufferOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Makes a buffer of one picture, which a block can fill later.
extern OSStatus CMSampleBufferCreateForImageBufferWithMakeDataReadyHandler(CFAllocatorRef _Nullable allocator, CVImageBufferRef _Nonnull imageBuffer, Boolean dataReady, CMVideoFormatDescriptionRef _Nonnull formatDescription, const CMSampleTimingInfo * _Nonnull sampleTiming, __attribute__((cf_returns_retained)) CMSampleBufferRef _Nullable * _Nonnull sampleBufferOut, CMSampleBufferMakeDataReadyHandler _Nullable makeDataReadyHandler) API_AVAILABLE(macos(10.14.4), ios(12.2), tvos(12.2), watchos(6.0), visionos(1.0));
/// Makes a buffer of one picture.
extern OSStatus CMSampleBufferCreateReadyWithImageBuffer(CFAllocatorRef _Nullable allocator, CVImageBufferRef _Nonnull imageBuffer, CMVideoFormatDescriptionRef _Nonnull formatDescription, const CMSampleTimingInfo * _Nonnull sampleTiming, __attribute__((cf_returns_retained)) CMSampleBufferRef _Nullable * _Nonnull sampleBufferOut) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Makes a buffer with the same samples.
extern OSStatus CMSampleBufferCreateCopy(CFAllocatorRef _Nullable allocator, CMSampleBufferRef _Nonnull sbuf, __attribute__((cf_returns_retained)) CMSampleBufferRef _Nullable * _Nonnull sampleBufferOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Makes a buffer with the same samples at other times.
extern OSStatus CMSampleBufferCreateCopyWithNewTiming(CFAllocatorRef _Nullable allocator, CMSampleBufferRef _Nonnull originalSBuf, CMItemCount numSampleTimingEntries, const CMSampleTimingInfo * _Nullable sampleTimingArray, __attribute__((cf_returns_retained)) CMSampleBufferRef _Nullable * _Nonnull sampleBufferOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Makes a buffer of some of the samples.
extern OSStatus CMSampleBufferCopySampleBufferForRange(CFAllocatorRef _Nullable allocator, CMSampleBufferRef _Nonnull sbuf, CFRange sampleRange, __attribute__((cf_returns_retained)) CMSampleBufferRef _Nullable * _Nonnull sampleBufferOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The Core Foundation type of sample buffers.
extern CFTypeID CMSampleBufferGetTypeID(void) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Gives a buffer its data, once.
extern OSStatus CMSampleBufferSetDataBuffer(CMSampleBufferRef _Nonnull sbuf, CMBlockBufferRef _Nonnull dataBuffer) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The data of a buffer.
extern CMBlockBufferRef _Nullable CMSampleBufferGetDataBuffer(CMSampleBufferRef _Nonnull sbuf) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The picture in a buffer.
extern CVImageBufferRef _Nullable CMSampleBufferGetImageBuffer(CMSampleBufferRef _Nonnull sbuf) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Copies audio into a buffer, which is ready then.
extern OSStatus CMSampleBufferSetDataBufferFromAudioBufferList(CMSampleBufferRef _Nonnull sbuf, CFAllocatorRef _Nullable blockBufferStructureAllocator, CFAllocatorRef _Nullable blockBufferBlockAllocator, uint32_t flags, const AudioBufferList * _Nonnull bufferList) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Gives pointers to the audio in a buffer, and the object that keeps it.
extern OSStatus CMSampleBufferGetAudioBufferListWithRetainedBlockBuffer(CMSampleBufferRef _Nonnull sbuf, size_t * _Nullable bufferListSizeNeededOut, AudioBufferList * _Nullable bufferListOut, size_t bufferListSize, CFAllocatorRef _Nullable blockBufferStructureAllocator, CFAllocatorRef _Nullable blockBufferBlockAllocator, uint32_t flags, __attribute__((cf_returns_retained)) CMBlockBufferRef _Nullable * _Nullable blockBufferOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Copies the description of each packet of audio.
extern OSStatus CMSampleBufferGetAudioStreamPacketDescriptions(CMSampleBufferRef _Nonnull sbuf, size_t packetDescriptionsSize, AudioStreamPacketDescription * _Nullable packetDescriptionsOut, size_t * _Nullable packetDescriptionsSizeNeededOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Gives a pointer to the descriptions of the packets of audio.
extern OSStatus CMSampleBufferGetAudioStreamPacketDescriptionsPtr(CMSampleBufferRef _Nonnull sbuf, const AudioStreamPacketDescription * _Nullable * _Nullable packetDescriptionsPointerOut, size_t * _Nullable packetDescriptionsSizeOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Copies some frames of uncompressed audio to memory of the caller's.
extern OSStatus CMSampleBufferCopyPCMDataIntoAudioBufferList(CMSampleBufferRef _Nonnull sbuf, int32_t frameOffset, int32_t numFrames, AudioBufferList * _Nonnull bufferList) API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Tells that the data has come.
extern OSStatus CMSampleBufferSetDataReady(CMSampleBufferRef _Nonnull sbuf) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Whether the data has come.
extern Boolean CMSampleBufferDataIsReady(CMSampleBufferRef _Nonnull sbuf) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Tells that the data won't come.
extern OSStatus CMSampleBufferSetDataFailed(CMSampleBufferRef _Nonnull sbuf, OSStatus status) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Whether the data won't come, and why.
extern Boolean CMSampleBufferHasDataFailed(CMSampleBufferRef _Nonnull sbuf, OSStatus * _Nullable statusOut) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Has the program's function or block bring the data.
extern OSStatus CMSampleBufferMakeDataReady(CMSampleBufferRef _Nonnull sbuf) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Has a buffer be ready when another is.
extern OSStatus CMSampleBufferTrackDataReadiness(CMSampleBufferRef _Nonnull sbuf, CMSampleBufferRef _Nonnull sampleBufferToTrack) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Makes a buffer useless and calls its callback.
extern OSStatus CMSampleBufferInvalidate(CMSampleBufferRef _Nonnull sbuf) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Told that a buffer is made invalid.
typedef void (*CMSampleBufferInvalidateCallback)(CMSampleBufferRef _Nonnull, uint64_t) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Has a function called when a buffer is made invalid.
extern OSStatus CMSampleBufferSetInvalidateCallback(CMSampleBufferRef _Nonnull sbuf, CMSampleBufferInvalidateCallback _Nonnull invalidateCallback, uint64_t invalidateRefCon) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Told that a buffer is made invalid.
typedef void (^CMSampleBufferInvalidateHandler)(CMSampleBufferRef _Nonnull) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Has a block called when a buffer is made invalid.
extern OSStatus CMSampleBufferSetInvalidateHandler(CMSampleBufferRef _Nonnull sbuf, CMSampleBufferInvalidateHandler _Nonnull invalidateHandler) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Whether a buffer wasn't made invalid.
extern Boolean CMSampleBufferIsValid(CMSampleBufferRef _Nonnull sbuf) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Posted by a buffer whose data came.
extern const CFStringRef _Nonnull kCMSampleBufferNotification_DataBecameReady API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Posted by a buffer whose data won't come.
extern const CFStringRef _Nonnull kCMSampleBufferNotification_DataFailed API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Why the data won't come.
extern const CFStringRef _Nonnull kCMSampleBufferNotificationParameter_OSStatus API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Asks for no output until a buffer with a tag comes.
extern const CFStringRef _Nonnull kCMSampleBufferConduitNotification_InhibitOutputUntil API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the resume tag in a notification.
extern const CFStringRef _Nonnull kCMSampleBufferConduitNotificationParameter_ResumeTag API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Asks to drop what waits to be put out.
extern const CFStringRef _Nonnull kCMSampleBufferConduitNotification_ResetOutput API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Tells which times are put out next.
extern const CFStringRef _Nonnull kCMSampleBufferConduitNotification_UpcomingOutputPTSRangeChanged API_AVAILABLE(macos(10.7), ios(4.3), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the upcoming output PTS range may overlap queued output PTS range in a notification.
extern const CFStringRef _Nonnull kCMSampleBufferConduitNotificationParameter_UpcomingOutputPTSRangeMayOverlapQueuedOutputPTSRange API_AVAILABLE(macos(10.7), ios(4.3), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the min upcoming output PTS in a notification.
extern const CFStringRef _Nonnull kCMSampleBufferConduitNotificationParameter_MinUpcomingOutputPTS API_AVAILABLE(macos(10.7), ios(4.3), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the max upcoming output PTS in a notification.
extern const CFStringRef _Nonnull kCMSampleBufferConduitNotificationParameter_MaxUpcomingOutputPTS API_AVAILABLE(macos(10.8), ios(5.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Posted when a buffer that asked for it was used.
extern const CFStringRef _Nonnull kCMSampleBufferConsumerNotification_BufferConsumed API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// How many samples a buffer has.
extern CMItemCount CMSampleBufferGetNumSamples(CMSampleBufferRef _Nonnull sbuf) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// How long all samples last.
extern CMTime CMSampleBufferGetDuration(CMSampleBufferRef _Nonnull sbuf) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The first time at which a sample is shown.
extern CMTime CMSampleBufferGetPresentationTimeStamp(CMSampleBufferRef _Nonnull sbuf) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// When the first sample is decoded.
extern CMTime CMSampleBufferGetDecodeTimeStamp(CMSampleBufferRef _Nonnull sbuf) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// How long the samples last after trimming, at their speed.
extern CMTime CMSampleBufferGetOutputDuration(CMSampleBufferRef _Nonnull sbuf) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// When the samples are shown after trimming, or when the program said.
extern CMTime CMSampleBufferGetOutputPresentationTimeStamp(CMSampleBufferRef _Nonnull sbuf) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Sets when the samples are shown.
extern OSStatus CMSampleBufferSetOutputPresentationTimeStamp(CMSampleBufferRef _Nonnull sbuf, CMTime outputPresentationTimeStamp) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// When the samples are decoded, moved like the time they are shown.
extern CMTime CMSampleBufferGetOutputDecodeTimeStamp(CMSampleBufferRef _Nonnull sbuf) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Copies the times of all samples, or the one entry for them all.
extern OSStatus CMSampleBufferGetSampleTimingInfoArray(CMSampleBufferRef _Nonnull sbuf, CMItemCount numSampleTimingEntries, CMSampleTimingInfo * _Nullable timingArrayOut, CMItemCount * _Nullable timingArrayEntriesNeededOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Copies the times of all samples after trimming.
extern OSStatus CMSampleBufferGetOutputSampleTimingInfoArray(CMSampleBufferRef _Nonnull sbuf, CMItemCount timingArrayEntries, CMSampleTimingInfo * _Nullable timingArrayOut, CMItemCount * _Nullable timingArrayEntriesNeededOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The times of one sample.
extern OSStatus CMSampleBufferGetSampleTimingInfo(CMSampleBufferRef _Nonnull sbuf, CMItemIndex sampleIndex, CMSampleTimingInfo * _Nonnull timingInfoOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Copies the sizes of all samples, or the one entry for them all.
extern OSStatus CMSampleBufferGetSampleSizeArray(CMSampleBufferRef _Nonnull sbuf, CMItemCount sizeArrayEntries, size_t * _Nullable sizeArrayOut, CMItemCount * _Nullable sizeArrayEntriesNeededOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// How many bytes a sample has.
extern size_t CMSampleBufferGetSampleSize(CMSampleBufferRef _Nonnull sbuf, CMItemIndex sampleIndex) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// How many bytes all samples have.
extern size_t CMSampleBufferGetTotalSampleSize(CMSampleBufferRef _Nonnull sbuf) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// What the samples are like.
extern CMFormatDescriptionRef _Nullable CMSampleBufferGetFormatDescription(CMSampleBufferRef _Nonnull sbuf) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// A dictionary for each sample, which the program may change.
extern CFArrayRef _Nullable CMSampleBufferGetSampleAttachmentsArray(CMSampleBufferRef _Nonnull sbuf, Boolean createIfNecessary) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The attachment of a sample: not sync.
extern const CFStringRef _Nonnull kCMSampleAttachmentKey_NotSync API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The attachment of a sample: partial sync.
extern const CFStringRef _Nonnull kCMSampleAttachmentKey_PartialSync API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The attachment of a sample: has redundant coding.
extern const CFStringRef _Nonnull kCMSampleAttachmentKey_HasRedundantCoding API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The attachment of a sample: is depended on by others.
extern const CFStringRef _Nonnull kCMSampleAttachmentKey_IsDependedOnByOthers API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The attachment of a sample: depends on others.
extern const CFStringRef _Nonnull kCMSampleAttachmentKey_DependsOnOthers API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The attachment of a sample: earlier display times allowed.
extern const CFStringRef _Nonnull kCMSampleAttachmentKey_EarlierDisplayTimesAllowed API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The attachment of a sample: display immediately.
extern const CFStringRef _Nonnull kCMSampleAttachmentKey_DisplayImmediately API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The attachment of a sample: do not display.
extern const CFStringRef _Nonnull kCMSampleAttachmentKey_DoNotDisplay API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The attachment of a sample buffer: reset decoder before decoding.
extern const CFStringRef _Nonnull kCMSampleBufferAttachmentKey_ResetDecoderBeforeDecoding API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The attachment of a sample buffer: drain after decoding.
extern const CFStringRef _Nonnull kCMSampleBufferAttachmentKey_DrainAfterDecoding API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The attachment of a sample buffer: post notification when consumed.
extern const CFStringRef _Nonnull kCMSampleBufferAttachmentKey_PostNotificationWhenConsumed API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The attachment of a sample buffer: resume output.
extern const CFStringRef _Nonnull kCMSampleBufferAttachmentKey_ResumeOutput API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The attachment of a sample: HEVC temporal level info.
extern const CFStringRef _Nonnull kCMSampleAttachmentKey_HEVCTemporalLevelInfo API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(6.0), visionos(1.0));
/// The name of the temporal level of a temporal level.
extern const CFStringRef _Nonnull kCMHEVCTemporalLevelInfoKey_TemporalLevel API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(6.0), visionos(1.0));
/// The name of the profile space of a temporal level.
extern const CFStringRef _Nonnull kCMHEVCTemporalLevelInfoKey_ProfileSpace API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(6.0), visionos(1.0));
/// The name of the tier flag of a temporal level.
extern const CFStringRef _Nonnull kCMHEVCTemporalLevelInfoKey_TierFlag API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(6.0), visionos(1.0));
/// The name of the profile index of a temporal level.
extern const CFStringRef _Nonnull kCMHEVCTemporalLevelInfoKey_ProfileIndex API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(6.0), visionos(1.0));
/// The name of the profile compatibility flags of a temporal level.
extern const CFStringRef _Nonnull kCMHEVCTemporalLevelInfoKey_ProfileCompatibilityFlags API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(6.0), visionos(1.0));
/// The name of the constraint indicator flags of a temporal level.
extern const CFStringRef _Nonnull kCMHEVCTemporalLevelInfoKey_ConstraintIndicatorFlags API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(6.0), visionos(1.0));
/// The name of the level index of a temporal level.
extern const CFStringRef _Nonnull kCMHEVCTemporalLevelInfoKey_LevelIndex API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(6.0), visionos(1.0));
/// The attachment of a sample: HEVC temporal sub layer access.
extern const CFStringRef _Nonnull kCMSampleAttachmentKey_HEVCTemporalSubLayerAccess API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(6.0), visionos(1.0));
/// The attachment of a sample: HEVC stepwise temporal sub layer access.
extern const CFStringRef _Nonnull kCMSampleAttachmentKey_HEVCStepwiseTemporalSubLayerAccess API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(6.0), visionos(1.0));
/// The attachment of a sample: HEVC sync sample NAL unit type.
extern const CFStringRef _Nonnull kCMSampleAttachmentKey_HEVCSyncSampleNALUnitType API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(6.0), visionos(1.0));
/// The attachment of a sample: audio independent sample decoder refresh count.
extern const CFStringRef _Nonnull kCMSampleAttachmentKey_AudioIndependentSampleDecoderRefreshCount API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0), visionos(1.0));
/// The attachment of a sample buffer: transition ID.
extern const CFStringRef _Nonnull kCMSampleBufferAttachmentKey_TransitionID API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The attachment of a sample buffer: trim duration at start.
extern const CFStringRef _Nonnull kCMSampleBufferAttachmentKey_TrimDurationAtStart API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The attachment of a sample buffer: trim duration at end.
extern const CFStringRef _Nonnull kCMSampleBufferAttachmentKey_TrimDurationAtEnd API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The attachment of a sample buffer: speed multiplier.
extern const CFStringRef _Nonnull kCMSampleBufferAttachmentKey_SpeedMultiplier API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The attachment of a sample buffer: reverse.
extern const CFStringRef _Nonnull kCMSampleBufferAttachmentKey_Reverse API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The attachment of a sample buffer: fill discontinuities with silence.
extern const CFStringRef _Nonnull kCMSampleBufferAttachmentKey_FillDiscontinuitiesWithSilence API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The attachment of a sample buffer: empty media.
extern const CFStringRef _Nonnull kCMSampleBufferAttachmentKey_EmptyMedia API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The attachment of a sample buffer: permanent empty media.
extern const CFStringRef _Nonnull kCMSampleBufferAttachmentKey_PermanentEmptyMedia API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The attachment of a sample buffer: display empty media immediately.
extern const CFStringRef _Nonnull kCMSampleBufferAttachmentKey_DisplayEmptyMediaImmediately API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The attachment of a sample buffer: ends previous sample duration.
extern const CFStringRef _Nonnull kCMSampleBufferAttachmentKey_EndsPreviousSampleDuration API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The attachment of a sample buffer: sample reference URL.
extern const CFStringRef _Nonnull kCMSampleBufferAttachmentKey_SampleReferenceURL API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The attachment of a sample buffer: sample reference byte offset.
extern const CFStringRef _Nonnull kCMSampleBufferAttachmentKey_SampleReferenceByteOffset API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The attachment of a sample buffer: gradual decoder refresh.
extern const CFStringRef _Nonnull kCMSampleBufferAttachmentKey_GradualDecoderRefresh API_AVAILABLE(macos(10.7), ios(4.3), tvos(9.0), watchos(6.0), visionos(1.0));
/// The attachment of a sample buffer: dropped frame reason.
extern const CFStringRef _Nonnull kCMSampleBufferAttachmentKey_DroppedFrameReason API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// A frame was dropped: frame was late.
extern const CFStringRef _Nonnull kCMSampleBufferDroppedFrameReason_FrameWasLate API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// A frame was dropped: out of buffers.
extern const CFStringRef _Nonnull kCMSampleBufferDroppedFrameReason_OutOfBuffers API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// A frame was dropped: discontinuity.
extern const CFStringRef _Nonnull kCMSampleBufferDroppedFrameReason_Discontinuity API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The attachment of a sample buffer: dropped frame reason info.
extern const CFStringRef _Nonnull kCMSampleBufferAttachmentKey_DroppedFrameReasonInfo API_AVAILABLE(macos(10.10), ios(7.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// More on a dropped frame: camera mode switch.
extern const CFStringRef _Nonnull kCMSampleBufferDroppedFrameReasonInfo_CameraModeSwitch API_AVAILABLE(macos(10.10), ios(7.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The attachment of a sample buffer: still image lens stabilization info.
extern const CFStringRef _Nonnull kCMSampleBufferAttachmentKey_StillImageLensStabilizationInfo API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The lens stabilization was active.
extern const CFStringRef _Nonnull kCMSampleBufferLensStabilizationInfo_Active API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The lens stabilization was out of range.
extern const CFStringRef _Nonnull kCMSampleBufferLensStabilizationInfo_OutOfRange API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The lens stabilization was unavailable.
extern const CFStringRef _Nonnull kCMSampleBufferLensStabilizationInfo_Unavailable API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The lens stabilization was off.
extern const CFStringRef _Nonnull kCMSampleBufferLensStabilizationInfo_Off API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The attachment of a sample buffer: camera intrinsic matrix.
extern const CFStringRef _Nonnull kCMSampleBufferAttachmentKey_CameraIntrinsicMatrix API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(6.0), visionos(1.0));
/// The attachment of a sample buffer: force key frame.
extern const CFStringRef _Nonnull kCMSampleBufferAttachmentKey_ForceKeyFrame API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The attachment of a sample: cryptor subsample auxiliary data.
extern const CFStringRef _Nonnull kCMSampleAttachmentKey_CryptorSubsampleAuxiliaryData API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
/// The attachment of a sample: HDR10 plus per frame data.
extern const CFStringRef _Nonnull kCMSampleAttachmentKey_HDR10PlusPerFrameData API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), watchos(9.0), visionos(1.0));
/// The attachment of a sample: SMPTE ST 2094 50 data.
extern const CFStringRef _Nonnull kCMSampleAttachmentKey_SMPTE_ST_2094_50Data API_AVAILABLE(macos(27.3), ios(27.3), tvos(27.3), watchos(27.3), visionos(27.3));
/// The attachment of a sample: post decode processing metadata.
extern const CFStringRef kCMSampleAttachmentKey_PostDecodeProcessingMetadata API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, watchos, tvos, visionos);
/// Calls a function with each sample in a buffer of its own.
extern OSStatus CMSampleBufferCallForEachSample(CMSampleBufferRef _Nonnull sbuf, __attribute__((noescape)) OSStatus (*callback)(CMSampleBufferRef _Nonnull, CMItemCount, void * _Nullable), void * _Nullable refcon) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Calls a block with each sample in a buffer of its own.
extern OSStatus CMSampleBufferCallBlockForEachSample(CMSampleBufferRef _Nonnull sbuf, __attribute__((noescape)) OSStatus (^handler)(CMSampleBufferRef _Nonnull, CMItemCount)) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));

#ifdef __cplusplus
}
#endif

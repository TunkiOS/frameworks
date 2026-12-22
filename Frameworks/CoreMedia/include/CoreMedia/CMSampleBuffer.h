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
    kCMSampleBufferError_AllocationFailed = -12730,
    kCMSampleBufferError_RequiredParameterMissing = -12731,
    kCMSampleBufferError_AlreadyHasDataBuffer = -12732,
    kCMSampleBufferError_BufferNotReady = -12733,
    kCMSampleBufferError_SampleIndexOutOfRange = -12734,
    kCMSampleBufferError_BufferHasNoSampleSizes = -12735,
    kCMSampleBufferError_BufferHasNoSampleTimingInfo = -12736,
    kCMSampleBufferError_ArrayTooSmall = -12737,
    kCMSampleBufferError_InvalidEntryCount = -12738,
    kCMSampleBufferError_CannotSubdivide = -12739,
    kCMSampleBufferError_SampleTimingInfoInvalid = -12740,
    kCMSampleBufferError_InvalidMediaTypeForOperation = -12741,
    kCMSampleBufferError_InvalidSampleData = -12742,
    kCMSampleBufferError_InvalidMediaFormat = -12743,
    kCMSampleBufferError_Invalidated = -12744,
    kCMSampleBufferError_DataFailed = -16750,
    kCMSampleBufferError_DataCanceled = -16751
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    kCMSampleBufferError_AllocationFailed = -12730,
    kCMSampleBufferError_RequiredParameterMissing = -12731,
    kCMSampleBufferError_AlreadyHasDataBuffer = -12732,
    kCMSampleBufferError_BufferNotReady = -12733,
    kCMSampleBufferError_SampleIndexOutOfRange = -12734,
    kCMSampleBufferError_BufferHasNoSampleSizes = -12735,
    kCMSampleBufferError_BufferHasNoSampleTimingInfo = -12736,
    kCMSampleBufferError_ArrayTooSmall = -12737,
    kCMSampleBufferError_InvalidEntryCount = -12738,
    kCMSampleBufferError_CannotSubdivide = -12739,
    kCMSampleBufferError_SampleTimingInfoInvalid = -12740,
    kCMSampleBufferError_InvalidMediaTypeForOperation = -12741,
    kCMSampleBufferError_InvalidSampleData = -12742,
    kCMSampleBufferError_InvalidMediaFormat = -12743,
    kCMSampleBufferError_Invalidated = -12744,
    kCMSampleBufferError_DataFailed = -16750,
    kCMSampleBufferError_DataCanceled = -16751
};
#endif
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) : uint32_t {
    kCMSampleBufferFlag_AudioBufferList_Assure16ByteAlignment = (1L << 0)
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    kCMSampleBufferFlag_AudioBufferList_Assure16ByteAlignment = (1L << 0)
};
#endif
struct __attribute__((objc_bridge(id))) opaqueCMSampleBuffer;
typedef struct opaqueCMSampleBuffer *CMSampleBufferRef API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));

#pragma pack(push, 4)
typedef struct {
    CMTime duration;
    CMTime presentationTimeStamp;
    CMTime decodeTimeStamp;
} CMSampleTimingInfo API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
#pragma pack(pop)
extern const CMSampleTimingInfo kCMTimingInfoInvalid API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
typedef OSStatus (*CMSampleBufferMakeDataReadyCallback)(CMSampleBufferRef _Nonnull, void * _Nullable) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
typedef OSStatus (^CMSampleBufferMakeDataReadyHandler)(CMSampleBufferRef _Nonnull) API_AVAILABLE(macos(10.14.4), ios(12.2), tvos(12.2), watchos(6.0), visionos(1.0));
extern OSStatus CMSampleBufferCreate(CFAllocatorRef _Nullable allocator, CMBlockBufferRef _Nullable dataBuffer, Boolean dataReady, CMSampleBufferMakeDataReadyCallback _Nullable makeDataReadyCallback, void * _Nullable makeDataReadyRefcon, CMFormatDescriptionRef _Nullable formatDescription, CMItemCount numSamples, CMItemCount numSampleTimingEntries, const CMSampleTimingInfo * _Nullable sampleTimingArray, CMItemCount numSampleSizeEntries, const size_t * _Nullable sampleSizeArray, __attribute__((cf_returns_retained)) CMSampleBufferRef _Nullable * _Nonnull sampleBufferOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
OSStatus CMSampleBufferCreateWithMakeDataReadyHandler(CFAllocatorRef _Nullable allocator, CMBlockBufferRef _Nullable dataBuffer, Boolean dataReady, CMFormatDescriptionRef _Nullable formatDescription, CMItemCount numSamples, CMItemCount numSampleTimingEntries, const CMSampleTimingInfo * _Nullable sampleTimingArray, CMItemCount numSampleSizeEntries, const size_t * _Nullable sampleSizeArray, __attribute__((cf_returns_retained)) CMSampleBufferRef _Nullable * _Nonnull sampleBufferOut, CMSampleBufferMakeDataReadyHandler _Nullable makeDataReadyHandler) API_AVAILABLE(macos(10.14.4), ios(12.2), tvos(12.2), watchos(6.0), visionos(1.0));
extern OSStatus CMSampleBufferCreateReady(CFAllocatorRef _Nullable allocator, CMBlockBufferRef _Nullable dataBuffer, CMFormatDescriptionRef _Nullable formatDescription, CMItemCount numSamples, CMItemCount numSampleTimingEntries, const CMSampleTimingInfo * _Nullable sampleTimingArray, CMItemCount numSampleSizeEntries, const size_t * _Nullable sampleSizeArray, __attribute__((cf_returns_retained)) CMSampleBufferRef _Nullable * _Nonnull sampleBufferOut) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMAudioSampleBufferCreateWithPacketDescriptions(CFAllocatorRef _Nullable allocator, CMBlockBufferRef _Nullable dataBuffer, Boolean dataReady, CMSampleBufferMakeDataReadyCallback _Nullable makeDataReadyCallback, void * _Nullable makeDataReadyRefcon, CMFormatDescriptionRef _Nonnull formatDescription, CMItemCount numSamples, CMTime presentationTimeStamp, const AudioStreamPacketDescription * _Nullable packetDescriptions, __attribute__((cf_returns_retained)) CMSampleBufferRef _Nullable * _Nonnull sampleBufferOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMAudioSampleBufferCreateWithPacketDescriptionsAndMakeDataReadyHandler(CFAllocatorRef _Nullable allocator, CMBlockBufferRef _Nullable dataBuffer, Boolean dataReady, CMFormatDescriptionRef _Nonnull formatDescription, CMItemCount numSamples, CMTime presentationTimeStamp, const AudioStreamPacketDescription * _Nullable packetDescriptions, __attribute__((cf_returns_retained)) CMSampleBufferRef _Nullable * _Nonnull sampleBufferOut, CMSampleBufferMakeDataReadyHandler _Nullable makeDataReadyHandler) API_AVAILABLE(macos(10.14.4), ios(12.2), tvos(12.2), watchos(6.0), visionos(1.0));
extern OSStatus CMAudioSampleBufferCreateReadyWithPacketDescriptions(CFAllocatorRef _Nullable allocator, CMBlockBufferRef _Nonnull dataBuffer, CMFormatDescriptionRef _Nonnull formatDescription, CMItemCount numSamples, CMTime presentationTimeStamp, const AudioStreamPacketDescription * _Nullable packetDescriptions, __attribute__((cf_returns_retained)) CMSampleBufferRef _Nullable * _Nonnull sampleBufferOut) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMSampleBufferCreateForImageBuffer(CFAllocatorRef _Nullable allocator, CVImageBufferRef _Nonnull imageBuffer, Boolean dataReady, CMSampleBufferMakeDataReadyCallback _Nullable makeDataReadyCallback, void * _Nullable makeDataReadyRefcon, CMVideoFormatDescriptionRef _Nonnull formatDescription, const CMSampleTimingInfo * _Nonnull sampleTiming, __attribute__((cf_returns_retained)) CMSampleBufferRef _Nullable * _Nonnull sampleBufferOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMSampleBufferCreateForImageBufferWithMakeDataReadyHandler(CFAllocatorRef _Nullable allocator, CVImageBufferRef _Nonnull imageBuffer, Boolean dataReady, CMVideoFormatDescriptionRef _Nonnull formatDescription, const CMSampleTimingInfo * _Nonnull sampleTiming, __attribute__((cf_returns_retained)) CMSampleBufferRef _Nullable * _Nonnull sampleBufferOut, CMSampleBufferMakeDataReadyHandler _Nullable makeDataReadyHandler) API_AVAILABLE(macos(10.14.4), ios(12.2), tvos(12.2), watchos(6.0), visionos(1.0));
extern OSStatus CMSampleBufferCreateReadyWithImageBuffer(CFAllocatorRef _Nullable allocator, CVImageBufferRef _Nonnull imageBuffer, CMVideoFormatDescriptionRef _Nonnull formatDescription, const CMSampleTimingInfo * _Nonnull sampleTiming, __attribute__((cf_returns_retained)) CMSampleBufferRef _Nullable * _Nonnull sampleBufferOut) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMSampleBufferCreateCopy(CFAllocatorRef _Nullable allocator, CMSampleBufferRef _Nonnull sbuf, __attribute__((cf_returns_retained)) CMSampleBufferRef _Nullable * _Nonnull sampleBufferOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMSampleBufferCreateCopyWithNewTiming(CFAllocatorRef _Nullable allocator, CMSampleBufferRef _Nonnull originalSBuf, CMItemCount numSampleTimingEntries, const CMSampleTimingInfo * _Nullable sampleTimingArray, __attribute__((cf_returns_retained)) CMSampleBufferRef _Nullable * _Nonnull sampleBufferOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMSampleBufferCopySampleBufferForRange(CFAllocatorRef _Nullable allocator, CMSampleBufferRef _Nonnull sbuf, CFRange sampleRange, __attribute__((cf_returns_retained)) CMSampleBufferRef _Nullable * _Nonnull sampleBufferOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CFTypeID CMSampleBufferGetTypeID(void) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMSampleBufferSetDataBuffer(CMSampleBufferRef _Nonnull sbuf, CMBlockBufferRef _Nonnull dataBuffer) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CMBlockBufferRef _Nullable CMSampleBufferGetDataBuffer(CMSampleBufferRef _Nonnull sbuf) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CVImageBufferRef _Nullable CMSampleBufferGetImageBuffer(CMSampleBufferRef _Nonnull sbuf) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMSampleBufferSetDataBufferFromAudioBufferList(CMSampleBufferRef _Nonnull sbuf, CFAllocatorRef _Nullable blockBufferStructureAllocator, CFAllocatorRef _Nullable blockBufferBlockAllocator, uint32_t flags, const AudioBufferList * _Nonnull bufferList) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMSampleBufferGetAudioBufferListWithRetainedBlockBuffer(CMSampleBufferRef _Nonnull sbuf, size_t * _Nullable bufferListSizeNeededOut, AudioBufferList * _Nullable bufferListOut, size_t bufferListSize, CFAllocatorRef _Nullable blockBufferStructureAllocator, CFAllocatorRef _Nullable blockBufferBlockAllocator, uint32_t flags, __attribute__((cf_returns_retained)) CMBlockBufferRef _Nullable * _Nullable blockBufferOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMSampleBufferGetAudioStreamPacketDescriptions(CMSampleBufferRef _Nonnull sbuf, size_t packetDescriptionsSize, AudioStreamPacketDescription * _Nullable packetDescriptionsOut, size_t * _Nullable packetDescriptionsSizeNeededOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMSampleBufferGetAudioStreamPacketDescriptionsPtr(CMSampleBufferRef _Nonnull sbuf, const AudioStreamPacketDescription * _Nullable * _Nullable packetDescriptionsPointerOut, size_t * _Nullable packetDescriptionsSizeOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMSampleBufferCopyPCMDataIntoAudioBufferList(CMSampleBufferRef _Nonnull sbuf, int32_t frameOffset, int32_t numFrames, AudioBufferList * _Nonnull bufferList) API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMSampleBufferSetDataReady(CMSampleBufferRef _Nonnull sbuf) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern Boolean CMSampleBufferDataIsReady(CMSampleBufferRef _Nonnull sbuf) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMSampleBufferSetDataFailed(CMSampleBufferRef _Nonnull sbuf, OSStatus status) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern Boolean CMSampleBufferHasDataFailed(CMSampleBufferRef _Nonnull sbuf, OSStatus * _Nullable statusOut) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMSampleBufferMakeDataReady(CMSampleBufferRef _Nonnull sbuf) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMSampleBufferTrackDataReadiness(CMSampleBufferRef _Nonnull sbuf, CMSampleBufferRef _Nonnull sampleBufferToTrack) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMSampleBufferInvalidate(CMSampleBufferRef _Nonnull sbuf) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
typedef void (*CMSampleBufferInvalidateCallback)(CMSampleBufferRef _Nonnull, uint64_t) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMSampleBufferSetInvalidateCallback(CMSampleBufferRef _Nonnull sbuf, CMSampleBufferInvalidateCallback _Nonnull invalidateCallback, uint64_t invalidateRefCon) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
typedef void (^CMSampleBufferInvalidateHandler)(CMSampleBufferRef _Nonnull) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMSampleBufferSetInvalidateHandler(CMSampleBufferRef _Nonnull sbuf, CMSampleBufferInvalidateHandler _Nonnull invalidateHandler) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern Boolean CMSampleBufferIsValid(CMSampleBufferRef _Nonnull sbuf) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleBufferNotification_DataBecameReady API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleBufferNotification_DataFailed API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleBufferNotificationParameter_OSStatus API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleBufferConduitNotification_InhibitOutputUntil API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleBufferConduitNotificationParameter_ResumeTag API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleBufferConduitNotification_ResetOutput API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleBufferConduitNotification_UpcomingOutputPTSRangeChanged API_AVAILABLE(macos(10.7), ios(4.3), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleBufferConduitNotificationParameter_UpcomingOutputPTSRangeMayOverlapQueuedOutputPTSRange API_AVAILABLE(macos(10.7), ios(4.3), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleBufferConduitNotificationParameter_MinUpcomingOutputPTS API_AVAILABLE(macos(10.7), ios(4.3), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleBufferConduitNotificationParameter_MaxUpcomingOutputPTS API_AVAILABLE(macos(10.8), ios(5.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleBufferConsumerNotification_BufferConsumed API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CMItemCount CMSampleBufferGetNumSamples(CMSampleBufferRef _Nonnull sbuf) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CMTime CMSampleBufferGetDuration(CMSampleBufferRef _Nonnull sbuf) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CMTime CMSampleBufferGetPresentationTimeStamp(CMSampleBufferRef _Nonnull sbuf) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CMTime CMSampleBufferGetDecodeTimeStamp(CMSampleBufferRef _Nonnull sbuf) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CMTime CMSampleBufferGetOutputDuration(CMSampleBufferRef _Nonnull sbuf) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CMTime CMSampleBufferGetOutputPresentationTimeStamp(CMSampleBufferRef _Nonnull sbuf) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMSampleBufferSetOutputPresentationTimeStamp(CMSampleBufferRef _Nonnull sbuf, CMTime outputPresentationTimeStamp) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CMTime CMSampleBufferGetOutputDecodeTimeStamp(CMSampleBufferRef _Nonnull sbuf) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMSampleBufferGetSampleTimingInfoArray(CMSampleBufferRef _Nonnull sbuf, CMItemCount numSampleTimingEntries, CMSampleTimingInfo * _Nullable timingArrayOut, CMItemCount * _Nullable timingArrayEntriesNeededOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMSampleBufferGetOutputSampleTimingInfoArray(CMSampleBufferRef _Nonnull sbuf, CMItemCount timingArrayEntries, CMSampleTimingInfo * _Nullable timingArrayOut, CMItemCount * _Nullable timingArrayEntriesNeededOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMSampleBufferGetSampleTimingInfo(CMSampleBufferRef _Nonnull sbuf, CMItemIndex sampleIndex, CMSampleTimingInfo * _Nonnull timingInfoOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMSampleBufferGetSampleSizeArray(CMSampleBufferRef _Nonnull sbuf, CMItemCount sizeArrayEntries, size_t * _Nullable sizeArrayOut, CMItemCount * _Nullable sizeArrayEntriesNeededOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern size_t CMSampleBufferGetSampleSize(CMSampleBufferRef _Nonnull sbuf, CMItemIndex sampleIndex) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern size_t CMSampleBufferGetTotalSampleSize(CMSampleBufferRef _Nonnull sbuf) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CMFormatDescriptionRef _Nullable CMSampleBufferGetFormatDescription(CMSampleBufferRef _Nonnull sbuf) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CFArrayRef _Nullable CMSampleBufferGetSampleAttachmentsArray(CMSampleBufferRef _Nonnull sbuf, Boolean createIfNecessary) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleAttachmentKey_NotSync API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleAttachmentKey_PartialSync API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleAttachmentKey_HasRedundantCoding API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleAttachmentKey_IsDependedOnByOthers API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleAttachmentKey_DependsOnOthers API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleAttachmentKey_EarlierDisplayTimesAllowed API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleAttachmentKey_DisplayImmediately API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleAttachmentKey_DoNotDisplay API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleBufferAttachmentKey_ResetDecoderBeforeDecoding API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleBufferAttachmentKey_DrainAfterDecoding API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleBufferAttachmentKey_PostNotificationWhenConsumed API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleBufferAttachmentKey_ResumeOutput API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleAttachmentKey_HEVCTemporalLevelInfo API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMHEVCTemporalLevelInfoKey_TemporalLevel API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMHEVCTemporalLevelInfoKey_ProfileSpace API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMHEVCTemporalLevelInfoKey_TierFlag API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMHEVCTemporalLevelInfoKey_ProfileIndex API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMHEVCTemporalLevelInfoKey_ProfileCompatibilityFlags API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMHEVCTemporalLevelInfoKey_ConstraintIndicatorFlags API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMHEVCTemporalLevelInfoKey_LevelIndex API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleAttachmentKey_HEVCTemporalSubLayerAccess API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleAttachmentKey_HEVCStepwiseTemporalSubLayerAccess API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleAttachmentKey_HEVCSyncSampleNALUnitType API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleAttachmentKey_AudioIndependentSampleDecoderRefreshCount API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleBufferAttachmentKey_TransitionID API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleBufferAttachmentKey_TrimDurationAtStart API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleBufferAttachmentKey_TrimDurationAtEnd API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleBufferAttachmentKey_SpeedMultiplier API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleBufferAttachmentKey_Reverse API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleBufferAttachmentKey_FillDiscontinuitiesWithSilence API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleBufferAttachmentKey_EmptyMedia API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleBufferAttachmentKey_PermanentEmptyMedia API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleBufferAttachmentKey_DisplayEmptyMediaImmediately API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleBufferAttachmentKey_EndsPreviousSampleDuration API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleBufferAttachmentKey_SampleReferenceURL API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleBufferAttachmentKey_SampleReferenceByteOffset API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleBufferAttachmentKey_GradualDecoderRefresh API_AVAILABLE(macos(10.7), ios(4.3), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleBufferAttachmentKey_DroppedFrameReason API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleBufferDroppedFrameReason_FrameWasLate API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleBufferDroppedFrameReason_OutOfBuffers API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleBufferDroppedFrameReason_Discontinuity API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleBufferAttachmentKey_DroppedFrameReasonInfo API_AVAILABLE(macos(10.10), ios(7.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleBufferDroppedFrameReasonInfo_CameraModeSwitch API_AVAILABLE(macos(10.10), ios(7.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleBufferAttachmentKey_StillImageLensStabilizationInfo API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleBufferLensStabilizationInfo_Active API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleBufferLensStabilizationInfo_OutOfRange API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleBufferLensStabilizationInfo_Unavailable API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleBufferLensStabilizationInfo_Off API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleBufferAttachmentKey_CameraIntrinsicMatrix API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleBufferAttachmentKey_ForceKeyFrame API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleAttachmentKey_CryptorSubsampleAuxiliaryData API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleAttachmentKey_HDR10PlusPerFrameData API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), watchos(9.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMSampleAttachmentKey_SMPTE_ST_2094_50Data API_AVAILABLE(macos(27.3), ios(27.3), tvos(27.3), watchos(27.3), visionos(27.3));
extern const CFStringRef kCMSampleAttachmentKey_PostDecodeProcessingMetadata API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, watchos, tvos, visionos);
extern OSStatus CMSampleBufferCallForEachSample(CMSampleBufferRef _Nonnull sbuf, __attribute__((noescape)) OSStatus (*callback)(CMSampleBufferRef _Nonnull, CMItemCount, void * _Nullable), void * _Nullable refcon) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMSampleBufferCallBlockForEachSample(CMSampleBufferRef _Nonnull sbuf, __attribute__((noescape)) OSStatus (^handler)(CMSampleBufferRef _Nonnull, CMItemCount)) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));

#ifdef __cplusplus
}
#endif

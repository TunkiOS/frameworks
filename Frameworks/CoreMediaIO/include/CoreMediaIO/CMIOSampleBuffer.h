#pragma once
#include <os/availability.h>
#include <CoreFoundation/CFString.h>
#include <CoreMedia/CMSampleBuffer.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kCMIOSampleBufferNoDiscontinuities = 0,
    kCMIOSampleBufferDiscontinuityFlag_UnknownDiscontinuity = (1L << 0),
    kCMIOSampleBufferDiscontinuityFlag_TimecodeDiscontinuity = (1L << 1),
    kCMIOSampleBufferDiscontinuityFlag_PacketError = (1L << 2),
    kCMIOSampleBufferDiscontinuityFlag_StreamDiscontinuity = (1L << 3),
    kCMIOSampleBufferDiscontinuityFlag_MalformedData = (1L << 4),
    kCMIOSampleBufferDiscontinuityFlag_DataWasFlushed = (1L << 5),
    kCMIOSampleBufferDiscontinuityFlag_DataWasDropped = (1L << 6),
    kCMIOSampleBufferDiscontinuityFlag_BufferOverrun = (1L << 7),
    kCMIOSampleBufferDiscontinuityFlag_DiscontinuityInDTS = (1L << 8),
    kCMIOSampleBufferDiscontinuityFlag_RelatedToDiscontinuity = (1L << 9),
    kCMIOSampleBufferDiscontinuityFlag_ClientSyncDiscontinuity = (1L << 10),
    kCMIOSampleBufferDiscontinuityFlag_TrickPlay = (1L << 11),
    kCMIOSampleBufferDiscontinuityFlag_NoDataMarker = (1L << 12),
    kCMIOSampleBufferDiscontinuityFlag_DataFormatChanged = (1L << 13),
    kCMIOSampleBufferDiscontinuityFlag_TimingReferenceJumped = (1L << 14),
    kCMIOSampleBufferDiscontinuityFlag_DurationWasExtended = (1L << 15),
    kCMIOSampleBufferDiscontinuityFlag_SleepWakeCycle = (1L << 16),
    kCMIOSampleBufferDiscontinuityFlag_CodecSettingsChanged = (1L << 17)
};

enum {
    kCMIOSampleBufferNoDataEvent_Unknown = 0,
    kCMIOSampleBufferNoDataEvent_NoMedia = 1,
    kCMIOSampleBufferNoDataEvent_DeviceDidNotSync = 2,
    kCMIOSampleBufferNoDataEvent_DeviceInWrongMode = 3,
    kCMIOSampleBufferNoDataEvent_ProcessingError = 4,
    kCMIOSampleBufferNoDataEvent_SleepWakeCycle = 5
};
extern CFStringRef kCMIOSampleBufferAttachmentKey_DiscontinuityFlags API_AVAILABLE(macos(10.7));
extern CFStringRef kCMIOSampleBufferAttachmentKey_SequenceNumber API_AVAILABLE(macos(10.7));
extern CFStringRef kCMIOSampleBufferAttachmentKey_HDV1_PackData API_AVAILABLE(macos(10.7));
extern CFStringRef kCMIOSampleBufferAttachmentKey_HDV2_VAUX API_AVAILABLE(macos(10.7));
extern CFStringRef kCMIOSampleBufferAttachmentKey_CAAudioTimeStamp API_AVAILABLE(macos(10.7));
extern CFStringRef kCMIOSampleBufferAttachmentKey_SMPTETime API_AVAILABLE(macos(10.7));
extern CFStringRef kCMIOSampleBufferAttachmentKey_NativeSMPTEFrameCount API_AVAILABLE(macos(10.7));
extern CFStringRef kCMIOSampleBufferAttachmentKey_NumberOfVideoFramesInBuffer API_AVAILABLE(macos(10.7));
extern CFStringRef kCMIOSampleBufferAttachmentKey_NumberOfVideoFramesInGOP API_AVAILABLE(macos(10.7));
extern CFStringRef kCMIOSampleBufferAttachmentKey_MuxedSourcePresentationTimeStamp API_AVAILABLE(macos(10.7));
extern CFStringRef kCMIOSampleBufferAttachmentKey_HostTime API_AVAILABLE(macos(10.7));
extern CFStringRef kCMIOSampleBufferAttachmentKey_RepeatedBufferContents API_AVAILABLE(macos(10.7));
extern CFStringRef kCMIOSampleBufferAttachmentKey_SourceAudioFormatDescription API_AVAILABLE(macos(10.7));
extern CFStringRef kCMIOSampleBufferAttachmentKey_PulldownCadenceInfo API_AVAILABLE(macos(10.7));
extern CFStringRef kCMIOSampleBufferAttachmentKey_ClosedCaptionSampleBuffer API_AVAILABLE(macos(10.7));
extern CFStringRef kCMIOSampleBufferAttachmentKey_ClientSequenceID API_AVAILABLE(macos(10.8));
extern CFStringRef kCMIOSampleBufferAttachmentKey_MouseAndKeyboardModifiers API_AVAILABLE(macos(10.8));
extern CFStringRef kCMIOSampleBufferAttachment_MouseAndKeyboardModifiersKey_CursorPositionX API_AVAILABLE(macos(10.8));
extern CFStringRef kCMIOSampleBufferAttachment_MouseAndKeyboardModifiersKey_CursorPositionY API_AVAILABLE(macos(10.8));
extern CFStringRef kCMIOSampleBufferAttachment_MouseAndKeyboardModifiersKey_MouseButtonState API_AVAILABLE(macos(10.8));
extern CFStringRef kCMIOSampleBufferAttachment_MouseAndKeyboardModifiersKey_CursorIsVisible API_AVAILABLE(macos(10.13));
extern CFStringRef kCMIOSampleBufferAttachment_MouseAndKeyboardModifiersKey_CursorFrameRect API_AVAILABLE(macos(10.13));
extern CFStringRef kCMIOSampleBufferAttachment_MouseAndKeyboardModifiersKey_CursorReference API_AVAILABLE(macos(10.13));
extern CFStringRef kCMIOSampleBufferAttachment_MouseAndKeyboardModifiersKey_CursorSeed API_AVAILABLE(macos(10.13));
extern CFStringRef kCMIOSampleBufferAttachment_MouseAndKeyboardModifiersKey_CursorScale API_AVAILABLE(macos(10.13));
extern CFStringRef kCMIOSampleBufferAttachment_MouseAndKeyboardModifiersKey_CursorIsDrawnInFramebuffer API_AVAILABLE(macos(10.14));
extern CFStringRef kCMIOSampleBufferAttachment_MouseAndKeyboardModifiersKey_KeyboardModifiers API_AVAILABLE(macos(10.8));
extern CFStringRef kCMIOSampleBufferAttachment_MouseAndKeyboardModifiersKey_KeyboardModifiersEvent API_AVAILABLE(macos(10.14));
extern CFStringRef kCMIOSampleBufferAttachmentKey_PixelBufferOverlaidByStaticImage API_AVAILABLE(macos(14.0));
extern CFStringRef kCMIOSampleBufferAttachmentKey_NoDataMarker API_AVAILABLE(macos(10.7));
extern CFStringRef kCMIOBlockBufferAttachmentKey_CVPixelBufferReference API_AVAILABLE(macos(10.7));
extern OSStatus CMIOSampleBufferCreate(CFAllocatorRef allocator, CMBlockBufferRef dataBuffer, CMFormatDescriptionRef formatDescription, UInt32 numSamples, UInt32 numSampleTimingEntries, const CMSampleTimingInfo *sampleTimingArray, UInt32 numSampleSizeEntries, const size_t *sampleSizeArray, UInt64 sequenceNumber, UInt32 discontinuityFlags, CMSampleBufferRef *sBufOut) API_AVAILABLE(macos(10.7));
extern OSStatus CMIOSampleBufferCreateForImageBuffer(CFAllocatorRef allocator, CVImageBufferRef imageBuffer, CMVideoFormatDescriptionRef formatDescription, const CMSampleTimingInfo *sampleTiming, UInt64 sequenceNumber, UInt32 discontinuityFlags, CMSampleBufferRef *sBufOut) API_AVAILABLE(macos(10.7));
extern OSStatus CMIOSampleBufferCreateNoDataMarker(CFAllocatorRef allocator, UInt32 noDataEvent, CMFormatDescriptionRef formatDescription, UInt64 sequenceNumber, UInt32 discontinuityFlags, CMSampleBufferRef *sBufOut) API_AVAILABLE(macos(10.7));
extern void CMIOSampleBufferSetSequenceNumber(CFAllocatorRef allocator, CMSampleBufferRef sbuf, UInt64 sequenceNumber) API_AVAILABLE(macos(10.7));
extern UInt64 CMIOSampleBufferGetSequenceNumber(CMSampleBufferRef sbuf) API_AVAILABLE(macos(10.7));
extern void CMIOSampleBufferSetDiscontinuityFlags(CFAllocatorRef allocator, CMSampleBufferRef sbuf, UInt32 discontinuityFlags) API_AVAILABLE(macos(10.7));
extern UInt32 CMIOSampleBufferGetDiscontinuityFlags(CMSampleBufferRef sbuf) API_AVAILABLE(macos(10.7));
extern OSStatus CMIOSampleBufferCopyNonRequiredAttachments(CMSampleBufferRef sourceSBuf, CMSampleBufferRef destSBuf, CMAttachmentMode attachmentMode) API_AVAILABLE(macos(10.7));
extern OSStatus CMIOSampleBufferCopySampleAttachments(CMSampleBufferRef sourceSBuf, CMSampleBufferRef destSBuf) API_AVAILABLE(macos(10.7));

#ifdef __cplusplus
}
#endif

// Placeholder bodies for what CoreMedia declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <CoreMedia/CoreMedia.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreAudio\"");
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"CoreVideo\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "CoreMedia: %s is not implemented\n", name);
    abort();
}

OSStatus CMAudioDeviceClockCreate(CFAllocatorRef _Nullable allocator, CFStringRef _Nullable deviceUID, CMClockRef _Nullable * _Nonnull clockOut) { Stop(__func__); }
OSStatus CMAudioDeviceClockCreateFromAudioDeviceID(CFAllocatorRef _Nullable allocator, AudioDeviceID deviceID, CMClockRef _Nullable * _Nonnull clockOut) { Stop(__func__); }
OSStatus CMAudioDeviceClockGetAudioDevice(CMClockRef _Nonnull clock, CFStringRef _Nullable * _Nullable deviceUIDOut, AudioDeviceID * _Nullable deviceIDOut, Boolean * _Nullable trackingDefaultDeviceOut) { Stop(__func__); }
OSStatus CMAudioDeviceClockSetAudioDeviceID(CMClockRef _Nonnull clock, AudioDeviceID deviceID) { Stop(__func__); }
OSStatus CMAudioDeviceClockSetAudioDeviceUID(CMClockRef _Nonnull clock, CFStringRef _Nullable deviceUID) { Stop(__func__); }
OSStatus CMAudioFormatDescriptionCopyAsBigEndianSoundDescriptionBlockBuffer(CFAllocatorRef _Nullable allocator, CMAudioFormatDescriptionRef _Nonnull audioFormatDescription, CMSoundDescriptionFlavor _Nullable flavor, CMBlockBufferRef _Nullable * _Nonnull blockBufferOut) { Stop(__func__); }
OSStatus CMAudioFormatDescriptionCreate(CFAllocatorRef _Nullable allocator, const AudioStreamBasicDescription * _Nonnull asbd, size_t layoutSize, const AudioChannelLayout * _Nullable layout, size_t magicCookieSize, const void * _Nullable magicCookie, CFDictionaryRef _Nullable extensions, CMAudioFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) { Stop(__func__); }
OSStatus CMAudioFormatDescriptionCreateFromBigEndianSoundDescriptionBlockBuffer(CFAllocatorRef _Nullable allocator, CMBlockBufferRef _Nonnull soundDescriptionBlockBuffer, CMSoundDescriptionFlavor _Nullable flavor, CMAudioFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) { Stop(__func__); }
OSStatus CMAudioFormatDescriptionCreateFromBigEndianSoundDescriptionData(CFAllocatorRef _Nullable allocator, const uint8_t * _Nonnull soundDescriptionData, size_t size, CMSoundDescriptionFlavor _Nullable flavor, CMAudioFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) { Stop(__func__); }
OSStatus CMAudioFormatDescriptionCreateSummary(CFAllocatorRef _Nullable allocator, CFArrayRef _Nonnull formatDescriptionArray, uint32_t flags, CMAudioFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) { Stop(__func__); }
Boolean CMAudioFormatDescriptionEqual(CMAudioFormatDescriptionRef _Nonnull formatDescription, CMAudioFormatDescriptionRef _Nonnull otherFormatDescription, CMAudioFormatDescriptionMask equalityMask, CMAudioFormatDescriptionMask * _Nullable equalityMaskOut) { Stop(__func__); }
const AudioChannelLayout * _Nullable CMAudioFormatDescriptionGetChannelLayout(CMAudioFormatDescriptionRef _Nonnull desc, size_t * _Nullable sizeOut) { Stop(__func__); }
const AudioFormatListItem * _Nullable CMAudioFormatDescriptionGetFormatList(CMAudioFormatDescriptionRef _Nonnull desc, size_t * _Nullable sizeOut) { Stop(__func__); }
const void * _Nullable CMAudioFormatDescriptionGetMagicCookie(CMAudioFormatDescriptionRef _Nonnull desc, size_t * _Nullable sizeOut) { Stop(__func__); }
const AudioFormatListItem * _Nullable CMAudioFormatDescriptionGetMostCompatibleFormat(CMAudioFormatDescriptionRef _Nonnull desc) { Stop(__func__); }
const AudioFormatListItem * _Nullable CMAudioFormatDescriptionGetRichestDecodableFormat(CMAudioFormatDescriptionRef _Nonnull desc) { Stop(__func__); }
const AudioStreamBasicDescription * _Nullable CMAudioFormatDescriptionGetStreamBasicDescription(CMAudioFormatDescriptionRef _Nonnull desc) { Stop(__func__); }
OSStatus CMAudioSampleBufferCreateReadyWithPacketDescriptions(CFAllocatorRef _Nullable allocator, CMBlockBufferRef _Nonnull dataBuffer, CMFormatDescriptionRef _Nonnull formatDescription, CMItemCount numSamples, CMTime presentationTimeStamp, const AudioStreamPacketDescription * _Nullable packetDescriptions, CMSampleBufferRef _Nullable * _Nonnull sampleBufferOut) { Stop(__func__); }
OSStatus CMAudioSampleBufferCreateWithPacketDescriptions(CFAllocatorRef _Nullable allocator, CMBlockBufferRef _Nullable dataBuffer, Boolean dataReady, CMSampleBufferMakeDataReadyCallback _Nullable makeDataReadyCallback, void * _Nullable makeDataReadyRefcon, CMFormatDescriptionRef _Nonnull formatDescription, CMItemCount numSamples, CMTime presentationTimeStamp, const AudioStreamPacketDescription * _Nullable packetDescriptions, CMSampleBufferRef _Nullable * _Nonnull sampleBufferOut) { Stop(__func__); }
OSStatus CMAudioSampleBufferCreateWithPacketDescriptionsAndMakeDataReadyHandler(CFAllocatorRef _Nullable allocator, CMBlockBufferRef _Nullable dataBuffer, Boolean dataReady, CMFormatDescriptionRef _Nonnull formatDescription, CMItemCount numSamples, CMTime presentationTimeStamp, const AudioStreamPacketDescription * _Nullable packetDescriptions, CMSampleBufferRef _Nullable * _Nonnull sampleBufferOut, CMSampleBufferMakeDataReadyHandler _Nullable makeDataReadyHandler) { Stop(__func__); }
OSStatus CMBlockBufferAccessDataBytes(CMBlockBufferRef _Nonnull theBuffer, size_t offset, size_t length, void * _Nonnull temporaryBlock, char * _Nullable * _Nonnull returnedPointerOut) { Stop(__func__); }
OSStatus CMBlockBufferAppendBufferReference(CMBlockBufferRef _Nonnull theBuffer, CMBlockBufferRef _Nonnull targetBBuf, size_t offsetToData, size_t dataLength, CMBlockBufferFlags flags) { Stop(__func__); }
OSStatus CMBlockBufferAppendMemoryBlock(CMBlockBufferRef _Nonnull theBuffer, void * _Nullable memoryBlock, size_t blockLength, CFAllocatorRef _Nullable blockAllocator, const CMBlockBufferCustomBlockSource * _Nullable customBlockSource, size_t offsetToData, size_t dataLength, CMBlockBufferFlags flags) { Stop(__func__); }
OSStatus CMBlockBufferAssureBlockMemory(CMBlockBufferRef _Nonnull theBuffer) { Stop(__func__); }
OSStatus CMBlockBufferCopyDataBytes(CMBlockBufferRef _Nonnull theSourceBuffer, size_t offsetToData, size_t dataLength, void * _Nonnull destination) { Stop(__func__); }
OSStatus CMBlockBufferCreateContiguous(CFAllocatorRef _Nullable structureAllocator, CMBlockBufferRef _Nonnull sourceBuffer, CFAllocatorRef _Nullable blockAllocator, const CMBlockBufferCustomBlockSource * _Nullable customBlockSource, size_t offsetToData, size_t dataLength, CMBlockBufferFlags flags, CMBlockBufferRef _Nullable * _Nonnull blockBufferOut) { Stop(__func__); }
OSStatus CMBlockBufferCreateEmpty(CFAllocatorRef _Nullable structureAllocator, uint32_t subBlockCapacity, CMBlockBufferFlags flags, CMBlockBufferRef _Nullable * _Nonnull blockBufferOut) { Stop(__func__); }
OSStatus CMBlockBufferCreateWithBufferReference(CFAllocatorRef _Nullable structureAllocator, CMBlockBufferRef _Nonnull bufferReference, size_t offsetToData, size_t dataLength, CMBlockBufferFlags flags, CMBlockBufferRef _Nullable * _Nonnull blockBufferOut) { Stop(__func__); }
OSStatus CMBlockBufferCreateWithMemoryBlock(CFAllocatorRef _Nullable structureAllocator, void * _Nullable memoryBlock, size_t blockLength, CFAllocatorRef _Nullable blockAllocator, const CMBlockBufferCustomBlockSource * _Nullable customBlockSource, size_t offsetToData, size_t dataLength, CMBlockBufferFlags flags, CMBlockBufferRef _Nullable * _Nonnull blockBufferOut) { Stop(__func__); }
OSStatus CMBlockBufferFillDataBytes(char fillByte, CMBlockBufferRef _Nonnull destinationBuffer, size_t offsetIntoDestination, size_t dataLength) { Stop(__func__); }
size_t CMBlockBufferGetDataLength(CMBlockBufferRef _Nonnull theBuffer) { Stop(__func__); }
OSStatus CMBlockBufferGetDataPointer(CMBlockBufferRef _Nonnull theBuffer, size_t offset, size_t * _Nullable lengthAtOffsetOut, size_t * _Nullable totalLengthOut, char * _Nullable * _Nullable dataPointerOut) { Stop(__func__); }
CFTypeID CMBlockBufferGetTypeID(void) { Stop(__func__); }
Boolean CMBlockBufferIsEmpty(CMBlockBufferRef _Nonnull theBuffer) { Stop(__func__); }
Boolean CMBlockBufferIsRangeContiguous(CMBlockBufferRef _Nonnull theBuffer, size_t offset, size_t length) { Stop(__func__); }
OSStatus CMBlockBufferReplaceDataBytes(const void * _Nonnull sourceBytes, CMBlockBufferRef _Nonnull destinationBuffer, size_t offsetIntoDestination, size_t dataLength) { Stop(__func__); }
OSStatus CMBufferQueueCallForEachBuffer(CMBufferQueueRef _Nonnull queue, OSStatus (*callback)(CMBufferRef _Nonnull, void * _Nullable), void * _Nullable refcon) { Stop(__func__); }
Boolean CMBufferQueueContainsEndOfData(CMBufferQueueRef _Nonnull queue) { Stop(__func__); }
CMBufferRef _Nullable CMBufferQueueCopyHead(CMBufferQueueRef _Nonnull queue) { Stop(__func__); }
OSStatus CMBufferQueueCreate(CFAllocatorRef _Nullable allocator, CMItemCount capacity, const CMBufferCallbacks * _Nonnull callbacks, CMBufferQueueRef _Nullable * _Nonnull queueOut) { Stop(__func__); }
OSStatus CMBufferQueueCreateWithHandlers(CFAllocatorRef _Nullable allocator, CMItemCount capacity, const CMBufferHandlers * _Nonnull handlers, CMBufferQueueRef _Nullable * _Nonnull queueOut) { Stop(__func__); }
CMBufferRef _Nullable CMBufferQueueDequeueAndRetain(CMBufferQueueRef _Nonnull queue) { Stop(__func__); }
CMBufferRef _Nullable CMBufferQueueDequeueIfDataReadyAndRetain(CMBufferQueueRef _Nonnull queue) { Stop(__func__); }
OSStatus CMBufferQueueEnqueue(CMBufferQueueRef _Nonnull queue, CMBufferRef _Nonnull buf) { Stop(__func__); }
CMItemCount CMBufferQueueGetBufferCount(CMBufferQueueRef _Nonnull queue) { Stop(__func__); }
const CMBufferCallbacks * _Nonnull CMBufferQueueGetCallbacksForSampleBuffersSortedByOutputPTS(void) { Stop(__func__); }
const CMBufferCallbacks * _Nonnull CMBufferQueueGetCallbacksForUnsortedSampleBuffers(void) { Stop(__func__); }
CMTime CMBufferQueueGetDuration(CMBufferQueueRef _Nonnull queue) { Stop(__func__); }
CMTime CMBufferQueueGetEndPresentationTimeStamp(CMBufferQueueRef _Nonnull queue) { Stop(__func__); }
CMTime CMBufferQueueGetFirstDecodeTimeStamp(CMBufferQueueRef _Nonnull queue) { Stop(__func__); }
CMTime CMBufferQueueGetFirstPresentationTimeStamp(CMBufferQueueRef _Nonnull queue) { Stop(__func__); }
CMBufferRef _Nullable CMBufferQueueGetHead(CMBufferQueueRef _Nonnull queue) { Stop(__func__); }
CMTime CMBufferQueueGetMaxPresentationTimeStamp(CMBufferQueueRef _Nonnull queue) { Stop(__func__); }
CMTime CMBufferQueueGetMinDecodeTimeStamp(CMBufferQueueRef _Nonnull queue) { Stop(__func__); }
CMTime CMBufferQueueGetMinPresentationTimeStamp(CMBufferQueueRef _Nonnull queue) { Stop(__func__); }
size_t CMBufferQueueGetTotalSize(CMBufferQueueRef _Nonnull queue) { Stop(__func__); }
CFTypeID CMBufferQueueGetTypeID(void) { Stop(__func__); }
OSStatus CMBufferQueueInstallTrigger(CMBufferQueueRef _Nonnull queue, CMBufferQueueTriggerCallback _Nullable callback, void * _Nullable refcon, CMBufferQueueTriggerCondition condition, CMTime time, CMBufferQueueTriggerToken _Nullable * _Nullable triggerTokenOut) { Stop(__func__); }
OSStatus CMBufferQueueInstallTriggerHandler(CMBufferQueueRef _Nonnull queue, CMBufferQueueTriggerCondition condition, CMTime time, CMBufferQueueTriggerToken _Nullable * _Nullable triggerTokenOut, CMBufferQueueTriggerHandler _Nullable handler) { Stop(__func__); }
OSStatus CMBufferQueueInstallTriggerHandlerWithIntegerThreshold(CMBufferQueueRef _Nonnull queue, CMBufferQueueTriggerCondition condition, CMItemCount threshold, CMBufferQueueTriggerToken _Nullable * _Nullable triggerTokenOut, CMBufferQueueTriggerHandler _Nullable handler) { Stop(__func__); }
OSStatus CMBufferQueueInstallTriggerWithIntegerThreshold(CMBufferQueueRef _Nonnull queue, CMBufferQueueTriggerCallback _Nullable callback, void * _Nullable refcon, CMBufferQueueTriggerCondition condition, CMItemCount threshold, CMBufferQueueTriggerToken _Nullable * _Nullable triggerTokenOut) { Stop(__func__); }
Boolean CMBufferQueueIsAtEndOfData(CMBufferQueueRef _Nonnull queue) { Stop(__func__); }
Boolean CMBufferQueueIsEmpty(CMBufferQueueRef _Nonnull queue) { Stop(__func__); }
OSStatus CMBufferQueueMarkEndOfData(CMBufferQueueRef _Nonnull queue) { Stop(__func__); }
OSStatus CMBufferQueueRemoveTrigger(CMBufferQueueRef _Nonnull queue, CMBufferQueueTriggerToken _Nonnull triggerToken) { Stop(__func__); }
OSStatus CMBufferQueueReset(CMBufferQueueRef _Nonnull queue) { Stop(__func__); }
OSStatus CMBufferQueueResetWithCallback(CMBufferQueueRef _Nonnull queue, void (*callback)(CMBufferRef _Nonnull, void * _Nullable), void * _Nullable refcon) { Stop(__func__); }
OSStatus CMBufferQueueSetValidationCallback(CMBufferQueueRef _Nonnull queue, CMBufferValidationCallback _Nonnull callback, void * _Nullable refcon) { Stop(__func__); }
OSStatus CMBufferQueueSetValidationHandler(CMBufferQueueRef _Nonnull queue, CMBufferValidationHandler _Nonnull handler) { Stop(__func__); }
Boolean CMBufferQueueTestTrigger(CMBufferQueueRef _Nonnull queue, CMBufferQueueTriggerToken _Nonnull triggerToken) { Stop(__func__); }
uint64_t CMClockConvertHostTimeToSystemUnits(CMTime hostTime) { Stop(__func__); }
OSStatus CMClockGetAnchorTime(CMClockRef _Nonnull clock, CMTime * _Nonnull clockTimeOut, CMTime * _Nonnull referenceClockTimeOut) { Stop(__func__); }
CMClockRef _Nonnull CMClockGetHostTimeClock(void) { Stop(__func__); }
OSStatus CMClockGetPreferredStartTimePattern(CMClockRef _Nonnull clock, CMTime * _Nullable outClockStartTime, CMTime * _Nullable outHostClockStartTime, CMTime * _Nullable outDeltaBetweenPreferredStartTimes) { Stop(__func__); }
CMTime CMClockGetTime(CMClockRef _Nonnull clock) { Stop(__func__); }
CFTypeID CMClockGetTypeID(void) { Stop(__func__); }
Boolean CMClockImplementsGetPreferredStartTimePattern(CMClockRef _Nonnull clock) { Stop(__func__); }
void CMClockInvalidate(CMClockRef _Nonnull clock) { Stop(__func__); }
CMTime CMClockMakeHostTimeFromSystemUnits(uint64_t hostTime) { Stop(__func__); }
Boolean CMClockMightDrift(CMClockRef _Nonnull clock, CMClockRef _Nonnull otherClock) { Stop(__func__); }
OSStatus CMClosedCaptionFormatDescriptionCopyAsBigEndianClosedCaptionDescriptionBlockBuffer(CFAllocatorRef _Nullable allocator, CMClosedCaptionFormatDescriptionRef _Nonnull closedCaptionFormatDescription, CMClosedCaptionDescriptionFlavor _Nullable flavor, CMBlockBufferRef _Nullable * _Nonnull blockBufferOut) { Stop(__func__); }
OSStatus CMClosedCaptionFormatDescriptionCreateFromBigEndianClosedCaptionDescriptionBlockBuffer(CFAllocatorRef _Nullable allocator, CMBlockBufferRef _Nonnull closedCaptionDescriptionBlockBuffer, CMClosedCaptionDescriptionFlavor _Nullable flavor, CMClosedCaptionFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) { Stop(__func__); }
OSStatus CMClosedCaptionFormatDescriptionCreateFromBigEndianClosedCaptionDescriptionData(CFAllocatorRef _Nullable allocator, const uint8_t * _Nonnull closedCaptionDescriptionData, size_t size, CMClosedCaptionDescriptionFlavor _Nullable flavor, CMClosedCaptionFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) { Stop(__func__); }
CFDictionaryRef _Nullable CMCopyDictionaryOfAttachments(CFAllocatorRef _Nullable allocator, CMAttachmentBearerRef _Nonnull target, CMAttachmentMode attachmentMode) { Stop(__func__); }
Boolean CMDoesBigEndianSoundDescriptionRequireLegacyCBRSampleTableLayout(CMBlockBufferRef _Nonnull soundDescriptionBlockBuffer, CMSoundDescriptionFlavor _Nullable flavor) { Stop(__func__); }
OSStatus CMFormatDescriptionCreate(CFAllocatorRef _Nullable allocator, CMMediaType mediaType, FourCharCode mediaSubType, CFDictionaryRef _Nullable extensions, CMFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) { Stop(__func__); }
Boolean CMFormatDescriptionEqual(CMFormatDescriptionRef _Nullable formatDescription, CMFormatDescriptionRef _Nullable otherFormatDescription) { Stop(__func__); }
Boolean CMFormatDescriptionEqualIgnoringExtensionKeys(CMFormatDescriptionRef _Nullable formatDescription, CMFormatDescriptionRef _Nullable otherFormatDescription, CFTypeRef _Nullable formatDescriptionExtensionKeysToIgnore, CFTypeRef _Nullable sampleDescriptionExtensionAtomKeysToIgnore) { Stop(__func__); }
CFPropertyListRef _Nullable CMFormatDescriptionGetExtension(CMFormatDescriptionRef _Nonnull desc, CFStringRef _Nonnull extensionKey) { Stop(__func__); }
CFDictionaryRef _Nullable CMFormatDescriptionGetExtensions(CMFormatDescriptionRef _Nonnull desc) { Stop(__func__); }
FourCharCode CMFormatDescriptionGetMediaSubType(CMFormatDescriptionRef _Nonnull desc) { Stop(__func__); }
CMMediaType CMFormatDescriptionGetMediaType(CMFormatDescriptionRef _Nonnull desc) { Stop(__func__); }
CFTypeID CMFormatDescriptionGetTypeID(void) { Stop(__func__); }
CFTypeRef _Nullable CMGetAttachment(CMAttachmentBearerRef _Nonnull target, CFStringRef _Nonnull key, CMAttachmentMode * _Nullable attachmentModeOut) { Stop(__func__); }
CMMemoryPoolRef _Nonnull CMMemoryPoolCreate(CFDictionaryRef _Nullable options) { Stop(__func__); }
void CMMemoryPoolFlush(CMMemoryPoolRef _Nonnull pool) { Stop(__func__); }
CFAllocatorRef _Nonnull CMMemoryPoolGetAllocator(CMMemoryPoolRef _Nonnull pool) { Stop(__func__); }
CFTypeID CMMemoryPoolGetTypeID(void) { Stop(__func__); }
void CMMemoryPoolInvalidate(CMMemoryPoolRef _Nonnull pool) { Stop(__func__); }
OSStatus CMMetadataCreateIdentifierForKeyAndKeySpace(CFAllocatorRef _Nullable allocator, CFTypeRef _Nonnull key, CFStringRef _Nonnull keySpace, CFStringRef _Nullable * _Nonnull identifierOut) { Stop(__func__); }
OSStatus CMMetadataCreateKeyFromIdentifier(CFAllocatorRef _Nullable allocator, CFStringRef _Nonnull identifier, CFTypeRef _Nullable * _Nonnull keyOut) { Stop(__func__); }
OSStatus CMMetadataCreateKeyFromIdentifierAsCFData(CFAllocatorRef _Nullable allocator, CFStringRef _Nonnull identifier, CFDataRef _Nullable * _Nonnull keyOut) { Stop(__func__); }
OSStatus CMMetadataCreateKeySpaceFromIdentifier(CFAllocatorRef _Nullable allocator, CFStringRef _Nonnull identifier, CFStringRef _Nullable * _Nonnull keySpaceOut) { Stop(__func__); }
Boolean CMMetadataDataTypeRegistryDataTypeConformsToDataType(CFStringRef _Nonnull dataType, CFStringRef _Nonnull conformsToDataType) { Stop(__func__); }
Boolean CMMetadataDataTypeRegistryDataTypeIsBaseDataType(CFStringRef _Nonnull dataType) { Stop(__func__); }
Boolean CMMetadataDataTypeRegistryDataTypeIsRegistered(CFStringRef _Nonnull dataType) { Stop(__func__); }
CFStringRef _Nonnull CMMetadataDataTypeRegistryGetBaseDataTypeForConformingDataType(CFStringRef _Nonnull dataType) { Stop(__func__); }
CFArrayRef _Nullable CMMetadataDataTypeRegistryGetBaseDataTypes(void) { Stop(__func__); }
CFArrayRef _Nonnull CMMetadataDataTypeRegistryGetConformingDataTypes(CFStringRef _Nonnull dataType) { Stop(__func__); }
CFStringRef _Nonnull CMMetadataDataTypeRegistryGetDataTypeDescription(CFStringRef _Nonnull dataType) { Stop(__func__); }
OSStatus CMMetadataDataTypeRegistryRegisterDataType(CFStringRef _Nonnull dataType, CFStringRef _Nonnull description, CFArrayRef _Nonnull conformingDataTypes) { Stop(__func__); }
OSStatus CMMetadataFormatDescriptionCopyAsBigEndianMetadataDescriptionBlockBuffer(CFAllocatorRef _Nullable allocator, CMMetadataFormatDescriptionRef _Nonnull metadataFormatDescription, CMMetadataDescriptionFlavor _Nullable flavor, CMBlockBufferRef _Nullable * _Nonnull blockBufferOut) { Stop(__func__); }
OSStatus CMMetadataFormatDescriptionCreateByMergingMetadataFormatDescriptions(CFAllocatorRef _Nullable allocator, CMMetadataFormatDescriptionRef _Nonnull sourceDescription, CMMetadataFormatDescriptionRef _Nonnull otherSourceDescription, CMMetadataFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) { Stop(__func__); }
OSStatus CMMetadataFormatDescriptionCreateFromBigEndianMetadataDescriptionBlockBuffer(CFAllocatorRef _Nullable allocator, CMBlockBufferRef _Nonnull metadataDescriptionBlockBuffer, CMMetadataDescriptionFlavor _Nullable flavor, CMMetadataFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) { Stop(__func__); }
OSStatus CMMetadataFormatDescriptionCreateFromBigEndianMetadataDescriptionData(CFAllocatorRef _Nullable allocator, const uint8_t * _Nonnull metadataDescriptionData, size_t size, CMMetadataDescriptionFlavor _Nullable flavor, CMMetadataFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) { Stop(__func__); }
OSStatus CMMetadataFormatDescriptionCreateWithKeys(CFAllocatorRef _Nullable allocator, CMMetadataFormatType metadataType, CFArrayRef _Nullable keys, CMMetadataFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) { Stop(__func__); }
OSStatus CMMetadataFormatDescriptionCreateWithMetadataFormatDescriptionAndMetadataSpecifications(CFAllocatorRef _Nullable allocator, CMMetadataFormatDescriptionRef _Nonnull sourceDescription, CFArrayRef _Nonnull metadataSpecifications, CMMetadataFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) { Stop(__func__); }
OSStatus CMMetadataFormatDescriptionCreateWithMetadataSpecifications(CFAllocatorRef _Nullable allocator, CMMetadataFormatType metadataType, CFArrayRef _Nonnull metadataSpecifications, CMMetadataFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) { Stop(__func__); }
CFArrayRef _Nullable CMMetadataFormatDescriptionGetIdentifiers(CMMetadataFormatDescriptionRef _Nonnull desc) { Stop(__func__); }
CFDictionaryRef _Nullable CMMetadataFormatDescriptionGetKeyWithLocalID(CMMetadataFormatDescriptionRef _Nonnull desc, OSType localKeyID) { Stop(__func__); }
OSStatus CMMuxedFormatDescriptionCreate(CFAllocatorRef _Nullable allocator, CMMuxedStreamType muxType, CFDictionaryRef _Nullable extensions, CMMuxedFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) { Stop(__func__); }
void CMPropagateAttachments(CMAttachmentBearerRef _Nonnull source, CMAttachmentBearerRef _Nonnull destination) { Stop(__func__); }
void CMRemoveAllAttachments(CMAttachmentBearerRef _Nonnull target) { Stop(__func__); }
void CMRemoveAttachment(CMAttachmentBearerRef _Nonnull target, CFStringRef _Nonnull key) { Stop(__func__); }
OSStatus CMSampleBufferCallBlockForEachSample(CMSampleBufferRef _Nonnull sbuf, OSStatus (^handler)(CMSampleBufferRef _Nonnull, CMItemCount)) { Stop(__func__); }
OSStatus CMSampleBufferCallForEachSample(CMSampleBufferRef _Nonnull sbuf, OSStatus (*callback)(CMSampleBufferRef _Nonnull, CMItemCount, void * _Nullable), void * _Nullable refcon) { Stop(__func__); }
OSStatus CMSampleBufferCopyPCMDataIntoAudioBufferList(CMSampleBufferRef _Nonnull sbuf, int32_t frameOffset, int32_t numFrames, AudioBufferList * _Nonnull bufferList) { Stop(__func__); }
OSStatus CMSampleBufferCopySampleBufferForRange(CFAllocatorRef _Nullable allocator, CMSampleBufferRef _Nonnull sbuf, CFRange sampleRange, CMSampleBufferRef _Nullable * _Nonnull sampleBufferOut) { Stop(__func__); }
OSStatus CMSampleBufferCreate(CFAllocatorRef _Nullable allocator, CMBlockBufferRef _Nullable dataBuffer, Boolean dataReady, CMSampleBufferMakeDataReadyCallback _Nullable makeDataReadyCallback, void * _Nullable makeDataReadyRefcon, CMFormatDescriptionRef _Nullable formatDescription, CMItemCount numSamples, CMItemCount numSampleTimingEntries, const CMSampleTimingInfo * _Nullable sampleTimingArray, CMItemCount numSampleSizeEntries, const size_t * _Nullable sampleSizeArray, CMSampleBufferRef _Nullable * _Nonnull sampleBufferOut) { Stop(__func__); }
OSStatus CMSampleBufferCreateCopy(CFAllocatorRef _Nullable allocator, CMSampleBufferRef _Nonnull sbuf, CMSampleBufferRef _Nullable * _Nonnull sampleBufferOut) { Stop(__func__); }
OSStatus CMSampleBufferCreateCopyWithNewTiming(CFAllocatorRef _Nullable allocator, CMSampleBufferRef _Nonnull originalSBuf, CMItemCount numSampleTimingEntries, const CMSampleTimingInfo * _Nullable sampleTimingArray, CMSampleBufferRef _Nullable * _Nonnull sampleBufferOut) { Stop(__func__); }
OSStatus CMSampleBufferCreateForImageBuffer(CFAllocatorRef _Nullable allocator, CVImageBufferRef _Nonnull imageBuffer, Boolean dataReady, CMSampleBufferMakeDataReadyCallback _Nullable makeDataReadyCallback, void * _Nullable makeDataReadyRefcon, CMVideoFormatDescriptionRef _Nonnull formatDescription, const CMSampleTimingInfo * _Nonnull sampleTiming, CMSampleBufferRef _Nullable * _Nonnull sampleBufferOut) { Stop(__func__); }
OSStatus CMSampleBufferCreateForImageBufferWithMakeDataReadyHandler(CFAllocatorRef _Nullable allocator, CVImageBufferRef _Nonnull imageBuffer, Boolean dataReady, CMVideoFormatDescriptionRef _Nonnull formatDescription, const CMSampleTimingInfo * _Nonnull sampleTiming, CMSampleBufferRef _Nullable * _Nonnull sampleBufferOut, CMSampleBufferMakeDataReadyHandler _Nullable makeDataReadyHandler) { Stop(__func__); }
OSStatus CMSampleBufferCreateForTaggedBufferGroup(CFAllocatorRef _Nullable allocator, CMTaggedBufferGroupRef _Nonnull taggedBufferGroup, CMTime sbufPTS, CMTime sbufDuration, CMTaggedBufferGroupFormatDescriptionRef _Nonnull formatDescription, CMSampleBufferRef _Nullable * _Nonnull sBufOut) { Stop(__func__); }
OSStatus CMSampleBufferCreateReady(CFAllocatorRef _Nullable allocator, CMBlockBufferRef _Nullable dataBuffer, CMFormatDescriptionRef _Nullable formatDescription, CMItemCount numSamples, CMItemCount numSampleTimingEntries, const CMSampleTimingInfo * _Nullable sampleTimingArray, CMItemCount numSampleSizeEntries, const size_t * _Nullable sampleSizeArray, CMSampleBufferRef _Nullable * _Nonnull sampleBufferOut) { Stop(__func__); }
OSStatus CMSampleBufferCreateReadyWithImageBuffer(CFAllocatorRef _Nullable allocator, CVImageBufferRef _Nonnull imageBuffer, CMVideoFormatDescriptionRef _Nonnull formatDescription, const CMSampleTimingInfo * _Nonnull sampleTiming, CMSampleBufferRef _Nullable * _Nonnull sampleBufferOut) { Stop(__func__); }
OSStatus CMSampleBufferCreateWithMakeDataReadyHandler(CFAllocatorRef _Nullable allocator, CMBlockBufferRef _Nullable dataBuffer, Boolean dataReady, CMFormatDescriptionRef _Nullable formatDescription, CMItemCount numSamples, CMItemCount numSampleTimingEntries, const CMSampleTimingInfo * _Nullable sampleTimingArray, CMItemCount numSampleSizeEntries, const size_t * _Nullable sampleSizeArray, CMSampleBufferRef _Nullable * _Nonnull sampleBufferOut, CMSampleBufferMakeDataReadyHandler _Nullable makeDataReadyHandler) { Stop(__func__); }
Boolean CMSampleBufferDataIsReady(CMSampleBufferRef _Nonnull sbuf) { Stop(__func__); }
OSStatus CMSampleBufferGetAudioBufferListWithRetainedBlockBuffer(CMSampleBufferRef _Nonnull sbuf, size_t * _Nullable bufferListSizeNeededOut, AudioBufferList * _Nullable bufferListOut, size_t bufferListSize, CFAllocatorRef _Nullable blockBufferStructureAllocator, CFAllocatorRef _Nullable blockBufferBlockAllocator, uint32_t flags, CMBlockBufferRef _Nullable * _Nullable blockBufferOut) { Stop(__func__); }
OSStatus CMSampleBufferGetAudioStreamPacketDescriptions(CMSampleBufferRef _Nonnull sbuf, size_t packetDescriptionsSize, AudioStreamPacketDescription * _Nullable packetDescriptionsOut, size_t * _Nullable packetDescriptionsSizeNeededOut) { Stop(__func__); }
OSStatus CMSampleBufferGetAudioStreamPacketDescriptionsPtr(CMSampleBufferRef _Nonnull sbuf, const AudioStreamPacketDescription * _Nullable * _Nullable packetDescriptionsPointerOut, size_t * _Nullable packetDescriptionsSizeOut) { Stop(__func__); }
CMBlockBufferRef _Nullable CMSampleBufferGetDataBuffer(CMSampleBufferRef _Nonnull sbuf) { Stop(__func__); }
CMTime CMSampleBufferGetDecodeTimeStamp(CMSampleBufferRef _Nonnull sbuf) { Stop(__func__); }
CMTime CMSampleBufferGetDuration(CMSampleBufferRef _Nonnull sbuf) { Stop(__func__); }
CMFormatDescriptionRef _Nullable CMSampleBufferGetFormatDescription(CMSampleBufferRef _Nonnull sbuf) { Stop(__func__); }
CVImageBufferRef _Nullable CMSampleBufferGetImageBuffer(CMSampleBufferRef _Nonnull sbuf) { Stop(__func__); }
CMItemCount CMSampleBufferGetNumSamples(CMSampleBufferRef _Nonnull sbuf) { Stop(__func__); }
CMTime CMSampleBufferGetOutputDecodeTimeStamp(CMSampleBufferRef _Nonnull sbuf) { Stop(__func__); }
CMTime CMSampleBufferGetOutputDuration(CMSampleBufferRef _Nonnull sbuf) { Stop(__func__); }
CMTime CMSampleBufferGetOutputPresentationTimeStamp(CMSampleBufferRef _Nonnull sbuf) { Stop(__func__); }
OSStatus CMSampleBufferGetOutputSampleTimingInfoArray(CMSampleBufferRef _Nonnull sbuf, CMItemCount timingArrayEntries, CMSampleTimingInfo * _Nullable timingArrayOut, CMItemCount * _Nullable timingArrayEntriesNeededOut) { Stop(__func__); }
CMTime CMSampleBufferGetPresentationTimeStamp(CMSampleBufferRef _Nonnull sbuf) { Stop(__func__); }
CFArrayRef _Nullable CMSampleBufferGetSampleAttachmentsArray(CMSampleBufferRef _Nonnull sbuf, Boolean createIfNecessary) { Stop(__func__); }
size_t CMSampleBufferGetSampleSize(CMSampleBufferRef _Nonnull sbuf, CMItemIndex sampleIndex) { Stop(__func__); }
OSStatus CMSampleBufferGetSampleSizeArray(CMSampleBufferRef _Nonnull sbuf, CMItemCount sizeArrayEntries, size_t * _Nullable sizeArrayOut, CMItemCount * _Nullable sizeArrayEntriesNeededOut) { Stop(__func__); }
OSStatus CMSampleBufferGetSampleTimingInfo(CMSampleBufferRef _Nonnull sbuf, CMItemIndex sampleIndex, CMSampleTimingInfo * _Nonnull timingInfoOut) { Stop(__func__); }
OSStatus CMSampleBufferGetSampleTimingInfoArray(CMSampleBufferRef _Nonnull sbuf, CMItemCount numSampleTimingEntries, CMSampleTimingInfo * _Nullable timingArrayOut, CMItemCount * _Nullable timingArrayEntriesNeededOut) { Stop(__func__); }
CMTaggedBufferGroupRef _Nullable CMSampleBufferGetTaggedBufferGroup(CMSampleBufferRef _Nonnull sbuf) { Stop(__func__); }
size_t CMSampleBufferGetTotalSampleSize(CMSampleBufferRef _Nonnull sbuf) { Stop(__func__); }
CFTypeID CMSampleBufferGetTypeID(void) { Stop(__func__); }
Boolean CMSampleBufferHasDataFailed(CMSampleBufferRef _Nonnull sbuf, OSStatus * _Nullable statusOut) { Stop(__func__); }
OSStatus CMSampleBufferInvalidate(CMSampleBufferRef _Nonnull sbuf) { Stop(__func__); }
Boolean CMSampleBufferIsValid(CMSampleBufferRef _Nonnull sbuf) { Stop(__func__); }
OSStatus CMSampleBufferMakeDataReady(CMSampleBufferRef _Nonnull sbuf) { Stop(__func__); }
OSStatus CMSampleBufferSetDataBuffer(CMSampleBufferRef _Nonnull sbuf, CMBlockBufferRef _Nonnull dataBuffer) { Stop(__func__); }
OSStatus CMSampleBufferSetDataBufferFromAudioBufferList(CMSampleBufferRef _Nonnull sbuf, CFAllocatorRef _Nullable blockBufferStructureAllocator, CFAllocatorRef _Nullable blockBufferBlockAllocator, uint32_t flags, const AudioBufferList * _Nonnull bufferList) { Stop(__func__); }
OSStatus CMSampleBufferSetDataFailed(CMSampleBufferRef _Nonnull sbuf, OSStatus status) { Stop(__func__); }
OSStatus CMSampleBufferSetDataReady(CMSampleBufferRef _Nonnull sbuf) { Stop(__func__); }
OSStatus CMSampleBufferSetInvalidateCallback(CMSampleBufferRef _Nonnull sbuf, CMSampleBufferInvalidateCallback _Nonnull invalidateCallback, uint64_t invalidateRefCon) { Stop(__func__); }
OSStatus CMSampleBufferSetInvalidateHandler(CMSampleBufferRef _Nonnull sbuf, CMSampleBufferInvalidateHandler _Nonnull invalidateHandler) { Stop(__func__); }
OSStatus CMSampleBufferSetOutputPresentationTimeStamp(CMSampleBufferRef _Nonnull sbuf, CMTime outputPresentationTimeStamp) { Stop(__func__); }
OSStatus CMSampleBufferTrackDataReadiness(CMSampleBufferRef _Nonnull sbuf, CMSampleBufferRef _Nonnull sampleBufferToTrack) { Stop(__func__); }
void CMSetAttachment(CMAttachmentBearerRef _Nonnull target, CFStringRef _Nonnull key, CFTypeRef _Nullable value, CMAttachmentMode attachmentMode) { Stop(__func__); }
void CMSetAttachments(CMAttachmentBearerRef _Nonnull target, CFDictionaryRef _Nonnull theAttachments, CMAttachmentMode attachmentMode) { Stop(__func__); }
OSStatus CMSimpleQueueCreate(CFAllocatorRef _Nullable allocator, int32_t capacity, CMSimpleQueueRef _Nullable * _Nonnull queueOut) { Stop(__func__); }
const void * _Nullable CMSimpleQueueDequeue(CMSimpleQueueRef _Nonnull queue) { Stop(__func__); }
OSStatus CMSimpleQueueEnqueue(CMSimpleQueueRef _Nonnull queue, const void * _Nonnull element) { Stop(__func__); }
int32_t CMSimpleQueueGetCapacity(CMSimpleQueueRef _Nonnull queue) { Stop(__func__); }
int32_t CMSimpleQueueGetCount(CMSimpleQueueRef _Nonnull queue) { Stop(__func__); }
const void * _Nullable CMSimpleQueueGetHead(CMSimpleQueueRef _Nonnull queue) { Stop(__func__); }
CFTypeID CMSimpleQueueGetTypeID(void) { Stop(__func__); }
OSStatus CMSimpleQueueReset(CMSimpleQueueRef _Nonnull queue) { Stop(__func__); }
OSStatus CMSwapBigEndianClosedCaptionDescriptionToHost(uint8_t * _Nonnull closedCaptionDescriptionData, size_t closedCaptionDescriptionSize) { Stop(__func__); }
OSStatus CMSwapBigEndianImageDescriptionToHost(uint8_t * _Nonnull imageDescriptionData, size_t imageDescriptionSize) { Stop(__func__); }
OSStatus CMSwapBigEndianMetadataDescriptionToHost(uint8_t * _Nonnull metadataDescriptionData, size_t metadataDescriptionSize) { Stop(__func__); }
OSStatus CMSwapBigEndianSoundDescriptionToHost(uint8_t * _Nonnull soundDescriptionData, size_t soundDescriptionSize) { Stop(__func__); }
OSStatus CMSwapBigEndianTextDescriptionToHost(uint8_t * _Nonnull textDescriptionData, size_t textDescriptionSize) { Stop(__func__); }
OSStatus CMSwapBigEndianTimeCodeDescriptionToHost(uint8_t * _Nonnull timeCodeDescriptionData, size_t timeCodeDescriptionSize) { Stop(__func__); }
OSStatus CMSwapHostEndianClosedCaptionDescriptionToBig(uint8_t * _Nonnull closedCaptionDescriptionData, size_t closedCaptionDescriptionSize) { Stop(__func__); }
OSStatus CMSwapHostEndianImageDescriptionToBig(uint8_t * _Nonnull imageDescriptionData, size_t imageDescriptionSize) { Stop(__func__); }
OSStatus CMSwapHostEndianMetadataDescriptionToBig(uint8_t * _Nonnull metadataDescriptionData, size_t metadataDescriptionSize) { Stop(__func__); }
OSStatus CMSwapHostEndianSoundDescriptionToBig(uint8_t * _Nonnull soundDescriptionData, size_t soundDescriptionSize) { Stop(__func__); }
OSStatus CMSwapHostEndianTextDescriptionToBig(uint8_t * _Nonnull textDescriptionData, size_t textDescriptionSize) { Stop(__func__); }
OSStatus CMSwapHostEndianTimeCodeDescriptionToBig(uint8_t * _Nonnull timeCodeDescriptionData, size_t timeCodeDescriptionSize) { Stop(__func__); }
CMTime CMSyncConvertTime(CMTime time, CMClockOrTimebaseRef _Nonnull fromClockOrTimebase, CMClockOrTimebaseRef _Nonnull toClockOrTimebase) { Stop(__func__); }
Float64 CMSyncGetRelativeRate(CMClockOrTimebaseRef _Nonnull ofClockOrTimebase, CMClockOrTimebaseRef _Nonnull relativeToClockOrTimebase) { Stop(__func__); }
OSStatus CMSyncGetRelativeRateAndAnchorTime(CMClockOrTimebaseRef _Nonnull ofClockOrTimebase, CMClockOrTimebaseRef _Nonnull relativeToClockOrTimebase, Float64 * _Nullable outRelativeRate, CMTime * _Nullable outOfClockOrTimebaseAnchorTime, CMTime * _Nullable outRelativeToClockOrTimebaseAnchorTime) { Stop(__func__); }
CMTime CMSyncGetTime(CMClockOrTimebaseRef _Nonnull clockOrTimebase) { Stop(__func__); }
Boolean CMSyncMightDrift(CMClockOrTimebaseRef _Nonnull clockOrTimebase1, CMClockOrTimebaseRef _Nonnull clockOrTimebase2) { Stop(__func__); }
OSStatus CMTagCollectionAddTag(CMMutableTagCollectionRef _Nonnull tagCollection, CMTag tagToAdd) { Stop(__func__); }
OSStatus CMTagCollectionAddTagsFromArray(CMMutableTagCollectionRef _Nonnull tagCollection, CMTag * _Nonnull tags, CMItemCount tagCount) { Stop(__func__); }
OSStatus CMTagCollectionAddTagsFromCollection(CMMutableTagCollectionRef _Nonnull tagCollection, CMTagCollectionRef _Nonnull collectionWithTagsToAdd) { Stop(__func__); }
void CMTagCollectionApply(CMTagCollectionRef _Nonnull tagCollection, CMTagCollectionApplierFunction _Nonnull applier, void * _Nullable context) { Stop(__func__); }
CMTag CMTagCollectionApplyUntil(CMTagCollectionRef _Nonnull tagCollection, CMTagCollectionTagFilterFunction _Nonnull applier, void * _Nullable context) { Stop(__func__); }
Boolean CMTagCollectionContainsCategory(CMTagCollectionRef _Nonnull tagCollection, CMTagCategory category) { Stop(__func__); }
Boolean CMTagCollectionContainsSpecifiedTags(CMTagCollectionRef _Nonnull tagCollection, const CMTag * _Nonnull containedTags, CMItemCount containedTagCount) { Stop(__func__); }
Boolean CMTagCollectionContainsTag(CMTagCollectionRef _Nonnull tagCollection, CMTag tag) { Stop(__func__); }
Boolean CMTagCollectionContainsTagsOfCollection(CMTagCollectionRef _Nonnull tagCollection, CMTagCollectionRef _Nonnull containedTagCollection) { Stop(__func__); }
CFDataRef _Nullable CMTagCollectionCopyAsData(CMTagCollectionRef _Nonnull tagCollection, CFAllocatorRef _Nullable allocator) { Stop(__func__); }
CFDictionaryRef _Nullable CMTagCollectionCopyAsDictionary(CMTagCollectionRef _Nonnull tagCollection, CFAllocatorRef _Nullable allocator) { Stop(__func__); }
CFStringRef _Nullable CMTagCollectionCopyDescription(CFAllocatorRef _Nullable allocator, CMTagCollectionRef _Nullable tagCollection) { Stop(__func__); }
OSStatus CMTagCollectionCopyTagsOfCategories(CFAllocatorRef _Nullable allocator, CMTagCollectionRef _Nonnull tagCollection, const CMTagCategory * _Nonnull categories, CMItemCount categoriesCount, CMTagCollectionRef _Nullable * _Nonnull collectionWithTagsOfCategories) { Stop(__func__); }
CMItemCount CMTagCollectionCountTagsWithFilterFunction(CMTagCollectionRef _Nonnull tagCollection, CMTagCollectionTagFilterFunction _Nonnull filterApplier, void * _Nullable context) { Stop(__func__); }
OSStatus CMTagCollectionCreate(CFAllocatorRef _Nullable allocator, const CMTag * _Nullable tags, CMItemCount tagCount, CMTagCollectionRef _Nullable * _Nonnull newCollectionOut) { Stop(__func__); }
OSStatus CMTagCollectionCreateCopy(CMTagCollectionRef _Nonnull tagCollection, CFAllocatorRef _Nullable allocator, CMTagCollectionRef _Nullable * _Nonnull newCollectionCopyOut) { Stop(__func__); }
OSStatus CMTagCollectionCreateDifference(CMTagCollectionRef _Nullable tagCollectionMinuend, CMTagCollectionRef _Nullable tagCollectionSubtrahend, CMTagCollectionRef _Nullable * _Nonnull tagCollectionOut) { Stop(__func__); }
OSStatus CMTagCollectionCreateExclusiveOr(CMTagCollectionRef _Nullable tagCollection1, CMTagCollectionRef _Nullable tagCollection2, CMTagCollectionRef _Nullable * _Nonnull tagCollectionOut) { Stop(__func__); }
OSStatus CMTagCollectionCreateFromData(CFDataRef _Nonnull data, CFAllocatorRef _Nullable allocator, CMTagCollectionRef _Nullable * _Nonnull newCollectionOut) { Stop(__func__); }
OSStatus CMTagCollectionCreateFromDictionary(CFDictionaryRef _Nonnull dict, CFAllocatorRef _Nullable allocator, CMTagCollectionRef _Nullable * _Nonnull newCollectionOut) { Stop(__func__); }
OSStatus CMTagCollectionCreateIntersection(CMTagCollectionRef _Nullable tagCollection1, CMTagCollectionRef _Nullable tagCollection2, CMTagCollectionRef _Nullable * _Nonnull tagCollectionOut) { Stop(__func__); }
OSStatus CMTagCollectionCreateMutable(CFAllocatorRef _Nullable allocator, CFIndex capacity, CMMutableTagCollectionRef _Nullable * _Nonnull newMutableCollectionOut) { Stop(__func__); }
OSStatus CMTagCollectionCreateMutableCopy(CMTagCollectionRef _Nonnull tagCollection, CFAllocatorRef _Nullable allocator, CMMutableTagCollectionRef _Nullable * _Nonnull newMutableCollectionCopyOut) { Stop(__func__); }
OSStatus CMTagCollectionCreateUnion(CMTagCollectionRef _Nullable tagCollection1, CMTagCollectionRef _Nullable tagCollection2, CMTagCollectionRef _Nullable * _Nonnull tagCollectionOut) { Stop(__func__); }
CMItemCount CMTagCollectionGetCount(CMTagCollectionRef _Nonnull tagCollection) { Stop(__func__); }
CMItemCount CMTagCollectionGetCountOfCategory(CMTagCollectionRef _Nonnull tagCollection, CMTagCategory category) { Stop(__func__); }
OSStatus CMTagCollectionGetTags(CMTagCollectionRef _Nonnull tagCollection, CMTag * _Nonnull tagBuffer, CMItemCount tagBufferCount, CMItemCount * _Nullable numberOfTagsCopied) { Stop(__func__); }
OSStatus CMTagCollectionGetTagsWithCategory(CMTagCollectionRef _Nonnull tagCollection, CMTagCategory category, CMTag * _Nonnull tagBuffer, CMItemCount tagBufferCount, CMItemCount * _Nullable numberOfTagsCopied) { Stop(__func__); }
OSStatus CMTagCollectionGetTagsWithFilterFunction(CMTagCollectionRef _Nonnull tagCollection, CMTag * _Nonnull tagBuffer, CMItemCount tagBufferCount, CMItemCount * _Nullable numberOfTagsCopied, CMTagCollectionTagFilterFunction _Nonnull filter, void * _Nullable context) { Stop(__func__); }
CFTypeID CMTagCollectionGetTypeID(void) { Stop(__func__); }
Boolean CMTagCollectionIsEmpty(CMTagCollectionRef _Nonnull tagCollection) { Stop(__func__); }
OSStatus CMTagCollectionRemoveAllTags(CMMutableTagCollectionRef _Nonnull tagCollection) { Stop(__func__); }
OSStatus CMTagCollectionRemoveAllTagsOfCategory(CMMutableTagCollectionRef _Nonnull tagCollection, CMTagCategory category) { Stop(__func__); }
OSStatus CMTagCollectionRemoveTag(CMMutableTagCollectionRef _Nonnull tagCollection, CMTag tagToRemove) { Stop(__func__); }
CFComparisonResult CMTagCompare(CMTag tag1, CMTag tag2) { Stop(__func__); }
CFDictionaryRef _Nullable CMTagCopyAsDictionary(CMTag tag, CFAllocatorRef _Nullable allocator) { Stop(__func__); }
CFStringRef _Nullable CMTagCopyDescription(CFAllocatorRef _Nullable allocator, CMTag tag) { Stop(__func__); }
Boolean CMTagEqualToTag(CMTag tag1, CMTag tag2) { Stop(__func__); }
uint64_t CMTagGetFlagsValue(CMTag tag) { Stop(__func__); }
Float64 CMTagGetFloat64Value(CMTag tag) { Stop(__func__); }
OSType CMTagGetOSTypeValue(CMTag tag) { Stop(__func__); }
int64_t CMTagGetSInt64Value(CMTag tag) { Stop(__func__); }
CMTagDataType CMTagGetValueDataType(CMTag tag) { Stop(__func__); }
Boolean CMTagHasFlagsValue(CMTag tag) { Stop(__func__); }
Boolean CMTagHasFloat64Value(CMTag tag) { Stop(__func__); }
Boolean CMTagHasOSTypeValue(CMTag tag) { Stop(__func__); }
Boolean CMTagHasSInt64Value(CMTag tag) { Stop(__func__); }
CFHashCode CMTagHash(CMTag tag) { Stop(__func__); }
CMTag CMTagMakeFromDictionary(CFDictionaryRef _Nonnull dict) { Stop(__func__); }
CMTag CMTagMakeWithFlagsValue(CMTagCategory category, uint64_t flagsForTag) { Stop(__func__); }
CMTag CMTagMakeWithFloat64Value(CMTagCategory category, Float64 value) { Stop(__func__); }
CMTag CMTagMakeWithOSTypeValue(CMTagCategory category, OSType value) { Stop(__func__); }
CMTag CMTagMakeWithSInt64Value(CMTagCategory category, int64_t value) { Stop(__func__); }
OSStatus CMTaggedBufferGroupCreate(CFAllocatorRef _Nullable allocator, CFArrayRef _Nonnull tagCollections, CFArrayRef _Nonnull buffers, CMTaggedBufferGroupRef _Nullable * _Nonnull groupOut) { Stop(__func__); }
OSStatus CMTaggedBufferGroupCreateCombined(CFAllocatorRef _Nullable allocator, CFArrayRef _Nonnull taggedBufferGroups, CMTaggedBufferGroupRef _Nullable * _Nonnull groupOut) { Stop(__func__); }
OSStatus CMTaggedBufferGroupFormatDescriptionCreateForTaggedBufferGroup(CFAllocatorRef _Nullable allocator, CMTaggedBufferGroupRef _Nonnull taggedBufferGroup, CMTaggedBufferGroupFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) { Stop(__func__); }
OSStatus CMTaggedBufferGroupFormatDescriptionCreateForTaggedBufferGroupWithExtensions(CFAllocatorRef _Nullable allocator, CMTaggedBufferGroupRef _Nonnull taggedBufferGroup, CFDictionaryRef _Nullable extensions, CMTaggedBufferGroupFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) { Stop(__func__); }
Boolean CMTaggedBufferGroupFormatDescriptionMatchesTaggedBufferGroup(CMTaggedBufferGroupFormatDescriptionRef _Nonnull desc, CMTaggedBufferGroupRef _Nonnull taggedBufferGroup) { Stop(__func__); }
CMSampleBufferRef _Nullable CMTaggedBufferGroupGetCMSampleBufferAtIndex(CMTaggedBufferGroupRef _Nonnull group, CFIndex index) { Stop(__func__); }
CMSampleBufferRef _Nullable CMTaggedBufferGroupGetCMSampleBufferForTag(CMTaggedBufferGroupRef _Nonnull group, CMTag tag, CFIndex * _Nullable indexOut) { Stop(__func__); }
CMSampleBufferRef _Nullable CMTaggedBufferGroupGetCMSampleBufferForTagCollection(CMTaggedBufferGroupRef _Nonnull group, CMTagCollectionRef _Nonnull tagCollection, CFIndex * _Nullable indexOut) { Stop(__func__); }
CVPixelBufferRef _Nullable CMTaggedBufferGroupGetCVPixelBufferAtIndex(CMTaggedBufferGroupRef _Nonnull group, CFIndex index) { Stop(__func__); }
CVPixelBufferRef _Nullable CMTaggedBufferGroupGetCVPixelBufferForTag(CMTaggedBufferGroupRef _Nonnull group, CMTag tag, CFIndex * _Nullable indexOut) { Stop(__func__); }
CVPixelBufferRef _Nullable CMTaggedBufferGroupGetCVPixelBufferForTagCollection(CMTaggedBufferGroupRef _Nonnull group, CMTagCollectionRef _Nonnull tagCollection, CFIndex * _Nullable indexOut) { Stop(__func__); }
CMItemCount CMTaggedBufferGroupGetCount(CMTaggedBufferGroupRef _Nonnull group) { Stop(__func__); }
CMItemCount CMTaggedBufferGroupGetNumberOfMatchesForTagCollection(CMTaggedBufferGroupRef _Nonnull group, CMTagCollectionRef _Nonnull tagCollection) { Stop(__func__); }
CMTagCollectionRef _Nullable CMTaggedBufferGroupGetTagCollectionAtIndex(CMTaggedBufferGroupRef _Nonnull group, CFIndex index) { Stop(__func__); }
CFTypeID CMTaggedBufferGroupGetTypeID(void) { Stop(__func__); }
OSStatus CMTextFormatDescriptionCopyAsBigEndianTextDescriptionBlockBuffer(CFAllocatorRef _Nullable allocator, CMTextFormatDescriptionRef _Nonnull textFormatDescription, CMTextDescriptionFlavor _Nullable flavor, CMBlockBufferRef _Nullable * _Nonnull blockBufferOut) { Stop(__func__); }
OSStatus CMTextFormatDescriptionCreateFromBigEndianTextDescriptionBlockBuffer(CFAllocatorRef _Nullable allocator, CMBlockBufferRef _Nonnull textDescriptionBlockBuffer, CMTextDescriptionFlavor _Nullable flavor, CMMediaType mediaType, CMTextFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) { Stop(__func__); }
OSStatus CMTextFormatDescriptionCreateFromBigEndianTextDescriptionData(CFAllocatorRef _Nullable allocator, const uint8_t * _Nonnull textDescriptionData, size_t size, CMTextDescriptionFlavor _Nullable flavor, CMMediaType mediaType, CMTextFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) { Stop(__func__); }
OSStatus CMTextFormatDescriptionGetDefaultStyle(CMFormatDescriptionRef _Nonnull desc, uint16_t * _Nullable localFontIDOut, Boolean * _Nullable boldOut, Boolean * _Nullable italicOut, Boolean * _Nullable underlineOut, CGFloat * _Nullable fontSizeOut, CGFloat colorComponentsOut[_Nullable 4]) { Stop(__func__); }
OSStatus CMTextFormatDescriptionGetDefaultTextBox(CMFormatDescriptionRef _Nonnull desc, Boolean originIsAtTopLeft, CGFloat heightOfTextTrack, CGRect * _Nonnull defaultTextBoxOut) { Stop(__func__); }
OSStatus CMTextFormatDescriptionGetDisplayFlags(CMFormatDescriptionRef _Nonnull desc, CMTextDisplayFlags * _Nonnull displayFlagsOut) { Stop(__func__); }
OSStatus CMTextFormatDescriptionGetFontName(CMFormatDescriptionRef _Nonnull desc, uint16_t localFontID, CFStringRef _Nullable * _Nonnull fontNameOut) { Stop(__func__); }
OSStatus CMTextFormatDescriptionGetJustification(CMFormatDescriptionRef _Nonnull desc, CMTextJustificationValue * _Nullable horizontaJustificationlOut, CMTextJustificationValue * _Nullable verticalJustificationOut) { Stop(__func__); }
CMTime CMTimeAbsoluteValue(CMTime time) { Stop(__func__); }
CMTime CMTimeAdd(CMTime lhs, CMTime rhs) { Stop(__func__); }
CMTime CMTimeClampToRange(CMTime time, CMTimeRange range) { Stop(__func__); }
OSStatus CMTimeCodeFormatDescriptionCopyAsBigEndianTimeCodeDescriptionBlockBuffer(CFAllocatorRef _Nullable allocator, CMTimeCodeFormatDescriptionRef _Nonnull timeCodeFormatDescription, CMTimeCodeDescriptionFlavor _Nullable flavor, CMBlockBufferRef _Nullable * _Nonnull blockBufferOut) { Stop(__func__); }
OSStatus CMTimeCodeFormatDescriptionCreate(CFAllocatorRef _Nullable allocator, CMTimeCodeFormatType timeCodeFormatType, CMTime frameDuration, uint32_t frameQuanta, uint32_t flags, CFDictionaryRef _Nullable extensions, CMTimeCodeFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) { Stop(__func__); }
OSStatus CMTimeCodeFormatDescriptionCreateFromBigEndianTimeCodeDescriptionBlockBuffer(CFAllocatorRef _Nullable allocator, CMBlockBufferRef _Nonnull timeCodeDescriptionBlockBuffer, CMTimeCodeDescriptionFlavor _Nullable flavor, CMTimeCodeFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) { Stop(__func__); }
OSStatus CMTimeCodeFormatDescriptionCreateFromBigEndianTimeCodeDescriptionData(CFAllocatorRef _Nullable allocator, const uint8_t * _Nonnull timeCodeDescriptionData, size_t size, CMTimeCodeDescriptionFlavor _Nullable flavor, CMTimeCodeFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) { Stop(__func__); }
CMTime CMTimeCodeFormatDescriptionGetFrameDuration(CMTimeCodeFormatDescriptionRef _Nonnull timeCodeFormatDescription) { Stop(__func__); }
uint32_t CMTimeCodeFormatDescriptionGetFrameQuanta(CMTimeCodeFormatDescriptionRef _Nonnull timeCodeFormatDescription) { Stop(__func__); }
uint32_t CMTimeCodeFormatDescriptionGetTimeCodeFlags(CMTimeCodeFormatDescriptionRef _Nonnull desc) { Stop(__func__); }
int32_t CMTimeCompare(CMTime time1, CMTime time2) { Stop(__func__); }
CMTime CMTimeConvertScale(CMTime time, int32_t newTimescale, CMTimeRoundingMethod method) { Stop(__func__); }
CFDictionaryRef _Nullable CMTimeCopyAsDictionary(CMTime time, CFAllocatorRef _Nullable allocator) { Stop(__func__); }
CFStringRef _Nullable CMTimeCopyDescription(CFAllocatorRef _Nullable allocator, CMTime time) { Stop(__func__); }
CMTime CMTimeFoldIntoRange(CMTime time, CMTimeRange foldRange) { Stop(__func__); }
Float64 CMTimeGetSeconds(CMTime time) { Stop(__func__); }
CMTime CMTimeMake(int64_t value, int32_t timescale) { Stop(__func__); }
CMTime CMTimeMakeFromDictionary(CFDictionaryRef _Nullable dictionaryRepresentation) { Stop(__func__); }
CMTime CMTimeMakeWithEpoch(int64_t value, int32_t timescale, int64_t epoch) { Stop(__func__); }
CMTime CMTimeMakeWithSeconds(Float64 seconds, int32_t preferredTimescale) { Stop(__func__); }
CMTime CMTimeMapDurationFromRangeToRange(CMTime dur, CMTimeRange fromRange, CMTimeRange toRange) { Stop(__func__); }
CMTime CMTimeMapTimeFromRangeToRange(CMTime t, CMTimeRange fromRange, CMTimeRange toRange) { Stop(__func__); }
CFDictionaryRef _Nullable CMTimeMappingCopyAsDictionary(CMTimeMapping mapping, CFAllocatorRef _Nullable allocator) { Stop(__func__); }
CFStringRef _Nullable CMTimeMappingCopyDescription(CFAllocatorRef _Nullable allocator, CMTimeMapping mapping) { Stop(__func__); }
CMTimeMapping CMTimeMappingMake(CMTimeRange source, CMTimeRange target) { Stop(__func__); }
CMTimeMapping CMTimeMappingMakeEmpty(CMTimeRange target) { Stop(__func__); }
CMTimeMapping CMTimeMappingMakeFromDictionary(CFDictionaryRef _Nonnull dictionaryRepresentation) { Stop(__func__); }
void CMTimeMappingShow(CMTimeMapping mapping) { Stop(__func__); }
CMTime CMTimeMaximum(CMTime time1, CMTime time2) { Stop(__func__); }
CMTime CMTimeMinimum(CMTime time1, CMTime time2) { Stop(__func__); }
CMTime CMTimeMultiply(CMTime time, int32_t multiplier) { Stop(__func__); }
CMTime CMTimeMultiplyByFloat64(CMTime time, Float64 multiplier) { Stop(__func__); }
CMTime CMTimeMultiplyByRatio(CMTime time, int32_t multiplier, int32_t divisor) { Stop(__func__); }
Boolean CMTimeRangeContainsTime(CMTimeRange range, CMTime time) { Stop(__func__); }
Boolean CMTimeRangeContainsTimeRange(CMTimeRange range, CMTimeRange otherRange) { Stop(__func__); }
CFDictionaryRef _Nullable CMTimeRangeCopyAsDictionary(CMTimeRange range, CFAllocatorRef _Nullable allocator) { Stop(__func__); }
CFStringRef _Nullable CMTimeRangeCopyDescription(CFAllocatorRef _Nullable allocator, CMTimeRange range) { Stop(__func__); }
Boolean CMTimeRangeEqual(CMTimeRange range1, CMTimeRange range2) { Stop(__func__); }
CMTimeRange CMTimeRangeFromTimeToTime(CMTime start, CMTime end) { Stop(__func__); }
CMTime CMTimeRangeGetEnd(CMTimeRange range) { Stop(__func__); }
CMTimeRange CMTimeRangeGetIntersection(CMTimeRange range, CMTimeRange otherRange) { Stop(__func__); }
CMTimeRange CMTimeRangeGetUnion(CMTimeRange range, CMTimeRange otherRange) { Stop(__func__); }
CMTimeRange CMTimeRangeMake(CMTime start, CMTime duration) { Stop(__func__); }
CMTimeRange CMTimeRangeMakeFromDictionary(CFDictionaryRef _Nonnull dictionaryRepresentation) { Stop(__func__); }
void CMTimeRangeShow(CMTimeRange range) { Stop(__func__); }
void CMTimeShow(CMTime time) { Stop(__func__); }
CMTime CMTimeSubtract(CMTime lhs, CMTime rhs) { Stop(__func__); }
OSStatus CMTimebaseAddTimer(CMTimebaseRef _Nonnull timebase, CFRunLoopTimerRef _Nonnull timer, CFRunLoopRef _Nonnull runloop) { Stop(__func__); }
OSStatus CMTimebaseAddTimerDispatchSource(CMTimebaseRef _Nonnull timebase, dispatch_source_t _Nonnull timerSource) { Stop(__func__); }
CMClockOrTimebaseRef _Nonnull CMTimebaseCopySource(CMTimebaseRef _Nonnull timebase) { Stop(__func__); }
CMClockRef _Nullable CMTimebaseCopySourceClock(CMTimebaseRef _Nonnull timebase) { Stop(__func__); }
CMTimebaseRef _Nullable CMTimebaseCopySourceTimebase(CMTimebaseRef _Nonnull timebase) { Stop(__func__); }
CMClockRef _Nonnull CMTimebaseCopyUltimateSourceClock(CMTimebaseRef _Nonnull timebase) { Stop(__func__); }
OSStatus CMTimebaseCreateWithSourceClock(CFAllocatorRef _Nullable allocator, CMClockRef _Nonnull sourceClock, CMTimebaseRef _Nullable * _Nonnull timebaseOut) { Stop(__func__); }
OSStatus CMTimebaseCreateWithSourceTimebase(CFAllocatorRef _Nullable allocator, CMTimebaseRef _Nonnull sourceTimebase, CMTimebaseRef _Nullable * _Nonnull timebaseOut) { Stop(__func__); }
Float64 CMTimebaseGetEffectiveRate(CMTimebaseRef _Nonnull timebase) { Stop(__func__); }
CMClockOrTimebaseRef _Nullable CMTimebaseGetMaster(CMTimebaseRef _Nonnull timebase) { Stop(__func__); }
CMClockRef _Nullable CMTimebaseGetMasterClock(CMTimebaseRef _Nonnull timebase) { Stop(__func__); }
CMTimebaseRef _Nullable CMTimebaseGetMasterTimebase(CMTimebaseRef _Nonnull timebase) { Stop(__func__); }
Float64 CMTimebaseGetRate(CMTimebaseRef _Nonnull timebase) { Stop(__func__); }
CMTime CMTimebaseGetTime(CMTimebaseRef _Nonnull timebase) { Stop(__func__); }
OSStatus CMTimebaseGetTimeAndRate(CMTimebaseRef _Nonnull timebase, CMTime * _Nullable timeOut, Float64 * _Nullable rateOut) { Stop(__func__); }
CMTime CMTimebaseGetTimeWithTimeScale(CMTimebaseRef _Nonnull timebase, CMTimeScale timescale, CMTimeRoundingMethod method) { Stop(__func__); }
CFTypeID CMTimebaseGetTypeID(void) { Stop(__func__); }
CMClockRef _Nullable CMTimebaseGetUltimateMasterClock(CMTimebaseRef _Nonnull timebase) { Stop(__func__); }
OSStatus CMTimebaseNotificationBarrier(CMTimebaseRef _Nonnull timebase) { Stop(__func__); }
OSStatus CMTimebaseRemoveTimer(CMTimebaseRef _Nonnull timebase, CFRunLoopTimerRef _Nonnull timer) { Stop(__func__); }
OSStatus CMTimebaseRemoveTimerDispatchSource(CMTimebaseRef _Nonnull timebase, dispatch_source_t _Nonnull timerSource) { Stop(__func__); }
OSStatus CMTimebaseSetAnchorTime(CMTimebaseRef _Nonnull timebase, CMTime timebaseTime, CMTime immediateSourceTime) { Stop(__func__); }
OSStatus CMTimebaseSetRate(CMTimebaseRef _Nonnull timebase, Float64 rate) { Stop(__func__); }
OSStatus CMTimebaseSetRateAndAnchorTime(CMTimebaseRef _Nonnull timebase, Float64 rate, CMTime timebaseTime, CMTime immediateSourceTime) { Stop(__func__); }
OSStatus CMTimebaseSetSourceClock(CMTimebaseRef _Nonnull timebase, CMClockRef _Nonnull newSourceClock) { Stop(__func__); }
OSStatus CMTimebaseSetSourceTimebase(CMTimebaseRef _Nonnull timebase, CMTimebaseRef _Nonnull newSourceTimebase) { Stop(__func__); }
OSStatus CMTimebaseSetTime(CMTimebaseRef _Nonnull timebase, CMTime time) { Stop(__func__); }
OSStatus CMTimebaseSetTimerDispatchSourceNextFireTime(CMTimebaseRef _Nonnull timebase, dispatch_source_t _Nonnull timerSource, CMTime fireTime, uint32_t flags) { Stop(__func__); }
OSStatus CMTimebaseSetTimerDispatchSourceToFireImmediately(CMTimebaseRef _Nonnull timebase, dispatch_source_t _Nonnull timerSource) { Stop(__func__); }
OSStatus CMTimebaseSetTimerNextFireTime(CMTimebaseRef _Nonnull timebase, CFRunLoopTimerRef _Nonnull timer, CMTime fireTime, uint32_t flags) { Stop(__func__); }
OSStatus CMTimebaseSetTimerToFireImmediately(CMTimebaseRef _Nonnull timebase, CFRunLoopTimerRef _Nonnull timer) { Stop(__func__); }
OSStatus CMVideoFormatDescriptionCopyAsBigEndianImageDescriptionBlockBuffer(CFAllocatorRef _Nullable allocator, CMVideoFormatDescriptionRef _Nonnull videoFormatDescription, CFStringEncoding stringEncoding, CMImageDescriptionFlavor _Nullable flavor, CMBlockBufferRef _Nullable * _Nonnull blockBufferOut) { Stop(__func__); }
OSStatus CMVideoFormatDescriptionCopyTagCollectionArray(CMVideoFormatDescriptionRef _Nonnull formatDescription, CFArrayRef _Nullable * _Nullable tagCollectionsOut) { Stop(__func__); }
OSStatus CMVideoFormatDescriptionCreate(CFAllocatorRef _Nullable allocator, CMVideoCodecType codecType, int32_t width, int32_t height, CFDictionaryRef _Nullable extensions, CMVideoFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) { Stop(__func__); }
OSStatus CMVideoFormatDescriptionCreateForImageBuffer(CFAllocatorRef _Nullable allocator, CVImageBufferRef _Nonnull imageBuffer, CMVideoFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) { Stop(__func__); }
OSStatus CMVideoFormatDescriptionCreateFromBigEndianImageDescriptionBlockBuffer(CFAllocatorRef _Nullable allocator, CMBlockBufferRef _Nonnull imageDescriptionBlockBuffer, CFStringEncoding stringEncoding, CMImageDescriptionFlavor _Nullable flavor, CMVideoFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) { Stop(__func__); }
OSStatus CMVideoFormatDescriptionCreateFromBigEndianImageDescriptionData(CFAllocatorRef _Nullable allocator, const uint8_t * _Nonnull imageDescriptionData, size_t size, CFStringEncoding stringEncoding, CMImageDescriptionFlavor _Nullable flavor, CMVideoFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) { Stop(__func__); }
OSStatus CMVideoFormatDescriptionCreateFromH264ParameterSets(CFAllocatorRef _Nullable allocator, size_t parameterSetCount, const uint8_t *const _Nonnull * _Nonnull parameterSetPointers, const size_t * _Nonnull parameterSetSizes, int NALUnitHeaderLength, CMFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) { Stop(__func__); }
OSStatus CMVideoFormatDescriptionCreateFromHEVCParameterSets(CFAllocatorRef _Nullable allocator, size_t parameterSetCount, const uint8_t *const _Nonnull * _Nonnull parameterSetPointers, const size_t * _Nonnull parameterSetSizes, int NALUnitHeaderLength, CFDictionaryRef _Nullable extensions, CMFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) { Stop(__func__); }
CGRect CMVideoFormatDescriptionGetCleanAperture(CMVideoFormatDescriptionRef _Nonnull videoDesc, Boolean originIsAtTopLeft) { Stop(__func__); }
CMVideoDimensions CMVideoFormatDescriptionGetDimensions(CMVideoFormatDescriptionRef _Nonnull videoDesc) { Stop(__func__); }
CFArrayRef _Nonnull CMVideoFormatDescriptionGetExtensionKeysCommonWithImageBuffers(void) { Stop(__func__); }
OSStatus CMVideoFormatDescriptionGetH264ParameterSetAtIndex(CMFormatDescriptionRef _Nonnull videoDesc, size_t parameterSetIndex, const uint8_t * _Nullable * _Nullable parameterSetPointerOut, size_t * _Nullable parameterSetSizeOut, size_t * _Nullable parameterSetCountOut, int * _Nullable NALUnitHeaderLengthOut) { Stop(__func__); }
OSStatus CMVideoFormatDescriptionGetHEVCParameterSetAtIndex(CMFormatDescriptionRef _Nonnull videoDesc, size_t parameterSetIndex, const uint8_t * _Nullable * _Nullable parameterSetPointerOut, size_t * _Nullable parameterSetSizeOut, size_t * _Nullable parameterSetCountOut, int * _Nullable NALUnitHeaderLengthOut) { Stop(__func__); }
CGSize CMVideoFormatDescriptionGetPresentationDimensions(CMVideoFormatDescriptionRef _Nonnull videoDesc, Boolean usePixelAspectRatio, Boolean useCleanAperture) { Stop(__func__); }
Boolean CMVideoFormatDescriptionMatchesImageBuffer(CMVideoFormatDescriptionRef _Nonnull desc, CVImageBufferRef _Nonnull imageBuffer) { Stop(__func__); }

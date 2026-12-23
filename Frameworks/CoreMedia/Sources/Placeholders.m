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

#if !TARGET_OS_IPHONE
OSStatus CMAudioDeviceClockCreate(CFAllocatorRef _Nullable allocator, CFStringRef _Nullable deviceUID, CMClockRef _Nullable * _Nonnull clockOut) { Stop(__func__); }
OSStatus CMAudioDeviceClockCreateFromAudioDeviceID(CFAllocatorRef _Nullable allocator, AudioDeviceID deviceID, CMClockRef _Nullable * _Nonnull clockOut) { Stop(__func__); }
OSStatus CMAudioDeviceClockGetAudioDevice(CMClockRef _Nonnull clock, CFStringRef _Nullable * _Nullable deviceUIDOut, AudioDeviceID * _Nullable deviceIDOut, Boolean * _Nullable trackingDefaultDeviceOut) { Stop(__func__); }
OSStatus CMAudioDeviceClockSetAudioDeviceID(CMClockRef _Nonnull clock, AudioDeviceID deviceID) { Stop(__func__); }
OSStatus CMAudioDeviceClockSetAudioDeviceUID(CMClockRef _Nonnull clock, CFStringRef _Nullable deviceUID) { Stop(__func__); }
#endif
OSStatus CMAudioFormatDescriptionCopyAsBigEndianSoundDescriptionBlockBuffer(CFAllocatorRef _Nullable allocator, CMAudioFormatDescriptionRef _Nonnull audioFormatDescription, CMSoundDescriptionFlavor _Nullable flavor, CMBlockBufferRef _Nullable * _Nonnull blockBufferOut) { Stop(__func__); }
OSStatus CMAudioFormatDescriptionCreateFromBigEndianSoundDescriptionBlockBuffer(CFAllocatorRef _Nullable allocator, CMBlockBufferRef _Nonnull soundDescriptionBlockBuffer, CMSoundDescriptionFlavor _Nullable flavor, CMAudioFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) { Stop(__func__); }
OSStatus CMAudioFormatDescriptionCreateFromBigEndianSoundDescriptionData(CFAllocatorRef _Nullable allocator, const uint8_t * _Nonnull soundDescriptionData, size_t size, CMSoundDescriptionFlavor _Nullable flavor, CMAudioFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) { Stop(__func__); }
OSStatus CMAudioFormatDescriptionCreateSummary(CFAllocatorRef _Nullable allocator, CFArrayRef _Nonnull formatDescriptionArray, uint32_t flags, CMAudioFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) { Stop(__func__); }
OSStatus CMClosedCaptionFormatDescriptionCopyAsBigEndianClosedCaptionDescriptionBlockBuffer(CFAllocatorRef _Nullable allocator, CMClosedCaptionFormatDescriptionRef _Nonnull closedCaptionFormatDescription, CMClosedCaptionDescriptionFlavor _Nullable flavor, CMBlockBufferRef _Nullable * _Nonnull blockBufferOut) { Stop(__func__); }
OSStatus CMClosedCaptionFormatDescriptionCreateFromBigEndianClosedCaptionDescriptionBlockBuffer(CFAllocatorRef _Nullable allocator, CMBlockBufferRef _Nonnull closedCaptionDescriptionBlockBuffer, CMClosedCaptionDescriptionFlavor _Nullable flavor, CMClosedCaptionFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) { Stop(__func__); }
OSStatus CMClosedCaptionFormatDescriptionCreateFromBigEndianClosedCaptionDescriptionData(CFAllocatorRef _Nullable allocator, const uint8_t * _Nonnull closedCaptionDescriptionData, size_t size, CMClosedCaptionDescriptionFlavor _Nullable flavor, CMClosedCaptionFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) { Stop(__func__); }
Boolean CMDoesBigEndianSoundDescriptionRequireLegacyCBRSampleTableLayout(CMBlockBufferRef _Nonnull soundDescriptionBlockBuffer, CMSoundDescriptionFlavor _Nullable flavor) { Stop(__func__); }
OSStatus CMMetadataFormatDescriptionCopyAsBigEndianMetadataDescriptionBlockBuffer(CFAllocatorRef _Nullable allocator, CMMetadataFormatDescriptionRef _Nonnull metadataFormatDescription, CMMetadataDescriptionFlavor _Nullable flavor, CMBlockBufferRef _Nullable * _Nonnull blockBufferOut) { Stop(__func__); }
OSStatus CMMetadataFormatDescriptionCreateFromBigEndianMetadataDescriptionBlockBuffer(CFAllocatorRef _Nullable allocator, CMBlockBufferRef _Nonnull metadataDescriptionBlockBuffer, CMMetadataDescriptionFlavor _Nullable flavor, CMMetadataFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) { Stop(__func__); }
OSStatus CMMetadataFormatDescriptionCreateFromBigEndianMetadataDescriptionData(CFAllocatorRef _Nullable allocator, const uint8_t * _Nonnull metadataDescriptionData, size_t size, CMMetadataDescriptionFlavor _Nullable flavor, CMMetadataFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) { Stop(__func__); }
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
OSStatus CMTextFormatDescriptionCopyAsBigEndianTextDescriptionBlockBuffer(CFAllocatorRef _Nullable allocator, CMTextFormatDescriptionRef _Nonnull textFormatDescription, CMTextDescriptionFlavor _Nullable flavor, CMBlockBufferRef _Nullable * _Nonnull blockBufferOut) { Stop(__func__); }
OSStatus CMTextFormatDescriptionCreateFromBigEndianTextDescriptionBlockBuffer(CFAllocatorRef _Nullable allocator, CMBlockBufferRef _Nonnull textDescriptionBlockBuffer, CMTextDescriptionFlavor _Nullable flavor, CMMediaType mediaType, CMTextFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) { Stop(__func__); }
OSStatus CMTextFormatDescriptionCreateFromBigEndianTextDescriptionData(CFAllocatorRef _Nullable allocator, const uint8_t * _Nonnull textDescriptionData, size_t size, CMTextDescriptionFlavor _Nullable flavor, CMMediaType mediaType, CMTextFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) { Stop(__func__); }
OSStatus CMTimeCodeFormatDescriptionCopyAsBigEndianTimeCodeDescriptionBlockBuffer(CFAllocatorRef _Nullable allocator, CMTimeCodeFormatDescriptionRef _Nonnull timeCodeFormatDescription, CMTimeCodeDescriptionFlavor _Nullable flavor, CMBlockBufferRef _Nullable * _Nonnull blockBufferOut) { Stop(__func__); }
OSStatus CMTimeCodeFormatDescriptionCreateFromBigEndianTimeCodeDescriptionBlockBuffer(CFAllocatorRef _Nullable allocator, CMBlockBufferRef _Nonnull timeCodeDescriptionBlockBuffer, CMTimeCodeDescriptionFlavor _Nullable flavor, CMTimeCodeFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) { Stop(__func__); }
OSStatus CMTimeCodeFormatDescriptionCreateFromBigEndianTimeCodeDescriptionData(CFAllocatorRef _Nullable allocator, const uint8_t * _Nonnull timeCodeDescriptionData, size_t size, CMTimeCodeDescriptionFlavor _Nullable flavor, CMTimeCodeFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) { Stop(__func__); }
OSStatus CMVideoFormatDescriptionCopyAsBigEndianImageDescriptionBlockBuffer(CFAllocatorRef _Nullable allocator, CMVideoFormatDescriptionRef _Nonnull videoFormatDescription, CFStringEncoding stringEncoding, CMImageDescriptionFlavor _Nullable flavor, CMBlockBufferRef _Nullable * _Nonnull blockBufferOut) { Stop(__func__); }
OSStatus CMVideoFormatDescriptionCreateFromBigEndianImageDescriptionBlockBuffer(CFAllocatorRef _Nullable allocator, CMBlockBufferRef _Nonnull imageDescriptionBlockBuffer, CFStringEncoding stringEncoding, CMImageDescriptionFlavor _Nullable flavor, CMVideoFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) { Stop(__func__); }
OSStatus CMVideoFormatDescriptionCreateFromBigEndianImageDescriptionData(CFAllocatorRef _Nullable allocator, const uint8_t * _Nonnull imageDescriptionData, size_t size, CFStringEncoding stringEncoding, CMImageDescriptionFlavor _Nullable flavor, CMVideoFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) { Stop(__func__); }

#pragma once
#include <os/availability.h>
#include <CoreMedia/CMBase.h>
#include <CoreMedia/CMFormatDescription.h>
#include <CoreMedia/CMBlockBuffer.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0)) : OSStatus {
    /// An argument makes no sense.
    kCMFormatDescriptionBridgeError_InvalidParameter = -12712,
    /// There wasn't enough memory.
    kCMFormatDescriptionBridgeError_AllocationFailed = -12713,
    /// The error: invalid serialized sample description.
    kCMFormatDescriptionBridgeError_InvalidSerializedSampleDescription = -12714,
    /// The error: invalid format description.
    kCMFormatDescriptionBridgeError_InvalidFormatDescription = -12715,
    /// The error: incompatible format description.
    kCMFormatDescriptionBridgeError_IncompatibleFormatDescription = -12716,
    /// The error: unsupported sample description flavor.
    kCMFormatDescriptionBridgeError_UnsupportedSampleDescriptionFlavor = -12717,
    /// The error: invalid slice.
    kCMFormatDescriptionBridgeError_InvalidSlice = -12719
};
#else

enum API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    /// An argument makes no sense.
    kCMFormatDescriptionBridgeError_InvalidParameter = -12712,
    /// There wasn't enough memory.
    kCMFormatDescriptionBridgeError_AllocationFailed = -12713,
    /// The error: invalid serialized sample description.
    kCMFormatDescriptionBridgeError_InvalidSerializedSampleDescription = -12714,
    /// The error: invalid format description.
    kCMFormatDescriptionBridgeError_InvalidFormatDescription = -12715,
    /// The error: incompatible format description.
    kCMFormatDescriptionBridgeError_IncompatibleFormatDescription = -12716,
    /// The error: unsupported sample description flavor.
    kCMFormatDescriptionBridgeError_UnsupportedSampleDescriptionFlavor = -12717,
    /// The error: invalid slice.
    kCMFormatDescriptionBridgeError_InvalidSlice = -12719
};
#endif
/// A variant of the description of pictures in a file.
typedef CFStringRef CMImageDescriptionFlavor __attribute__((swift_wrapper(struct))) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// As in files of the kind quick time movie.
extern const CMImageDescriptionFlavor _Nonnull kCMImageDescriptionFlavor_QuickTimeMovie API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// As in files of the kind ISO family.
extern const CMImageDescriptionFlavor _Nonnull kCMImageDescriptionFlavor_ISOFamily API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// As in files of the kind 3 GP family.
extern const CMImageDescriptionFlavor _Nonnull kCMImageDescriptionFlavor_3GPFamily API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// As in files of the kind ISO family with apple extensions.
extern const CMImageDescriptionFlavor _Nonnull kCMImageDescriptionFlavor_ISOFamilyWithAppleExtensions API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), watchos(9.0), visionos(1.0));
extern OSStatus CMVideoFormatDescriptionCreateFromBigEndianImageDescriptionData(CFAllocatorRef _Nullable allocator, const uint8_t * _Nonnull imageDescriptionData, size_t size, CFStringEncoding stringEncoding, CMImageDescriptionFlavor _Nullable flavor, __attribute__((cf_returns_retained)) CMVideoFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMVideoFormatDescriptionCreateFromBigEndianImageDescriptionBlockBuffer(CFAllocatorRef _Nullable allocator, CMBlockBufferRef _Nonnull imageDescriptionBlockBuffer, CFStringEncoding stringEncoding, CMImageDescriptionFlavor _Nullable flavor, __attribute__((cf_returns_retained)) CMVideoFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMVideoFormatDescriptionCopyAsBigEndianImageDescriptionBlockBuffer(CFAllocatorRef _Nullable allocator, CMVideoFormatDescriptionRef _Nonnull videoFormatDescription, CFStringEncoding stringEncoding, CMImageDescriptionFlavor _Nullable flavor, __attribute__((cf_returns_retained)) CMBlockBufferRef _Nullable * _Nonnull blockBufferOut) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMSwapBigEndianImageDescriptionToHost(uint8_t * _Nonnull imageDescriptionData, size_t imageDescriptionSize) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMSwapHostEndianImageDescriptionToBig(uint8_t * _Nonnull imageDescriptionData, size_t imageDescriptionSize) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// A variant of the description of sound in a file.
typedef CFStringRef CMSoundDescriptionFlavor __attribute__((swift_wrapper(struct))) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// As in files of the kind quick time movie.
extern const CMSoundDescriptionFlavor _Nonnull kCMSoundDescriptionFlavor_QuickTimeMovie API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// As in files of the kind quick time movie v 2.
extern const CMSoundDescriptionFlavor _Nonnull kCMSoundDescriptionFlavor_QuickTimeMovieV2 API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// As in files of the kind ISO family.
extern const CMSoundDescriptionFlavor _Nonnull kCMSoundDescriptionFlavor_ISOFamily API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// As in files of the kind 3 GP family.
extern const CMSoundDescriptionFlavor _Nonnull kCMSoundDescriptionFlavor_3GPFamily API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMAudioFormatDescriptionCreateFromBigEndianSoundDescriptionData(CFAllocatorRef _Nullable allocator, const uint8_t * _Nonnull soundDescriptionData, size_t size, CMSoundDescriptionFlavor _Nullable flavor, __attribute__((cf_returns_retained)) CMAudioFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMAudioFormatDescriptionCreateFromBigEndianSoundDescriptionBlockBuffer(CFAllocatorRef _Nullable allocator, CMBlockBufferRef _Nonnull soundDescriptionBlockBuffer, CMSoundDescriptionFlavor _Nullable flavor, __attribute__((cf_returns_retained)) CMAudioFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMAudioFormatDescriptionCopyAsBigEndianSoundDescriptionBlockBuffer(CFAllocatorRef _Nullable allocator, CMAudioFormatDescriptionRef _Nonnull audioFormatDescription, CMSoundDescriptionFlavor _Nullable flavor, __attribute__((cf_returns_retained)) CMBlockBufferRef _Nullable * _Nonnull blockBufferOut) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern Boolean CMDoesBigEndianSoundDescriptionRequireLegacyCBRSampleTableLayout(CMBlockBufferRef _Nonnull soundDescriptionBlockBuffer, CMSoundDescriptionFlavor _Nullable flavor) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMSwapBigEndianSoundDescriptionToHost(uint8_t * _Nonnull soundDescriptionData, size_t soundDescriptionSize) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMSwapHostEndianSoundDescriptionToBig(uint8_t * _Nonnull soundDescriptionData, size_t soundDescriptionSize) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// A variant of the description of text in a file.
typedef CFStringRef CMTextDescriptionFlavor __attribute__((swift_wrapper(struct))) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMTextFormatDescriptionCreateFromBigEndianTextDescriptionData(CFAllocatorRef _Nullable allocator, const uint8_t * _Nonnull textDescriptionData, size_t size, CMTextDescriptionFlavor _Nullable flavor, CMMediaType mediaType, __attribute__((cf_returns_retained)) CMTextFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMTextFormatDescriptionCreateFromBigEndianTextDescriptionBlockBuffer(CFAllocatorRef _Nullable allocator, CMBlockBufferRef _Nonnull textDescriptionBlockBuffer, CMTextDescriptionFlavor _Nullable flavor, CMMediaType mediaType, __attribute__((cf_returns_retained)) CMTextFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMTextFormatDescriptionCopyAsBigEndianTextDescriptionBlockBuffer(CFAllocatorRef _Nullable allocator, CMTextFormatDescriptionRef _Nonnull textFormatDescription, CMTextDescriptionFlavor _Nullable flavor, __attribute__((cf_returns_retained)) CMBlockBufferRef _Nullable * _Nonnull blockBufferOut) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMSwapBigEndianTextDescriptionToHost(uint8_t * _Nonnull textDescriptionData, size_t textDescriptionSize) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMSwapHostEndianTextDescriptionToBig(uint8_t * _Nonnull textDescriptionData, size_t textDescriptionSize) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// A variant of the description of closed captions in a file.
typedef CFStringRef CMClosedCaptionDescriptionFlavor __attribute__((swift_wrapper(struct))) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMClosedCaptionFormatDescriptionCreateFromBigEndianClosedCaptionDescriptionData(CFAllocatorRef _Nullable allocator, const uint8_t * _Nonnull closedCaptionDescriptionData, size_t size, CMClosedCaptionDescriptionFlavor _Nullable flavor, __attribute__((cf_returns_retained)) CMClosedCaptionFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMClosedCaptionFormatDescriptionCreateFromBigEndianClosedCaptionDescriptionBlockBuffer(CFAllocatorRef _Nullable allocator, CMBlockBufferRef _Nonnull closedCaptionDescriptionBlockBuffer, CMClosedCaptionDescriptionFlavor _Nullable flavor, __attribute__((cf_returns_retained)) CMClosedCaptionFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMClosedCaptionFormatDescriptionCopyAsBigEndianClosedCaptionDescriptionBlockBuffer(CFAllocatorRef _Nullable allocator, CMClosedCaptionFormatDescriptionRef _Nonnull closedCaptionFormatDescription, CMClosedCaptionDescriptionFlavor _Nullable flavor, __attribute__((cf_returns_retained)) CMBlockBufferRef _Nullable * _Nonnull blockBufferOut) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMSwapBigEndianClosedCaptionDescriptionToHost(uint8_t * _Nonnull closedCaptionDescriptionData, size_t closedCaptionDescriptionSize) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMSwapHostEndianClosedCaptionDescriptionToBig(uint8_t * _Nonnull closedCaptionDescriptionData, size_t closedCaptionDescriptionSize) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// A variant of the description of time codes in a file.
typedef CFStringRef CMTimeCodeDescriptionFlavor __attribute__((swift_wrapper(struct))) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMTimeCodeFormatDescriptionCreateFromBigEndianTimeCodeDescriptionData(CFAllocatorRef _Nullable allocator, const uint8_t * _Nonnull timeCodeDescriptionData, size_t size, CMTimeCodeDescriptionFlavor _Nullable flavor, __attribute__((cf_returns_retained)) CMTimeCodeFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMTimeCodeFormatDescriptionCreateFromBigEndianTimeCodeDescriptionBlockBuffer(CFAllocatorRef _Nullable allocator, CMBlockBufferRef _Nonnull timeCodeDescriptionBlockBuffer, CMTimeCodeDescriptionFlavor _Nullable flavor, __attribute__((cf_returns_retained)) CMTimeCodeFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMTimeCodeFormatDescriptionCopyAsBigEndianTimeCodeDescriptionBlockBuffer(CFAllocatorRef _Nullable allocator, CMTimeCodeFormatDescriptionRef _Nonnull timeCodeFormatDescription, CMTimeCodeDescriptionFlavor _Nullable flavor, __attribute__((cf_returns_retained)) CMBlockBufferRef _Nullable * _Nonnull blockBufferOut) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMSwapBigEndianTimeCodeDescriptionToHost(uint8_t * _Nonnull timeCodeDescriptionData, size_t timeCodeDescriptionSize) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMSwapHostEndianTimeCodeDescriptionToBig(uint8_t * _Nonnull timeCodeDescriptionData, size_t timeCodeDescriptionSize) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// A variant of the description of metadata in a file.
typedef CFStringRef CMMetadataDescriptionFlavor __attribute__((swift_wrapper(struct))) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMMetadataFormatDescriptionCreateFromBigEndianMetadataDescriptionData(CFAllocatorRef _Nullable allocator, const uint8_t * _Nonnull metadataDescriptionData, size_t size, CMMetadataDescriptionFlavor _Nullable flavor, __attribute__((cf_returns_retained)) CMMetadataFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMMetadataFormatDescriptionCreateFromBigEndianMetadataDescriptionBlockBuffer(CFAllocatorRef _Nullable allocator, CMBlockBufferRef _Nonnull metadataDescriptionBlockBuffer, CMMetadataDescriptionFlavor _Nullable flavor, __attribute__((cf_returns_retained)) CMMetadataFormatDescriptionRef _Nullable * _Nonnull formatDescriptionOut) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMMetadataFormatDescriptionCopyAsBigEndianMetadataDescriptionBlockBuffer(CFAllocatorRef _Nullable allocator, CMMetadataFormatDescriptionRef _Nonnull metadataFormatDescription, CMMetadataDescriptionFlavor _Nullable flavor, __attribute__((cf_returns_retained)) CMBlockBufferRef _Nullable * _Nonnull blockBufferOut) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMSwapBigEndianMetadataDescriptionToHost(uint8_t * _Nonnull metadataDescriptionData, size_t metadataDescriptionSize) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMSwapHostEndianMetadataDescriptionToBig(uint8_t * _Nonnull metadataDescriptionData, size_t metadataDescriptionSize) API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(6.0), visionos(1.0));

#ifdef __cplusplus
}
#endif

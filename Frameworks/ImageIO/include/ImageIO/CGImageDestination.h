#pragma once
#include <os/availability.h>
#include <ImageIO/ImageIOBase.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) CGImageDestination;
typedef struct CGImageDestination *CGImageDestinationRef;

#ifdef __cplusplus
}
#endif

#include <CoreGraphics/CoreGraphics.h>
#include <ImageIO/CGImageSource.h>
#include <ImageIO/CGImageMetadata.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationLossyCompressionQuality API_AVAILABLE(macos(10.4), ios(4.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationBackgroundColor API_AVAILABLE(macos(10.4), ios(4.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationImageMaxPixelSize API_AVAILABLE(macos(10.10), ios(8.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationEmbedThumbnail API_AVAILABLE(macos(10.10), ios(8.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationOptimizeColorForSharing API_AVAILABLE(macos(10.12), ios(9.3));
__attribute__((visibility("default"))) extern CFTypeID CGImageDestinationGetTypeID(void) API_AVAILABLE(macos(10.4), ios(4.0));
__attribute__((visibility("default"))) extern CFArrayRef _Nonnull CGImageDestinationCopyTypeIdentifiers(void) API_AVAILABLE(macos(10.4), ios(4.0));
__attribute__((visibility("default"))) extern CGImageDestinationRef _Nullable CGImageDestinationCreateWithDataConsumer(CGDataConsumerRef _Nonnull consumer, CFStringRef _Nonnull type, size_t count, CFDictionaryRef _Nullable options) API_AVAILABLE(macos(10.4), ios(4.0));
__attribute__((visibility("default"))) extern CGImageDestinationRef _Nullable CGImageDestinationCreateWithData(CFMutableDataRef _Nonnull data, CFStringRef _Nonnull type, size_t count, CFDictionaryRef _Nullable options) API_AVAILABLE(macos(10.4), ios(4.0));
__attribute__((visibility("default"))) extern CGImageDestinationRef _Nullable CGImageDestinationCreateWithURL(CFURLRef _Nonnull url, CFStringRef _Nonnull type, size_t count, CFDictionaryRef _Nullable options) API_AVAILABLE(macos(10.4), ios(4.0));
__attribute__((visibility("default"))) extern void CGImageDestinationSetProperties(CGImageDestinationRef _Nonnull idst, CFDictionaryRef _Nullable properties) API_AVAILABLE(macos(10.4), ios(4.0));
__attribute__((visibility("default"))) extern void CGImageDestinationAddImage(CGImageDestinationRef _Nonnull idst, CGImageRef _Nonnull image, CFDictionaryRef _Nullable properties) API_AVAILABLE(macos(10.4), ios(4.0));
__attribute__((visibility("default"))) extern void CGImageDestinationAddImageFromSource(CGImageDestinationRef _Nonnull idst, CGImageSourceRef _Nonnull isrc, size_t index, CFDictionaryRef _Nullable properties) API_AVAILABLE(macos(10.4), ios(4.0));
__attribute__((visibility("default"))) extern bool CGImageDestinationFinalize(CGImageDestinationRef _Nonnull idst) API_AVAILABLE(macos(10.4), ios(4.0));
__attribute__((visibility("default"))) extern void CGImageDestinationAddImageAndMetadata(CGImageDestinationRef _Nonnull idst, CGImageRef _Nonnull image, CGImageMetadataRef _Nullable metadata, CFDictionaryRef _Nullable options) API_AVAILABLE(macos(10.8), ios(7.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationPreserveGainMap API_AVAILABLE(macos(11.0), ios(14.1));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationMetadata API_AVAILABLE(macos(10.8), ios(7.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationMergeMetadata API_AVAILABLE(macos(10.8), ios(7.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageMetadataShouldExcludeXMP API_AVAILABLE(macos(10.8), ios(7.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageMetadataShouldExcludeGPS API_AVAILABLE(macos(10.10), ios(8.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationDateTime API_AVAILABLE(macos(10.8), ios(7.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationOrientation API_AVAILABLE(macos(10.8), ios(7.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyEncoder API_AVAILABLE(macos(10.12), ios(10.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyASTCEncoder API_AVAILABLE(macos(10.12), ios(10.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyPVREncoder API_AVAILABLE(macos(10.12), ios(10.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyBCEncoder API_AVAILABLE(macos(10.14), ios(12.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyBCFormat API_AVAILABLE(macos(10.14), ios(12.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyASTCBlockSize API_AVAILABLE(macos(10.12), ios(10.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyASTCBlockSize4x4 API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyASTCBlockSize8x8 API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0));
__attribute__((visibility("default"))) extern bool CGImageDestinationCopyImageSource(CGImageDestinationRef _Nonnull idst, CGImageSourceRef _Nonnull isrc, CFDictionaryRef _Nullable options, CFErrorRef _Nullable * _Nullable err) API_AVAILABLE(macos(10.8), ios(7.0));
__attribute__((visibility("default"))) extern void CGImageDestinationAddAuxiliaryDataInfo(CGImageDestinationRef _Nonnull idst, CFStringRef _Nonnull auxiliaryImageDataType, CFDictionaryRef _Nonnull auxiliaryDataInfoDictionary) API_AVAILABLE(macos(10.13), ios(11.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationEncodeRequest API_AVAILABLE(macos(15), ios(18.0), tvos(18.0), watchos(11.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationEncodeToSDR API_AVAILABLE(macos(15), ios(18.0), tvos(18.0), watchos(11.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationEncodeToISOHDR API_AVAILABLE(macos(15), ios(18.0), tvos(18.0), watchos(11.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationEncodeToISOGainmap API_AVAILABLE(macos(15), ios(18.0), tvos(18.0), watchos(11.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationEncodeRequestOptions API_AVAILABLE(macos(15), ios(18.0), tvos(18.0), watchos(11.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationEncodeBaseIsSDR API_AVAILABLE(macos(15), ios(18.0), tvos(18.0), watchos(11.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationEncodeTonemapMode API_AVAILABLE(macos(15), ios(18.0), tvos(18.0), watchos(11.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationEncodeIsBaseImage API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationEncodeBaseColorSpace API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationEncodeBasePixelFormatRequest API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationEncodeGenerateGainMapWithBaseImage API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationEncodeGainMapPixelFormatRequest API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationEncodeGainMapSubsampleFactor API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationEncodeAlternateColorSpace API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0));

#ifdef __cplusplus
}
#endif

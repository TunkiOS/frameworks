#pragma once
#include <os/availability.h>
#include <ImageIO/ImageIOBase.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) CGImageSource;
typedef struct CGImageSource *CGImageSourceRef;

#ifdef __cplusplus
}
#endif

#include <CoreGraphics/CoreGraphics.h>
#include <ImageIO/CGImageMetadata.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) CGImageSourceStatus : int32_t;
typedef enum CGImageSourceStatus CGImageSourceStatus;

enum CGImageSourceStatus : int32_t {
    kCGImageStatusUnexpectedEOF = -5,
    kCGImageStatusInvalidData = -4,
    kCGImageStatusUnknownType = -3,
    kCGImageStatusReadingHeader = -2,
    kCGImageStatusIncomplete = -1,
    kCGImageStatusComplete = 0
};
#else
typedef int32_t CGImageSourceStatus;

enum {
    kCGImageStatusUnexpectedEOF = -5,
    kCGImageStatusInvalidData = -4,
    kCGImageStatusUnknownType = -3,
    kCGImageStatusReadingHeader = -2,
    kCGImageStatusIncomplete = -1,
    kCGImageStatusComplete = 0
};
#endif
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageSourceTypeIdentifierHint API_AVAILABLE(macos(10.4), ios(4.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageSourceAllowableTypes API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageSourceShouldCache API_AVAILABLE(macos(10.4), ios(4.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageSourceShouldCacheImmediately API_AVAILABLE(macos(10.9), ios(7.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageSourceShouldAllowFloat API_AVAILABLE(macos(10.4), ios(4.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageSourcePrioritizeQuality API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageSourceCreateThumbnailFromImageIfAbsent API_AVAILABLE(macos(10.4), ios(4.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageSourceCreateThumbnailFromImageAlways API_AVAILABLE(macos(10.4), ios(4.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageSourceThumbnailMaxPixelSize API_AVAILABLE(macos(10.4), ios(4.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageSourceCreateThumbnailWithTransform API_AVAILABLE(macos(10.4), ios(4.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageSourceSubsampleFactor API_AVAILABLE(macos(10.11), ios(9.0));
__attribute__((visibility("default"))) extern CFTypeID CGImageSourceGetTypeID(void) API_AVAILABLE(macos(10.4), ios(4.0));
__attribute__((visibility("default"))) extern CFArrayRef _Nonnull CGImageSourceCopyTypeIdentifiers(void) API_AVAILABLE(macos(10.4), ios(4.0));
__attribute__((visibility("default"))) extern CGImageSourceRef _Nullable CGImageSourceCreateWithDataProvider(CGDataProviderRef _Nonnull provider, CFDictionaryRef _Nullable options) API_AVAILABLE(macos(10.4), ios(4.0));
__attribute__((visibility("default"))) extern CGImageSourceRef _Nullable CGImageSourceCreateWithData(CFDataRef _Nonnull data, CFDictionaryRef _Nullable options) API_AVAILABLE(macos(10.4), ios(4.0));
__attribute__((visibility("default"))) extern CGImageSourceRef _Nullable CGImageSourceCreateWithURL(CFURLRef _Nonnull url, CFDictionaryRef _Nullable options) API_AVAILABLE(macos(10.4), ios(4.0));
__attribute__((visibility("default"))) extern CFStringRef _Nullable CGImageSourceGetType(CGImageSourceRef _Nonnull isrc) API_AVAILABLE(macos(10.4), ios(4.0));
__attribute__((visibility("default"))) extern size_t CGImageSourceGetCount(CGImageSourceRef _Nonnull isrc) API_AVAILABLE(macos(10.4), ios(4.0));
__attribute__((visibility("default"))) extern CFDictionaryRef _Nullable CGImageSourceCopyProperties(CGImageSourceRef _Nonnull isrc, CFDictionaryRef _Nullable options) API_AVAILABLE(macos(10.4), ios(4.0));
__attribute__((visibility("default"))) extern CFDictionaryRef _Nullable CGImageSourceCopyPropertiesAtIndex(CGImageSourceRef _Nonnull isrc, size_t index, CFDictionaryRef _Nullable options) API_AVAILABLE(macos(10.4), ios(4.0));
__attribute__((visibility("default"))) extern CGImageMetadataRef _Nullable CGImageSourceCopyMetadataAtIndex(CGImageSourceRef _Nonnull isrc, size_t index, CFDictionaryRef _Nullable options) API_AVAILABLE(macos(10.8), ios(7.0));
__attribute__((visibility("default"))) extern CGImageRef _Nullable CGImageSourceCreateImageAtIndex(CGImageSourceRef _Nonnull isrc, size_t index, CFDictionaryRef _Nullable options) API_AVAILABLE(macos(10.4), ios(4.0));
__attribute__((visibility("default"))) extern void CGImageSourceRemoveCacheAtIndex(CGImageSourceRef _Nonnull isrc, size_t index) API_AVAILABLE(macos(10.9), ios(7.0));
__attribute__((visibility("default"))) extern CGImageRef _Nullable CGImageSourceCreateThumbnailAtIndex(CGImageSourceRef _Nonnull isrc, size_t index, CFDictionaryRef _Nullable options) API_AVAILABLE(macos(10.4), ios(4.0));
__attribute__((visibility("default"))) extern CGImageSourceRef _Nonnull CGImageSourceCreateIncremental(CFDictionaryRef _Nullable options) API_AVAILABLE(macos(10.4), ios(4.0));
__attribute__((visibility("default"))) extern void CGImageSourceUpdateData(CGImageSourceRef _Nonnull isrc, CFDataRef _Nonnull data, bool final) API_AVAILABLE(macos(10.4), ios(4.0));
__attribute__((visibility("default"))) extern void CGImageSourceUpdateDataProvider(CGImageSourceRef _Nonnull isrc, CGDataProviderRef _Nonnull provider, bool final) API_AVAILABLE(macos(10.4), ios(4.0));
__attribute__((visibility("default"))) extern CGImageSourceStatus CGImageSourceGetStatus(CGImageSourceRef _Nonnull isrc) API_AVAILABLE(macos(10.4), ios(4.0));
__attribute__((visibility("default"))) extern CGImageSourceStatus CGImageSourceGetStatusAtIndex(CGImageSourceRef _Nonnull isrc, size_t index) API_AVAILABLE(macos(10.4), ios(4.0));
__attribute__((visibility("default"))) extern size_t CGImageSourceGetPrimaryImageIndex(CGImageSourceRef _Nonnull isrc) API_AVAILABLE(macos(10.14), ios(12.0));
__attribute__((visibility("default"))) extern CFDictionaryRef _Nullable CGImageSourceCopyAuxiliaryDataInfoAtIndex(CGImageSourceRef _Nonnull isrc, size_t index, CFStringRef _Nonnull auxiliaryImageDataType) API_AVAILABLE(macos(10.13), ios(11.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageSourceDecodeRequest API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageSourceDecodeToHDR API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageSourceDecodeToSDR API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageSourceGenerateImageSpecificLumaScaling API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageSourceDecodeRequestOptions API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0));
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGComputeHDRStats API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0));
__attribute__((visibility("default"))) extern OSStatus CGImageSourceSetAllowableTypes(CFArrayRef _Nonnull allowableTypes) API_AVAILABLE(macos(14.2), ios(17.2), tvos(17.2), watchos(10.2));

#ifdef __cplusplus
}
#endif

#pragma once
#include <os/availability.h>
#include <ImageIO/ImageIOBase.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) CGImageSource;
/// A file with images that is read, whole or as it comes.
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
/// How far a file, or one of its images, was read.
typedef enum CGImageSourceStatus CGImageSourceStatus;

enum CGImageSourceStatus : int32_t {
    /// The file ended before there was enough of it.
    kCGImageStatusUnexpectedEOF = -5,
    /// The data is no image that is known, or there is no image at the index.
    kCGImageStatusInvalidData = -4,
    /// Nothing says what kind of file it is.
    kCGImageStatusUnknownType = -3,
    /// There is too little yet to know what it is.
    kCGImageStatusReadingHeader = -2,
    /// More of the file has to come.
    kCGImageStatusIncomplete = -1,
    /// All of it is there.
    kCGImageStatusComplete = 0
};
#else
/// How far a file, or one of its images, was read.
typedef int32_t CGImageSourceStatus;

enum {
    /// The file ended before there was enough of it.
    kCGImageStatusUnexpectedEOF = -5,
    /// The data is no image that is known, or there is no image at the index.
    kCGImageStatusInvalidData = -4,
    /// Nothing says what kind of file it is.
    kCGImageStatusUnknownType = -3,
    /// There is too little yet to know what it is.
    kCGImageStatusReadingHeader = -2,
    /// More of the file has to come.
    kCGImageStatusIncomplete = -1,
    /// All of it is there.
    kCGImageStatusComplete = 0
};
#endif
/// An option: the type that the file probably has. What the file itself shows counts more.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageSourceTypeIdentifierHint API_AVAILABLE(macos(10.4), ios(4.0));
/// An option: the only types, in an array, that the source may read.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageSourceAllowableTypes API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0));
/// An option: whether a decoded image is kept for the next time; it is unless this is false.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageSourceShouldCache API_AVAILABLE(macos(10.4), ios(4.0));
/// An option: whether an image is decoded when it is made. Here it always is.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageSourceShouldCacheImmediately API_AVAILABLE(macos(10.9), ios(7.0));
/// An option: whether an image may have floating-point pixels. None of the formats that are read has them.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageSourceShouldAllowFloat API_AVAILABLE(macos(10.4), ios(4.0));
/// An option: whether a better image is worth more time. It changes nothing here.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageSourcePrioritizeQuality API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0));
/// An option: whether a thumbnail is made from the image when the file has none.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageSourceCreateThumbnailFromImageIfAbsent API_AVAILABLE(macos(10.4), ios(4.0));
/// An option: whether a thumbnail is made from the image even when the file has one.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageSourceCreateThumbnailFromImageAlways API_AVAILABLE(macos(10.4), ios(4.0));
/// An option: the most pixels that a thumbnail is wide or high.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageSourceThumbnailMaxPixelSize API_AVAILABLE(macos(10.4), ios(4.0));
/// An option: whether a thumbnail is turned as the image's orientation says.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageSourceCreateThumbnailWithTransform API_AVAILABLE(macos(10.4), ios(4.0));
/// An option: 2, 4 or 8, by which an image is made smaller when it is read.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageSourceSubsampleFactor API_AVAILABLE(macos(10.11), ios(9.0));
/// Core Foundation's number for the type of sources.
__attribute__((visibility("default"))) extern CFTypeID CGImageSourceGetTypeID(void) API_AVAILABLE(macos(10.4), ios(4.0));
/// The types of the files that can be read.
__attribute__((visibility("default"))) extern CFArrayRef _Nonnull CGImageSourceCopyTypeIdentifiers(void) API_AVAILABLE(macos(10.4), ios(4.0));
/// A source with the data of a provider.
__attribute__((visibility("default"))) extern CGImageSourceRef _Nullable CGImageSourceCreateWithDataProvider(CGDataProviderRef _Nonnull provider, CFDictionaryRef _Nullable options) API_AVAILABLE(macos(10.4), ios(4.0));
/// A source with a file's data. It is made for any data; its status says whether that is an image.
__attribute__((visibility("default"))) extern CGImageSourceRef _Nullable CGImageSourceCreateWithData(CFDataRef _Nonnull data, CFDictionaryRef _Nullable options) API_AVAILABLE(macos(10.4), ios(4.0));
/// A source with the file at a URL; NULL when that can't be read.
__attribute__((visibility("default"))) extern CGImageSourceRef _Nullable CGImageSourceCreateWithURL(CFURLRef _Nonnull url, CFDictionaryRef _Nullable options) API_AVAILABLE(macos(10.4), ios(4.0));
/// The type of the file, or NULL when it isn't known.
__attribute__((visibility("default"))) extern CFStringRef _Nullable CGImageSourceGetType(CGImageSourceRef _Nonnull isrc) API_AVAILABLE(macos(10.4), ios(4.0));
/// How many images the file has, thumbnails not counted.
__attribute__((visibility("default"))) extern size_t CGImageSourceGetCount(CGImageSourceRef _Nonnull isrc) API_AVAILABLE(macos(10.4), ios(4.0));
/// What the file says of itself and of all its images.
__attribute__((visibility("default"))) extern CFDictionaryRef _Nullable CGImageSourceCopyProperties(CGImageSourceRef _Nonnull isrc, CFDictionaryRef _Nullable options) API_AVAILABLE(macos(10.4), ios(4.0));
/// What is known of an image, without its pixels being decoded.
__attribute__((visibility("default"))) extern CFDictionaryRef _Nullable CGImageSourceCopyPropertiesAtIndex(CGImageSourceRef _Nonnull isrc, size_t index, CFDictionaryRef _Nullable options) API_AVAILABLE(macos(10.4), ios(4.0));
/// The metadata of an image: its packet, and in the same terms what its other tags say.
__attribute__((visibility("default"))) extern CGImageMetadataRef _Nullable CGImageSourceCopyMetadataAtIndex(CGImageSourceRef _Nonnull isrc, size_t index, CFDictionaryRef _Nullable options) API_AVAILABLE(macos(10.8), ios(7.0));
/// Decodes an image. One whose file was cut off has the pixels that are there.
__attribute__((visibility("default"))) extern CGImageRef _Nullable CGImageSourceCreateImageAtIndex(CGImageSourceRef _Nonnull isrc, size_t index, CFDictionaryRef _Nullable options) API_AVAILABLE(macos(10.4), ios(4.0));
/// Forgets the decoded pixels of an image.
__attribute__((visibility("default"))) extern void CGImageSourceRemoveCacheAtIndex(CGImageSourceRef _Nonnull isrc, size_t index) API_AVAILABLE(macos(10.9), ios(7.0));
/// Makes a small image, never bigger than the image itself.
__attribute__((visibility("default"))) extern CGImageRef _Nullable CGImageSourceCreateThumbnailAtIndex(CGImageSourceRef _Nonnull isrc, size_t index, CFDictionaryRef _Nullable options) API_AVAILABLE(macos(10.4), ios(4.0));
/// A source without data, which gets it with the update functions.
__attribute__((visibility("default"))) extern CGImageSourceRef _Nonnull CGImageSourceCreateIncremental(CFDictionaryRef _Nullable options) API_AVAILABLE(macos(10.4), ios(4.0));
/// Gives a source all the data that has come so far, and says whether it is all there will be.
__attribute__((visibility("default"))) extern void CGImageSourceUpdateData(CGImageSourceRef _Nonnull isrc, CFDataRef _Nonnull data, bool final) API_AVAILABLE(macos(10.4), ios(4.0));
/// Gives a source all the data that has come so far, from a provider.
__attribute__((visibility("default"))) extern void CGImageSourceUpdateDataProvider(CGImageSourceRef _Nonnull isrc, CGDataProviderRef _Nonnull provider, bool final) API_AVAILABLE(macos(10.4), ios(4.0));
/// How far the file was read.
__attribute__((visibility("default"))) extern CGImageSourceStatus CGImageSourceGetStatus(CGImageSourceRef _Nonnull isrc) API_AVAILABLE(macos(10.4), ios(4.0));
/// How far an image was read.
__attribute__((visibility("default"))) extern CGImageSourceStatus CGImageSourceGetStatusAtIndex(CGImageSourceRef _Nonnull isrc, size_t index) API_AVAILABLE(macos(10.4), ios(4.0));
/// The image that stands for the file: here always the first.
__attribute__((visibility("default"))) extern size_t CGImageSourceGetPrimaryImageIndex(CGImageSourceRef _Nonnull isrc) API_AVAILABLE(macos(10.14), ios(12.0));
/// The data beside an image, such as depths; NULL, as none of the formats that are read has any.
__attribute__((visibility("default"))) extern CFDictionaryRef _Nullable CGImageSourceCopyAuxiliaryDataInfoAtIndex(CGImageSourceRef _Nonnull isrc, size_t index, CFStringRef _Nonnull auxiliaryImageDataType) API_AVAILABLE(macos(10.13), ios(11.0));
/// An option: the range of brightness to decode to. It changes nothing here.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageSourceDecodeRequest API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0));
/// A request for a high range of brightness.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageSourceDecodeToHDR API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0));
/// A request for the standard range of brightness.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageSourceDecodeToSDR API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0));
/// An option for decoding: whether the scale of brightness is computed for the image.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageSourceGenerateImageSpecificLumaScaling API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0));
/// An option: a dictionary of further options for the request.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageSourceDecodeRequestOptions API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0));
/// An option: whether the brightness of the pixels is measured.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGComputeHDRStats API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0));
/// Limits, once and for the whole program, the types that are read. A second call returns -50.
__attribute__((visibility("default"))) extern OSStatus CGImageSourceSetAllowableTypes(CFArrayRef _Nonnull allowableTypes) API_AVAILABLE(macos(14.2), ios(17.2), tvos(17.2), watchos(10.2));

#ifdef __cplusplus
}
#endif

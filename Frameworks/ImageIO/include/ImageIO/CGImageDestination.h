#pragma once
#include <os/availability.h>
#include <ImageIO/ImageIOBase.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) CGImageDestination;
/// A file with images that is written.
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

/// An option: how well JPEG keeps an image, from 0 to 1.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationLossyCompressionQuality API_AVAILABLE(macos(10.4), ios(4.0));
/// An option: the color behind clear pixels, for a format without alpha; white by default.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationBackgroundColor API_AVAILABLE(macos(10.4), ios(4.0));
/// An option: how many pixels the longer side gets. A smaller image is made bigger too.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationImageMaxPixelSize API_AVAILABLE(macos(10.10), ios(8.0));
/// An option: whether a small image goes into the file too. None does here.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationEmbedThumbnail API_AVAILABLE(macos(10.10), ios(8.0));
/// An option: whether the colors are turned into sRGB, which every reader knows.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationOptimizeColorForSharing API_AVAILABLE(macos(10.12), ios(9.3));
/// Core Foundation's number for the type of destinations.
__attribute__((visibility("default"))) extern CFTypeID CGImageDestinationGetTypeID(void) API_AVAILABLE(macos(10.4), ios(4.0));
/// The types of the files that can be written.
__attribute__((visibility("default"))) extern CFArrayRef _Nonnull CGImageDestinationCopyTypeIdentifiers(void) API_AVAILABLE(macos(10.4), ios(4.0));
/// A destination that gives the file to a consumer; NULL when the type can't be written, or not with so many images.
__attribute__((visibility("default"))) extern CGImageDestinationRef _Nullable CGImageDestinationCreateWithDataConsumer(CGDataConsumerRef _Nonnull consumer, CFStringRef _Nonnull type, size_t count, CFDictionaryRef _Nullable options) API_AVAILABLE(macos(10.4), ios(4.0));
/// A destination that puts the file into data, which is emptied at once; NULL when the type can't be written, or not with so many images.
__attribute__((visibility("default"))) extern CGImageDestinationRef _Nullable CGImageDestinationCreateWithData(CFMutableDataRef _Nonnull data, CFStringRef _Nonnull type, size_t count, CFDictionaryRef _Nullable options) API_AVAILABLE(macos(10.4), ios(4.0));
/// A destination that writes a file at the end; NULL also when nothing can be written there.
__attribute__((visibility("default"))) extern CGImageDestinationRef _Nullable CGImageDestinationCreateWithURL(CFURLRef _Nonnull url, CFStringRef _Nonnull type, size_t count, CFDictionaryRef _Nullable options) API_AVAILABLE(macos(10.4), ios(4.0));
/// Sets properties for the file as a whole, such as how often an animation is shown.
__attribute__((visibility("default"))) extern void CGImageDestinationSetProperties(CGImageDestinationRef _Nonnull idst, CFDictionaryRef _Nullable properties) API_AVAILABLE(macos(10.4), ios(4.0));
/// Adds an image, with its properties and options for writing it.
__attribute__((visibility("default"))) extern void CGImageDestinationAddImage(CGImageDestinationRef _Nonnull idst, CGImageRef _Nonnull image, CFDictionaryRef _Nullable properties) API_AVAILABLE(macos(10.4), ios(4.0));
/// Adds an image of a source with all that is said of it. The properties change that, and nulls among them take away.
__attribute__((visibility("default"))) extern void CGImageDestinationAddImageFromSource(CGImageDestinationRef _Nonnull idst, CGImageSourceRef _Nonnull isrc, size_t index, CFDictionaryRef _Nullable properties) API_AVAILABLE(macos(10.4), ios(4.0));
/// Writes the file; false when it can't, when there is no image, or when one couldn't be added. Nothing can be added afterwards.
__attribute__((visibility("default"))) extern bool CGImageDestinationFinalize(CGImageDestinationRef _Nonnull idst) API_AVAILABLE(macos(10.4), ios(4.0));
/// Adds an image with metadata.
__attribute__((visibility("default"))) extern void CGImageDestinationAddImageAndMetadata(CGImageDestinationRef _Nonnull idst, CGImageRef _Nonnull image, CGImageMetadataRef _Nullable metadata, CFDictionaryRef _Nullable options) API_AVAILABLE(macos(10.8), ios(7.0));
/// An option: whether a gain map of the source is kept. No format here has one.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationPreserveGainMap API_AVAILABLE(macos(11.0), ios(14.1));
/// An option for copying a source: the metadata that the copy gets.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationMetadata API_AVAILABLE(macos(10.8), ios(7.0));
/// An option for copying a source: whether the metadata is added to what is there, and doesn't take its place.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationMergeMetadata API_AVAILABLE(macos(10.8), ios(7.0));
/// An option: whether no packet of XMP is written.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageMetadataShouldExcludeXMP API_AVAILABLE(macos(10.8), ios(7.0));
/// An option: whether nothing is written of where the picture was taken.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageMetadataShouldExcludeGPS API_AVAILABLE(macos(10.10), ios(8.0));
/// An option for copying a source: a new date, as a date or as text.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationDateTime API_AVAILABLE(macos(10.8), ios(7.0));
/// An option for copying a source: a new orientation, from 1 to 8.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationOrientation API_AVAILABLE(macos(10.8), ios(7.0));
/// Encode: r.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyEncoder API_AVAILABLE(macos(10.12), ios(10.0));
/// ASTC: encoder.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyASTCEncoder API_AVAILABLE(macos(10.12), ios(10.0));
/// PVR: encoder.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyPVREncoder API_AVAILABLE(macos(10.12), ios(10.0));
/// BC: encoder.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyBCEncoder API_AVAILABLE(macos(10.14), ios(12.0));
/// BC: format.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyBCFormat API_AVAILABLE(macos(10.14), ios(12.0));
/// ASTC: block size.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyASTCBlockSize API_AVAILABLE(macos(10.12), ios(10.0));
/// ASTC: block size 4x4.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyASTCBlockSize4x4 API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0));
/// ASTC: block size 8x8.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImagePropertyASTCBlockSize8x8 API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0));
/// Writes the images of a source, of the destination's type, with other metadata; a JPEG's pixels stay as they are to the byte.
__attribute__((visibility("default"))) extern bool CGImageDestinationCopyImageSource(CGImageDestinationRef _Nonnull idst, CGImageSourceRef _Nonnull isrc, CFDictionaryRef _Nullable options, CFErrorRef _Nullable * _Nullable err) API_AVAILABLE(macos(10.8), ios(7.0));
/// Adds data beside the last image. It does nothing, as none of the formats that are written has room for any.
__attribute__((visibility("default"))) extern void CGImageDestinationAddAuxiliaryDataInfo(CGImageDestinationRef _Nonnull idst, CFStringRef _Nonnull auxiliaryImageDataType, CFDictionaryRef _Nonnull auxiliaryDataInfoDictionary) API_AVAILABLE(macos(10.13), ios(11.0));
/// About encoding for a range of brightness, which is not done here: request.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationEncodeRequest API_AVAILABLE(macos(15), ios(18.0), tvos(18.0), watchos(11.0));
/// About encoding for a range of brightness, which is not done here: to SDR.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationEncodeToSDR API_AVAILABLE(macos(15), ios(18.0), tvos(18.0), watchos(11.0));
/// About encoding for a range of brightness, which is not done here: to ISOHDR.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationEncodeToISOHDR API_AVAILABLE(macos(15), ios(18.0), tvos(18.0), watchos(11.0));
/// About encoding for a range of brightness, which is not done here: to ISO gainmap.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationEncodeToISOGainmap API_AVAILABLE(macos(15), ios(18.0), tvos(18.0), watchos(11.0));
/// About encoding for a range of brightness, which is not done here: request options.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationEncodeRequestOptions API_AVAILABLE(macos(15), ios(18.0), tvos(18.0), watchos(11.0));
/// About encoding for a range of brightness, which is not done here: base is SDR.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationEncodeBaseIsSDR API_AVAILABLE(macos(15), ios(18.0), tvos(18.0), watchos(11.0));
/// About encoding for a range of brightness, which is not done here: tonemap mode.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationEncodeTonemapMode API_AVAILABLE(macos(15), ios(18.0), tvos(18.0), watchos(11.0));
/// About encoding for a range of brightness, which is not done here: is base image.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationEncodeIsBaseImage API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0));
/// About encoding for a range of brightness, which is not done here: base color space.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationEncodeBaseColorSpace API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0));
/// About encoding for a range of brightness, which is not done here: base pixel format request.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationEncodeBasePixelFormatRequest API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0));
/// About encoding for a range of brightness, which is not done here: generate gain map with base image.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationEncodeGenerateGainMapWithBaseImage API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0));
/// About encoding for a range of brightness, which is not done here: gain map pixel format request.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationEncodeGainMapPixelFormatRequest API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0));
/// About encoding for a range of brightness, which is not done here: gain map subsample factor.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationEncodeGainMapSubsampleFactor API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0));
/// About encoding for a range of brightness, which is not done here: alternate color space.
__attribute__((visibility("default"))) extern const CFStringRef _Nonnull kCGImageDestinationEncodeAlternateColorSpace API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0));

#ifdef __cplusplus
}
#endif

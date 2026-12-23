#pragma once
#include <os/availability.h>
#ifdef __OBJC__
#include <CoreImage/CIFilter.h>
#include <CoreImage/CIRAWFilter_Deprecated.h>
#include <CoreImage/CoreImageDefines.h>
#include <CoreVideo/CoreVideo.h>
#include <ImageIO/CGImageProperties.h>

@class NSURL;
@class NSDictionary<__covariant KeyType, __covariant ObjectType>;
@class NSData;
@class NSProgress;
@class CIRAWFilter;
/// A version of the RAW decoder.
typedef NSString *CIRAWDecoderVersion __attribute__((swift_wrapper(enum)));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__
/// No version.
__attribute__((visibility("default"))) extern const CIRAWDecoderVersion _Nonnull CIRAWDecoderVersionNone;
/// Version 9.
__attribute__((visibility("default"))) extern const CIRAWDecoderVersion _Nonnull CIRAWDecoderVersion9 API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0));
/// Version 9, for DNG files.
__attribute__((visibility("default"))) extern const CIRAWDecoderVersion _Nonnull CIRAWDecoderVersion9DNG API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0));
/// Version 8.
__attribute__((visibility("default"))) extern const CIRAWDecoderVersion _Nonnull CIRAWDecoderVersion8;
/// Version 8, for DNG files.
__attribute__((visibility("default"))) extern const CIRAWDecoderVersion _Nonnull CIRAWDecoderVersion8DNG;
/// Version 7.
__attribute__((visibility("default"))) extern const CIRAWDecoderVersion _Nonnull CIRAWDecoderVersion7;
/// Version 7, for DNG files.
__attribute__((visibility("default"))) extern const CIRAWDecoderVersion _Nonnull CIRAWDecoderVersion7DNG;
/// Version 6.
__attribute__((visibility("default"))) extern const CIRAWDecoderVersion _Nonnull CIRAWDecoderVersion6;
/// Version 6, for DNG files.
__attribute__((visibility("default"))) extern const CIRAWDecoderVersion _Nonnull CIRAWDecoderVersion6DNG;

/// Develops the RAW files of cameras. None can be read here, so none is made.
__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0))
@interface CIRAWFilter : CIFilter
/// The cameras whose files can be read, which are none.
@property (readonly, class) NSArray<NSString *> * _Nonnull supportedCameraModels;
/// The cameras that a version can read, which are none.
+ (nonnull NSArray<NSString *> *)supportedCameraModelsWithVersion:(nonnull CIRAWDecoderVersion)version __attribute__((swift_name("supportedCameraModels(version:)"))) API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0));
/// Fetches what the camera needs. There is nothing to fetch.
- (nonnull NSProgress *)downloadResourcesWithTimeout:(NSTimeInterval)timeout completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("downloadResources(timeout:completionHandler:)"))) API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0));
/// Fetches what all cameras need. There is nothing to fetch.
+ (nonnull NSProgress *)downloadAllResourcesWithTimeout:(NSTimeInterval)timeout completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("downloadAllResources(timeout:completionHandler:)"))) API_AVAILABLE(macos(27.2), ios(27.2), tvos(27.2), visionos(27.2));
/// The versions that can read the file.
@property (readonly) NSArray<CIRAWDecoderVersion> * _Nonnull supportedDecoderVersions;
/// The size of the image as taken.
@property (readonly) CGSize nativeSize;
/// The properties of the file.
@property (readonly) NSDictionary * _Nonnull properties;
/// Which way up the image is.
@property (readwrite) CGImagePropertyOrientation orientation;
/// Whether to be quick rather than careful.
@property (getter=isDraftModeEnabled, readwrite) BOOL draftModeEnabled;
/// The version in use.
@property (readwrite, retain) CIRAWDecoderVersion _Nonnull decoderVersion;
/// The size of the result, where 1 is that of the image.
@property (readwrite) float scaleFactor;
/// The change of exposure, in stops.
@property (readwrite) float exposure;
/// The exposure that the camera asks for.
@property (readwrite) float baselineExposure;
/// What is subtracted from dark parts.
@property (readwrite) float shadowBias;
/// How much of the usual tone curve is used.
@property (readwrite) float boostAmount;
/// How much dark parts are lifted.
@property (readwrite) float boostShadowAmount;
/// Whether highlight recovery can be changed.
@property (readonly, getter=isHighlightRecoverySupported) BOOL highlightRecoverySupported API_AVAILABLE(macos(26.0));
/// Whether highlight recovery is on.
@property (getter=isHighlightRecoveryEnabled, readwrite) BOOL highlightRecoveryEnabled API_AVAILABLE(macos(26.0));
/// Whether colors are brought into range.
@property (getter=isGamutMappingEnabled, readwrite) BOOL gamutMappingEnabled;
/// Whether lens correction can be changed.
@property (readonly, getter=isLensCorrectionSupported) BOOL lensCorrectionSupported;
/// Whether lens correction is on.
@property (getter=isLensCorrectionEnabled, readwrite) BOOL lensCorrectionEnabled;
/// Whether luminance noise reduction can be changed.
@property (readonly, getter=isLuminanceNoiseReductionSupported) BOOL luminanceNoiseReductionSupported;
/// The strength of luminance noise reduction.
@property (readwrite) float luminanceNoiseReductionAmount;
/// Whether color noise reduction can be changed.
@property (readonly, getter=isColorNoiseReductionSupported) BOOL colorNoiseReductionSupported;
/// The strength of color noise reduction.
@property (readwrite) float colorNoiseReductionAmount;
/// Whether sharpness can be changed.
@property (readonly, getter=isSharpnessSupported) BOOL sharpnessSupported;
/// The strength of sharpness.
@property (readwrite) float sharpnessAmount;
/// Whether contrast can be changed.
@property (readonly, getter=isContrastSupported) BOOL contrastSupported;
/// The strength of contrast.
@property (readwrite) float contrastAmount;
/// Whether detail can be changed.
@property (readonly, getter=isDetailSupported) BOOL detailSupported;
/// The strength of detail.
@property (readwrite) float detailAmount;
/// Whether moire reduction can be changed.
@property (readonly, getter=isMoireReductionSupported) BOOL moireReductionSupported;
/// The strength of moire reduction.
@property (readwrite) float moireReductionAmount;
/// Whether despeckle can be changed.
@property (readonly, getter=isDespeckleSupported) BOOL despeckleSupported;
/// The strength of despeckle.
@property (readwrite) float despeckleAmount;
/// Whether local tone map can be changed.
@property (readonly, getter=isLocalToneMapSupported) BOOL localToneMapSupported;
/// The strength of local tone map.
@property (readwrite) float localToneMapAmount;
/// How much brighter than white it may be.
@property (readwrite) float extendedDynamicRangeAmount;
/// The white, as x and y.
@property (readwrite) CGPoint neutralChromaticity;
/// The place in the image that is to be gray.
@property (readwrite) CGPoint neutralLocation;
/// The white, as a temperature in kelvins.
@property (readwrite) float neutralTemperature;
/// The white's shift between green and magenta.
@property (readwrite) float neutralTint;
/// A filter that runs while colors are still linear.
@property (readwrite, retain, nullable) CIFilter *linearSpaceFilter;
/// The preview in the file, or nil.
@property (readonly, nullable) CIImage *previewImage;
/// The person's matte in the file, or nil.
@property (readonly, nullable) CIImage *portraitEffectsMatte;
/// The skin matte in the file, or nil.
@property (readonly, nullable) CIImage *semanticSegmentationSkinMatte;
/// The hair matte in the file, or nil.
@property (readonly, nullable) CIImage *semanticSegmentationHairMatte;
/// The glasses matte in the file, or nil.
@property (readonly, nullable) CIImage *semanticSegmentationGlassesMatte;
/// The sky matte in the file, or nil.
@property (readonly, nullable) CIImage *semanticSegmentationSkyMatte;
/// The teeth matte in the file, or nil.
@property (readonly, nullable) CIImage *semanticSegmentationTeethMatte;
/// Returns nil: RAW files aren't read.
+ (nullable instancetype)filterWithImageURL:(nonnull NSURL *)url;
/// Returns nil: RAW files aren't read.
+ (nullable instancetype)filterWithImageData:(nonnull NSData *)data identifierHint:(nullable NSString *)identifierHint;
/// Returns nil: RAW files aren't read.
+ (nullable instancetype)filterWithCVPixelBuffer:(nonnull CVPixelBufferRef)buffer properties:(nonnull NSDictionary *)properties;
@end

#endif

#ifdef __cplusplus
}
#endif

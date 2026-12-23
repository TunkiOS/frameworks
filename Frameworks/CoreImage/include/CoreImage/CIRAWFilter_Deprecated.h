#pragma once
#include <os/availability.h>
#ifdef __OBJC__
#include <CoreImage/CIFilter.h>
#include <CoreImage/CoreImageDefines.h>
#include <CoreVideo/CoreVideo.h>

/// The key of an option for a RAW file.
typedef NSString *CIRAWFilterOption API_DEPRECATED("No longer supported.", macos(10.5, 100000), ios(10.0, 100000), tvos(10.0, 100000)) __attribute__((swift_wrapper(enum)));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__
/// The key of the allow draft mode input.
API_DEPRECATED("No longer supported.", macos(10.5, 100000), ios(10.0, 100000), tvos(10.0, 100000)) __attribute__((visibility("default"))) extern const CIRAWFilterOption kCIInputAllowDraftModeKey;
/// The key of the decoder version input.
API_DEPRECATED("No longer supported.", macos(10.5, 100000), ios(10.0, 100000), tvos(10.0, 100000)) __attribute__((visibility("default"))) extern const CIRAWFilterOption kCIInputDecoderVersionKey;
/// The versions that can read the file.
API_DEPRECATED("No longer supported.", macos(10.5, 100000), ios(10.0, 100000), tvos(10.0, 100000)) __attribute__((visibility("default"))) extern const CIRAWFilterOption kCISupportedDecoderVersionsKey;
/// The key of the baseline exposure input.
API_DEPRECATED("No longer supported.", macos(10.12, 100000), ios(10.0, 100000), tvos(10.0, 100000)) __attribute__((visibility("default"))) extern const CIRAWFilterOption kCIInputBaselineExposureKey;
/// The key of the boost input.
API_DEPRECATED("No longer supported.", macos(10.5, 100000), ios(10.0, 100000), tvos(10.0, 100000)) __attribute__((visibility("default"))) extern const CIRAWFilterOption kCIInputBoostKey;
/// The key of the boost shadow amount input.
API_DEPRECATED("No longer supported.", macos(10.5, 100000), ios(10.0, 100000), tvos(10.0, 100000)) __attribute__((visibility("default"))) extern const CIRAWFilterOption kCIInputBoostShadowAmountKey;
/// The key of the disable gamut map input.
API_DEPRECATED("No longer supported.", macos(10.12, 100000), ios(10.0, 100000), tvos(10.0, 100000)) __attribute__((visibility("default"))) extern const CIRAWFilterOption kCIInputDisableGamutMapKey;
/// The key of the neutral chromaticity x input.
API_DEPRECATED("No longer supported.", macos(10.5, 100000), ios(10.0, 100000), tvos(10.0, 100000)) __attribute__((visibility("default"))) extern const CIRAWFilterOption kCIInputNeutralChromaticityXKey;
/// The key of the neutral chromaticity y input.
API_DEPRECATED("No longer supported.", macos(10.5, 100000), ios(10.0, 100000), tvos(10.0, 100000)) __attribute__((visibility("default"))) extern const CIRAWFilterOption kCIInputNeutralChromaticityYKey;
/// The key of the neutral temperature input.
API_DEPRECATED("No longer supported.", macos(10.5, 100000), ios(10.0, 100000), tvos(10.0, 100000)) __attribute__((visibility("default"))) extern const CIRAWFilterOption kCIInputNeutralTemperatureKey;
/// The key of the neutral tint input.
API_DEPRECATED("No longer supported.", macos(10.5, 100000), ios(10.0, 100000), tvos(10.0, 100000)) __attribute__((visibility("default"))) extern const CIRAWFilterOption kCIInputNeutralTintKey;
/// The key of the neutral location input.
API_DEPRECATED("No longer supported.", macos(10.5, 100000), ios(10.0, 100000), tvos(10.0, 100000)) __attribute__((visibility("default"))) extern const CIRAWFilterOption kCIInputNeutralLocationKey;
/// The key of the scale factor input.
API_DEPRECATED("No longer supported.", macos(10.5, 100000), ios(10.0, 100000), tvos(10.0, 100000)) __attribute__((visibility("default"))) extern const CIRAWFilterOption kCIInputScaleFactorKey;
/// The key of the ignore image orientation input.
API_DEPRECATED("No longer supported.", macos(10.5, 100000), ios(10.0, 100000), tvos(10.0, 100000)) __attribute__((visibility("default"))) extern const CIRAWFilterOption kCIInputIgnoreImageOrientationKey;
/// The key of the image orientation input.
API_DEPRECATED("No longer supported.", macos(10.5, 100000), ios(10.0, 100000), tvos(10.0, 100000)) __attribute__((visibility("default"))) extern const CIRAWFilterOption kCIInputImageOrientationKey;
/// The key of the enable sharpening input.
API_DEPRECATED("No longer supported.", macos(10.5, 100000), ios(10.0, 100000), tvos(10.0, 100000)) __attribute__((visibility("default"))) extern const CIRAWFilterOption kCIInputEnableSharpeningKey;
/// The key of the enable chromatic noise tracking input.
API_DEPRECATED("No longer supported.", macos(10.5, 100000), ios(10.0, 100000), tvos(10.0, 100000)) __attribute__((visibility("default"))) extern const CIRAWFilterOption kCIInputEnableChromaticNoiseTrackingKey;
/// The key of the noise reduction amount input.
API_DEPRECATED("No longer supported.", macos(10.7, 100000), ios(10.0, 100000), tvos(10.0, 100000)) __attribute__((visibility("default"))) extern const CIRAWFilterOption kCIInputNoiseReductionAmountKey;
/// The key of the moire amount input.
API_DEPRECATED("No longer supported.", macos(10.13, 100000), ios(11.0, 100000), tvos(11.0, 100000)) __attribute__((visibility("default"))) extern const CIRAWFilterOption kCIInputMoireAmountKey;
/// The key of the enable vendor lens correction input.
API_DEPRECATED("No longer supported.", macos(10.10, 100000), ios(10.0, 100000), tvos(10.0, 100000)) __attribute__((visibility("default"))) extern const CIRAWFilterOption kCIInputEnableVendorLensCorrectionKey;
/// The key of the luminance noise reduction amount input.
API_DEPRECATED("No longer supported.", macos(10.10, 100000), ios(10.0, 100000), tvos(10.0, 100000)) __attribute__((visibility("default"))) extern const CIRAWFilterOption kCIInputLuminanceNoiseReductionAmountKey;
/// The key of the color noise reduction amount input.
API_DEPRECATED("No longer supported.", macos(10.10, 100000), ios(10.0, 100000), tvos(10.0, 100000)) __attribute__((visibility("default"))) extern const CIRAWFilterOption kCIInputColorNoiseReductionAmountKey;
/// The key of the noise reduction sharpness amount input.
API_DEPRECATED("No longer supported.", macos(10.10, 100000), ios(10.0, 100000), tvos(10.0, 100000)) __attribute__((visibility("default"))) extern const CIRAWFilterOption kCIInputNoiseReductionSharpnessAmountKey;
/// The key of the noise reduction contrast amount input.
API_DEPRECATED("No longer supported.", macos(10.10, 100000), ios(10.0, 100000), tvos(10.0, 100000)) __attribute__((visibility("default"))) extern const CIRAWFilterOption kCIInputNoiseReductionContrastAmountKey;
/// The key of the noise reduction detail amount input.
API_DEPRECATED("No longer supported.", macos(10.10, 100000), ios(10.0, 100000), tvos(10.0, 100000)) __attribute__((visibility("default"))) extern const CIRAWFilterOption kCIInputNoiseReductionDetailAmountKey;
/// The key of the enable EDR mode input.
API_DEPRECATED("No longer supported.", macos(10.14, 100000), ios(12.0, 100000), tvos(12.0, 100000)) __attribute__((visibility("default"))) extern const CIRAWFilterOption kCIInputEnableEDRModeKey;
/// The key of the local tone map amount input.
API_DEPRECATED("No longer supported.", macos(11.1, 100000), ios(14.3, 100000), tvos(14.3, 100000)) __attribute__((visibility("default"))) extern const CIRAWFilterOption kCIInputLocalToneMapAmountKey;
/// A filter that runs while colors are still linear.
API_DEPRECATED("No longer supported.", macos(10.7, 100000), ios(10.0, 100000), tvos(10.0, 100000)) __attribute__((visibility("default"))) extern const CIRAWFilterOption kCIInputLinearSpaceFilter;
/// The size of the image as taken.
API_DEPRECATED("No longer supported.", macos(10.5, 100000), ios(10.0, 100000), tvos(10.0, 100000)) __attribute__((visibility("default"))) extern const CIRAWFilterOption kCIOutputNativeSizeKey;
/// The inputs that have an effect.
API_DEPRECATED("No longer supported.", macos(10.7, 100000), ios(10.0, 100000), tvos(10.0, 100000)) __attribute__((visibility("default"))) extern const CIRAWFilterOption kCIActiveKeys;
/// The properties of the file.
API_DEPRECATED("No longer supported.", macos(12.0, 100000), ios(15.0, 100000), tvos(15.0, 100000)) __attribute__((visibility("default"))) extern const CIRAWFilterOption kCIPropertiesKey;

/// The former way to read RAW files.
@interface CIFilter(CIRAWFilter)
/// Returns nil: RAW files aren't read.
+ (CIFilter *)filterWithImageURL:(NSURL *)url options:(NSDictionary<CIRAWFilterOption,id> *)options API_DEPRECATED("No longer supported.", macos(10.5, 100000), ios(10.0, 100000), tvos(10.0, 100000));
/// Returns nil: RAW files aren't read.
+ (CIFilter *)filterWithImageData:(NSData *)data options:(NSDictionary<CIRAWFilterOption,id> *)options API_DEPRECATED("No longer supported.", macos(10.5, 100000), ios(10.0, 100000), tvos(10.0, 100000));
/// Returns nil: RAW files aren't read.
+ (CIFilter *)filterWithCVPixelBuffer:(CVPixelBufferRef)pixelBuffer properties:(NSDictionary *)properties options:(NSDictionary<CIRAWFilterOption,id> *)options API_DEPRECATED("No longer supported.", macos(10.12, 100000), ios(10.0, 100000), tvos(10.0, 100000));
/// The cameras whose files can be read, which are none.
+ (NSArray<NSString *> *)supportedRawCameraModels API_DEPRECATED("No longer supported.", macos(10.15, 100000), ios(13.0, 100000), tvos(13.0, 100000));
@end

#endif

#ifdef __cplusplus
}
#endif

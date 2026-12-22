#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const AVVideoCodecKey API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
typedef NSString *AVVideoCodecType __attribute__((swift_wrapper(enum)));
extern const AVVideoCodecType AVVideoCodecTypeHEVC API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern const AVVideoCodecType AVVideoCodecTypeH264 API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern const AVVideoCodecType AVVideoCodecTypeJPEG API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern const AVVideoCodecType AVVideoCodecTypeJPEGXL API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
extern const AVVideoCodecType AVVideoCodecTypeAppleProRes4444 API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos, visionos);
extern const AVVideoCodecType AVVideoCodecTypeAppleProRes4444XQ API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0)) API_UNAVAILABLE(watchos, visionos);
extern const AVVideoCodecType AVVideoCodecTypeAppleProRes422 API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos, visionos);
extern const AVVideoCodecType AVVideoCodecTypeAppleProRes422HQ API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos, visionos);
extern const AVVideoCodecType AVVideoCodecTypeAppleProRes422LT API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos, visionos);
extern const AVVideoCodecType AVVideoCodecTypeAppleProRes422Proxy API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos, visionos);
extern const AVVideoCodecType AVVideoCodecTypeAppleProResRAW API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos) __attribute__((swift_name("proResRAW")));
extern const AVVideoCodecType AVVideoCodecTypeAppleProResRAWHQ API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos) __attribute__((swift_name("proResRAWHQ")));
extern const AVVideoCodecType AVVideoCodecTypeHEVCWithAlpha API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoCodecHEVC API_DEPRECATED("No longer supported.", macos(10.13, 10.13), ios(11.0, 11.0), tvos(11.0, 11.0)) API_UNAVAILABLE(watchos, visionos);
extern NSString *const AVVideoCodecH264 API_DEPRECATED("No longer supported.", macos(10.7, 10.13), ios(4.0, 11.0), tvos(9.0, 11.0)) API_UNAVAILABLE(watchos, visionos);
extern NSString *const AVVideoCodecJPEG API_DEPRECATED("No longer supported.", macos(10.7, 10.13), ios(4.0, 11.0), tvos(9.0, 11.0)) API_UNAVAILABLE(watchos, visionos);
extern NSString *const AVVideoCodecAppleProRes4444 API_DEPRECATED("No longer supported.", macos(10.7, 10.13)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
extern NSString *const AVVideoCodecAppleProRes422 API_DEPRECATED("No longer supported.", macos(10.7, 10.13)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
extern NSString *const AVVideoWidthKey API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoHeightKey API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoPixelAspectRatioKey API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoPixelAspectRatioHorizontalSpacingKey API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoPixelAspectRatioVerticalSpacingKey API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoCleanApertureKey API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoCleanApertureWidthKey API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoCleanApertureHeightKey API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoCleanApertureHorizontalOffsetKey API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoCleanApertureVerticalOffsetKey API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoScalingModeKey API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoScalingModeFit API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoScalingModeResize API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoScalingModeResizeAspect API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoScalingModeResizeAspectFill API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoColorPropertiesKey API_AVAILABLE(macos(10.7), ios(10.0), tvos(10.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoColorPrimariesKey API_AVAILABLE(macos(10.7), ios(10.0), tvos(10.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoColorPrimaries_ITU_R_709_2 API_AVAILABLE(macos(10.7), ios(10.0), tvos(10.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoColorPrimaries_EBU_3213 API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
extern NSString *const AVVideoColorPrimaries_SMPTE_C API_AVAILABLE(macos(10.7), ios(10.0), tvos(10.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoColorPrimaries_P3_D65 API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoColorPrimaries_ITU_R_2020 API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoTransferFunctionKey API_AVAILABLE(macos(10.7), ios(10.0), tvos(10.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoTransferFunction_ITU_R_709_2 API_AVAILABLE(macos(10.7), ios(10.0), tvos(10.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoTransferFunction_SMPTE_240M_1995 API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
extern NSString *const AVVideoTransferFunction_SMPTE_ST_2084_PQ API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoTransferFunction_ITU_R_2100_HLG API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoTransferFunction_Linear API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoTransferFunction_IEC_sRGB API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoYCbCrMatrixKey API_AVAILABLE(macos(10.7), ios(10.0), tvos(10.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoYCbCrMatrix_ITU_R_709_2 API_AVAILABLE(macos(10.7), ios(10.0), tvos(10.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoYCbCrMatrix_ITU_R_601_4 API_AVAILABLE(macos(10.7), ios(10.0), tvos(10.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoYCbCrMatrix_SMPTE_240M_1995 API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
extern NSString *const AVVideoYCbCrMatrix_ITU_R_2020 API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoLogTransferFunctionKey API_AVAILABLE(macos(27), ios(27), tvos(27), visionos(27)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoLogTransferFunction_AppleLog API_AVAILABLE(macos(27), ios(27), tvos(27), visionos(27)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoLogTransferFunction_AppleLog2 API_AVAILABLE(macos(27), ios(27), tvos(27), visionos(27)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoAllowWideColorKey API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoCompressionPropertiesKey API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoAverageBitRateKey API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoQualityKey API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoMaxKeyFrameIntervalKey API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoMaxKeyFrameIntervalDurationKey API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoAppleProRAWBitDepthKey API_AVAILABLE(macos(11.1), ios(14.3), tvos(14.3), watchos(7.2), visionos(1.0));
extern NSString *const AVVideoAllowFrameReorderingKey API_AVAILABLE(macos(10.10), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoProfileLevelKey API_AVAILABLE(macos(10.8), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoProfileLevelH264Baseline30 API_AVAILABLE(macos(10.8), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoProfileLevelH264Baseline31 API_AVAILABLE(macos(10.8), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoProfileLevelH264Baseline41 API_AVAILABLE(macos(10.8), ios(5.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoProfileLevelH264BaselineAutoLevel API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoProfileLevelH264Main30 API_AVAILABLE(macos(10.8), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoProfileLevelH264Main31 API_AVAILABLE(macos(10.8), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoProfileLevelH264Main32 API_AVAILABLE(macos(10.8), ios(5.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoProfileLevelH264Main41 API_AVAILABLE(macos(10.8), ios(5.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoProfileLevelH264MainAutoLevel API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoProfileLevelH264High40 API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoProfileLevelH264High41 API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoProfileLevelH264HighAutoLevel API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoH264EntropyModeKey API_AVAILABLE(macos(10.10), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoH264EntropyModeCAVLC API_AVAILABLE(macos(10.10), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoH264EntropyModeCABAC API_AVAILABLE(macos(10.10), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoExpectedSourceFrameRateKey API_AVAILABLE(macos(10.10), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoAverageNonDroppableFrameRateKey API_AVAILABLE(macos(10.10), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVVideoDecompressionPropertiesKey API_AVAILABLE(macos(10.13), ios(17.0), visionos(1.0), tvos(26.4), watchos(26.4));
extern NSString *const AVVideoEncoderSpecificationKey API_AVAILABLE(macos(10.10)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
typedef NSString *AVVideoApertureMode __attribute__((swift_wrapper(enum)));
extern const AVVideoApertureMode AVVideoApertureModeCleanAperture API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern const AVVideoApertureMode AVVideoApertureModeProductionAperture API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern const AVVideoApertureMode AVVideoApertureModeEncodedPixels API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);

#ifdef __cplusplus
}
#endif

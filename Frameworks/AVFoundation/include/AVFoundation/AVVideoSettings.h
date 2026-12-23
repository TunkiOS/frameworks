#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// How pictures are coded.
extern NSString *const _Nonnull AVVideoCodecKey API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// A way to code pictures.
typedef NSString *AVVideoCodecType __attribute__((swift_wrapper(enum)));
/// Pictures coded as HEVC.
extern const AVVideoCodecType _Nonnull AVVideoCodecTypeHEVC API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Pictures coded as H264.
extern const AVVideoCodecType _Nonnull AVVideoCodecTypeH264 API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Pictures coded as JPEG.
extern const AVVideoCodecType _Nonnull AVVideoCodecTypeJPEG API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Pictures coded as JPEGXL.
extern const AVVideoCodecType _Nonnull AVVideoCodecTypeJPEGXL API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
/// Pictures coded as AppleProRes4444.
extern const AVVideoCodecType _Nonnull AVVideoCodecTypeAppleProRes4444 API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos, visionos);
/// Pictures coded as AppleProRes4444XQ.
extern const AVVideoCodecType _Nonnull AVVideoCodecTypeAppleProRes4444XQ API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0)) API_UNAVAILABLE(watchos, visionos);
/// Pictures coded as AppleProRes422.
extern const AVVideoCodecType _Nonnull AVVideoCodecTypeAppleProRes422 API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos, visionos);
/// Pictures coded as AppleProRes422HQ.
extern const AVVideoCodecType _Nonnull AVVideoCodecTypeAppleProRes422HQ API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos, visionos);
/// Pictures coded as AppleProRes422LT.
extern const AVVideoCodecType _Nonnull AVVideoCodecTypeAppleProRes422LT API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos, visionos);
/// Pictures coded as AppleProRes422Proxy.
extern const AVVideoCodecType _Nonnull AVVideoCodecTypeAppleProRes422Proxy API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos, visionos);
/// Pictures coded as AppleProResRAW.
extern const AVVideoCodecType _Nonnull AVVideoCodecTypeAppleProResRAW API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos) __attribute__((swift_name("proResRAW")));
/// Pictures coded as AppleProResRAWHQ.
extern const AVVideoCodecType _Nonnull AVVideoCodecTypeAppleProResRAWHQ API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos) __attribute__((swift_name("proResRAWHQ")));
/// Pictures coded as HEVCWithAlpha.
extern const AVVideoCodecType _Nonnull AVVideoCodecTypeHEVCWithAlpha API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Pictures coded as HEVC.
extern NSString *const _Nonnull AVVideoCodecHEVC API_DEPRECATED("No longer supported.", macos(10.13, 10.13), ios(11.0, 11.0), tvos(11.0, 11.0)) API_UNAVAILABLE(watchos, visionos);
/// Pictures coded as H264.
extern NSString *const _Nonnull AVVideoCodecH264 API_DEPRECATED("No longer supported.", macos(10.7, 10.13), ios(4.0, 11.0), tvos(9.0, 11.0)) API_UNAVAILABLE(watchos, visionos);
/// Pictures coded as JPEG.
extern NSString *const _Nonnull AVVideoCodecJPEG API_DEPRECATED("No longer supported.", macos(10.7, 10.13), ios(4.0, 11.0), tvos(9.0, 11.0)) API_UNAVAILABLE(watchos, visionos);
/// Pictures coded as AppleProRes4444.
extern NSString *const _Nonnull AVVideoCodecAppleProRes4444 API_DEPRECATED("No longer supported.", macos(10.7, 10.13)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// Pictures coded as AppleProRes422.
extern NSString *const _Nonnull AVVideoCodecAppleProRes422 API_DEPRECATED("No longer supported.", macos(10.7, 10.13)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// How wide pictures are, in pixels.
extern NSString *const _Nonnull AVVideoWidthKey API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// How high pictures are, in pixels.
extern NSString *const _Nonnull AVVideoHeightKey API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The shape of a pixel, as a dictionary.
extern NSString *const _Nonnull AVVideoPixelAspectRatioKey API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The horizontal part of the shape of a pixel.
extern NSString *const _Nonnull AVVideoPixelAspectRatioHorizontalSpacingKey API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The vertical part of the shape of a pixel.
extern NSString *const _Nonnull AVVideoPixelAspectRatioVerticalSpacingKey API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The part of the picture without its edges, as a dictionary.
extern NSString *const _Nonnull AVVideoCleanApertureKey API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The width of that part.
extern NSString *const _Nonnull AVVideoCleanApertureWidthKey API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The height of that part.
extern NSString *const _Nonnull AVVideoCleanApertureHeightKey API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The horizontal offset of that part.
extern NSString *const _Nonnull AVVideoCleanApertureHorizontalOffsetKey API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The vertical offset of that part.
extern NSString *const _Nonnull AVVideoCleanApertureVerticalOffsetKey API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// How pictures of another shape are made to fit.
extern NSString *const _Nonnull AVVideoScalingModeKey API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// They are cut and their pixels get the right shape.
extern NSString *const _Nonnull AVVideoScalingModeFit API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// They are stretched.
extern NSString *const _Nonnull AVVideoScalingModeResize API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// All of them is seen, with black edges.
extern NSString *const _Nonnull AVVideoScalingModeResizeAspect API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The size is filled, and some of them is cut off.
extern NSString *const _Nonnull AVVideoScalingModeResizeAspectFill API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// What the colours mean, as a dictionary.
extern NSString *const _Nonnull AVVideoColorPropertiesKey API_AVAILABLE(macos(10.7), ios(10.0), tvos(10.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Which red, green and blue.
extern NSString *const _Nonnull AVVideoColorPrimariesKey API_AVAILABLE(macos(10.7), ios(10.0), tvos(10.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The red, green and blue of ITU_R_709_2.
extern NSString *const _Nonnull AVVideoColorPrimaries_ITU_R_709_2 API_AVAILABLE(macos(10.7), ios(10.0), tvos(10.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The red, green and blue of EBU_3213.
extern NSString *const _Nonnull AVVideoColorPrimaries_EBU_3213 API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// The red, green and blue of SMPTE_C.
extern NSString *const _Nonnull AVVideoColorPrimaries_SMPTE_C API_AVAILABLE(macos(10.7), ios(10.0), tvos(10.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The red, green and blue of P3_D65.
extern NSString *const _Nonnull AVVideoColorPrimaries_P3_D65 API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The red, green and blue of ITU_R_2020.
extern NSString *const _Nonnull AVVideoColorPrimaries_ITU_R_2020 API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// How bright a value is.
extern NSString *const _Nonnull AVVideoTransferFunctionKey API_AVAILABLE(macos(10.7), ios(10.0), tvos(10.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The brightness of values as in ITU_R_709_2.
extern NSString *const _Nonnull AVVideoTransferFunction_ITU_R_709_2 API_AVAILABLE(macos(10.7), ios(10.0), tvos(10.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The brightness of values as in SMPTE_240M_1995.
extern NSString *const _Nonnull AVVideoTransferFunction_SMPTE_240M_1995 API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// The brightness of values as in SMPTE_ST_2084_PQ.
extern NSString *const _Nonnull AVVideoTransferFunction_SMPTE_ST_2084_PQ API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The brightness of values as in ITU_R_2100_HLG.
extern NSString *const _Nonnull AVVideoTransferFunction_ITU_R_2100_HLG API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The brightness of values as in Linear.
extern NSString *const _Nonnull AVVideoTransferFunction_Linear API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The brightness of values as in IEC_sRGB.
extern NSString *const _Nonnull AVVideoTransferFunction_IEC_sRGB API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
/// How brightness and colour are made from red, green and blue.
extern NSString *const _Nonnull AVVideoYCbCrMatrixKey API_AVAILABLE(macos(10.7), ios(10.0), tvos(10.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Brightness and colour as in ITU_R_709_2.
extern NSString *const _Nonnull AVVideoYCbCrMatrix_ITU_R_709_2 API_AVAILABLE(macos(10.7), ios(10.0), tvos(10.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Brightness and colour as in ITU_R_601_4.
extern NSString *const _Nonnull AVVideoYCbCrMatrix_ITU_R_601_4 API_AVAILABLE(macos(10.7), ios(10.0), tvos(10.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Brightness and colour as in SMPTE_240M_1995.
extern NSString *const _Nonnull AVVideoYCbCrMatrix_SMPTE_240M_1995 API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// Brightness and colour as in ITU_R_2020.
extern NSString *const _Nonnull AVVideoYCbCrMatrix_ITU_R_2020 API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Which logarithmic curve the values follow.
extern NSString *const _Nonnull AVVideoLogTransferFunctionKey API_AVAILABLE(macos(27), ios(27), tvos(27), visionos(27)) API_UNAVAILABLE(watchos);
/// The logarithmic curve named AppleLog.
extern NSString *const _Nonnull AVVideoLogTransferFunction_AppleLog API_AVAILABLE(macos(27), ios(27), tvos(27), visionos(27)) API_UNAVAILABLE(watchos);
/// The logarithmic curve named AppleLog2.
extern NSString *const _Nonnull AVVideoLogTransferFunction_AppleLog2 API_AVAILABLE(macos(27), ios(27), tvos(27), visionos(27)) API_UNAVAILABLE(watchos);
/// Whether pictures may have colours beyond the usual ones.
extern NSString *const _Nonnull AVVideoAllowWideColorKey API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// How the codec works, as a dictionary.
extern NSString *const _Nonnull AVVideoCompressionPropertiesKey API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// How many bits a second should have.
extern NSString *const _Nonnull AVVideoAverageBitRateKey API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// How good pictures should be, from 0 to 1.
extern NSString *const _Nonnull AVVideoQualityKey API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// At least one of so many pictures needs no others.
extern NSString *const _Nonnull AVVideoMaxKeyFrameIntervalKey API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// In so many seconds at least one picture needs no others.
extern NSString *const _Nonnull AVVideoMaxKeyFrameIntervalDurationKey API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// How many bits a value of a raw photo has.
extern NSString *const _Nonnull AVVideoAppleProRAWBitDepthKey API_AVAILABLE(macos(11.1), ios(14.3), tvos(14.3), watchos(7.2), visionos(1.0));
/// Whether pictures may need later ones.
extern NSString *const _Nonnull AVVideoAllowFrameReorderingKey API_AVAILABLE(macos(10.10), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Which tools the codec may use, and how much it may ask of a decoder.
extern NSString *const _Nonnull AVVideoProfileLevelKey API_AVAILABLE(macos(10.8), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The baseline profile of H.264 at level 3.0.
extern NSString *const _Nonnull AVVideoProfileLevelH264Baseline30 API_AVAILABLE(macos(10.8), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The baseline profile of H.264 at level 3.1.
extern NSString *const _Nonnull AVVideoProfileLevelH264Baseline31 API_AVAILABLE(macos(10.8), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The baseline profile of H.264 at level 4.1.
extern NSString *const _Nonnull AVVideoProfileLevelH264Baseline41 API_AVAILABLE(macos(10.8), ios(5.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The baseline profile of H.264 at the level that is needed.
extern NSString *const _Nonnull AVVideoProfileLevelH264BaselineAutoLevel API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The main profile of H.264 at level 3.0.
extern NSString *const _Nonnull AVVideoProfileLevelH264Main30 API_AVAILABLE(macos(10.8), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The main profile of H.264 at level 3.1.
extern NSString *const _Nonnull AVVideoProfileLevelH264Main31 API_AVAILABLE(macos(10.8), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The main profile of H.264 at level 3.2.
extern NSString *const _Nonnull AVVideoProfileLevelH264Main32 API_AVAILABLE(macos(10.8), ios(5.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The main profile of H.264 at level 4.1.
extern NSString *const _Nonnull AVVideoProfileLevelH264Main41 API_AVAILABLE(macos(10.8), ios(5.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The main profile of H.264 at the level that is needed.
extern NSString *const _Nonnull AVVideoProfileLevelH264MainAutoLevel API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The high profile of H.264 at level 4.0.
extern NSString *const _Nonnull AVVideoProfileLevelH264High40 API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The high profile of H.264 at level 4.1.
extern NSString *const _Nonnull AVVideoProfileLevelH264High41 API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The high profile of H.264 at the level that is needed.
extern NSString *const _Nonnull AVVideoProfileLevelH264HighAutoLevel API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// How H.264 packs its values.
extern NSString *const _Nonnull AVVideoH264EntropyModeKey API_AVAILABLE(macos(10.10), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// With codes of different lengths.
extern NSString *const _Nonnull AVVideoH264EntropyModeCAVLC API_AVAILABLE(macos(10.10), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// With arithmetic coding, which is smaller.
extern NSString *const _Nonnull AVVideoH264EntropyModeCABAC API_AVAILABLE(macos(10.10), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// How many pictures a second will come.
extern NSString *const _Nonnull AVVideoExpectedSourceFrameRateKey API_AVAILABLE(macos(10.10), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// How many pictures a second others need.
extern NSString *const _Nonnull AVVideoAverageNonDroppableFrameRateKey API_AVAILABLE(macos(10.10), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// How the decoder works, as a dictionary.
extern NSString *const _Nonnull AVVideoDecompressionPropertiesKey API_AVAILABLE(macos(10.13), ios(17.0), visionos(1.0), tvos(26.4), watchos(26.4));
/// Which encoder is wanted, as a dictionary.
extern NSString *const _Nonnull AVVideoEncoderSpecificationKey API_AVAILABLE(macos(10.10)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// Which part of a picture is shown.
typedef NSString *AVVideoApertureMode __attribute__((swift_wrapper(enum)));
/// Without the edges, and with the right shape.
extern const AVVideoApertureMode _Nonnull AVVideoApertureModeCleanAperture API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// With the edges, and with the right shape.
extern const AVVideoApertureMode _Nonnull AVVideoApertureModeProductionAperture API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The pixels as they are stored.
extern const AVVideoApertureMode _Nonnull AVVideoApertureModeEncodedPixels API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);

#ifdef __cplusplus
}
#endif

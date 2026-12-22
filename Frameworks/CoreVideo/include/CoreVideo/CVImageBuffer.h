#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>
#include <Availability.h>
#include <AvailabilityMacros.h>
#include <ApplicationServices/ApplicationServices.h>
#include <CoreGraphics/CGColorSpace.h>
#include <CoreGraphics/CGGeometry.h>
#include <CoreVideo/CVBuffer.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferCGColorSpaceKey API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferCleanApertureKey API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferCleanApertureWidthKey API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferCleanApertureHeightKey API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferCleanApertureHorizontalOffsetKey API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferCleanApertureVerticalOffsetKey API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferPreferredCleanApertureKey API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferFieldCountKey API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferFieldDetailKey API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferFieldDetailTemporalTopFirst API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferFieldDetailTemporalBottomFirst API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferFieldDetailSpatialFirstLineEarly API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferFieldDetailSpatialFirstLineLate API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferPixelAspectRatioKey API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferPixelAspectRatioHorizontalSpacingKey API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferPixelAspectRatioVerticalSpacingKey API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferDisplayDimensionsKey API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferDisplayWidthKey API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferDisplayHeightKey API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferGammaLevelKey API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferICCProfileKey API_AVAILABLE(macos(10.6));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferYCbCrMatrixKey API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferYCbCrMatrix_ITU_R_709_2 API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferYCbCrMatrix_ITU_R_601_4 API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferYCbCrMatrix_SMPTE_240M_1995 API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVImageBufferYCbCrMatrix_DCI_P3 API_DEPRECATED("No longer supported.", macos(10.11, 11.0), ios(9.0, 14.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVImageBufferYCbCrMatrix_P3_D65 API_DEPRECATED("No longer supported.", macos(10.11, 11.0), ios(9.0, 14.0));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferYCbCrMatrix_ITU_R_2020 API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferColorPrimariesKey API_AVAILABLE(macos(10.5));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferColorPrimaries_ITU_R_709_2 API_AVAILABLE(macos(10.5));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferColorPrimaries_EBU_3213 API_AVAILABLE(macos(10.5));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferColorPrimaries_SMPTE_C API_AVAILABLE(macos(10.5));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferColorPrimaries_P22 API_AVAILABLE(macos(10.8));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferColorPrimaries_DCI_P3 API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferColorPrimaries_P3_D65 API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferColorPrimaries_ITU_R_2020 API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferTransferFunctionKey API_AVAILABLE(macos(10.5));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferTransferFunction_ITU_R_709_2 API_AVAILABLE(macos(10.5));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferTransferFunction_SMPTE_240M_1995 API_AVAILABLE(macos(10.6));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferTransferFunction_UseGamma API_AVAILABLE(macos(10.6));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferTransferFunction_EBU_3213 API_DEPRECATED("No longer supported.", macos(10.5, 10.6));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferTransferFunction_SMPTE_C API_DEPRECATED("No longer supported.", macos(10.5, 10.6));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferTransferFunction_sRGB API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferTransferFunction_ITU_R_2020 API_AVAILABLE(macos(10.11));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferTransferFunction_SMPTE_ST_428_1 API_AVAILABLE(macos(10.12));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferTransferFunction_SMPTE_ST_2084_PQ API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferTransferFunction_ITU_R_2100_HLG API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferTransferFunction_Linear API_AVAILABLE(macos(10.14));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferChromaLocationTopFieldKey API_AVAILABLE(macos(10.5));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferChromaLocationBottomFieldKey API_AVAILABLE(macos(10.5));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferChromaLocation_Left API_AVAILABLE(macos(10.5));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferChromaLocation_Center API_AVAILABLE(macos(10.5));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferChromaLocation_TopLeft API_AVAILABLE(macos(10.5));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferChromaLocation_Top API_AVAILABLE(macos(10.5));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferChromaLocation_BottomLeft API_AVAILABLE(macos(10.5));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferChromaLocation_Bottom API_AVAILABLE(macos(10.5));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferChromaLocation_DV420 API_AVAILABLE(macos(10.5));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferChromaSubsamplingKey API_AVAILABLE(macos(10.5));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferChromaSubsampling_420 API_AVAILABLE(macos(10.5));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferChromaSubsampling_422 API_AVAILABLE(macos(10.5));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferChromaSubsampling_411 API_AVAILABLE(macos(10.5));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferAlphaChannelIsOpaque API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferAlphaChannelModeKey API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferAlphaChannelMode_StraightAlpha API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferAlphaChannelMode_PremultipliedAlpha API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferPostDecodeProcessingSequenceMetadataKey API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, watchos, tvos, visionos);
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferPostDecodeProcessingFrameMetadataKey API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, watchos, tvos, visionos);
__attribute__((visibility("default"))) extern int CVYCbCrMatrixGetIntegerCodePointForString(CFStringRef _Nullable yCbCrMatrixString) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
__attribute__((visibility("default"))) extern int CVColorPrimariesGetIntegerCodePointForString(CFStringRef _Nullable colorPrimariesString) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
__attribute__((visibility("default"))) extern int CVTransferFunctionGetIntegerCodePointForString(CFStringRef _Nullable transferFunctionString) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
__attribute__((visibility("default"))) extern CFStringRef _Nullable CVYCbCrMatrixGetStringForIntegerCodePoint(int yCbCrMatrixCodePoint) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
__attribute__((visibility("default"))) extern CFStringRef _Nullable CVColorPrimariesGetStringForIntegerCodePoint(int colorPrimariesCodePoint) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
__attribute__((visibility("default"))) extern CFStringRef _Nullable CVTransferFunctionGetStringForIntegerCodePoint(int transferFunctionCodePoint) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
typedef CVBufferRef CVImageBufferRef;
__attribute__((visibility("default"))) extern CGSize CVImageBufferGetEncodedSize(CVImageBufferRef _Nonnull imageBuffer) API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern CGSize CVImageBufferGetDisplaySize(CVImageBufferRef _Nonnull imageBuffer) API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern CGRect CVImageBufferGetCleanRect(CVImageBufferRef _Nonnull imageBuffer) API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern Boolean CVImageBufferIsFlipped(CVImageBufferRef _Nonnull imageBuffer) API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern CGColorSpaceRef _Nullable CVImageBufferGetColorSpace(CVImageBufferRef _Nonnull imageBuffer) API_AVAILABLE(macos(10.4));
__attribute__((visibility("default"))) extern CGColorSpaceRef _Nullable CVImageBufferCreateColorSpaceFromAttachments(CFDictionaryRef _Nonnull attachments) API_AVAILABLE(macos(10.8));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferMasteringDisplayColorVolumeKey API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferContentLightLevelInfoKey API_AVAILABLE(macos(10.13));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVImageBufferAmbientViewingEnvironmentKey API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVImageBufferSceneIlluminationKey API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVImageBufferRegionOfInterestKey API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVImageBufferLogTransferFunctionKey API_AVAILABLE(macos(14.2), ios(17.2), tvos(17.2), watchos(10.2), visionos(1.1));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVImageBufferLogTransferFunction_AppleLog API_AVAILABLE(macos(14.2), ios(17.2), tvos(17.2), watchos(10.2), visionos(1.1));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVImageBufferLogTransferFunction_AppleLog2 API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVImageBufferDisplayMaskRectangleKey API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVImageBufferDisplayMaskRectangle_ReferenceRasterWidthKey API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVImageBufferDisplayMaskRectangle_ReferenceRasterHeightKey API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVImageBufferDisplayMaskRectangle_RectangleLeftKey API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVImageBufferDisplayMaskRectangle_RectangleWidthKey API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVImageBufferDisplayMaskRectangle_RectangleTopKey API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVImageBufferDisplayMaskRectangle_RectangleHeightKey API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVImageBufferDisplayMaskRectangleStereoLeftKey API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVImageBufferDisplayMaskRectangleStereoRightKey API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVImageBufferDisplayMaskRectangle_LeftEdgePointsKey API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVImageBufferDisplayMaskRectangle_RightEdgePointsKey API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVImageBufferHorizontalDisparityAdjustmentKey API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0));

#ifdef __cplusplus
}
#endif

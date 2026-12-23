#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>
#include <Availability.h>
#include <AvailabilityMacros.h>
#if TARGET_OS_OSX || TARGET_OS_MACCATALYST
#include <ApplicationServices/ApplicationServices.h>
#else
#include <CoreGraphics/CoreGraphics.h>
#endif
#include <CoreGraphics/CGColorSpace.h>
#include <CoreGraphics/CGGeometry.h>
#include <CoreVideo/CVBuffer.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The color space of the picture, a `CGColorSpace`.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferCGColorSpaceKey API_AVAILABLE(macos(10.4));
/// The part of the picture that is to be seen, a dictionary.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferCleanApertureKey API_AVAILABLE(macos(10.4));
/// How wide that part is.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferCleanApertureWidthKey API_AVAILABLE(macos(10.4));
/// How high that part is.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferCleanApertureHeightKey API_AVAILABLE(macos(10.4));
/// How far its middle is to the right of the picture's.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferCleanApertureHorizontalOffsetKey API_AVAILABLE(macos(10.4));
/// How far its middle is below the picture's.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferCleanApertureVerticalOffsetKey API_AVAILABLE(macos(10.4));
/// The part that is best shown, a dictionary like that of the clean aperture.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferPreferredCleanApertureKey API_AVAILABLE(macos(10.4));
/// How many fields the picture has: 1, or 2 when it is interlaced.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferFieldCountKey API_AVAILABLE(macos(10.4));
/// How the two fields are arranged.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferFieldDetailKey API_AVAILABLE(macos(10.4));
/// The fields follow each other in memory, the one with the top line shown first.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferFieldDetailTemporalTopFirst API_AVAILABLE(macos(10.4));
/// The fields follow each other in memory, the one with the bottom line shown first.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferFieldDetailTemporalBottomFirst API_AVAILABLE(macos(10.4));
/// The lines of both take turns, and the first line is shown early.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferFieldDetailSpatialFirstLineEarly API_AVAILABLE(macos(10.4));
/// The lines of both take turns, and the first line is shown late.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferFieldDetailSpatialFirstLineLate API_AVAILABLE(macos(10.4));
/// The shape of a pixel, a dictionary.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferPixelAspectRatioKey API_AVAILABLE(macos(10.4));
/// How wide a pixel is, against its height.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferPixelAspectRatioHorizontalSpacingKey API_AVAILABLE(macos(10.4));
/// How high a pixel is, against its width.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferPixelAspectRatioVerticalSpacingKey API_AVAILABLE(macos(10.4));
/// The size at which the picture is to be shown, a dictionary.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferDisplayDimensionsKey API_AVAILABLE(macos(10.4));
/// The width at which it is to be shown.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferDisplayWidthKey API_AVAILABLE(macos(10.4));
/// The height at which it is to be shown.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferDisplayHeightKey API_AVAILABLE(macos(10.4));
/// The power that turns the values into light, for the transfer function that is just that.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferGammaLevelKey API_AVAILABLE(macos(10.4));
/// The ICC profile of the colors, as data.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferICCProfileKey API_AVAILABLE(macos(10.6));
/// Which matrix turns YCbCr into RGB.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferYCbCrMatrixKey API_AVAILABLE(macos(10.4));
/// That of ITU-R BT.709, for high definition.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferYCbCrMatrix_ITU_R_709_2 API_AVAILABLE(macos(10.4));
/// That of ITU-R BT.601, for standard definition.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferYCbCrMatrix_ITU_R_601_4 API_AVAILABLE(macos(10.4));
/// That of SMPTE 240M.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferYCbCrMatrix_SMPTE_240M_1995 API_AVAILABLE(macos(10.4));
/// That of DCI-P3.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVImageBufferYCbCrMatrix_DCI_P3 API_DEPRECATED("No longer supported.", macos(10.11, 11.0), ios(9.0, 14.0));
/// That of P3 with a white of D65.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVImageBufferYCbCrMatrix_P3_D65 API_DEPRECATED("No longer supported.", macos(10.11, 11.0), ios(9.0, 14.0));
/// That of ITU-R BT.2020, for ultra high definition.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferYCbCrMatrix_ITU_R_2020 API_AVAILABLE(macos(10.11));
/// Which red, green and blue the picture is made of.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferColorPrimariesKey API_AVAILABLE(macos(10.5));
/// Those of ITU-R BT.709, which sRGB has too.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferColorPrimaries_ITU_R_709_2 API_AVAILABLE(macos(10.5));
/// Those of EBU Tech 3213, for European television.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferColorPrimaries_EBU_3213 API_AVAILABLE(macos(10.5));
/// Those of SMPTE C, for American television.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferColorPrimaries_SMPTE_C API_AVAILABLE(macos(10.5));
/// Those of P22 phosphors.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferColorPrimaries_P22 API_AVAILABLE(macos(10.8));
/// Those of P3, with the white of a cinema.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferColorPrimaries_DCI_P3 API_AVAILABLE(macos(10.11));
/// Those of P3, with a white of D65.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferColorPrimaries_P3_D65 API_AVAILABLE(macos(10.11));
/// Those of ITU-R BT.2020.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferColorPrimaries_ITU_R_2020 API_AVAILABLE(macos(10.11));
/// Which curve turns the values into light.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferTransferFunctionKey API_AVAILABLE(macos(10.5));
/// That of ITU-R BT.709.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferTransferFunction_ITU_R_709_2 API_AVAILABLE(macos(10.5));
/// That of SMPTE 240M.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferTransferFunction_SMPTE_240M_1995 API_AVAILABLE(macos(10.6));
/// A power, which the gamma level gives.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferTransferFunction_UseGamma API_AVAILABLE(macos(10.6));
/// That of EBU Tech 3213.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferTransferFunction_EBU_3213 API_DEPRECATED("No longer supported.", macos(10.5, 10.6));
/// That of SMPTE C.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferTransferFunction_SMPTE_C API_DEPRECATED("No longer supported.", macos(10.5, 10.6));
/// That of sRGB.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferTransferFunction_sRGB API_AVAILABLE(macos(10.13));
/// That of ITU-R BT.2020.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferTransferFunction_ITU_R_2020 API_AVAILABLE(macos(10.11));
/// That of digital cinema, SMPTE ST 428-1.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferTransferFunction_SMPTE_ST_428_1 API_AVAILABLE(macos(10.12));
/// The perceptual quantizer for a high dynamic range, SMPTE ST 2084.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferTransferFunction_SMPTE_ST_2084_PQ API_AVAILABLE(macos(10.13));
/// The hybrid log-gamma for a high dynamic range, of ITU-R BT.2100.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferTransferFunction_ITU_R_2100_HLG API_AVAILABLE(macos(10.13));
/// None: the values are light already.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferTransferFunction_Linear API_AVAILABLE(macos(10.14));
/// Where the colors were measured among the pixels, in the top field or the whole picture.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferChromaLocationTopFieldKey API_AVAILABLE(macos(10.5));
/// Where the colors were measured among the pixels, in the bottom field.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferChromaLocationBottomFieldKey API_AVAILABLE(macos(10.5));
/// At the left, half way between the lines.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferChromaLocation_Left API_AVAILABLE(macos(10.5));
/// In the middle of the pixels that share them.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferChromaLocation_Center API_AVAILABLE(macos(10.5));
/// At the pixel at the top left.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferChromaLocation_TopLeft API_AVAILABLE(macos(10.5));
/// On the top line, half way between the pixels.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferChromaLocation_Top API_AVAILABLE(macos(10.5));
/// At the pixel at the bottom left.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferChromaLocation_BottomLeft API_AVAILABLE(macos(10.5));
/// On the bottom line, half way between the pixels.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferChromaLocation_Bottom API_AVAILABLE(macos(10.5));
/// As in DV: Cr and Cb at the left of lines that take turns.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferChromaLocation_DV420 API_AVAILABLE(macos(10.5));
/// How many pixels shared a color in the picture that this one was made from.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferChromaSubsamplingKey API_AVAILABLE(macos(10.5));
/// Two pixels of two lines.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferChromaSubsampling_420 API_AVAILABLE(macos(10.5));
/// Two pixels of one line.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferChromaSubsampling_422 API_AVAILABLE(macos(10.5));
/// Four pixels of one line.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferChromaSubsampling_411 API_AVAILABLE(macos(10.5));
/// True when no pixel lets anything through, whatever the alpha says.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferAlphaChannelIsOpaque API_AVAILABLE(macos(10.10));
/// Whether the colors have been multiplied by the alpha.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferAlphaChannelModeKey API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos);
/// They haven't.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferAlphaChannelMode_StraightAlpha API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos);
/// They have.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferAlphaChannelMode_PremultipliedAlpha API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos);
/// What a whole movie says about the work to do after decoding, as data.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferPostDecodeProcessingSequenceMetadataKey API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, watchos, tvos, visionos);
/// What this picture says about the work to do after decoding, as data.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferPostDecodeProcessingFrameMetadataKey API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, watchos, tvos, visionos);
/// The number of a matrix in ITU-T H.273, or 2 if its name isn't known.
__attribute__((visibility("default"))) extern int CVYCbCrMatrixGetIntegerCodePointForString(CFStringRef _Nullable yCbCrMatrixString) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
/// The number of some primaries in ITU-T H.273, or 2 if their name isn't known.
__attribute__((visibility("default"))) extern int CVColorPrimariesGetIntegerCodePointForString(CFStringRef _Nullable colorPrimariesString) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
/// The number of a transfer function in ITU-T H.273, or 2 if its name isn't known.
__attribute__((visibility("default"))) extern int CVTransferFunctionGetIntegerCodePointForString(CFStringRef _Nullable transferFunctionString) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
/// The name of the matrix with a number of ITU-T H.273, or NULL for one that says nothing.
__attribute__((visibility("default"))) extern CFStringRef _Nullable CVYCbCrMatrixGetStringForIntegerCodePoint(int yCbCrMatrixCodePoint) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
/// The name of the primaries with a number of ITU-T H.273, or NULL for one that says nothing.
__attribute__((visibility("default"))) extern CFStringRef _Nullable CVColorPrimariesGetStringForIntegerCodePoint(int colorPrimariesCodePoint) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
/// The name of the transfer function with a number of ITU-T H.273, or NULL for one that says nothing.
__attribute__((visibility("default"))) extern CFStringRef _Nullable CVTransferFunctionGetStringForIntegerCodePoint(int transferFunctionCodePoint) API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
/// A buffer that holds a picture.
typedef CVBufferRef CVImageBufferRef;
/// The size of the whole picture, in pixels.
__attribute__((visibility("default"))) extern CGSize CVImageBufferGetEncodedSize(CVImageBufferRef _Nonnull imageBuffer) API_AVAILABLE(macos(10.4));
/// The size at which the picture is to be shown, from what is attached to it.
__attribute__((visibility("default"))) extern CGSize CVImageBufferGetDisplaySize(CVImageBufferRef _Nonnull imageBuffer) API_AVAILABLE(macos(10.4));
/// The part of the picture that is to be seen, with its origin at the bottom left.
__attribute__((visibility("default"))) extern CGRect CVImageBufferGetCleanRect(CVImageBufferRef _Nonnull imageBuffer) API_AVAILABLE(macos(10.4));
/// Whether the first row in memory is the top of the picture.
__attribute__((visibility("default"))) extern Boolean CVImageBufferIsFlipped(CVImageBufferRef _Nonnull imageBuffer) API_AVAILABLE(macos(10.4));
/// The color space attached to a picture, which the picture owns, or NULL.
__attribute__((visibility("default"))) extern CGColorSpaceRef _Nullable CVImageBufferGetColorSpace(CVImageBufferRef _Nonnull imageBuffer) API_AVAILABLE(macos(10.4));
/// Makes the color space that attachments describe, or returns NULL if they don't.
__attribute__((visibility("default"))) extern CGColorSpaceRef _Nullable CVImageBufferCreateColorSpaceFromAttachments(CFDictionaryRef _Nonnull attachments) API_AVAILABLE(macos(10.8));
/// The colors and light of the display the picture was graded on, as the 24 bytes of the HEVC message.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferMasteringDisplayColorVolumeKey API_AVAILABLE(macos(10.13));
/// The brightest pixel and picture of the movie, as the 4 bytes of the HEVC message.
__attribute__((visibility("default"))) extern const CFStringRef kCVImageBufferContentLightLevelInfoKey API_AVAILABLE(macos(10.13));
/// The light of the room the picture is meant for, as the 8 bytes of the HEVC message.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVImageBufferAmbientViewingEnvironmentKey API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0));
/// How much light the scene had, in thousandths of a lux.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVImageBufferSceneIlluminationKey API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), watchos(11.0), visionos(2.0));
/// The part of the picture that matters most, a rectangle as a dictionary.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVImageBufferRegionOfInterestKey API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0));
/// Which logarithmic curve a camera used.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVImageBufferLogTransferFunctionKey API_AVAILABLE(macos(14.2), ios(17.2), tvos(17.2), watchos(10.2), visionos(1.1));
/// Apple Log.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVImageBufferLogTransferFunction_AppleLog API_AVAILABLE(macos(14.2), ios(17.2), tvos(17.2), watchos(10.2), visionos(1.1));
/// Apple Log 2.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVImageBufferLogTransferFunction_AppleLog2 API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The part of a picture that isn't covered when it is shown, a dictionary.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVImageBufferDisplayMaskRectangleKey API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The width of the picture that the numbers of the mask are for.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVImageBufferDisplayMaskRectangle_ReferenceRasterWidthKey API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The height of the picture that the numbers of the mask are for.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVImageBufferDisplayMaskRectangle_ReferenceRasterHeightKey API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The left side of the mask's rectangle.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVImageBufferDisplayMaskRectangle_RectangleLeftKey API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The width of the mask's rectangle.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVImageBufferDisplayMaskRectangle_RectangleWidthKey API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The top of the mask's rectangle.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVImageBufferDisplayMaskRectangle_RectangleTopKey API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The height of the mask's rectangle.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVImageBufferDisplayMaskRectangle_RectangleHeightKey API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The mask for the left eye.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVImageBufferDisplayMaskRectangleStereoLeftKey API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The mask for the right eye.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVImageBufferDisplayMaskRectangleStereoRightKey API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Points that the left side of the mask goes through.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVImageBufferDisplayMaskRectangle_LeftEdgePointsKey API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Points that the right side of the mask goes through.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVImageBufferDisplayMaskRectangle_RightEdgePointsKey API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// How far the pictures of both eyes are moved against each other, in ten-thousandths of the width.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull const kCVImageBufferHorizontalDisparityAdjustmentKey API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0));

#ifdef __cplusplus
}
#endif

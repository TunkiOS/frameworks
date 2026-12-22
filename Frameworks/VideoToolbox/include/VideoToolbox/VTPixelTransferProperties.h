#pragma once

#include <CoreMedia/CMBase.h>
#include <VideoToolbox/VTBase.h>
#include <CoreFoundation/CoreFoundation.h>

CF_EXTERN_C_BEGIN
#ifndef VT_SUPPORT_COLORSYNC_PIXEL_TRANSFER
/// Whether pixel transfer sessions take ICC profiles and other color conversion properties.
#define VT_SUPPORT_COLORSYNC_PIXEL_TRANSFER COREMEDIA_TRUE
#endif
#pragma pack(push, 4)
CM_ASSUME_NONNULL_BEGIN
/// String: how to fit the picture to the destination, one of the `kVTScalingMode` values.
VT_EXPORT const CFStringRef kVTPixelTransferPropertyKey_ScalingMode
    API_AVAILABLE(macos(10.8), ios(9.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Stretch the whole source over the whole destination.
VT_EXPORT const CFStringRef kVTScalingMode_Normal
    API_AVAILABLE(macos(10.8), ios(9.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Stretch only the source's clean aperture over the destination's.
VT_EXPORT const CFStringRef kVTScalingMode_CropSourceToCleanAperture
    API_AVAILABLE(macos(10.8), ios(9.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Keep the picture's proportions, with black bars where it doesn't reach.
VT_EXPORT const CFStringRef kVTScalingMode_Letterbox
    API_AVAILABLE(macos(10.8), ios(9.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Keep the picture's proportions, and cut off what doesn't fit.
VT_EXPORT const CFStringRef kVTScalingMode_Trim
    API_AVAILABLE(macos(10.8), ios(9.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Dictionary: the clean aperture of the destination, with Core Video's keys.
VT_EXPORT const CFStringRef kVTPixelTransferPropertyKey_DestinationCleanAperture
    API_AVAILABLE(macos(10.8), ios(9.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Dictionary: the shape of the destination's pixels, with Core Video's keys.
VT_EXPORT const CFStringRef kVTPixelTransferPropertyKey_DestinationPixelAspectRatio
    API_AVAILABLE(macos(10.8), ios(9.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// String: how to reduce chroma resolution, one of the `kVTDownsamplingMode` values.
VT_EXPORT const CFStringRef kVTPixelTransferPropertyKey_DownsamplingMode
    API_AVAILABLE(macos(10.8), ios(9.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Keep some chroma samples and skip the others.
VT_EXPORT const CFStringRef kVTDownsamplingMode_Decimate
    API_AVAILABLE(macos(10.8), ios(9.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Blend neighboring chroma samples.
VT_EXPORT const CFStringRef kVTDownsamplingMode_Average
    API_AVAILABLE(macos(10.8), ios(9.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// String: the color primaries to convert to, one of Core Video's values.
VT_EXPORT const CFStringRef kVTPixelTransferPropertyKey_DestinationColorPrimaries
    API_AVAILABLE(macos(10.8), ios(9.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// String: the transfer function to convert to, one of Core Video's values.
VT_EXPORT const CFStringRef kVTPixelTransferPropertyKey_DestinationTransferFunction
    API_AVAILABLE(macos(10.8), ios(9.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Data: the ICC profile to convert to.
VT_EXPORT const CFStringRef kVTPixelTransferPropertyKey_DestinationICCProfile
    API_AVAILABLE(macos(10.8), ios(9.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// String: the matrix for the destination's luma and chroma, one of Core Video's values.
VT_EXPORT const CFStringRef kVTPixelTransferPropertyKey_DestinationYCbCrMatrix
    API_AVAILABLE(macos(10.8), ios(9.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Boolean: whether transfers should keep up with playback. A hint.
VT_EXPORT const CFStringRef kVTPixelTransferPropertyKey_RealTime
    API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos);
CM_ASSUME_NONNULL_END
#pragma pack(pop)
CF_EXTERN_C_END

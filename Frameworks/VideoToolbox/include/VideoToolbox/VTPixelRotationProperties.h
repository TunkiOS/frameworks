#pragma once

#include <CoreMedia/CMBase.h>
#include <VideoToolbox/VTBase.h>
#include <CoreFoundation/CoreFoundation.h>

CF_EXTERN_C_BEGIN
#pragma pack(push, 4)
CM_ASSUME_NONNULL_BEGIN
/// String: how far to turn the picture, one of the `kVTRotation` values.
VT_EXPORT const CFStringRef kVTPixelRotationPropertyKey_Rotation
    API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// No turn.
VT_EXPORT const CFStringRef kVTRotation_0
    API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// A quarter turn clockwise.
VT_EXPORT const CFStringRef kVTRotation_CW90
    API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// A half turn.
VT_EXPORT const CFStringRef kVTRotation_180
    API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// A quarter turn counterclockwise.
VT_EXPORT const CFStringRef kVTRotation_CCW90
    API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Boolean: whether to swap left and right.
VT_EXPORT const CFStringRef kVTPixelRotationPropertyKey_FlipHorizontalOrientation
    API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Boolean: whether to swap top and bottom.
VT_EXPORT const CFStringRef kVTPixelRotationPropertyKey_FlipVerticalOrientation
    API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), visionos(1.0)) API_UNAVAILABLE(watchos);
CM_ASSUME_NONNULL_END
#pragma pack(pop)
CF_EXTERN_C_END

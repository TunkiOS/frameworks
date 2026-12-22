#pragma once

#include <CoreMedia/CMBase.h>
#include <VideoToolbox/VTBase.h>
#include <CoreMedia/CMFormatDescription.h>

CF_EXTERN_C_BEGIN
#pragma pack(push, 4)

/// Copies an array of dictionaries, one for each encoder there is. The caller releases it.
VT_EXPORT OSStatus VTCopyVideoEncoderList(
    CM_NULLABLE CFDictionaryRef options,
    CM_RETURNS_RETAINED_PARAMETER CM_NULLABLE CFArrayRef *CM_NONNULL listOfVideoEncodersOut)
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
CM_ASSUME_NONNULL_BEGIN
/// List option, boolean: whether to include the encoders for standard definition DV.
VT_EXPORT const CFStringRef kVTVideoEncoderListOption_IncludeStandardDefinitionDVEncoders
    API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Number: the four-character code of the encoder's codec.
VT_EXPORT const CFStringRef kVTVideoEncoderList_CodecType
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// String: the encoder's identifier, usable in an encoder specification.
VT_EXPORT const CFStringRef kVTVideoEncoderList_EncoderID
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// String: the codec's name.
VT_EXPORT const CFStringRef kVTVideoEncoderList_CodecName
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// String: the encoder's name.
VT_EXPORT const CFStringRef kVTVideoEncoderList_EncoderName
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// String: the name to show people when they choose an encoder.
VT_EXPORT const CFStringRef kVTVideoEncoderList_DisplayName
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Number: the registry ID of the GPU the encoder runs on, if it is tied to one.
VT_EXPORT const CFStringRef kVTVideoEncoderList_GPURegistryID
    API_AVAILABLE(macos(10.14), ios(13.0), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Dictionary: the encoder's properties that can help choose it.
VT_EXPORT const CFStringRef kVTVideoEncoderList_SupportedSelectionProperties
    API_AVAILABLE(macos(10.14), ios(13.0), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Number: how fast the encoder is, rated against others of its codec.
VT_EXPORT const CFStringRef kVTVideoEncoderList_PerformanceRating
    API_AVAILABLE(macos(10.14), ios(13.0), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Number: how good the encoder's output is, rated against others of its codec.
VT_EXPORT const CFStringRef kVTVideoEncoderList_QualityRating
    API_AVAILABLE(macos(10.14), ios(13.0), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Number: how many sessions can use the encoder at once, if there is a limit.
VT_EXPORT const CFStringRef kVTVideoEncoderList_InstanceLimit
    API_AVAILABLE(macos(10.14), ios(13.0), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Boolean: whether the encoder runs in hardware.
VT_EXPORT const CFStringRef kVTVideoEncoderList_IsHardwareAccelerated
    API_AVAILABLE(macos(10.14), ios(13.0), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Boolean: whether the encoder can output frames in another order than they are shown.
VT_EXPORT const CFStringRef kVTVideoEncoderList_SupportsFrameReordering
    API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Boolean: whether the encoder can take several passes.
VT_EXPORT const CFStringRef kVTVideoEncoderList_SupportsMultiPass
    API_UNAVAILABLE(macos, ios, tvos, watchos, visionos);
CM_ASSUME_NONNULL_END

/// Finds the encoder a session would use, and copies its identifier and properties. The caller releases both.
VT_EXPORT OSStatus VTCopySupportedPropertyDictionaryForEncoder(
    int32_t width,
    int32_t height,
    CMVideoCodecType codecType,
    CM_NULLABLE CFDictionaryRef encoderSpecification,
    CM_RETURNS_RETAINED_PARAMETER CM_NULLABLE CFStringRef *CM_NULLABLE encoderIDOut,
    CM_RETURNS_RETAINED_PARAMETER CM_NULLABLE CFDictionaryRef *CM_NULLABLE supportedPropertiesOut)
    API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
#pragma pack(pop)
CF_EXTERN_C_END

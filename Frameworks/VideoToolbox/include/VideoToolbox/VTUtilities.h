#pragma once

#include <VideoToolbox/VTBase.h>
#include <CoreVideo/CoreVideo.h>
#include <CoreGraphics/CoreGraphics.h>
#include <CoreMedia/CMBase.h>
#include <CoreMedia/CMFormatDescription.h>

CF_EXTERN_C_BEGIN
#pragma pack(push, 4)

/// Makes an image of a pixel buffer's picture. The caller releases it. Pass NULL for `options`.
VT_EXPORT OSStatus VTCreateCGImageFromCVPixelBuffer(
    CM_NONNULL CVPixelBufferRef pixelBuffer,
    CM_NULLABLE CFDictionaryRef options,
    CM_RETURNS_RETAINED_PARAMETER CM_NULLABLE CGImageRef *CM_NONNULL imageOut)
    API_AVAILABLE(macos(10.11), ios(9.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);

/// Lets this process use a decoder for a codec that isn't offered by default, if the system has one.
VT_EXPORT void VTRegisterSupplementalVideoDecoderIfAvailable(CMVideoCodecType codecType)
    API_AVAILABLE(macos(11.0), ios(26.2), tvos(26.2), visionos(26.2)) API_UNAVAILABLE(watchos);

/// Describes the media extension that decodes a format. The caller releases the dictionary.
VT_EXPORT OSStatus VTCopyVideoDecoderExtensionProperties(
    CMFormatDescriptionRef CM_NONNULL formatDesc,
    CM_RETURNS_RETAINED_PARAMETER CM_NULLABLE CFDictionaryRef *CM_NONNULL mediaExtensionPropertiesOut)
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);

/// Describes the media extension that processes a RAW format. The caller releases the dictionary.
VT_EXPORT OSStatus VTCopyRAWProcessorExtensionProperties(
    CMFormatDescriptionRef CM_NONNULL formatDesc,
    CM_RETURNS_RETAINED_PARAMETER CM_NULLABLE CFDictionaryRef *CM_NONNULL mediaExtensionPropertiesOut)
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);

/// A key in the description of a media extension.
typedef CFStringRef VTExtensionPropertiesKey CF_TYPED_ENUM
    API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
CM_ASSUME_NONNULL_BEGIN

/// String: the extension's identifier.
VT_EXPORT VTExtensionPropertiesKey const kVTExtensionProperties_ExtensionIdentifierKey
    API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos) CF_SWIFT_NAME(extensionIdentifier);

/// String: the extension's name.
VT_EXPORT VTExtensionPropertiesKey const kVTExtensionProperties_ExtensionNameKey
    API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos) CF_SWIFT_NAME(extensionName);

/// String: the name of the app the extension comes with.
VT_EXPORT VTExtensionPropertiesKey const kVTExtensionProperties_ContainingBundleNameKey
    API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos) CF_SWIFT_NAME(containingBundleName);

/// URL: where the extension is.
VT_EXPORT VTExtensionPropertiesKey const kVTExtensionProperties_ExtensionURLKey
    API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos) CF_SWIFT_NAME(extensionURL);

/// URL: where the app the extension comes with is.
VT_EXPORT VTExtensionPropertiesKey const kVTExtensionProperties_ContainingBundleURLKey
    API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos) CF_SWIFT_NAME(containingBundleURL);

/// String: the name of the codec the extension handles.
VT_EXPORT VTExtensionPropertiesKey const kVTExtensionProperties_CodecNameKey
    API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
CM_ASSUME_NONNULL_END
#pragma pack(pop)
CF_EXTERN_C_END

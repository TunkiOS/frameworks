#pragma once

#include <CoreMedia/CMBase.h>
#include <VideoToolbox/VTBase.h>
#include <CoreFoundation/CoreFoundation.h>

CF_EXTERN_C_BEGIN
#pragma pack(push, 4)
/// Number: the registry ID of the Metal device to process on.
VT_EXPORT const CFStringRef kVTRAWProcessingPropertyKey_MetalDeviceRegistryID
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// Dictionary: the color attachments of the pictures the session makes.
VT_EXPORT const CFStringRef kVTRAWProcessingPropertyKey_OutputColorAttachments
    API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos);
/// The current processing metadata, ready to save in a file beside the video.
VT_EXPORT const CFStringRef kVTRAWProcessingPropertyKey_MetadataForSidecarFile
    API_AVAILABLE(macos(26.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
#pragma pack(pop)
CF_EXTERN_C_END

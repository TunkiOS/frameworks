#pragma once

#include <CoreMedia/CMBase.h>
#include <VideoToolbox/VTBase.h>
#include <VideoToolbox/VTErrors.h>
#include <VideoToolbox/VTSession.h>
#include <CoreFoundation/CoreFoundation.h>
#include <CoreVideo/CoreVideo.h>

CF_EXTERN_C_BEGIN
#pragma pack(push)
#pragma pack()
CF_IMPLICIT_BRIDGING_ENABLED
CM_ASSUME_NONNULL_BEGIN

/// A kind of HDR metadata that can be generated.
typedef CFStringRef VTHDRPerFrameMetadataGenerationHDRFormatType CF_EXTENSIBLE_STRING_ENUM
    API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);

/// Dolby Vision metadata.
VT_EXPORT const VTHDRPerFrameMetadataGenerationHDRFormatType kVTHDRPerFrameMetadataGenerationHDRFormatType_DolbyVision
    API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
/// Creation option: an array of the HDR formats to generate metadata for.
VT_EXPORT const CFStringRef kVTHDRPerFrameMetadataGenerationOptionsKey_HDRFormats
    API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);

/// A session that analyzes HDR pictures and attaches metadata to them.
typedef struct CM_BRIDGED_TYPE(id) OpaqueVTHDRPerFrameMetadataGenerationSession *VTHDRPerFrameMetadataGenerationSessionRef
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);

/// The Core Foundation type of HDR metadata sessions.
VT_EXPORT CFTypeID VTHDRPerFrameMetadataGenerationSessionGetTypeID(void)
    API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), visionos(2.0)) CF_REFINED_FOR_SWIFT API_UNAVAILABLE(watchos);

/// Creates a session for video of a frame rate. The caller releases it.
VT_EXPORT OSStatus VTHDRPerFrameMetadataGenerationSessionCreate(
    CM_NULLABLE CFAllocatorRef allocator,
    float framesPerSecond,
    CM_NULLABLE CFDictionaryRef options,
    CM_RETURNS_RETAINED_PARAMETER CM_NULLABLE VTHDRPerFrameMetadataGenerationSessionRef *CM_NONNULL hdrPerFrameMetadataGenerationSessionOut)
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);

/// Analyzes a picture and attaches its metadata to the buffer. Say when it begins a new scene.
VT_EXPORT OSStatus VTHDRPerFrameMetadataGenerationSessionAttachMetadata(
    VTHDRPerFrameMetadataGenerationSessionRef hdrPerFrameMetadataGenerationSession,
    CVPixelBufferRef pixelBuffer,
    Boolean sceneChange)
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
CM_ASSUME_NONNULL_END
CF_IMPLICIT_BRIDGING_DISABLED
#pragma pack(pop)
CF_EXTERN_C_END

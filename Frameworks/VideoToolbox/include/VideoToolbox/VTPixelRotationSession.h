#pragma once

#include <CoreFoundation/CoreFoundation.h>
#include <CoreVideo/CoreVideo.h>
#include <CoreMedia/CMBase.h>
#include <VideoToolbox/VTBase.h>
#include <VideoToolbox/VTSession.h>

CF_EXTERN_C_BEGIN
#pragma pack(push, 4)

/// A session that turns and mirrors pictures.
typedef struct CM_BRIDGED_TYPE(id) OpaqueVTPixelRotationSession *VTPixelRotationSessionRef CM_SWIFT_NONSENDABLE
    API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), visionos(1.0)) API_UNAVAILABLE(watchos);

/// Creates a session that turns pictures. The caller releases it.
VT_EXPORT OSStatus VTPixelRotationSessionCreate(
    CM_NULLABLE CFAllocatorRef allocator,
    CM_RETURNS_RETAINED_PARAMETER CM_NULLABLE VTPixelRotationSessionRef *CM_NONNULL pixelRotationSessionOut)
    API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), visionos(1.0)) API_UNAVAILABLE(watchos);

/// Ends a session, which can't be used afterwards.
VT_EXPORT void VTPixelRotationSessionInvalidate(CM_NONNULL VTPixelRotationSessionRef session)
    API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), visionos(1.0)) API_UNAVAILABLE(watchos);

/// The Core Foundation type of pixel rotation sessions.
VT_EXPORT CFTypeID VTPixelRotationSessionGetTypeID(void)
    API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), visionos(1.0)) API_UNAVAILABLE(watchos);

/// Writes the source picture, turned as the properties say, into the destination's format and size.
VT_EXPORT OSStatus VTPixelRotationSessionRotateImage(
    CM_NONNULL VTPixelRotationSessionRef session,
    CM_NONNULL CVPixelBufferRef sourceBuffer,
    CM_NONNULL CVPixelBufferRef destinationBuffer)
    API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), visionos(1.0)) API_UNAVAILABLE(watchos);
#pragma pack(pop)
CF_EXTERN_C_END

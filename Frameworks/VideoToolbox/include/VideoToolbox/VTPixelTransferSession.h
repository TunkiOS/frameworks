#pragma once

#include <CoreMedia/CMBase.h>
#include <VideoToolbox/VTBase.h>
#include <CoreFoundation/CoreFoundation.h>
#include <CoreVideo/CoreVideo.h>
#include <VideoToolbox/VTSession.h>
#include <VideoToolbox/VTPixelTransferProperties.h>

CF_EXTERN_C_BEGIN
#pragma pack(push, 4)

/// A session that copies pictures between pixel buffers, converting format, size and color.
typedef struct CM_BRIDGED_TYPE(id) OpaqueVTPixelTransferSession *VTPixelTransferSessionRef CM_SWIFT_NONSENDABLE
    API_AVAILABLE(macos(10.8), ios(16.0), tvos(16.0), visionos(1.0)) API_UNAVAILABLE(watchos);

/// Creates a session that copies pictures. The caller releases it.
VT_EXPORT OSStatus VTPixelTransferSessionCreate(
    CM_NULLABLE CFAllocatorRef allocator,
    CM_RETURNS_RETAINED_PARAMETER CM_NULLABLE VTPixelTransferSessionRef *CM_NONNULL pixelTransferSessionOut)
    API_AVAILABLE(macos(10.8), ios(16.0), tvos(16.0), visionos(1.0)) API_UNAVAILABLE(watchos);
CF_IMPLICIT_BRIDGING_ENABLED

/// Ends a session, which can't be used afterwards.
VT_EXPORT void VTPixelTransferSessionInvalidate(CM_NONNULL VTPixelTransferSessionRef session)
    API_AVAILABLE(macos(10.8), ios(16.0), tvos(16.0), visionos(1.0)) API_UNAVAILABLE(watchos);

/// The Core Foundation type of pixel transfer sessions.
VT_EXPORT CFTypeID VTPixelTransferSessionGetTypeID(void)
    API_AVAILABLE(macos(10.8), ios(16.0), tvos(16.0), visionos(1.0)) API_UNAVAILABLE(watchos);

/// Copies the source picture into the destination's format and size.
VT_EXPORT OSStatus VTPixelTransferSessionTransferImage(
    CM_NONNULL VTPixelTransferSessionRef session,
    CM_NONNULL CVPixelBufferRef sourceBuffer,
    CM_NONNULL CVPixelBufferRef destinationBuffer)
    API_AVAILABLE(macos(10.8), ios(16.0), tvos(16.0), visionos(1.0)) API_UNAVAILABLE(watchos);
CF_IMPLICIT_BRIDGING_DISABLED
#pragma pack(pop)
CF_EXTERN_C_END

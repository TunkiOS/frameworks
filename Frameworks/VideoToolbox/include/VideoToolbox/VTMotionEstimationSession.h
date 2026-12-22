#pragma once

#include <CoreFoundation/CoreFoundation.h>
#include <CoreVideo/CoreVideo.h>
#include <CoreMedia/CMBase.h>
#include <VideoToolbox/VTBase.h>
#include <VideoToolbox/VTSession.h>

CF_EXTERN_C_BEGIN
#pragma pack(push)
#pragma pack()
#if __BLOCKS__
CF_IMPLICIT_BRIDGING_ENABLED

/// Options for one estimate of motion.
typedef CF_OPTIONS(uint32_t, VTMotionEstimationFrameFlags) {
    /// The next estimate will use this current picture as its reference, so work on it can be kept.
    kVTMotionEstimationFrameFlags_CurrentBufferWillBeNextReferenceBuffer = 1<<0,
} CF_REFINED_FOR_SWIFT;

/// Information that comes with an estimate of motion.
typedef CF_OPTIONS(uint32_t, VTMotionEstimationInfoFlags) {
    /// Reserved; has no meaning yet.
    kVTMotionEstimationInfoFlags_Reserved0 = 1<<0,
} CF_REFINED_FOR_SWIFT;

/// A session that finds how the blocks of a picture moved since another one.
typedef struct CM_BRIDGED_TYPE(id) OpaqueVTMotionEstimationSession *VTMotionEstimationSessionRef
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos) CM_SWIFT_SENDABLE;

/// The Core Foundation type of motion estimation sessions.
VT_EXPORT CFTypeID VTMotionEstimationSessionGetTypeID(void)
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);

/// Creates a session for pictures of a size, in pixels. The caller releases it.
VT_EXPORT OSStatus VTMotionEstimationSessionCreate(
    CM_NULLABLE CFAllocatorRef allocator,
    CM_NULLABLE CFDictionaryRef motionVectorProcessorSelectionOptions,
    uint32_t width,
    uint32_t height,
    CM_RETURNS_RETAINED_PARAMETER CM_NULLABLE VTMotionEstimationSessionRef *CM_NONNULL motionEstimationSessionOut)
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);

/// Copies the attributes of the pixel buffers that suit the session best. The caller releases them.
VT_EXPORT OSStatus VTMotionEstimationSessionCopySourcePixelBufferAttributes(
    CM_NONNULL VTMotionEstimationSessionRef motionEstimationSession,
    CM_RETURNS_RETAINED_PARAMETER CM_NULLABLE CFDictionaryRef *CM_NONNULL attributesOut)
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);

/// Ends a session, which can't be used afterwards.
VT_EXPORT void VTMotionEstimationSessionInvalidate(CM_NONNULL VTMotionEstimationSessionRef session)
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);

/// Receives the vectors as a pixel buffer, or NULL if the estimate failed.
typedef void (^VTMotionEstimationOutputHandler)(
    OSStatus status,
    VTMotionEstimationInfoFlags infoFlags,
    CM_NULLABLE CFDictionaryRef additionalInfo,
    CM_NULLABLE CVPixelBufferRef motionVectors);

/// Starts finding how the current picture moved from the reference. The result goes to the block.
VT_EXPORT OSStatus VTMotionEstimationSessionEstimateMotionVectors(
    CM_NONNULL VTMotionEstimationSessionRef session,
    CM_NONNULL CVPixelBufferRef referenceImage,
    CM_NONNULL CVPixelBufferRef currentImage,
    VTMotionEstimationFrameFlags motionEstimationFrameFlags,
    CM_NULLABLE CFDictionaryRef additionalFrameOptions,
    CM_NONNULL VTMotionEstimationOutputHandler outputHandler)
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);

/// Waits until every estimate asked for has been delivered.
VT_EXPORT OSStatus VTMotionEstimationSessionCompleteFrames(CM_NONNULL VTMotionEstimationSessionRef session)
    CF_REFINED_FOR_SWIFT API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
CF_IMPLICIT_BRIDGING_DISABLED
#endif
#pragma pack(pop)
CF_EXTERN_C_END

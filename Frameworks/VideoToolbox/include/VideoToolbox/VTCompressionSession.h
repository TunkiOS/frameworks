#pragma once

#include <CoreMedia/CMBase.h>
#include <VideoToolbox/VTBase.h>
#include <CoreFoundation/CoreFoundation.h>
#include <CoreVideo/CoreVideo.h>
#include <CoreMedia/CMSampleBuffer.h>
#include <CoreMedia/CMFormatDescription.h>
#include <CoreMedia/CMTime.h>
#include <CoreMedia/CMTimeRange.h>
#include <CoreMedia/CMTaggedBufferGroup.h>
#include <VideoToolbox/VTSession.h>
#include <VideoToolbox/VTCompressionProperties.h>
#include <VideoToolbox/VTErrors.h>

CF_EXTERN_C_BEGIN
#pragma pack(push, 4)
CF_IMPLICIT_BRIDGING_ENABLED

/// A session that encodes a sequence of pictures to a video codec.
typedef struct CM_BRIDGED_TYPE(id) OpaqueVTCompressionSession *VTCompressionSessionRef CM_SWIFT_NONSENDABLE;

/// Called with each encoded sample, in decode order. The sample is NULL if encoding failed or the frame was dropped.
typedef void (*VTCompressionOutputCallback)(
    void *CM_NULLABLE outputCallbackRefCon,
    void *CM_NULLABLE sourceFrameRefCon,
    OSStatus status,
    VTEncodeInfoFlags infoFlags,
    CM_NULLABLE CMSampleBufferRef sampleBuffer)
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
CM_ASSUME_NONNULL_BEGIN
/// Encoder specification key: a string naming the one encoder to use.
VT_EXPORT const CFStringRef kVTVideoEncoderSpecification_EncoderID
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
CM_ASSUME_NONNULL_END
CF_IMPLICIT_BRIDGING_DISABLED

/// Creates a session that encodes pictures of a size to a codec. The caller releases it.
/// Pass no callback to encode with output handlers instead.
VT_EXPORT OSStatus VTCompressionSessionCreate(
    CM_NULLABLE CFAllocatorRef allocator,
    int32_t width,
    int32_t height,
    CMVideoCodecType codecType,
    CM_NULLABLE CFDictionaryRef encoderSpecification,
    CM_NULLABLE CFDictionaryRef sourceImageBufferAttributes,
    CM_NULLABLE CFAllocatorRef compressedDataAllocator,
    CM_NULLABLE VTCompressionOutputCallback outputCallback,
    void *CM_NULLABLE outputCallbackRefCon,
    CM_RETURNS_RETAINED_PARAMETER CM_NULLABLE VTCompressionSessionRef *CM_NONNULL compressionSessionOut)
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
CF_IMPLICIT_BRIDGING_ENABLED

/// Ends a session, which then encodes nothing more. Call it before the last release.
VT_EXPORT void VTCompressionSessionInvalidate(CM_NONNULL VTCompressionSessionRef session)
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);

/// The Core Foundation type of compression sessions.
VT_EXPORT CFTypeID VTCompressionSessionGetTypeID(void)
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);

/// A pool of pixel buffers suited to the encoder, or NULL if there is none. The session owns it.
VT_EXPORT CM_NULLABLE CVPixelBufferPoolRef VTCompressionSessionGetPixelBufferPool(CM_NONNULL VTCompressionSessionRef session)
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);

/// Lets the encoder set itself up ahead of the first picture. Calling it is optional.
VT_EXPORT OSStatus VTCompressionSessionPrepareToEncodeFrames(CM_NONNULL VTCompressionSessionRef session)
    API_AVAILABLE(macos(10.9), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);

/// Submits a picture, whose sample goes to the session's callback. Each presentation time must be later than the last.
VT_EXPORT OSStatus VTCompressionSessionEncodeFrame(
    CM_NONNULL VTCompressionSessionRef session,
    CM_NONNULL CVImageBufferRef imageBuffer,
    CMTime presentationTimeStamp,
    CMTime duration,
    CM_NULLABLE CFDictionaryRef frameProperties,
    void *CM_NULLABLE sourceFrameRefcon,
    VTEncodeInfoFlags *CM_NULLABLE infoFlagsOut)
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
#if __BLOCKS__
/// Receives the sample of one picture. The sample is NULL if encoding failed or the frame was dropped.
typedef void (^VTCompressionOutputHandler)(
    OSStatus status,
    VTEncodeInfoFlags infoFlags,
    CM_NULLABLE CMSampleBufferRef sampleBuffer)
    CM_SWIFT_SENDABLE API_AVAILABLE(macos(10.11), ios(9.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);

/// Submits a picture, whose sample goes to a block. The session must have been created without a callback.
VT_EXPORT OSStatus VTCompressionSessionEncodeFrameWithOutputHandler(
    CM_NONNULL VTCompressionSessionRef session,
    CM_NONNULL CVImageBufferRef imageBuffer,
    CMTime presentationTimeStamp,
    CMTime duration,
    CM_NULLABLE CFDictionaryRef frameProperties,
    VTEncodeInfoFlags *CM_NULLABLE infoFlagsOut,
    CM_NONNULL VTCompressionOutputHandler outputHandler)
    API_AVAILABLE(macos(10.11), ios(9.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
#endif

/// Outputs every picture up to a time before returning, or all of them if the time isn't numeric.
VT_EXPORT OSStatus VTCompressionSessionCompleteFrames(
    CM_NONNULL VTCompressionSessionRef session,
    CMTime completeUntilPresentationTimeStamp)
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);

/// Whether this machine can encode the views of both eyes into one MV-HEVC stream.
VT_EXPORT Boolean VTIsStereoMVHEVCEncodeSupported(void)
    API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos);

/// Submits pictures that share one moment, such as two eyes' views. The sample goes to the session's callback.
VT_EXPORT OSStatus VTCompressionSessionEncodeMultiImageFrame(
    CM_NONNULL VTCompressionSessionRef session,
    CM_NONNULL CMTaggedBufferGroupRef taggedBufferGroup,
    CMTime presentationTimeStamp,
    CMTime duration,
    CM_NULLABLE CFDictionaryRef frameProperties,
    void *CM_NULLABLE sourceFrameRefcon,
    VTEncodeInfoFlags *CM_NULLABLE infoFlagsOut)
    API_AVAILABLE(macos(14.0), ios(17.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos) CF_SWIFT_UNAVAILABLE("Unavailable in Swift");
#if __BLOCKS__
/// Submits pictures that share one moment, such as two eyes' views. The sample goes to a block.
VT_EXPORT OSStatus VTCompressionSessionEncodeMultiImageFrameWithOutputHandler(
    CM_NONNULL VTCompressionSessionRef session,
    CM_NONNULL CMTaggedBufferGroupRef taggedBufferGroup,
    CMTime presentationTimeStamp,
    CMTime duration,
    CM_NULLABLE CFDictionaryRef frameProperties,
    VTEncodeInfoFlags *CM_NULLABLE infoFlagsOut,
    CM_NONNULL VTCompressionOutputHandler outputHandler)
    API_AVAILABLE(macos(14.0), ios(17.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos) CF_REFINED_FOR_SWIFT;
#endif

/// Options for beginning an encoding pass.
typedef CF_OPTIONS(uint32_t, VTCompressionSessionOptionFlags) {
    /// No other pass follows this one.
    kVTCompressionSessionBeginFinalPass = 1<<0,
} API_AVAILABLE(macos(10.10), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);

/// Starts a pass over the pictures, in a session that has multi-pass storage. Pass NULL for `reserved`.
VT_EXPORT OSStatus VTCompressionSessionBeginPass(
    CM_NONNULL VTCompressionSessionRef session,
    VTCompressionSessionOptionFlags beginPassFlags,
    uint32_t *CM_NULLABLE reserved)
    API_AVAILABLE(macos(10.10), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);

/// Finishes a pass, and says whether the encoder would gain from another one. Pass NULL for `reserved`.
VT_EXPORT OSStatus VTCompressionSessionEndPass(
    CM_NONNULL VTCompressionSessionRef session,
    Boolean *CM_NULLABLE furtherPassesRequestedOut,
    uint32_t *CM_NULLABLE reserved)
    API_AVAILABLE(macos(10.10), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);

/// Gets the parts of the video to submit again in the next pass. The session owns the array; don't free it.
VT_EXPORT OSStatus VTCompressionSessionGetTimeRangesForNextPass(
    CM_NONNULL VTCompressionSessionRef session,
    CMItemCount *CM_NONNULL timeRangeCountOut,
    const CMTimeRange *CM_NULLABLE *CM_NONNULL timeRangeArrayOut)
    API_AVAILABLE(macos(10.10), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
CF_IMPLICIT_BRIDGING_DISABLED
#pragma pack(pop)
CF_EXTERN_C_END

#pragma once

#include <CoreMedia/CMBase.h>
#include <VideoToolbox/VTBase.h>
#include <CoreFoundation/CoreFoundation.h>
#include <CoreVideo/CoreVideo.h>
#include <CoreMedia/CMSampleBuffer.h>
#include <CoreMedia/CMFormatDescription.h>
#include <CoreMedia/CMTime.h>
#include <CoreMedia/CMTaggedBufferGroup.h>
#include <VideoToolbox/VTSession.h>
#include <VideoToolbox/VTDecompressionProperties.h>
#include <VideoToolbox/VTErrors.h>

CF_EXTERN_C_BEGIN
#pragma pack(push, 4)

/// A session that decodes compressed video samples to pixel buffers.
typedef struct CM_BRIDGED_TYPE(id) OpaqueVTDecompressionSession *VTDecompressionSessionRef CM_SWIFT_NONSENDABLE;

/// Called once for each decoded frame. The image is NULL if decoding failed or the frame was dropped.
typedef void (*VTDecompressionOutputCallback)(
    void *CM_NULLABLE decompressionOutputRefCon,
    void *CM_NULLABLE sourceFrameRefCon,
    OSStatus status,
    VTDecodeInfoFlags infoFlags,
    CM_NULLABLE CVImageBufferRef imageBuffer,
    CMTime presentationTimeStamp,
    CMTime presentationDuration)
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0));

/// A callback together with the pointer to pass it.
struct VTDecompressionOutputCallbackRecord {
    /// The function to call with each frame.
    CM_NULLABLE VTDecompressionOutputCallback decompressionOutputCallback;
    /// The caller's own pointer, passed as the callback's first argument.
    void *CM_NULLABLE decompressionOutputRefCon;
} CM_SWIFT_NONSENDABLE API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0));

/// The callback record, usable without the `struct` keyword.
typedef struct VTDecompressionOutputCallbackRecord VTDecompressionOutputCallbackRecord CM_SWIFT_NONSENDABLE
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);

/// Creates a session that decodes video of a format. The caller releases it.
/// Pass no callback to decode with output handlers instead.
VT_EXPORT OSStatus VTDecompressionSessionCreate(
    CM_NULLABLE CFAllocatorRef allocator,
    CM_NONNULL CMVideoFormatDescriptionRef videoFormatDescription,
    CM_NULLABLE CFDictionaryRef videoDecoderSpecification,
    CM_NULLABLE CFDictionaryRef destinationImageBufferAttributes,
    const VTDecompressionOutputCallbackRecord *CM_NULLABLE outputCallback,
    CM_RETURNS_RETAINED_PARAMETER CM_NULLABLE VTDecompressionSessionRef *CM_NONNULL decompressionSessionOut)
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
CF_IMPLICIT_BRIDGING_ENABLED

/// Ends a session, which then decodes nothing more. Call it before the last release.
VT_EXPORT void VTDecompressionSessionInvalidate(CM_NONNULL VTDecompressionSessionRef session)
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);

/// The Core Foundation type of decompression sessions.
VT_EXPORT CFTypeID VTDecompressionSessionGetTypeID(void)
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);

/// Decodes a sample buffer; the pictures go to the session's callback.
VT_EXPORT OSStatus VTDecompressionSessionDecodeFrame(
    CM_NONNULL VTDecompressionSessionRef session,
    CM_NONNULL CMSampleBufferRef sampleBuffer,
    VTDecodeFrameFlags decodeFlags,
    void *CM_NULLABLE sourceFrameRefCon,
    VTDecodeInfoFlags *CM_NULLABLE infoFlagsOut)
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
#if __BLOCKS__
/// Receives one decoded frame. The image is NULL if decoding failed or the frame was dropped.
typedef void (^VTDecompressionOutputHandler)(
    OSStatus status,
    VTDecodeInfoFlags infoFlags,
    CM_NULLABLE CVImageBufferRef imageBuffer,
    CMTime presentationTimeStamp,
    CMTime presentationDuration)
    CM_SWIFT_SENDABLE API_AVAILABLE(macos(10.11), ios(9.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);

/// Decodes a sample buffer; the pictures go to a block. The session must have been created without a callback.
VT_EXPORT OSStatus VTDecompressionSessionDecodeFrameWithOutputHandler(
    CM_NONNULL VTDecompressionSessionRef session,
    CM_NONNULL CMSampleBufferRef sampleBuffer,
    VTDecodeFrameFlags decodeFlags,
    VTDecodeInfoFlags *CM_NULLABLE infoFlagsOut,
    CM_NONNULL VTDecompressionOutputHandler outputHandler)
    API_AVAILABLE(macos(10.11), ios(9.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
#endif

/// Has the decoder output the frames it is holding back.
VT_EXPORT OSStatus VTDecompressionSessionFinishDelayedFrames(CM_NONNULL VTDecompressionSessionRef session)
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);

/// Whether the session can go on to samples of another format, without a new session.
VT_EXPORT Boolean VTDecompressionSessionCanAcceptFormatDescription(
    CM_NONNULL VTDecompressionSessionRef session,
    CM_NONNULL CMFormatDescriptionRef newFormatDesc)
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);

/// Outputs any delayed frames, and returns once every submitted frame is finished.
VT_EXPORT OSStatus VTDecompressionSessionWaitForAsynchronousFrames(CM_NONNULL VTDecompressionSessionRef session)
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
CF_IMPLICIT_BRIDGING_DISABLED

/// Makes a black picture in the session's output format. The caller releases it.
VT_EXPORT OSStatus VTDecompressionSessionCopyBlackPixelBuffer(
    CM_NONNULL VTDecompressionSessionRef session,
    CM_RETURNS_RETAINED_PARAMETER CM_NULLABLE CVPixelBufferRef *CM_NONNULL pixelBufferOut)
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);

/// Whether this machine decodes a codec in hardware.
VT_EXPORT Boolean VTIsHardwareDecodeSupported(CMVideoCodecType codecType)
    API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);

/// Whether this machine can decode the views of both eyes from one MV-HEVC stream.
VT_EXPORT Boolean VTIsStereoMVHEVCDecodeSupported(void)
    API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos);

/// Called for each frame that decodes to several pictures, which come as a tagged group, or that fails to decode.
typedef void (*VTDecompressionOutputMultiImageCallback)(
    void *CM_NULLABLE decompressionOutputMultiImageRefCon,
    void *CM_NULLABLE sourceFrameRefCon,
    OSStatus status,
    VTDecodeInfoFlags infoFlags,
    CM_NULLABLE CMTaggedBufferGroupRef taggedBufferGroup,
    CMTime presentationTimeStamp,
    CMTime presentationDuration)
    API_AVAILABLE(macos(14.0), ios(17.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);

/// Sets the callback for frames that decode to several pictures.
VT_EXPORT OSStatus VTDecompressionSessionSetMultiImageCallback(
    CM_NONNULL VTDecompressionSessionRef decompressionSession,
    CM_NONNULL VTDecompressionOutputMultiImageCallback outputMultiImageCallback,
    void *CM_NULLABLE outputMultiImageRefcon)
    API_AVAILABLE(macos(14.0), ios(17.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos) CF_SWIFT_UNAVAILABLE("Unavailable in Swift");
#if __BLOCKS__
/// Receives one decoded frame, as a single image or as a tagged group of several.
typedef void (^VTDecompressionMultiImageCapableOutputHandler)(
    OSStatus status,
    VTDecodeInfoFlags infoFlags,
    CM_NULLABLE CVImageBufferRef imageBuffer,
    CM_NULLABLE CMTaggedBufferGroupRef taggedBufferGroup,
    CMTime presentationTimeStamp,
    CMTime presentationDuration)
    CM_SWIFT_SENDABLE API_AVAILABLE(macos(14.0), ios(17.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);

/// Decodes a sample buffer; the pictures, single or grouped, go to a block.
VT_EXPORT OSStatus VTDecompressionSessionDecodeFrameWithMultiImageCapableOutputHandler(
    CM_NONNULL VTDecompressionSessionRef session,
    CM_NONNULL CMSampleBufferRef sampleBuffer,
    VTDecodeFrameFlags decodeFlags,
    VTDecodeInfoFlags *CM_NULLABLE infoFlagsOut,
    CM_NONNULL VTDecompressionMultiImageCapableOutputHandler multiImageCapableOutputHandler)
    API_AVAILABLE(macos(14.0), ios(17.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos) CF_REFINED_FOR_SWIFT;
#endif

/// Decodes a sample buffer with options for that frame; the pictures go to the session's callback.
VT_EXPORT OSStatus VTDecompressionSessionDecodeFrameWithOptions(
    CM_NONNULL VTDecompressionSessionRef session,
    CM_NONNULL CMSampleBufferRef sampleBuffer,
    VTDecodeFrameFlags decodeFlags,
    CM_NULLABLE CFDictionaryRef frameOptions,
    void *CM_NULLABLE sourceFrameRefCon,
    VTDecodeInfoFlags *CM_NULLABLE infoFlagsOut)
    API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
#if __BLOCKS__
/// Decodes a sample buffer with options for that frame; the pictures go to a block.
VT_EXPORT OSStatus VTDecompressionSessionDecodeFrameWithOptionsAndOutputHandler(
    CM_NONNULL VTDecompressionSessionRef session,
    CM_NONNULL CMSampleBufferRef sampleBuffer,
    VTDecodeFrameFlags decodeFlags,
    CM_NULLABLE CFDictionaryRef frameOptions,
    VTDecodeInfoFlags *CM_NULLABLE infoFlagsOut,
    CM_NONNULL VTDecompressionOutputHandler outputHandler)
    API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
#endif
#pragma pack(pop)
CF_EXTERN_C_END

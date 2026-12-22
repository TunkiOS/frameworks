#pragma once

#include <CoreMedia/CMBase.h>
#include <VideoToolbox/VTBase.h>
#include <CoreFoundation/CoreFoundation.h>

CF_EXTERN_C_BEGIN
#pragma pack(push, 4)
CM_ASSUME_NONNULL_BEGIN
/// The pool that output pixel buffers come from. Read-only.
VT_EXPORT const CFStringRef kVTDecompressionPropertyKey_PixelBufferPool
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Boolean: whether the decoder and the session use one pool, so pictures need no copy. Read-only.
VT_EXPORT const CFStringRef kVTDecompressionPropertyKey_PixelBufferPoolIsShared
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Number: the fewest buffers the output pool should keep.
VT_EXPORT const CFStringRef kVTDecompressionPropertyKey_OutputPoolRequestedMinimumBufferCount
    API_AVAILABLE(macos(10.9), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Number of frames submitted and not output yet. Read-only.
VT_EXPORT const CFStringRef kVTDecompressionPropertyKey_NumberOfFramesBeingDecoded
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The earliest presentation time among frames still being decoded, as a time dictionary. Read-only.
VT_EXPORT const CFStringRef kVTDecompressionPropertyKey_MinOutputPresentationTimeStampOfFramesBeingDecoded
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The latest presentation time among frames still being decoded, as a time dictionary. Read-only.
VT_EXPORT const CFStringRef kVTDecompressionPropertyKey_MaxOutputPresentationTimeStampOfFramesBeingDecoded
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Boolean: whether some frames need others to be decoded. Read-only.
VT_EXPORT const CFStringRef kVTDecompressionPropertyKey_ContentHasInterframeDependencies
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Decoder specification key, boolean: whether a hardware decoder may be chosen, with software as the fallback.
VT_EXPORT const CFStringRef kVTVideoDecoderSpecification_EnableHardwareAcceleratedVideoDecoder
    API_AVAILABLE(macos(10.9), ios(17.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Decoder specification key, boolean: whether to fail rather than decode in software.
VT_EXPORT const CFStringRef kVTVideoDecoderSpecification_RequireHardwareAcceleratedVideoDecoder
    API_AVAILABLE(macos(10.9), ios(17.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Boolean: whether the session decodes in hardware. Read-only.
VT_EXPORT const CFStringRef kVTDecompressionPropertyKey_UsingHardwareAcceleratedVideoDecoder
    API_AVAILABLE(macos(10.9), ios(17.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Boolean: whether decoding should keep up with playback. A hint.
VT_EXPORT const CFStringRef kVTDecompressionPropertyKey_RealTime
    API_AVAILABLE(macos(10.10), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Boolean: whether to favor low power use over speed. A hint.
VT_EXPORT const CFStringRef kVTDecompressionPropertyKey_MaximizePowerEfficiency
    API_AVAILABLE(macos(10.14), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Number of threads the decoder uses.
VT_EXPORT const CFStringRef kVTDecompressionPropertyKey_ThreadCount
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// String: what to do with the fields of interlaced video, one of the `FieldMode` values.
VT_EXPORT const CFStringRef kVTDecompressionPropertyKey_FieldMode
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Output both fields, interleaved as they were coded.
VT_EXPORT const CFStringRef kVTDecompressionProperty_FieldMode_BothFields
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Output the top field alone.
VT_EXPORT const CFStringRef kVTDecompressionProperty_FieldMode_TopFieldOnly
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Output the bottom field alone.
VT_EXPORT const CFStringRef kVTDecompressionProperty_FieldMode_BottomFieldOnly
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Output a single field.
VT_EXPORT const CFStringRef kVTDecompressionProperty_FieldMode_SingleField
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Combine the fields into a progressive picture.
VT_EXPORT const CFStringRef kVTDecompressionProperty_FieldMode_DeinterlaceFields
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// String: how to deinterlace, when the field mode asks for it.
VT_EXPORT const CFStringRef kVTDecompressionPropertyKey_DeinterlaceMode
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Filter between the lines of a single frame.
VT_EXPORT const CFStringRef kVTDecompressionProperty_DeinterlaceMode_VerticalFilter
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Use neighboring frames as well as the current one.
VT_EXPORT const CFStringRef kVTDecompressionProperty_DeinterlaceMode_Temporal
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Dictionary with a width and a height: a smaller size to decode at, where the decoder can.
VT_EXPORT const CFStringRef kVTDecompressionPropertyKey_ReducedResolutionDecode
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Number: the width in a reduced resolution dictionary.
VT_EXPORT const CFStringRef kVTDecompressionResolutionKey_Width
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Number: the height in a reduced resolution dictionary.
VT_EXPORT const CFStringRef kVTDecompressionResolutionKey_Height
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Number: how many coefficients to decode, for a faster and rougher picture.
VT_EXPORT const CFStringRef kVTDecompressionPropertyKey_ReducedCoefficientDecode
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Number from 0 to 1: the share of frames to output.
VT_EXPORT const CFStringRef kVTDecompressionPropertyKey_ReducedFrameDelivery
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// String: which kinds of frame to decode, one of the `OnlyTheseFrames` values.
VT_EXPORT const CFStringRef kVTDecompressionPropertyKey_OnlyTheseFrames
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Decode every frame.
VT_EXPORT const CFStringRef kVTDecompressionProperty_OnlyTheseFrames_AllFrames
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Skip the frames that no other frame needs.
VT_EXPORT const CFStringRef kVTDecompressionProperty_OnlyTheseFrames_NonDroppableFrames
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Decode only frames coded without reference to others.
VT_EXPORT const CFStringRef kVTDecompressionProperty_OnlyTheseFrames_IFrames
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Decode only frames that decoding can start from.
VT_EXPORT const CFStringRef kVTDecompressionProperty_OnlyTheseFrames_KeyFrames
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Number: the highest temporal layer to decode, in streams that have layers.
VT_EXPORT const CFStringRef kVTDecompressionProperty_TemporalLevelLimit
    API_AVAILABLE(macos(10.13), ios(11.0), tvos(10.4), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Array of property dictionaries, each a way to trade quality for speed. Read-only.
VT_EXPORT const CFStringRef kVTDecompressionPropertyKey_SuggestedQualityOfServiceTiers
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Array of the decoder's output pixel formats, best quality first. Read-only.
VT_EXPORT const CFStringRef kVTDecompressionPropertyKey_SupportedPixelFormatsOrderedByQuality
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Array of the decoder's output pixel formats, fastest first. Read-only.
VT_EXPORT const CFStringRef kVTDecompressionPropertyKey_SupportedPixelFormatsOrderedByPerformance
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Array of the pixel formats that can be decoded at a reduced resolution. Read-only.
VT_EXPORT const CFStringRef kVTDecompressionPropertyKey_PixelFormatsWithReducedResolutionSupport
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Boolean: whether pictures may take the size of each frame, in formats such as AV1 where it can vary.
VT_EXPORT const CFStringRef kVTDecompressionPropertyKey_AllowBitstreamToChangeFrameDimensions
    API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
/// Boolean: whether to check more closely that the stream is well formed.
VT_EXPORT const CFStringRef kVTDecompressionPropertyKey_EnableStrictBitstreamValidation
    API_AVAILABLE(macos(27.3), ios(27.3), tvos(27.3), visionos(27.3)) API_UNAVAILABLE(watchos);
/// Dictionary of pixel transfer properties for converting decoded pictures to the output format.
VT_EXPORT const CFStringRef kVTDecompressionPropertyKey_PixelTransferProperties
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Decoder specification key, number: the registry ID of the only GPU to decode on.
VT_EXPORT const CFStringRef kVTVideoDecoderSpecification_RequiredDecoderGPURegistryID
    API_AVAILABLE(macos(10.13), ios(11.3), tvos(11.3), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Decoder specification key, number: the registry ID of the GPU to try first.
VT_EXPORT const CFStringRef kVTVideoDecoderSpecification_PreferredDecoderGPURegistryID
    API_AVAILABLE(macos(10.13), ios(11.3), tvos(11.3), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Number: the registry ID of the GPU in use, or none when no GPU decodes. Read-only.
VT_EXPORT const CFStringRef kVTDecompressionPropertyKey_UsingGPURegistryID
    API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Boolean: whether HDR metadata found with a frame is attached to its picture.
VT_EXPORT const CFStringRef kVTDecompressionPropertyKey_PropagatePerFrameHDRDisplayMetadata
    API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Boolean: whether to work out HDR metadata for each picture and attach it.
VT_EXPORT const CFStringRef kVTDecompressionPropertyKey_GeneratePerFrameHDRDisplayMetadata
    API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Boolean: whether the decoder gives RAW pictures that need further processing. Read-only.
VT_EXPORT const CFStringRef kVTDecompressionPropertyKey_DecoderProducesRAWOutput
    API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// Boolean: whether to output RAW pictures without processing them.
VT_EXPORT const CFStringRef kVTDecompressionPropertyKey_RequestRAWOutput
    API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// Array of numbers: the MV-HEVC layers to output.
VT_EXPORT const CFStringRef kVTDecompressionPropertyKey_RequestedMVHEVCVideoLayerIDs
    API_AVAILABLE(macos(14.0), ios(17.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
/// Decode option, number: degrees to turn the picture clockwise before analyzing its content: 0, 90, 180 or 270.
VT_EXPORT const CFStringRef kVTDecodeFrameOptionKey_ContentAnalyzerRotation
    API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
/// Decode option, rectangle dictionary: the part of the picture to analyze, taken before any rotation.
VT_EXPORT const CFStringRef kVTDecodeFrameOptionKey_ContentAnalyzerCropRectangle
    API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
CM_ASSUME_NONNULL_END
#pragma pack(pop)
CF_EXTERN_C_END

#pragma once

#include <CoreMedia/CMBase.h>
#include <VideoToolbox/VTBase.h>
#include <CoreFoundation/CoreFoundation.h>

CF_EXTERN_C_BEGIN
#pragma pack(push, 4)
CM_ASSUME_NONNULL_BEGIN
/// Number of frames submitted and not output yet. Read-only.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_NumberOfPendingFrames
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Boolean: whether the encoder and the session use one pool, so pictures need no copy. Read-only.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_PixelBufferPoolIsShared
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Dictionary: the pixel buffer attributes the encoder wants. Read-only.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_VideoEncoderPixelBufferAttributes
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Number: the most frames from one keyframe to the next. 1 makes every frame a keyframe; 0 leaves it to the encoder.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_MaxKeyFrameInterval
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Number: the most seconds from one keyframe to the next. 0 sets no limit.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_MaxKeyFrameIntervalDuration
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Boolean: whether frames may be predicted from others. If not, all are keyframes.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_AllowTemporalCompression
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Boolean: whether samples may come out in another order than their pictures are shown, as B-frames need.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_AllowFrameReordering
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Boolean: whether frames may refer to others across a keyframe.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_AllowOpenGOP
    API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Number: the bit rate to aim for over time, in bits per second. 0 leaves it to the encoder.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_AverageBitRate
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Array of numbers in pairs: a count of bytes, and the seconds in which no more than that may be used.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_DataRateLimits
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Number from 0 to 1: the picture quality to aim for, where 1 is the best.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_Quality
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Number from 0 to 1: the quality to aim for in the alpha channel, where 1 is the best.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_TargetQualityForAlpha
    API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Boolean: whether these frames continue a video whose earlier part is encoded elsewhere.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_MoreFramesBeforeStart
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Boolean: whether the video goes on after these frames, in a part encoded elsewhere.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_MoreFramesAfterEnd
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Boolean: whether to favor speed over quality. A hint.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_PrioritizeEncodingSpeedOverQuality
    API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Number: a steady bit rate to keep to, in bits per second.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_ConstantBitRate
    API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Number: about how many bytes an encoded frame takes. Read-only.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_EstimatedAverageBytesPerFrame
    API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Number: the bit rate to aim for when the rate may vary, in bits per second.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_VariableBitRate
    API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
/// Number: the highest rate at which the video buffering verifier fills, in bits per second.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_VBVMaxBitRate
    API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
/// Number: the size of the video buffering verifier's buffer, in seconds.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_VBVBufferDuration
    API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
/// Number from 0 to 100: how long a frame waits in the verifier's buffer before decoding, in percent of its duration.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_VBVInitialDelayPercentage
    API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
/// String: the profile and level of the stream, one of the `kVTProfileLevel` values.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_ProfileLevel
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// HEVC Main profile, at a level the encoder chooses.
VT_EXPORT const CFStringRef kVTProfileLevel_HEVC_Main_AutoLevel
    API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// HEVC Main 10 profile, at a level the encoder chooses.
VT_EXPORT const CFStringRef kVTProfileLevel_HEVC_Main10_AutoLevel
    API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// HEVC Main 4:2:2 10 profile, at a level the encoder chooses.
VT_EXPORT const CFStringRef kVTProfileLevel_HEVC_Main42210_AutoLevel
    API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4), visionos(1.0)) API_UNAVAILABLE(watchos);
/// HEVC Monochrome profile, at a level the encoder chooses.
VT_EXPORT const CFStringRef kVTProfileLevel_HEVC_Monochrome_AutoLevel
    API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// HEVC Monochrome 10 profile, at a level the encoder chooses.
VT_EXPORT const CFStringRef kVTProfileLevel_HEVC_Monochrome10_AutoLevel
    API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// H.264 Baseline profile, level 1.3.
VT_EXPORT const CFStringRef kVTProfileLevel_H264_Baseline_1_3
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// H.264 Baseline profile, level 3.0.
VT_EXPORT const CFStringRef kVTProfileLevel_H264_Baseline_3_0
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// H.264 Baseline profile, level 3.1.
VT_EXPORT const CFStringRef kVTProfileLevel_H264_Baseline_3_1
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// H.264 Baseline profile, level 3.2.
VT_EXPORT const CFStringRef kVTProfileLevel_H264_Baseline_3_2
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// H.264 Baseline profile, level 4.0.
VT_EXPORT const CFStringRef kVTProfileLevel_H264_Baseline_4_0
    API_AVAILABLE(macos(10.9), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// H.264 Baseline profile, level 4.1.
VT_EXPORT const CFStringRef kVTProfileLevel_H264_Baseline_4_1
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// H.264 Baseline profile, level 4.2.
VT_EXPORT const CFStringRef kVTProfileLevel_H264_Baseline_4_2
    API_AVAILABLE(macos(10.9), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// H.264 Baseline profile, level 5.0.
VT_EXPORT const CFStringRef kVTProfileLevel_H264_Baseline_5_0
    API_AVAILABLE(macos(10.9), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// H.264 Baseline profile, level 5.1.
VT_EXPORT const CFStringRef kVTProfileLevel_H264_Baseline_5_1
    API_AVAILABLE(macos(10.9), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// H.264 Baseline profile, level 5.2.
VT_EXPORT const CFStringRef kVTProfileLevel_H264_Baseline_5_2
    API_AVAILABLE(macos(10.9), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// H.264 Baseline profile, at a level the encoder chooses.
VT_EXPORT const CFStringRef kVTProfileLevel_H264_Baseline_AutoLevel
    API_AVAILABLE(macos(10.9), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// H.264 Constrained Baseline profile, at a level the encoder chooses.
VT_EXPORT const CFStringRef kVTProfileLevel_H264_ConstrainedBaseline_AutoLevel
    API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// H.264 Main profile, level 3.0.
VT_EXPORT const CFStringRef kVTProfileLevel_H264_Main_3_0
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// H.264 Main profile, level 3.1.
VT_EXPORT const CFStringRef kVTProfileLevel_H264_Main_3_1
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// H.264 Main profile, level 3.2.
VT_EXPORT const CFStringRef kVTProfileLevel_H264_Main_3_2
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// H.264 Main profile, level 4.0.
VT_EXPORT const CFStringRef kVTProfileLevel_H264_Main_4_0
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// H.264 Main profile, level 4.1.
VT_EXPORT const CFStringRef kVTProfileLevel_H264_Main_4_1
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// H.264 Main profile, level 4.2.
VT_EXPORT const CFStringRef kVTProfileLevel_H264_Main_4_2
    API_AVAILABLE(macos(10.9), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// H.264 Main profile, level 5.0.
VT_EXPORT const CFStringRef kVTProfileLevel_H264_Main_5_0
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// H.264 Main profile, level 5.1.
VT_EXPORT const CFStringRef kVTProfileLevel_H264_Main_5_1
    API_AVAILABLE(macos(10.9), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// H.264 Main profile, level 5.2.
VT_EXPORT const CFStringRef kVTProfileLevel_H264_Main_5_2
    API_AVAILABLE(macos(10.9), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// H.264 Main profile, at a level the encoder chooses.
VT_EXPORT const CFStringRef kVTProfileLevel_H264_Main_AutoLevel
    API_AVAILABLE(macos(10.9), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// H.264 Extended profile, level 5.0.
VT_EXPORT const CFStringRef kVTProfileLevel_H264_Extended_5_0
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// H.264 Extended profile, at a level the encoder chooses.
VT_EXPORT const CFStringRef kVTProfileLevel_H264_Extended_AutoLevel
    API_AVAILABLE(macos(10.9), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// H.264 High profile, level 3.0.
VT_EXPORT const CFStringRef kVTProfileLevel_H264_High_3_0
    API_AVAILABLE(macos(10.9), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// H.264 High profile, level 3.1.
VT_EXPORT const CFStringRef kVTProfileLevel_H264_High_3_1
    API_AVAILABLE(macos(10.9), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// H.264 High profile, level 3.2.
VT_EXPORT const CFStringRef kVTProfileLevel_H264_High_3_2
    API_AVAILABLE(macos(10.9), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// H.264 High profile, level 4.0.
VT_EXPORT const CFStringRef kVTProfileLevel_H264_High_4_0
    API_AVAILABLE(macos(10.9), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// H.264 High profile, level 4.1.
VT_EXPORT const CFStringRef kVTProfileLevel_H264_High_4_1
    API_AVAILABLE(macos(10.9), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// H.264 High profile, level 4.2.
VT_EXPORT const CFStringRef kVTProfileLevel_H264_High_4_2
    API_AVAILABLE(macos(10.9), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// H.264 High profile, level 5.0.
VT_EXPORT const CFStringRef kVTProfileLevel_H264_High_5_0
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// H.264 High profile, level 5.1.
VT_EXPORT const CFStringRef kVTProfileLevel_H264_High_5_1
    API_AVAILABLE(macos(10.9), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// H.264 High profile, level 5.2.
VT_EXPORT const CFStringRef kVTProfileLevel_H264_High_5_2
    API_AVAILABLE(macos(10.9), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// H.264 High profile, at a level the encoder chooses.
VT_EXPORT const CFStringRef kVTProfileLevel_H264_High_AutoLevel
    API_AVAILABLE(macos(10.9), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// H.264 Constrained High profile, at a level the encoder chooses.
VT_EXPORT const CFStringRef kVTProfileLevel_H264_ConstrainedHigh_AutoLevel
    API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// MPEG-4 Part 2 Simple profile, level 0.
VT_EXPORT const CFStringRef kVTProfileLevel_MP4V_Simple_L0
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// MPEG-4 Part 2 Simple profile, level 1.
VT_EXPORT const CFStringRef kVTProfileLevel_MP4V_Simple_L1
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// MPEG-4 Part 2 Simple profile, level 2.
VT_EXPORT const CFStringRef kVTProfileLevel_MP4V_Simple_L2
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// MPEG-4 Part 2 Simple profile, level 3.
VT_EXPORT const CFStringRef kVTProfileLevel_MP4V_Simple_L3
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// MPEG-4 Part 2 Main profile, level 2.
VT_EXPORT const CFStringRef kVTProfileLevel_MP4V_Main_L2
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// MPEG-4 Part 2 Main profile, level 3.
VT_EXPORT const CFStringRef kVTProfileLevel_MP4V_Main_L3
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// MPEG-4 Part 2 Main profile, level 4.
VT_EXPORT const CFStringRef kVTProfileLevel_MP4V_Main_L4
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// MPEG-4 Part 2 Advanced Simple profile, level 0.
VT_EXPORT const CFStringRef kVTProfileLevel_MP4V_AdvancedSimple_L0
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// MPEG-4 Part 2 Advanced Simple profile, level 1.
VT_EXPORT const CFStringRef kVTProfileLevel_MP4V_AdvancedSimple_L1
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// MPEG-4 Part 2 Advanced Simple profile, level 2.
VT_EXPORT const CFStringRef kVTProfileLevel_MP4V_AdvancedSimple_L2
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// MPEG-4 Part 2 Advanced Simple profile, level 3.
VT_EXPORT const CFStringRef kVTProfileLevel_MP4V_AdvancedSimple_L3
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// MPEG-4 Part 2 Advanced Simple profile, level 4.
VT_EXPORT const CFStringRef kVTProfileLevel_MP4V_AdvancedSimple_L4
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// H.263 profile 0, level 10.
VT_EXPORT const CFStringRef kVTProfileLevel_H263_Profile0_Level10
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// H.263 profile 0, level 45.
VT_EXPORT const CFStringRef kVTProfileLevel_H263_Profile0_Level45
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// H.263 profile 3, level 45.
VT_EXPORT const CFStringRef kVTProfileLevel_H263_Profile3_Level45
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Number: the bits for each component of the encoded video.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_OutputBitDepth
    API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4), visionos(1.0)) API_UNAVAILABLE(watchos);
/// String: whether HDR metadata goes into the stream, one of the `kVTHDRMetadataInsertionMode` values.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_HDRMetadataInsertionMode
    API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Put no HDR metadata in the stream.
VT_EXPORT const CFStringRef kVTHDRMetadataInsertionMode_None
    API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Let the encoder decide from the video's colors.
VT_EXPORT const CFStringRef kVTHDRMetadataInsertionMode_Auto
    API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Ask for metadata that preserves the standard dynamic range.
VT_EXPORT const CFStringRef kVTHDRMetadataInsertionMode_RequestSDRRangePreservation
    API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
/// String: how H.264 codes its symbols, one of the `kVTH264EntropyMode` values.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_H264EntropyMode
    API_AVAILABLE(macos(10.9), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Variable-length codes: simpler to decode.
VT_EXPORT const CFStringRef kVTH264EntropyMode_CAVLC
    API_AVAILABLE(macos(10.9), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Arithmetic coding: smaller, and more work to decode.
VT_EXPORT const CFStringRef kVTH264EntropyMode_CABAC
    API_AVAILABLE(macos(10.9), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Number: the pixel depth of the encoded video, as in a format description.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_Depth
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Boolean: whether to keep the pictures' alpha, where the codec can.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_PreserveAlphaChannel
    API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Number: the most frames the encoder may hold before it must output one.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_MaxFrameDelayCount
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);

/// A value for the `MaxFrameDelayCount` property.
enum {
    /// The encoder may hold any number of frames.
    kVTUnlimitedFrameDelayCount = -1,
};
/// Number: the largest size of an H.264 slice, in bytes.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_MaxH264SliceBytes
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Boolean: whether encoding should keep up with capture. A hint.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_RealTime
    API_AVAILABLE(macos(10.9), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Boolean: whether to favor low power use over speed. A hint.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_MaximizePowerEfficiency
    API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Number of frames that will be submitted, if known. 0 if not. A hint.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_SourceFrameCount
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Number of frames expected per second. A hint, which doesn't change the video's timing.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_ExpectedFrameRate
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Number: the most frames per second that will be submitted in real time, so the encoder can prepare for them.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_MaximumRealTimeFrameRate
    API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
/// Number: the share of the frames that go in the base temporal layer.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_BaseLayerFrameRateFraction
    API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Number: the share of the bit rate that goes to the base temporal layer.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_BaseLayerBitRateFraction
    API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Number: how long the whole video is expected to be, in seconds. A hint.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_ExpectedDuration
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Number: the frames per second of the base temporal layer.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_BaseLayerFrameRate
    API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Number of reference frames the encoder keeps.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_ReferenceBufferCount
    API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Boolean: whether to measure how far encoded frames are from their pictures, and attach the result.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_CalculateMeanSquaredError
    API_AVAILABLE(macos(14.4), ios(17.4), tvos(17.4), visionos(1.1)) API_UNAVAILABLE(watchos);
/// Attachment of an encoded sample, a dictionary: how far it is from its picture.
VT_EXPORT const CFStringRef kVTSampleAttachmentKey_QualityMetrics
    API_AVAILABLE(macos(14.4), ios(17.4), tvos(17.4), visionos(1.1)) API_UNAVAILABLE(watchos);
/// Number: the mean squared error of luma.
VT_EXPORT const CFStringRef kVTSampleAttachmentQualityMetricsKey_LumaMeanSquaredError
    API_AVAILABLE(macos(14.4), ios(17.4), tvos(17.4), visionos(1.1)) API_UNAVAILABLE(watchos);
/// Number: the mean squared error of blue-difference chroma.
VT_EXPORT const CFStringRef kVTSampleAttachmentQualityMetricsKey_ChromaBlueMeanSquaredError
    API_AVAILABLE(macos(14.4), ios(17.4), tvos(17.4), visionos(1.1)) API_UNAVAILABLE(watchos);
/// Number: the mean squared error of red-difference chroma.
VT_EXPORT const CFStringRef kVTSampleAttachmentQualityMetricsKey_ChromaRedMeanSquaredError
    API_AVAILABLE(macos(14.4), ios(17.4), tvos(17.4), visionos(1.1)) API_UNAVAILABLE(watchos);
/// Encoder specification key, boolean: whether a hardware encoder may be chosen, with software as the fallback.
VT_EXPORT const CFStringRef kVTVideoEncoderSpecification_EnableHardwareAcceleratedVideoEncoder
    API_AVAILABLE(macos(10.9), ios(17.4), tvos(17.4), visionos(1.1)) API_UNAVAILABLE(watchos);
/// Encoder specification key, boolean: whether to fail rather than encode in software.
VT_EXPORT const CFStringRef kVTVideoEncoderSpecification_RequireHardwareAcceleratedVideoEncoder
    API_AVAILABLE(macos(10.9), ios(17.4), tvos(17.4), visionos(1.1)) API_UNAVAILABLE(watchos);
/// Boolean: whether the session encodes in hardware. Read-only.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_UsingHardwareAcceleratedVideoEncoder
    API_AVAILABLE(macos(10.9), ios(17.4), tvos(17.4), visionos(1.1)) API_UNAVAILABLE(watchos);
/// Encoder specification key, number: the registry ID of the only GPU to encode on.
VT_EXPORT const CFStringRef kVTVideoEncoderSpecification_RequiredEncoderGPURegistryID
    API_AVAILABLE(macos(10.14), ios(13.0), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Encoder specification key, number: the registry ID of the GPU to try first.
VT_EXPORT const CFStringRef kVTVideoEncoderSpecification_PreferredEncoderGPURegistryID
    API_AVAILABLE(macos(10.14), ios(13.0), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Number: the registry ID of the GPU in use, or none when no GPU encodes. Read-only.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_UsingGPURegistryID
    API_AVAILABLE(macos(10.14), ios(13.0), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Boolean: whether a quantizer can be given for each frame. Read-only.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_SupportsBaseFrameQP
    API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Frame option, boolean: whether the picture must become a keyframe.
VT_EXPORT const CFStringRef kVTEncodeFrameOptionKey_ForceKeyFrame
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Frame option, number: the base quantizer for the frame.
VT_EXPORT const CFStringRef kVTEncodeFrameOptionKey_BaseFrameQP
    API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Dictionary: the part of the picture meant to be shown, with Core Video's keys.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_CleanAperture
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Dictionary: the shape of a pixel, with Core Video's keys.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_PixelAspectRatio
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Number of fields in a frame: 1 for progressive video, 2 for interlaced.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_FieldCount
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// String: how a frame's two fields are ordered and stored.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_FieldDetail
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Boolean: whether DV video is wide, 16 by 9, rather than 4 by 3.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_AspectRatio16x9
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Boolean: whether DV video is progressive rather than interlaced.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_ProgressiveScan
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// String: the video's color primaries, one of Core Media's values.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_ColorPrimaries
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// String: the video's transfer function, one of Core Media's values.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_TransferFunction
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// String: the matrix between RGB and the video's luma and chroma, one of Core Media's values.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_YCbCrMatrix
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// String: the log curve the video was recorded with. Pictures with any other curve fail to encode.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_LogTransferFunction
    API_AVAILABLE(macos(27), ios(27), tvos(27), visionos(27)) API_UNAVAILABLE(watchos);
/// Data: an ICC profile that describes the video's colors.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_ICCProfile
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Data, 24 bytes: the colors and brightness of the display the video was mastered on, laid out as in HEVC.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_MasteringDisplayColorVolume
    API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Data, 4 bytes: the brightest pixel and brightest frame average of the video, laid out as in HEVC.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_ContentLightLevelInfo
    API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Number: the gamma of the video, where its transfer function is a plain power.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_GammaLevel
    API_AVAILABLE(macos(10.9), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// String: how color relates to alpha, one of the `kVTAlphaChannelMode` values.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_AlphaChannelMode
    API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Color is stored as it is, apart from alpha.
VT_EXPORT const CFStringRef kVTAlphaChannelMode_StraightAlpha
    API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Color is already multiplied by alpha.
VT_EXPORT const CFStringRef kVTAlphaChannelMode_PremultipliedAlpha
    API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Dictionary of pixel transfer properties for converting pictures to the encoder's format.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_PixelTransferProperties
    API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The multi-pass storage to encode with, which allows several passes.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_MultiPassStorage
    API_AVAILABLE(macos(10.10), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// String: the identifier of the encoder in use. Read-only.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_EncoderID
    API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Number: how many parts of a video to encode at once at most. Read-only.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_RecommendedParallelizationLimit
    API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// Number: the fewest frames worth encoding as a separate part. Read-only.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_RecommendedParallelizedSubdivisionMinimumFrameCount
    API_AVAILABLE(macos(14.0), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
/// The shortest time worth encoding as a separate part, as a time dictionary. Read-only.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_RecommendedParallelizedSubdivisionMinimumDuration
    API_AVAILABLE(macos(14.0), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
/// Boolean: whether HDR metadata that varies by frame is kept in the output.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_PreserveDynamicHDRMetadata
    API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Encoder specification key, boolean: whether to control the bit rate for low delay, as calls need.
VT_EXPORT const CFStringRef kVTVideoEncoderSpecification_EnableLowLatencyRateControl
    API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Number: the greatest quantizer a frame may have, which bounds how poor it can get.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_MaxAllowedFrameQP
    API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Number: the least quantizer a frame may have, which bounds how many bits it can take.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_MinAllowedFrameQP
    API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Boolean: whether to keep long-term reference frames, to recover from lost ones.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_EnableLTR
    API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Frame option, array of numbers: the tokens of long-term references the receiver has confirmed.
VT_EXPORT const CFStringRef kVTEncodeFrameOptionKey_AcknowledgedLTRTokens
    API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Frame option, boolean: whether to predict the frame from a confirmed long-term reference only.
VT_EXPORT const CFStringRef kVTEncodeFrameOptionKey_ForceLTRRefresh
    API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Attachment of an encoded sample, number: the token to give back once the receiver has the frame.
VT_EXPORT const CFStringRef kVTSampleAttachmentKey_RequireLTRAcknowledgementToken
    API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Array of numbers: the layer of each view in an MV-HEVC stream.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_MVHEVCVideoLayerIDs
    API_AVAILABLE(macos(14.0), ios(17.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
/// Array of numbers: the view in each layer of an MV-HEVC stream.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_MVHEVCViewIDs
    API_AVAILABLE(macos(14.0), ios(17.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
/// Array of two numbers: the views for the left and right eyes.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_MVHEVCLeftAndRightViewIDs
    API_AVAILABLE(macos(14.0), ios(17.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
/// String: the eye whose view is the main one, one of the `kVTHeroEye` values.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_HeroEye
    API_AVAILABLE(macos(14.0), ios(17.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
/// The left eye's view.
VT_EXPORT const CFStringRef kVTHeroEye_Left
    API_AVAILABLE(macos(26.0), ios(26.0), visionos(26.0)) API_UNAVAILABLE(tvos, watchos);
/// The right eye's view.
VT_EXPORT const CFStringRef kVTHeroEye_Right
    API_AVAILABLE(macos(26.0), ios(26.0), visionos(26.0)) API_UNAVAILABLE(tvos, watchos);
/// Number: the distance between the centers of the two lenses, in micrometers.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_StereoCameraBaseline
    API_AVAILABLE(macos(14.0), ios(17.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
/// Number: how far to shift the two eyes' views apart, in ten-thousandths of the picture's width.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_HorizontalDisparityAdjustment
    API_AVAILABLE(macos(14.0), ios(17.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
/// Boolean: whether the video has a view for the left eye.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_HasLeftStereoEyeView
    API_AVAILABLE(macos(14.0), ios(17.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
/// Boolean: whether the video has a view for the right eye.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_HasRightStereoEyeView
    API_AVAILABLE(macos(14.0), ios(17.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
/// Number: how wide an angle the picture covers, in thousandths of a degree.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_HorizontalFieldOfView
    API_AVAILABLE(macos(14.4), ios(17.4), visionos(1.1)) API_UNAVAILABLE(tvos, watchos);
/// String: how the scene is projected on the picture, one of the `kVTProjectionKind` values.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_ProjectionKind
    API_AVAILABLE(macos(15.0), ios(18.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos);
/// An ordinary flat picture.
VT_EXPORT const CFStringRef kVTProjectionKind_Rectilinear
    API_AVAILABLE(macos(26.0), ios(26.0), visionos(26.0)) API_UNAVAILABLE(tvos, watchos);
/// A full sphere, with longitude and latitude as the axes.
VT_EXPORT const CFStringRef kVTProjectionKind_Equirectangular
    API_AVAILABLE(macos(26.0), ios(26.0), visionos(26.0)) API_UNAVAILABLE(tvos, watchos);
/// Half a sphere, with longitude and latitude as the axes.
VT_EXPORT const CFStringRef kVTProjectionKind_HalfEquirectangular
    API_AVAILABLE(macos(26.0), ios(26.0), visionos(26.0)) API_UNAVAILABLE(tvos, watchos);
/// A wide-angle picture described by its lens calibration.
VT_EXPORT const CFStringRef kVTProjectionKind_ParametricImmersive
    API_AVAILABLE(macos(26.0), ios(26.0), visionos(26.0)) API_UNAVAILABLE(tvos, watchos);
/// The projection of Apple Immersive Video.
VT_EXPORT const CFStringRef kVTProjectionKind_AppleImmersiveVideo
    API_AVAILABLE(macos(27.0), ios(27.0), visionos(27.0)) API_UNAVAILABLE(tvos, watchos);
/// String: how two views share a frame, one of the `kVTViewPackingKind` values.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_ViewPackingKind
    API_AVAILABLE(macos(15.0), ios(18.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos);
/// One view beside the other.
VT_EXPORT const CFStringRef kVTViewPackingKind_SideBySide
    API_AVAILABLE(macos(26.0), ios(26.0), visionos(26.0)) API_UNAVAILABLE(tvos, watchos);
/// One view above the other.
VT_EXPORT const CFStringRef kVTViewPackingKind_OverUnder
    API_AVAILABLE(macos(26.0), ios(26.0), visionos(26.0)) API_UNAVAILABLE(tvos, watchos);
/// Array of dictionaries: the calibration of each lens of the camera.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_CameraCalibrationDataLensCollection
    API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// String: the model that describes the lens.
VT_EXPORT const CFStringRef kVTCompressionPropertyCameraCalibrationKey_LensAlgorithmKind
    API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// A lens described by parameters for its distortion.
VT_EXPORT const CFStringRef kVTCameraCalibrationLensAlgorithmKind_ParametricLens
    API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// String: the kind of picture the lens takes.
VT_EXPORT const CFStringRef kVTCompressionPropertyCameraCalibrationKey_LensDomain
    API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Color pictures.
VT_EXPORT const CFStringRef kVTCameraCalibrationLensDomain_Color
    API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Number: what tells this lens from the camera's others.
VT_EXPORT const CFStringRef kVTCompressionPropertyCameraCalibrationKey_LensIdentifier
    API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// String: which view the lens provides, one of the `LensRole` values.
VT_EXPORT const CFStringRef kVTCompressionPropertyCameraCalibrationKey_LensRole
    API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The only view.
VT_EXPORT const CFStringRef kVTCameraCalibrationLensRole_Mono
    API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The left eye's view.
VT_EXPORT const CFStringRef kVTCameraCalibrationLensRole_Left
    API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The right eye's view.
VT_EXPORT const CFStringRef kVTCameraCalibrationLensRole_Right
    API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Array of numbers: the coefficients of the lens's distortion.
VT_EXPORT const CFStringRef kVTCompressionPropertyCameraCalibrationKey_LensDistortions
    API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Array of numbers: the polynomial that adjusts horizontal positions in the frame.
VT_EXPORT const CFStringRef kVTCompressionPropertyCameraCalibrationKey_LensFrameAdjustmentsPolynomialX
    API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Array of numbers: the polynomial that adjusts vertical positions in the frame.
VT_EXPORT const CFStringRef kVTCompressionPropertyCameraCalibrationKey_LensFrameAdjustmentsPolynomialY
    API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Number: how far from the lens's axis the calibration holds, as an angle.
VT_EXPORT const CFStringRef kVTCompressionPropertyCameraCalibrationKey_RadialAngleLimit
    API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Data: the 3 by 3 matrix of the lens's focal length and optical center.
VT_EXPORT const CFStringRef kVTCompressionPropertyCameraCalibrationKey_IntrinsicMatrix
    API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Number: an offset that goes with the intrinsic matrix when projecting.
VT_EXPORT const CFStringRef kVTCompressionPropertyCameraCalibrationKey_IntrinsicMatrixProjectionOffset
    API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Dictionary: the picture size the intrinsic matrix is for.
VT_EXPORT const CFStringRef kVTCompressionPropertyCameraCalibrationKey_IntrinsicMatrixReferenceDimensions
    API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// String: the point the lens's position is measured from.
VT_EXPORT const CFStringRef kVTCompressionPropertyCameraCalibrationKey_ExtrinsicOriginSource
    API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The origin is on the baseline of the stereo camera system.
VT_EXPORT const CFStringRef kVTCameraCalibrationExtrinsicOriginSource_StereoCameraSystemBaseline
    API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Array of numbers: the lens's orientation, as a quaternion.
VT_EXPORT const CFStringRef kVTCompressionPropertyCameraCalibrationKey_ExtrinsicOrientationQuaternion
    API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Number of coming frames the encoder should examine before it encodes one. A hint.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_SuggestedLookAheadFrameCount
    API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// Number: how much the quantizer may vary within a frame, one of the `kVTQPModulationLevel` values.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_SpatialAdaptiveQPLevel
    API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);

/// Values for the `SpatialAdaptiveQPLevel` property.
enum {
    /// The encoder chooses.
    kVTQPModulationLevel_Default = -1,
    /// The quantizer doesn't vary within a frame for this reason.
    kVTQPModulationLevel_Disable = 0,
};
/// Number from 0 to 1: an even visual quality to hold, where 1 is the best and the bit rate may vary.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_ConstantQualityFactor
    API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0));
/// Dictionary: for each preset the encoder has, the property values it stands for. Read-only.
VT_EXPORT const CFStringRef kVTCompressionPropertyKey_SupportedPresetDictionaries
    API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Favors quality over speed.
VT_EXPORT const CFStringRef kVTCompressionPreset_HighQuality
    API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Weighs quality and speed evenly.
VT_EXPORT const CFStringRef kVTCompressionPreset_Balanced
    API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Favors speed over quality.
VT_EXPORT const CFStringRef kVTCompressionPreset_HighSpeed
    API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Suits calls, where delay must be low.
VT_EXPORT const CFStringRef kVTCompressionPreset_VideoConferencing
    API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Keeps the quality even through the video.
VT_EXPORT const CFStringRef kVTCompressionPreset_ConsistentQuality
    API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0));
CM_ASSUME_NONNULL_END
#pragma pack(pop)
CF_EXTERN_C_END

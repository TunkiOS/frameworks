#pragma once

#include <CoreMedia/CMBase.h>
#include <VideoToolbox/VTFrameProcessorConfiguration.h>
#include <VideoToolbox/VTFrameProcessorParameters.h>
#include <VideoToolbox/VTFrameProcessorFrame.h>

#if !TARGET_OS_SIMULATOR
#ifdef __OBJC__

/// Whether to favor speed or quality.
API_AVAILABLE(macos(15.4), ios(26.0)) API_UNAVAILABLE(tvos, visionos, watchos)
typedef NS_ENUM(NSInteger, VTOpticalFlowConfigurationQualityPrioritization) {
    /// The usual balance of speed and quality.
    VTOpticalFlowConfigurationQualityPrioritizationNormal = 1,
    /// Favor quality.
    VTOpticalFlowConfigurationQualityPrioritizationQuality = 2,
} NS_SWIFT_NAME(VTOpticalFlowConfiguration.QualityPrioritization);

/// Versions of the algorithm.
API_AVAILABLE(macos(15.4), ios(26.0)) API_UNAVAILABLE(tvos, visionos, watchos)
typedef NS_ENUM(NSInteger, VTOpticalFlowConfigurationRevision) {
    /// The first version.
    VTOpticalFlowConfigurationRevision1 = 1,
} NS_SWIFT_NAME(VTOpticalFlowConfiguration.Revision);

/// How a submission relates to the one before.
API_AVAILABLE(macos(15.4), ios(26.0)) API_UNAVAILABLE(tvos, visionos, watchos)
typedef NS_ENUM(NSInteger, VTOpticalFlowParametersSubmissionMode) {
    /// The frames don't follow those submitted before.
    VTOpticalFlowParametersSubmissionModeRandom = 1,
    /// The frames follow directly on those submitted before.
    VTOpticalFlowParametersSubmissionModeSequential = 2,
} NS_SWIFT_NAME(VTOpticalFlowParameters.SubmissionMode);
NS_HEADER_AUDIT_BEGIN(nullability, sendability)

/// Sets up optical flow, which finds how content moves between frames.
API_AVAILABLE(macos(15.4), ios(26.0)) API_UNAVAILABLE(tvos, visionos, watchos)
NS_SWIFT_SENDABLE
@interface VTOpticalFlowConfiguration : NSObject <VTFrameProcessorConfiguration>

/// Describes a flow computation, or gives nil for a size or revision the processor cannot take.
- (nullable instancetype)initWithFrameWidth:(NSInteger)frameWidth frameHeight:(NSInteger)frameHeight qualityPrioritization:(VTOpticalFlowConfigurationQualityPrioritization)qualityPrioritization revision:(VTOpticalFlowConfigurationRevision)revision;
/// Not available; use the designated initializer.
- (instancetype)init NS_UNAVAILABLE;
/// Not available; use the designated initializer.
+ (instancetype)new NS_UNAVAILABLE;
/// The width of source frames, in pixels.
@property (nonatomic, readonly) NSInteger frameWidth;
/// The height of source frames, in pixels.
@property (nonatomic, readonly) NSInteger frameHeight;
/// Whether to favor speed or quality.
@property (nonatomic, readonly) VTOpticalFlowConfigurationQualityPrioritization qualityPrioritization;
/// The version of the algorithm.
@property (nonatomic, readonly) VTOpticalFlowConfigurationRevision revision;
/// The versions of the algorithm this machine can run.
@property (class, nonatomic, readonly) NSIndexSet *supportedRevisions;
/// The version to use unless there is a reason not to.
@property (class, nonatomic, readonly) VTOpticalFlowConfigurationRevision defaultRevision;
/// The pixel formats the processor takes.
@property (nonatomic, readonly) NSArray<NSNumber *> *frameSupportedPixelFormats NS_REFINED_FOR_SWIFT;
/// Attributes for buffers that can hold source frames.
@property (nonatomic, readonly) NSDictionary<NSString *, id> *NS_SWIFT_SENDABLE sourcePixelBufferAttributes;
/// Attributes for buffers that can hold destination frames.
@property (nonatomic, readonly) NSDictionary<NSString *, id> *NS_SWIFT_SENDABLE destinationPixelBufferAttributes;
/// Whether this machine can run the processor.
@property (class, nonatomic, readonly, getter=isSupported) BOOL supported;
/// Former name of `supported`.
@property (class, nonatomic, readonly) Boolean processorSupported API_DEPRECATED_WITH_REPLACEMENT("isSupported", macos(15.4, 26.0)) API_UNAVAILABLE(ios) API_UNAVAILABLE(tvos, watchos, visionos);
@end

/// One pair of frames to find the movement between.
API_AVAILABLE(macos(15.4), ios(26.0)) API_UNAVAILABLE(tvos, visionos, watchos)
@interface VTOpticalFlowParameters : NSObject <VTFrameProcessorParameters>

/// Describes one pair of frames, or gives nil if their pixel formats differ.
- (nullable instancetype)initWithSourceFrame:(VTFrameProcessorFrame *)sourceFrame nextFrame:(VTFrameProcessorFrame *)nextFrame submissionMode:(VTOpticalFlowParametersSubmissionMode)submissionMode destinationOpticalFlow:(VTFrameProcessorOpticalFlow *)destinationOpticalFlow;
/// Not available; use the designated initializer.
- (instancetype)init NS_UNAVAILABLE;
/// Not available; use the designated initializer.
+ (instancetype)new NS_UNAVAILABLE;
/// The frame to process.
@property (nonatomic, readonly) VTFrameProcessorFrame *sourceFrame;
/// The frame after the source.
@property (nonatomic, readonly) VTFrameProcessorFrame *nextFrame;
/// Whether the frames follow those submitted before.
@property (nonatomic, readonly) VTOpticalFlowParametersSubmissionMode submissionMode;
/// The buffers that receive the movement between the frames.
@property (nonatomic, readonly) VTFrameProcessorOpticalFlow *destinationOpticalFlow;
@end
NS_HEADER_AUDIT_END(nullability, sendability)
#endif
#endif

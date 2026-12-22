#pragma once

#include <CoreMedia/CMBase.h>
#include <VideoToolbox/VTFrameProcessorConfiguration.h>
#include <VideoToolbox/VTFrameProcessorParameters.h>
#include <VideoToolbox/VTFrameProcessorFrame.h>

#if !TARGET_OS_SIMULATOR
#ifdef __OBJC__

/// Whether to favor speed or quality.
API_AVAILABLE(macos(15.4), ios(26.0)) API_UNAVAILABLE(tvos, visionos, watchos)
typedef NS_ENUM(NSInteger, VTMotionBlurConfigurationQualityPrioritization) {
    /// The usual balance of speed and quality.
    VTMotionBlurConfigurationQualityPrioritizationNormal = 1,
    /// Favor quality.
    VTMotionBlurConfigurationQualityPrioritizationQuality = 2,
} NS_SWIFT_NAME(VTMotionBlurConfiguration.QualityPrioritization);

/// Versions of the algorithm.
API_AVAILABLE(macos(15.4), ios(26.0)) API_UNAVAILABLE(tvos, visionos, watchos)
typedef NS_ENUM(NSInteger, VTMotionBlurConfigurationRevision) {
    /// The first version.
    VTMotionBlurConfigurationRevision1 = 1,
} NS_SWIFT_NAME(VTMotionBlurConfiguration.Revision);

/// How a submission relates to the one before.
API_AVAILABLE(macos(15.4), ios(26.0)) API_UNAVAILABLE(tvos, visionos, watchos)
typedef NS_ENUM(NSInteger, VTMotionBlurParametersSubmissionMode) {
    /// The frames don't follow those submitted before.
    VTMotionBlurParametersSubmissionModeRandom = 1,
    /// The frames follow directly on those submitted before.
    VTMotionBlurParametersSubmissionModeSequential = 2,
} NS_SWIFT_NAME(VTMotionBlurParameters.SubmissionMode);
NS_HEADER_AUDIT_BEGIN(nullability, sendability)

/// Sets up motion blur, which smears what moves as a slow shutter would.
API_AVAILABLE(macos(15.4), ios(26.0)) API_UNAVAILABLE(tvos, visionos, watchos)
NS_SWIFT_SENDABLE
@interface VTMotionBlurConfiguration : NSObject <VTFrameProcessorConfiguration>

/// Describes a blur, or gives nil for a size or revision the processor cannot take.
- (nullable instancetype)initWithFrameWidth:(NSInteger)frameWidth frameHeight:(NSInteger)frameHeight usePrecomputedFlow:(BOOL)usePrecomputedFlow qualityPrioritization:(VTMotionBlurConfigurationQualityPrioritization)qualityPrioritization revision:(VTMotionBlurConfigurationRevision)revision;
/// Not available; use the designated initializer.
- (instancetype)init NS_UNAVAILABLE;
/// Not available; use the designated initializer.
+ (instancetype)new NS_UNAVAILABLE;
/// The width of source frames, in pixels.
@property (nonatomic, readonly) NSInteger frameWidth;
/// The height of source frames, in pixels.
@property (nonatomic, readonly) NSInteger frameHeight;
/// Whether the caller supplies the optical flow.
@property (nonatomic, readonly) BOOL usePrecomputedFlow;
/// Whether to favor speed or quality.
@property (nonatomic, readonly) VTMotionBlurConfigurationQualityPrioritization qualityPrioritization;
/// The version of the algorithm.
@property (nonatomic, readonly) VTMotionBlurConfigurationRevision revision;
/// The versions of the algorithm this machine can run.
@property (class, nonatomic, readonly) NSIndexSet *supportedRevisions;
/// The version to use unless there is a reason not to.
@property (class, nonatomic, readonly) VTMotionBlurConfigurationRevision defaultRevision;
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

/// One frame to blur, with its neighbors.
API_AVAILABLE(macos(15.4), ios(26.0)) API_UNAVAILABLE(tvos, visionos, watchos)
@interface VTMotionBlurParameters : NSObject <VTFrameProcessorParameters>

/// Describes one frame's blur, or gives nil for a strength outside 1 to 100 or neighbors in another pixel format.
- (nullable instancetype)initWithSourceFrame:(VTFrameProcessorFrame *)sourceFrame nextFrame:(VTFrameProcessorFrame *_Nullable)nextFrame previousFrame:(VTFrameProcessorFrame *_Nullable)previousFrame nextOpticalFlow:(VTFrameProcessorOpticalFlow *_Nullable)nextOpticalFlow previousOpticalFlow:(VTFrameProcessorOpticalFlow *_Nullable)previousOpticalFlow motionBlurStrength:(NSInteger)motionBlurStrength submissionMode:(VTMotionBlurParametersSubmissionMode)submissionMode destinationFrame:(VTFrameProcessorFrame *)destinationFrame;
/// Not available; use the designated initializer.
- (instancetype)init NS_UNAVAILABLE;
/// Not available; use the designated initializer.
+ (instancetype)new NS_UNAVAILABLE;
/// The frame to process.
@property (nonatomic, readonly) VTFrameProcessorFrame *sourceFrame;
/// The frame after the source, if there is one.
@property (nonatomic, readonly, nullable) VTFrameProcessorFrame *nextFrame;
/// The frame before the source, if there is one.
@property (nonatomic, readonly, nullable) VTFrameProcessorFrame *previousFrame;
/// The movement between the source and the next frame.
@property (nonatomic, readonly, nullable) VTFrameProcessorOpticalFlow *nextOpticalFlow;
/// The movement between the source and the previous frame.
@property (nonatomic, readonly, nullable) VTFrameProcessorOpticalFlow *previousOpticalFlow;
/// How strong the blur is, from 1 to 100.
@property (nonatomic, readonly) NSInteger motionBlurStrength;
/// Whether the frames follow those submitted before.
@property (nonatomic, readonly) VTMotionBlurParametersSubmissionMode submissionMode;
/// The frame that receives the result.
@property (nonatomic, readonly) VTFrameProcessorFrame *destinationFrame;
@end
NS_HEADER_AUDIT_END(nullability, sendability)
#endif
#endif

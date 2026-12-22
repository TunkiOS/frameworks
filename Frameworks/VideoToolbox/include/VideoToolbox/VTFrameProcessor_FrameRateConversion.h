#pragma once

#include <CoreMedia/CMBase.h>
#include <VideoToolbox/VTFrameProcessorConfiguration.h>
#include <VideoToolbox/VTFrameProcessorParameters.h>
#include <VideoToolbox/VTFrameProcessorFrame.h>

#if !TARGET_OS_SIMULATOR
#ifdef __OBJC__

/// Whether to favor speed or quality.
API_AVAILABLE(macos(15.4), ios(26.0)) API_UNAVAILABLE(tvos, visionos, watchos)
typedef NS_ENUM(NSInteger, VTFrameRateConversionConfigurationQualityPrioritization) {
    /// The usual balance of speed and quality.
    VTFrameRateConversionConfigurationQualityPrioritizationNormal = 1,
    /// Favor quality.
    VTFrameRateConversionConfigurationQualityPrioritizationQuality = 2,
} NS_SWIFT_NAME(VTFrameRateConversionConfiguration.QualityPrioritization);

/// Versions of the algorithm.
API_AVAILABLE(macos(15.4), ios(26.0)) API_UNAVAILABLE(tvos, visionos, watchos)
typedef NS_ENUM(NSInteger, VTFrameRateConversionConfigurationRevision) {
    /// The first version.
    VTFrameRateConversionConfigurationRevision1 = 1,
} NS_SWIFT_NAME(VTFrameRateConversionConfiguration.Revision);

/// How a submission relates to the one before.
API_AVAILABLE(macos(15.4), ios(26.0)) API_UNAVAILABLE(tvos, visionos, watchos)
typedef NS_ENUM(NSInteger, VTFrameRateConversionParametersSubmissionMode) {
    /// The frames don't follow those submitted before.
    VTFrameRateConversionParametersSubmissionModeRandom = 1,
    /// The frames follow directly on those submitted before.
    VTFrameRateConversionParametersSubmissionModeSequential = 2,
    /// The same two frames as the submission before, with other phases.
    VTFrameRateConversionParametersSubmissionModeSequentialReferencesUnchanged = 3,
} NS_SWIFT_NAME(VTFrameRateConversionParameters.SubmissionMode);
NS_HEADER_AUDIT_BEGIN(nullability, sendability)

/// Sets up frame rate conversion, which makes new frames between two.
API_AVAILABLE(macos(15.4), ios(26.0)) API_UNAVAILABLE(tvos, visionos, watchos)
NS_SWIFT_SENDABLE
@interface VTFrameRateConversionConfiguration : NSObject <VTFrameProcessorConfiguration>

/// Describes a conversion, or gives nil for a size or revision the processor cannot take.
- (nullable instancetype)initWithFrameWidth:(NSInteger)frameWidth frameHeight:(NSInteger)frameHeight usePrecomputedFlow:(BOOL)usePrecomputedFlow qualityPrioritization:(VTFrameRateConversionConfigurationQualityPrioritization)qualityPrioritization revision:(VTFrameRateConversionConfigurationRevision)revision;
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
@property (nonatomic, readonly) VTFrameRateConversionConfigurationQualityPrioritization qualityPrioritization;
/// The version of the algorithm.
@property (nonatomic, readonly) VTFrameRateConversionConfigurationRevision revision;
/// The versions of the algorithm this machine can run.
@property (class, nonatomic, readonly) NSIndexSet *supportedRevisions;
/// The version to use unless there is a reason not to.
@property (class, nonatomic, readonly) VTFrameRateConversionConfigurationRevision defaultRevision;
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

/// One pair of frames, and the new frames to make between them.
API_AVAILABLE(macos(15.4), ios(26.0)) API_UNAVAILABLE(tvos, visionos, watchos)
@interface VTFrameRateConversionParameters : NSObject <VTFrameProcessorParameters>

/// Describes the frames to make, or gives nil unless there is a destination for each phase
/// and the frames share a pixel format.
- (nullable instancetype)initWithSourceFrame:(VTFrameProcessorFrame *)sourceFrame nextFrame:(VTFrameProcessorFrame *)nextFrame opticalFlow:(VTFrameProcessorOpticalFlow *_Nullable)opticalFlow interpolationPhase:(NSArray<NSNumber *> *)interpolationPhase submissionMode:(VTFrameRateConversionParametersSubmissionMode)submissionMode destinationFrames:(NSArray<VTFrameProcessorFrame *> *)destinationFrame NS_REFINED_FOR_SWIFT;
/// Not available; use the designated initializer.
- (instancetype)init NS_UNAVAILABLE;
/// Not available; use the designated initializer.
+ (instancetype)new NS_UNAVAILABLE;
/// The frame to process.
@property (nonatomic, readonly) VTFrameProcessorFrame *sourceFrame;
/// The frame after the source.
@property (nonatomic, readonly, nullable) VTFrameProcessorFrame *nextFrame;
/// The movement between the two frames, if the caller has worked it out.
@property (nonatomic, readonly, nullable) VTFrameProcessorOpticalFlow *opticalFlow;
/// How far each new frame is between the two given, from 0 to 1.
@property (nonatomic, readonly) NSArray<NSNumber *> *interpolationPhase NS_REFINED_FOR_SWIFT;
/// Whether the frames follow those submitted before.
@property (nonatomic, readonly) VTFrameRateConversionParametersSubmissionMode submissionMode;
/// The frames that receive the results, one for each phase.
@property (nonatomic, readonly) NSArray<VTFrameProcessorFrame *> *destinationFrames;
@end
NS_HEADER_AUDIT_END(nullability, sendability)
#endif
#endif

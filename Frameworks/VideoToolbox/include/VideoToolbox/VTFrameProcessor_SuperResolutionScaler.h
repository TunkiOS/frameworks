#pragma once

#include <CoreMedia/CMBase.h>
#include <VideoToolbox/VTFrameProcessorConfiguration.h>
#include <VideoToolbox/VTFrameProcessorParameters.h>
#include <VideoToolbox/VTFrameProcessorFrame.h>

#if !TARGET_OS_SIMULATOR
#ifdef __OBJC__

/// Whether to favor speed or quality.
API_AVAILABLE(macos(26.0), ios(26.0)) API_UNAVAILABLE(tvos, visionos, watchos)
typedef NS_ENUM(NSInteger, VTSuperResolutionScalerConfigurationQualityPrioritization) {
    /// The usual balance of speed and quality.
    VTSuperResolutionScalerConfigurationQualityPrioritizationNormal = 1,
} NS_SWIFT_NAME(VTSuperResolutionScalerConfiguration.QualityPrioritization);

/// Versions of the algorithm.
API_AVAILABLE(macos(26.0), ios(26.0)) API_UNAVAILABLE(tvos, visionos, watchos)
typedef NS_ENUM(NSInteger, VTSuperResolutionScalerConfigurationRevision) {
    /// The first version.
    VTSuperResolutionScalerConfigurationRevision1 = 1,
} NS_SWIFT_NAME(VTSuperResolutionScalerConfiguration.Revision);

/// What kind of frames a scaler gets.
API_AVAILABLE(macos(26.0), ios(26.0)) API_UNAVAILABLE(tvos, visionos, watchos)
typedef NS_ENUM(NSInteger, VTSuperResolutionScalerConfigurationInputType) {
    /// Frames of a video, which resemble one another.
    VTSuperResolutionScalerConfigurationInputTypeVideo = 1,
    /// Separate images.
    VTSuperResolutionScalerConfigurationInputTypeImage = 2,
} NS_SWIFT_NAME(VTSuperResolutionScalerConfiguration.InputType);

/// Whether a scaler's model is ready.
API_AVAILABLE(macos(26.0), ios(26.0)) API_UNAVAILABLE(tvos, visionos, watchos)
typedef NS_ENUM(NSInteger, VTSuperResolutionScalerConfigurationModelStatus) {
    /// The model has to be downloaded first.
    VTSuperResolutionScalerConfigurationModelStatusDownloadRequired = 0,
    /// The model is on its way.
    VTSuperResolutionScalerConfigurationModelStatusDownloading = 1,
    /// The model is here to use.
    VTSuperResolutionScalerConfigurationModelStatusReady = 2,
} NS_SWIFT_NAME(VTSuperResolutionScalerConfiguration.ModelStatus);

/// How a submission relates to the one before.
API_AVAILABLE(macos(26.0), ios(26.0)) API_UNAVAILABLE(tvos, visionos, watchos)
typedef NS_ENUM(NSInteger, VTSuperResolutionScalerParametersSubmissionMode) {
    /// The frames don't follow those submitted before.
    VTSuperResolutionScalerParametersSubmissionModeRandom = 1,
    /// The frames follow directly on those submitted before.
    VTSuperResolutionScalerParametersSubmissionModeSequential = 2,
} NS_SWIFT_NAME(VTSuperResolutionScalerParameters.SubmissionMode);
NS_HEADER_AUDIT_BEGIN(nullability, sendability)

/// Sets up a scaler that enlarges frames with a downloadable model.
API_AVAILABLE(macos(26.0), ios(26.0)) API_UNAVAILABLE(tvos, visionos, watchos)
NS_SWIFT_SENDABLE
@interface VTSuperResolutionScalerConfiguration : NSObject <VTFrameProcessorConfiguration>

/// Describes a scaler, or gives nil for a size, scale or revision the processor cannot take.
- (nullable instancetype)initWithFrameWidth:(NSInteger)frameWidth frameHeight:(NSInteger)frameHeight scaleFactor:(NSInteger)scaleFactor inputType:(VTSuperResolutionScalerConfigurationInputType)inputType usePrecomputedFlow:(BOOL)usePrecomputedFlow qualityPrioritization:(VTSuperResolutionScalerConfigurationQualityPrioritization)qualityPrioritization revision:(VTSuperResolutionScalerConfigurationRevision)revision;
/// Not available; use the designated initializer.
- (instancetype)init NS_UNAVAILABLE;
/// Not available; use the designated initializer.
+ (instancetype)new NS_UNAVAILABLE;
/// The width of source frames, in pixels.
@property (nonatomic, readonly) NSInteger frameWidth;
/// The height of source frames, in pixels.
@property (nonatomic, readonly) NSInteger frameHeight;
/// Whether the frames are a video or separate images.
@property (nonatomic, readonly) VTSuperResolutionScalerConfigurationInputType inputType;
/// Whether the caller supplies the optical flow.
@property (nonatomic, readonly, getter=usesPrecomputedFlow) BOOL precomputedFlow;
/// How many times longer each side becomes.
@property (nonatomic, readonly) NSInteger scaleFactor;
/// Whether to favor speed or quality.
@property (nonatomic, readonly) VTSuperResolutionScalerConfigurationQualityPrioritization qualityPrioritization;
/// The version of the algorithm.
@property (nonatomic, readonly) VTSuperResolutionScalerConfigurationRevision revision;
/// The versions of the algorithm this machine can run.
@property (class, nonatomic, readonly) NSIndexSet *supportedRevisions;
/// The version to use unless there is a reason not to.
@property (class, nonatomic, readonly) VTSuperResolutionScalerConfigurationRevision defaultRevision;
/// The pixel formats the processor takes.
@property (nonatomic, readonly) NSArray<NSNumber *> *frameSupportedPixelFormats NS_REFINED_FOR_SWIFT;
/// Attributes for buffers that can hold source frames.
@property (nonatomic, readonly) NSDictionary<NSString *, id> *NS_SWIFT_SENDABLE sourcePixelBufferAttributes;
/// Attributes for buffers that can hold destination frames.
@property (nonatomic, readonly) NSDictionary<NSString *, id> *NS_SWIFT_SENDABLE destinationPixelBufferAttributes;
/// Whether the scaler's model is on this machine.
@property (nonatomic, readonly) VTSuperResolutionScalerConfigurationModelStatus configurationModelStatus;
/// Downloads the model for this configuration, and calls the handler with any error when done.
- (void)downloadConfigurationModelWithCompletionHandler:(void (^)(NSError *_Nullable error))completionHandler;
/// How much of the model has been downloaded, from 0 to 1.
@property (nonatomic, readonly) float configurationModelPercentageAvailable;
/// Whether this machine can run the processor.
@property (class, nonatomic, readonly, getter=isSupported) BOOL supported;
/// The scales the processor can make.
@property (class, nonatomic, readonly) NSArray<NSNumber*> *supportedScaleFactors NS_REFINED_FOR_SWIFT;
@end

/// One frame to enlarge, with what came before it.
API_AVAILABLE(macos(26.0), ios(26.0)) API_UNAVAILABLE(tvos, visionos, watchos)
@interface VTSuperResolutionScalerParameters : NSObject <VTFrameProcessorParameters>

/// Describes one frame's scaling, or gives nil if the earlier frames are in another pixel format.
- (nullable instancetype)initWithSourceFrame:(VTFrameProcessorFrame *)sourceFrame previousFrame:(VTFrameProcessorFrame *_Nullable)previousFrame previousOutputFrame:(VTFrameProcessorFrame *_Nullable)previousOutputFrame opticalFlow:(VTFrameProcessorOpticalFlow *_Nullable)opticalFlow submissionMode:(VTSuperResolutionScalerParametersSubmissionMode)submissionMode destinationFrame:(VTFrameProcessorFrame *)destinationFrame;
/// Not available; use the designated initializer.
- (instancetype)init NS_UNAVAILABLE;
/// Not available; use the designated initializer.
+ (instancetype)new NS_UNAVAILABLE;
/// The frame to process.
@property (nonatomic, readonly) VTFrameProcessorFrame *sourceFrame;
/// The frame before the source, if there is one.
@property (nonatomic, readonly, nullable) VTFrameProcessorFrame *previousFrame;
/// What the previous frame was scaled to, if it was.
@property (nonatomic, readonly, nullable) VTFrameProcessorFrame *previousOutputFrame;
/// The movement between the two frames, if the caller has worked it out.
@property (nonatomic, readonly, nullable) VTFrameProcessorOpticalFlow *opticalFlow;
/// Whether the frames follow those submitted before.
@property (nonatomic, readonly) VTSuperResolutionScalerParametersSubmissionMode submissionMode;
/// The frame that receives the result.
@property (nonatomic, readonly) VTFrameProcessorFrame *destinationFrame;
@end
NS_HEADER_AUDIT_END(nullability, sendability)
#endif
#endif

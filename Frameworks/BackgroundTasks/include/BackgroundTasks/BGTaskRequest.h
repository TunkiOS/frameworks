#pragma once
#import <BackgroundTasks/BGDefines.h>

NS_ASSUME_NONNULL_BEGIN

/// Describes a request for future background execution.
BG_EXTERN API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(macos, watchos)
@interface BGTaskRequest : NSObject <NSCopying>
/// The registered task identifier.
@property(copy, readonly) NSString *identifier;
/// The earliest requested start date.
@property(copy, nullable) NSDate *earliestBeginDate;
/// Instantiate a concrete request subclass.
- (instancetype)init NS_UNAVAILABLE;
/// Instantiate a concrete request subclass.
+ (instancetype)new NS_UNAVAILABLE;
@end

/// A request to refresh application data.
BG_EXTERN API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(macos, watchos)
@interface BGAppRefreshTaskRequest : BGTaskRequest
/// Creates a refresh request for an identifier.
- (instancetype)initWithIdentifier:(NSString *)identifier;
@end

/// A request for a longer-running task.
BG_EXTERN API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(macos, watchos)
@interface BGProcessingTaskRequest : BGTaskRequest
/// Creates a processing request for an identifier.
- (instancetype)initWithIdentifier:(NSString *)identifier;
/// Whether the task requires a network connection.
@property(assign) BOOL requiresNetworkConnectivity;
/// Whether the task needs external power.
@property(assign) BOOL requiresExternalPower;
@end

/// A processing request for health research.
BG_EXTERN API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos)
@interface BGHealthResearchTaskRequest : BGProcessingTaskRequest
/// The file protection required to access task data.
@property(assign) NSFileProtectionType protectionTypeOfRequiredData;
@end

/// How to submit work if it cannot begin immediately.
typedef NS_ENUM(NSInteger, BGContinuedProcessingTaskRequestSubmissionStrategy) {
    /// Reports failure when the system cannot begin the work.
    BGContinuedProcessingTaskRequestSubmissionStrategyFail = 0,
    /// Allows the request to wait for resources.
    BGContinuedProcessingTaskRequestSubmissionStrategyQueue = 1,
} NS_SWIFT_NAME(BGContinuedProcessingTaskRequest.SubmissionStrategy) API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macos, tvos, visionos, macCatalyst, watchos);

/// Additional resources requested by a continued processing task.
typedef NS_OPTIONS(NSInteger, BGContinuedProcessingTaskRequestResources) {
    /// The default resources.
    BGContinuedProcessingTaskRequestResourcesDefault = 0,
    /// Requests graphics processing resources.
    BGContinuedProcessingTaskRequestResourcesGPU NS_SWIFT_NAME(gpu) = 1 << 0,
} NS_SWIFT_NAME(BGContinuedProcessingTaskRequest.Resources) API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macos, tvos, visionos, macCatalyst, watchos);

/// Requests continued execution of user-initiated work.
BG_EXTERN API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macos, tvos, visionos, macCatalyst, watchos)
@interface BGContinuedProcessingTaskRequest : BGTaskRequest
/// User-visible task title.
@property(copy, nonnull) NSString *title;
/// User-visible task subtitle.
@property(copy, nonnull) NSString *subtitle;
/// Behavior if the system cannot begin the work immediately.
@property(nonatomic) BGContinuedProcessingTaskRequestSubmissionStrategy strategy;
/// Requested processing resources.
@property(nonatomic) BGContinuedProcessingTaskRequestResources requiredResources;
/// Creates a work request with its identifier and presentation text.
- (instancetype)initWithIdentifier:(NSString *)identifier title:(NSString *)title subtitle:(NSString *)subtitle;
@end

NS_ASSUME_NONNULL_END

#pragma once
#import <BackgroundTasks/BGTask.h>
#import <BackgroundTasks/BGTaskRequest.h>

NS_ASSUME_NONNULL_BEGIN

/// Error domain for background task scheduling.
BG_EXTERN API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(macos, watchos)
NSErrorDomain const BGTaskSchedulerErrorDomain;

/// Reasons the scheduler may reject a request.
typedef NS_ERROR_ENUM(BGTaskSchedulerErrorDomain, BGTaskSchedulerErrorCode) {
    /// Scheduling is unavailable.
    BGTaskSchedulerErrorCodeUnavailable = 1,
    /// Too many requests are pending.
    BGTaskSchedulerErrorCodeTooManyPendingTaskRequests = 2,
    /// The requested work is not permitted.
    BGTaskSchedulerErrorCodeNotPermitted = 3,
    /// The request cannot begin immediately.
    BGTaskSchedulerErrorCodeImmediateRunIneligible = 4,
} API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(macos, watchos);

/// Registers background work and submits its requests.
BG_EXTERN API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(macos, watchos)
@interface BGTaskScheduler : NSObject
/// Use the shared scheduler.
- (instancetype)init NS_UNAVAILABLE;
/// Use the shared scheduler.
+ (instancetype)new NS_UNAVAILABLE;
/// The process's scheduler.
@property(class, strong, readonly) __kindof BGTaskScheduler *sharedScheduler;
/// Resources available to continued background work.
@property(class, readonly) BGContinuedProcessingTaskRequestResources supportedResources API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macos, tvos, visionos, macCatalyst, watchos);
/// Associates a launch handler with a task identifier.
- (BOOL)registerForTaskWithIdentifier:(NSString *)identifier usingQueue:(nullable dispatch_queue_t)queue launchHandler:(void (^)(BGTask *task))launchHandler;
/// Submits a request using the synchronous error interface.
- (BOOL)submitTaskRequest:(BGTaskRequest *)taskRequest error:(NSError * _Nullable *)error
    API_DEPRECATED("Use the completion-handler request submission interface", ios(13.0, 27.0), tvos(13.0, 27.0)) API_UNAVAILABLE(macos, watchos);
/// Submits a request and reports acceptance or failure in the completion handler.
- (void)submitTaskRequest:(BGTaskRequest *)taskRequest completionHandler:(void (^)(NSError * _Nullable error))completionHandler
    NS_SWIFT_ASYNC_NAME(submitTaskRequest(_:)) API_AVAILABLE(ios(27.0), tvos(27.0)) API_UNAVAILABLE(macos, watchos);
/// Removes pending requests with this identifier.
- (void)cancelTaskRequestWithIdentifier:(NSString *)identifier;
/// Removes all pending requests.
- (void)cancelAllTaskRequests;
/// Delivers the pending requests to the supplied callback.
- (void)getPendingTaskRequestsWithCompletionHandler:(void (^)(NSArray<BGTaskRequest *> *taskRequests))completionHandler;
@end

NS_ASSUME_NONNULL_END

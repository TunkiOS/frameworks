#pragma once
#import <BackgroundTasks/BGDefines.h>

NS_ASSUME_NONNULL_BEGIN

/// A background execution instance delivered by a scheduler.
BG_EXTERN API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(macos, watchos)
@interface BGTask : NSObject
/// The registered identifier of the task.
@property(copy, readonly) NSString *identifier;
/// A callback for expiration of the task's execution allowance.
@property(nullable, strong) void (^expirationHandler)(void);
/// Reports the outcome of completion.
- (void)setTaskCompletedWithSuccess:(BOOL)success;
/// Execution instances are supplied by the scheduler.
- (instancetype)init NS_UNAVAILABLE;
/// Execution instances are supplied by the scheduler.
+ (instancetype)new NS_UNAVAILABLE;
@end

/// A longer background processing execution.
BG_EXTERN API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(macos, watchos)
@interface BGProcessingTask : BGTask @end

/// A health research execution.
BG_EXTERN API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(macos, tvos, watchos)
@interface BGHealthResearchTask : BGProcessingTask @end

/// An application refresh execution.
BG_EXTERN API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(macos, watchos)
@interface BGAppRefreshTask : BGTask @end

/// Continued user-initiated execution with user-visible progress.
BG_EXTERN API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macos, tvos, visionos, macCatalyst, watchos)
@interface BGContinuedProcessingTask : BGTask <NSProgressReporting>
/// The task's presentation title.
@property(copy, readonly) NSString *title;
/// The task's presentation subtitle.
@property(copy, readonly) NSString *subtitle;
/// Updates the task presentation text.
- (void)updateTitle:(NSString *)title subtitle:(NSString *)subtitle;
@end

NS_ASSUME_NONNULL_END

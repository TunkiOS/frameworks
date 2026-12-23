#pragma once
#include <os/availability.h>
#import <Intents/INTaskListResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INDeleteTasksTaskListUnsupportedReason : NSInteger;
typedef enum INDeleteTasksTaskListUnsupportedReason INDeleteTasksTaskListUnsupportedReason;

/// Why the task list in a request can't be used.
enum API_DEPRECATED("No longer supported.", ios(13.0, 15.0), watchos(6.0, 8.0)) API_UNAVAILABLE(macos, tvos) INDeleteTasksTaskListUnsupportedReason : NSInteger {
    /// No task list found.
    INDeleteTasksTaskListUnsupportedReasonNoTaskListFound = 1
};

/// What an app makes of the task list in a request of one kind.
API_DEPRECATED("No longer supported.", ios(13.0, 15.0), watchos(6.0, 8.0)) API_UNAVAILABLE(macos, tvos)
@interface INDeleteTasksTaskListResolutionResult : INTaskListResolutionResult
/// It can't be used, for a reason.
+ (nonnull instancetype)unsupportedForReason:(INDeleteTasksTaskListUnsupportedReason)reason __attribute__((swift_name("unsupported(forReason:)")));
/// Makes one of a more general one.
- (nonnull instancetype)initWithTaskListResolutionResult:(nonnull INTaskListResolutionResult *)taskListResolutionResult;
@end

#ifdef __cplusplus
}
#endif

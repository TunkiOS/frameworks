#pragma once
#include <os/availability.h>
#import <Intents/INTaskListResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INAddTasksTargetTaskListConfirmationReason : NSInteger;
typedef enum INAddTasksTargetTaskListConfirmationReason INAddTasksTargetTaskListConfirmationReason;

/// Why the user is asked about the add tasks target task list in a request.
enum API_DEPRECATED("No longer supported.", ios(13.0, 27.0), watchos(6.0, 27.0)) API_UNAVAILABLE(macos, tvos) INAddTasksTargetTaskListConfirmationReason : NSInteger {
    /// List should be created.
    INAddTasksTargetTaskListConfirmationReasonListShouldBeCreated = 1
};

/// What an app makes of the target task list in a request of one kind.
API_DEPRECATED("No longer supported.", ios(13.0, 27.0), watchos(6.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INAddTasksTargetTaskListResolutionResult : INTaskListResolutionResult
/// It may be this task list. The user is asked, for a reason.
+ (nonnull instancetype)confirmationRequiredWithTaskListToConfirm:(nullable INTaskList *)taskListToConfirm forReason:(INAddTasksTargetTaskListConfirmationReason)reason __attribute__((swift_name("confirmationRequired(with:forReason:)")));
/// Makes one of a more general one.
- (nonnull instancetype)initWithTaskListResolutionResult:(nonnull INTaskListResolutionResult *)taskListResolutionResult;
@end

#ifdef __cplusplus
}
#endif

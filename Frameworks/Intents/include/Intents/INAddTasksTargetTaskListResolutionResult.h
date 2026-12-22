#pragma once
#include <os/availability.h>
#import <Intents/INTaskListResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INAddTasksTargetTaskListConfirmationReason : NSInteger;
typedef enum INAddTasksTargetTaskListConfirmationReason INAddTasksTargetTaskListConfirmationReason;

enum API_DEPRECATED("No longer supported.", ios(13.0, 27.0), watchos(6.0, 27.0)) API_UNAVAILABLE(macos, tvos) INAddTasksTargetTaskListConfirmationReason : NSInteger {
    INAddTasksTargetTaskListConfirmationReasonListShouldBeCreated = 1
};

API_DEPRECATED("No longer supported.", ios(13.0, 27.0), watchos(6.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INAddTasksTargetTaskListResolutionResult : INTaskListResolutionResult
+ (nonnull instancetype)confirmationRequiredWithTaskListToConfirm:(nullable INTaskList *)taskListToConfirm forReason:(INAddTasksTargetTaskListConfirmationReason)reason __attribute__((swift_name("confirmationRequired(with:forReason:)")));
- (nonnull instancetype)initWithTaskListResolutionResult:(nonnull INTaskListResolutionResult *)taskListResolutionResult;
@end

#ifdef __cplusplus
}
#endif

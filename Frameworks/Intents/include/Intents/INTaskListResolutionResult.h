#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

@class INTaskList;

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the task list in a request.
API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INTaskListResolutionResult : INIntentResolutionResult
/// It is this task list.
+ (nonnull instancetype)successWithResolvedTaskList:(nonnull INTaskList *)resolvedTaskList __attribute__((swift_name("success(with:)")));
/// It can be any of these task lists. The user is asked which.
+ (nonnull instancetype)disambiguationWithTaskListsToDisambiguate:(nonnull NSArray<INTaskList *> *)taskListsToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
/// It may be this task list. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithTaskListToConfirm:(nullable INTaskList *)taskListToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif

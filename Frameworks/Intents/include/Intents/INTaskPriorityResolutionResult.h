#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INTaskPriority.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the task priority in a request.
API_DEPRECATED("No longer supported.", ios(13.0, 27.0), watchos(6.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INTaskPriorityResolutionResult : INIntentResolutionResult
/// It is this task priority.
+ (nonnull instancetype)successWithResolvedTaskPriority:(INTaskPriority)resolvedTaskPriority __attribute__((swift_name("success(with:)")));
/// It may be this task priority. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithTaskPriorityToConfirm:(INTaskPriority)taskPriorityToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif

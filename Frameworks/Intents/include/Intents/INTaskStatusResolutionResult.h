#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INTaskStatus.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the task status in a request.
API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INTaskStatusResolutionResult : INIntentResolutionResult
/// It is this task status.
+ (nonnull instancetype)successWithResolvedTaskStatus:(INTaskStatus)resolvedTaskStatus __attribute__((swift_name("success(with:)")));
/// It may be this task status. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithTaskStatusToConfirm:(INTaskStatus)taskStatusToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif

#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INTaskPriority.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", ios(13.0, 27.0), watchos(6.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INTaskPriorityResolutionResult : INIntentResolutionResult
+ (nonnull instancetype)successWithResolvedTaskPriority:(INTaskPriority)resolvedTaskPriority __attribute__((swift_name("success(with:)")));
+ (nonnull instancetype)confirmationRequiredWithTaskPriorityToConfirm:(INTaskPriority)taskPriorityToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif

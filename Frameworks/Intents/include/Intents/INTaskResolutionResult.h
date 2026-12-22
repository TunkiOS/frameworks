#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

@class INTask;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INTaskResolutionResult : INIntentResolutionResult
+ (nonnull instancetype)successWithResolvedTask:(nonnull INTask *)resolvedTask __attribute__((swift_name("success(with:)")));
+ (nonnull instancetype)disambiguationWithTasksToDisambiguate:(nonnull NSArray<INTask *> *)tasksToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
+ (nonnull instancetype)confirmationRequiredWithTaskToConfirm:(nullable INTask *)taskToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif

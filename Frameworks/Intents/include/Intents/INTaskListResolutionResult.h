#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

@class INTaskList;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INTaskListResolutionResult : INIntentResolutionResult
+ (nonnull instancetype)successWithResolvedTaskList:(nonnull INTaskList *)resolvedTaskList __attribute__((swift_name("success(with:)")));
+ (nonnull instancetype)disambiguationWithTaskListsToDisambiguate:(nonnull NSArray<INTaskList *> *)taskListsToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
+ (nonnull instancetype)confirmationRequiredWithTaskListToConfirm:(nullable INTaskList *)taskListToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif

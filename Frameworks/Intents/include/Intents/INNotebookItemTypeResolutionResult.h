#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INNotebookItemType.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INNotebookItemTypeResolutionResult : INIntentResolutionResult
+ (nonnull instancetype)successWithResolvedNotebookItemType:(INNotebookItemType)resolvedNotebookItemType __attribute__((swift_name("success(with:)")));
+ (nonnull instancetype)disambiguationWithNotebookItemTypesToDisambiguate:(nonnull NSArray<NSNumber *> *)notebookItemTypesToDisambiguate __attribute__((swift_private));
+ (nonnull instancetype)confirmationRequiredWithNotebookItemTypeToConfirm:(INNotebookItemType)notebookItemTypeToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif

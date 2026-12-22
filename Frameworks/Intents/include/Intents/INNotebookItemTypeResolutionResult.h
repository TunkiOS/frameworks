#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INNotebookItemType.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the notebook item type in a request.
API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INNotebookItemTypeResolutionResult : INIntentResolutionResult
/// It is this notebook item type.
+ (nonnull instancetype)successWithResolvedNotebookItemType:(INNotebookItemType)resolvedNotebookItemType __attribute__((swift_name("success(with:)")));
/// It can be any of these notebook item types. The user is asked which.
+ (nonnull instancetype)disambiguationWithNotebookItemTypesToDisambiguate:(nonnull NSArray<NSNumber *> *)notebookItemTypesToDisambiguate __attribute__((swift_private));
/// It may be this notebook item type. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithNotebookItemTypeToConfirm:(INNotebookItemType)notebookItemTypeToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif

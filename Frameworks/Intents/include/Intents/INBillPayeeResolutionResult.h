#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

@class INBillPayee;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", ios(10.3, 15.0), watchos(3.2, 8.0)) API_UNAVAILABLE(macos, tvos)
@interface INBillPayeeResolutionResult : INIntentResolutionResult
+ (nonnull instancetype)successWithResolvedBillPayee:(nonnull INBillPayee *)resolvedBillPayee __attribute__((swift_name("success(with:)")));
+ (nonnull instancetype)disambiguationWithBillPayeesToDisambiguate:(nonnull NSArray<INBillPayee *> *)billPayeesToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
+ (nonnull instancetype)confirmationRequiredWithBillPayeeToConfirm:(nullable INBillPayee *)billPayeeToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif

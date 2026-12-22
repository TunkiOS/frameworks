#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

@class INBillPayee;

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the bill payee in a request.
API_DEPRECATED("No longer supported.", ios(10.3, 15.0), watchos(3.2, 8.0)) API_UNAVAILABLE(macos, tvos)
@interface INBillPayeeResolutionResult : INIntentResolutionResult
/// It is this bill payee.
+ (nonnull instancetype)successWithResolvedBillPayee:(nonnull INBillPayee *)resolvedBillPayee __attribute__((swift_name("success(with:)")));
/// It can be any of these bill payees. The user is asked which.
+ (nonnull instancetype)disambiguationWithBillPayeesToDisambiguate:(nonnull NSArray<INBillPayee *> *)billPayeesToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
/// It may be this bill payee. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithBillPayeeToConfirm:(nullable INBillPayee *)billPayeeToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif

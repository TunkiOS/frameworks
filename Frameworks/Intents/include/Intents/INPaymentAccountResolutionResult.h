#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

@class INPaymentAccount;

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the payment account in a request.
API_AVAILABLE(ios(10.3), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INPaymentAccountResolutionResult : INIntentResolutionResult
/// It is this payment account.
+ (nonnull instancetype)successWithResolvedPaymentAccount:(nonnull INPaymentAccount *)resolvedPaymentAccount __attribute__((swift_name("success(with:)")));
/// It can be any of these payment accounts. The user is asked which.
+ (nonnull instancetype)disambiguationWithPaymentAccountsToDisambiguate:(nonnull NSArray<INPaymentAccount *> *)paymentAccountsToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
/// It may be this payment account. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithPaymentAccountToConfirm:(nullable INPaymentAccount *)paymentAccountToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif

#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

@class INPaymentAccount;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.3), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INPaymentAccountResolutionResult : INIntentResolutionResult
+ (nonnull instancetype)successWithResolvedPaymentAccount:(nonnull INPaymentAccount *)resolvedPaymentAccount __attribute__((swift_name("success(with:)")));
+ (nonnull instancetype)disambiguationWithPaymentAccountsToDisambiguate:(nonnull NSArray<INPaymentAccount *> *)paymentAccountsToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
+ (nonnull instancetype)confirmationRequiredWithPaymentAccountToConfirm:(nullable INPaymentAccount *)paymentAccountToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif

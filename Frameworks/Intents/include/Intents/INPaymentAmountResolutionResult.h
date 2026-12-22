#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

@class INPaymentAmount;

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the payment amount in a request.
API_AVAILABLE(ios(10.3), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INPaymentAmountResolutionResult : INIntentResolutionResult
/// It is this payment amount.
+ (nonnull instancetype)successWithResolvedPaymentAmount:(nonnull INPaymentAmount *)resolvedPaymentAmount __attribute__((swift_name("success(with:)")));
/// It can be any of these payment amounts. The user is asked which.
+ (nonnull instancetype)disambiguationWithPaymentAmountsToDisambiguate:(nonnull NSArray<INPaymentAmount *> *)paymentAmountsToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
/// It may be this payment amount. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithPaymentAmountToConfirm:(nullable INPaymentAmount *)paymentAmountToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif

#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

@class INPaymentAmount;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.3), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INPaymentAmountResolutionResult : INIntentResolutionResult
+ (nonnull instancetype)successWithResolvedPaymentAmount:(nonnull INPaymentAmount *)resolvedPaymentAmount __attribute__((swift_name("success(with:)")));
+ (nonnull instancetype)disambiguationWithPaymentAmountsToDisambiguate:(nonnull NSArray<INPaymentAmount *> *)paymentAmountsToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
+ (nonnull instancetype)confirmationRequiredWithPaymentAmountToConfirm:(nullable INPaymentAmount *)paymentAmountToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif

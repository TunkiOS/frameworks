#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

@class INCurrencyAmount;

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the currency amount in a request.
API_AVAILABLE(ios(10.0), macos(11.0), watchos(3.2)) API_UNAVAILABLE(tvos)
@interface INCurrencyAmountResolutionResult : INIntentResolutionResult
/// It is this currency amount.
+ (nonnull instancetype)successWithResolvedCurrencyAmount:(nonnull INCurrencyAmount *)resolvedCurrencyAmount __attribute__((swift_name("success(with:)")));
/// It can be any of these currency amounts. The user is asked which.
+ (nonnull instancetype)disambiguationWithCurrencyAmountsToDisambiguate:(nonnull NSArray<INCurrencyAmount *> *)currencyAmountsToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
/// It may be this currency amount. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithCurrencyAmountToConfirm:(nullable INCurrencyAmount *)currencyAmountToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif

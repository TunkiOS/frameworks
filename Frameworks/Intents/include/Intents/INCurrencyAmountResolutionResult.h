#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

@class INCurrencyAmount;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.0), macos(11.0), watchos(3.2)) API_UNAVAILABLE(tvos)
@interface INCurrencyAmountResolutionResult : INIntentResolutionResult
+ (nonnull instancetype)successWithResolvedCurrencyAmount:(nonnull INCurrencyAmount *)resolvedCurrencyAmount __attribute__((swift_name("success(with:)")));
+ (nonnull instancetype)disambiguationWithCurrencyAmountsToDisambiguate:(nonnull NSArray<INCurrencyAmount *> *)currencyAmountsToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
+ (nonnull instancetype)confirmationRequiredWithCurrencyAmountToConfirm:(nullable INCurrencyAmount *)currencyAmountToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif

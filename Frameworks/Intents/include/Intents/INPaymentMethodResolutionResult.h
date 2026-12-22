#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

@class INPaymentMethod;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INPaymentMethodResolutionResult : INIntentResolutionResult
+ (nonnull instancetype)successWithResolvedPaymentMethod:(nonnull INPaymentMethod *)resolvedPaymentMethod __attribute__((swift_name("success(with:)")));
+ (nonnull instancetype)disambiguationWithPaymentMethodsToDisambiguate:(nonnull NSArray<INPaymentMethod *> *)paymentMethodsToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
+ (nonnull instancetype)confirmationRequiredWithPaymentMethodToConfirm:(nullable INPaymentMethod *)paymentMethodToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif

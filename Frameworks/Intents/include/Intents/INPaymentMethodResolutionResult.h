#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

@class INPaymentMethod;

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the payment method in a request.
API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0)) API_UNAVAILABLE(tvos)
@interface INPaymentMethodResolutionResult : INIntentResolutionResult
/// It is this payment method.
+ (nonnull instancetype)successWithResolvedPaymentMethod:(nonnull INPaymentMethod *)resolvedPaymentMethod __attribute__((swift_name("success(with:)")));
/// It can be any of these payment methods. The user is asked which.
+ (nonnull instancetype)disambiguationWithPaymentMethodsToDisambiguate:(nonnull NSArray<INPaymentMethod *> *)paymentMethodsToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
/// It may be this payment method. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithPaymentMethodToConfirm:(nullable INPaymentMethod *)paymentMethodToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif

#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INPaymentStatus.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the payment status in a request.
API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INPaymentStatusResolutionResult : INIntentResolutionResult
/// It is this payment status.
+ (nonnull instancetype)successWithResolvedPaymentStatus:(INPaymentStatus)resolvedPaymentStatus __attribute__((swift_name("success(with:)")));
/// It is this value.
+ (nonnull instancetype)successWithResolvedValue:(INPaymentStatus)resolvedValue API_DEPRECATED("No longer supported.", ios(10.0, 11.0), watchos(3.2, 4.0)) API_UNAVAILABLE(macos, tvos) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
/// It may be this payment status. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithPaymentStatusToConfirm:(INPaymentStatus)paymentStatusToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
/// It may be this value. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithValueToConfirm:(INPaymentStatus)valueToConfirm API_DEPRECATED("No longer supported.", ios(10.0, 11.0), watchos(3.2, 4.0)) API_UNAVAILABLE(macos, tvos) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
@end

#ifdef __cplusplus
}
#endif

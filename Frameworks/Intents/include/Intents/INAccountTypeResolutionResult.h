#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INAccountType.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the account type in a request.
API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos, tvos)
@interface INAccountTypeResolutionResult : INIntentResolutionResult
/// It is this account type.
+ (nonnull instancetype)successWithResolvedAccountType:(INAccountType)resolvedAccountType __attribute__((swift_name("success(with:)")));
/// It is this value.
+ (nonnull instancetype)successWithResolvedValue:(INAccountType)resolvedValue API_DEPRECATED("No longer supported.", ios(11.0, 11.0), watchos(4.0, 4.0)) API_UNAVAILABLE(macos, tvos) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
/// It may be this account type. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithAccountTypeToConfirm:(INAccountType)accountTypeToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
/// It may be this value. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithValueToConfirm:(INAccountType)valueToConfirm API_DEPRECATED("No longer supported.", ios(11.0, 11.0), watchos(4.0, 4.0)) API_UNAVAILABLE(macos, tvos) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
@end

#ifdef __cplusplus
}
#endif

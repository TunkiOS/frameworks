#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INCarSignalOptions.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the car signal options in a request.
API_AVAILABLE(ios(10.3), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INCarSignalOptionsResolutionResult : INIntentResolutionResult
/// It is this car signal options.
+ (nonnull instancetype)successWithResolvedCarSignalOptions:(INCarSignalOptions)resolvedCarSignalOptions __attribute__((swift_name("success(with:)")));
/// It is this value.
+ (nonnull instancetype)successWithResolvedValue:(INCarSignalOptions)resolvedValue API_DEPRECATED("No longer supported.", ios(10.3, 11.0), watchos(3.2, 4.0)) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
/// It may be this car signal options. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithCarSignalOptionsToConfirm:(INCarSignalOptions)carSignalOptionsToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
/// It may be this value. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithValueToConfirm:(INCarSignalOptions)valueToConfirm API_DEPRECATED("No longer supported.", ios(10.3, 11.0), watchos(3.2, 4.0)) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
@end

#ifdef __cplusplus
}
#endif

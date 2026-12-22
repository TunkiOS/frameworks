#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INCarSignalOptions.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.3), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INCarSignalOptionsResolutionResult : INIntentResolutionResult
+ (nonnull instancetype)successWithResolvedCarSignalOptions:(INCarSignalOptions)resolvedCarSignalOptions __attribute__((swift_name("success(with:)")));
+ (nonnull instancetype)successWithResolvedValue:(INCarSignalOptions)resolvedValue API_DEPRECATED("No longer supported.", ios(10.3, 11.0), watchos(3.2, 4.0)) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
+ (nonnull instancetype)confirmationRequiredWithCarSignalOptionsToConfirm:(INCarSignalOptions)carSignalOptionsToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
+ (nonnull instancetype)confirmationRequiredWithValueToConfirm:(INCarSignalOptions)valueToConfirm API_DEPRECATED("No longer supported.", ios(10.3, 11.0), watchos(3.2, 4.0)) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
@end

#ifdef __cplusplus
}
#endif

#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INRadioType.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the radio type in a request.
API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INRadioTypeResolutionResult : INIntentResolutionResult
/// It is this radio type.
+ (nonnull instancetype)successWithResolvedRadioType:(INRadioType)resolvedRadioType __attribute__((swift_name("success(with:)")));
/// It is this value.
+ (nonnull instancetype)successWithResolvedValue:(INRadioType)resolvedValue API_DEPRECATED("No longer supported.", ios(10.0, 11.0)) API_UNAVAILABLE(watchos, macos, tvos) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
/// It may be this radio type. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithRadioTypeToConfirm:(INRadioType)radioTypeToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
/// It may be this value. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithValueToConfirm:(INRadioType)valueToConfirm API_DEPRECATED("No longer supported.", ios(10.0, 11.0)) API_UNAVAILABLE(watchos, macos, tvos) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
@end

#ifdef __cplusplus
}
#endif

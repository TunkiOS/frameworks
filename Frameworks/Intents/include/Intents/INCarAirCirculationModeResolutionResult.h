#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INCarAirCirculationMode.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the car air circulation mode in a request.
API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INCarAirCirculationModeResolutionResult : INIntentResolutionResult
/// It is this car air circulation mode.
+ (nonnull instancetype)successWithResolvedCarAirCirculationMode:(INCarAirCirculationMode)resolvedCarAirCirculationMode __attribute__((swift_name("success(with:)")));
/// It is this value.
+ (nonnull instancetype)successWithResolvedValue:(INCarAirCirculationMode)resolvedValue API_DEPRECATED("No longer supported.", ios(10.0, 11.0)) API_UNAVAILABLE(watchos, macos, tvos) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
/// It may be this car air circulation mode. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithCarAirCirculationModeToConfirm:(INCarAirCirculationMode)carAirCirculationModeToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
/// It may be this value. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithValueToConfirm:(INCarAirCirculationMode)valueToConfirm API_DEPRECATED("No longer supported.", ios(10.0, 11.0)) API_UNAVAILABLE(watchos, macos, tvos) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
@end

#ifdef __cplusplus
}
#endif

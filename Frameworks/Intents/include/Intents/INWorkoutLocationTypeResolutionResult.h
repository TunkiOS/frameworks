#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INWorkoutLocationType.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the workout location type in a request.
API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INWorkoutLocationTypeResolutionResult : INIntentResolutionResult
/// It is this workout location type.
+ (nonnull instancetype)successWithResolvedWorkoutLocationType:(INWorkoutLocationType)resolvedWorkoutLocationType __attribute__((swift_name("success(with:)")));
/// It is this value.
+ (nonnull instancetype)successWithResolvedValue:(INWorkoutLocationType)resolvedValue API_DEPRECATED("No longer supported.", ios(10.0, 11.0), watchos(3.2, 4.0)) API_UNAVAILABLE(macos, tvos) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
/// It may be this workout location type. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithWorkoutLocationTypeToConfirm:(INWorkoutLocationType)workoutLocationTypeToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
/// It may be this value. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithValueToConfirm:(INWorkoutLocationType)valueToConfirm API_DEPRECATED("No longer supported.", ios(10.0, 11.0), watchos(3.2, 4.0)) API_UNAVAILABLE(macos, tvos) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
@end

#ifdef __cplusplus
}
#endif

#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INRelativeReference.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the relative reference in a request.
API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INRelativeReferenceResolutionResult : INIntentResolutionResult
/// It is this relative reference.
+ (nonnull instancetype)successWithResolvedRelativeReference:(INRelativeReference)resolvedRelativeReference __attribute__((swift_name("success(with:)")));
/// It is this value.
+ (nonnull instancetype)successWithResolvedValue:(INRelativeReference)resolvedValue API_DEPRECATED("No longer supported.", ios(10.0, 11.0)) API_UNAVAILABLE(watchos, macos, tvos) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
/// It may be this relative reference. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithRelativeReferenceToConfirm:(INRelativeReference)relativeReferenceToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
/// It may be this value. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithValueToConfirm:(INRelativeReference)valueToConfirm API_DEPRECATED("No longer supported.", ios(10.0, 11.0)) API_UNAVAILABLE(watchos, macos, tvos) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
@end

#ifdef __cplusplus
}
#endif

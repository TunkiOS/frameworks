#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INCallDestinationType.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the call destination type in a request.
API_AVAILABLE(ios(11.0), macos(12.0), watchos(4.0)) API_UNAVAILABLE(tvos)
@interface INCallDestinationTypeResolutionResult : INIntentResolutionResult
/// It is this call destination type.
+ (nonnull instancetype)successWithResolvedCallDestinationType:(INCallDestinationType)resolvedCallDestinationType __attribute__((swift_name("success(with:)")));
/// It may be this call destination type. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithCallDestinationTypeToConfirm:(INCallDestinationType)callDestinationTypeToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif

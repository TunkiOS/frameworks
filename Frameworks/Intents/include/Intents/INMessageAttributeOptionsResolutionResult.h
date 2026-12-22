#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INMessageAttributeOptions.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the message attribute options in a request.
API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INMessageAttributeOptionsResolutionResult : INIntentResolutionResult
/// It is this message attribute options.
+ (nonnull instancetype)successWithResolvedMessageAttributeOptions:(INMessageAttributeOptions)resolvedMessageAttributeOptions __attribute__((swift_name("success(with:)")));
/// It is this value.
+ (nonnull instancetype)successWithResolvedValue:(INMessageAttributeOptions)resolvedValue API_DEPRECATED("No longer supported.", ios(10.0, 11.0), watchos(3.2, 4.0)) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
/// It may be this message attribute options. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithMessageAttributeOptionsToConfirm:(INMessageAttributeOptions)messageAttributeOptionsToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
/// It may be this value. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithValueToConfirm:(INMessageAttributeOptions)valueToConfirm API_DEPRECATED("No longer supported.", ios(10.0, 11.0), watchos(3.2, 4.0)) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
@end

#ifdef __cplusplus
}
#endif

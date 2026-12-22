#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INMessageAttribute.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the message attribute in a request.
API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INMessageAttributeResolutionResult : INIntentResolutionResult
/// It is this message attribute.
+ (nonnull instancetype)successWithResolvedMessageAttribute:(INMessageAttribute)resolvedMessageAttribute __attribute__((swift_name("success(with:)")));
/// It is this value.
+ (nonnull instancetype)successWithResolvedValue:(INMessageAttribute)resolvedValue API_DEPRECATED("No longer supported.", ios(10.0, 11.0), watchos(3.2, 4.0)) API_UNAVAILABLE(macos, tvos) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
/// It may be this message attribute. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithMessageAttributeToConfirm:(INMessageAttribute)messageAttributeToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
/// It may be this value. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithValueToConfirm:(INMessageAttribute)valueToConfirm API_DEPRECATED("No longer supported.", ios(10.0, 11.0), watchos(3.2, 4.0)) API_UNAVAILABLE(macos, tvos) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
@end

#ifdef __cplusplus
}
#endif

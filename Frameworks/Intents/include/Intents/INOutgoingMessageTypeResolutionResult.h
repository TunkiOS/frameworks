#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INOutgoingMessageType.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the outgoing message type in a request.
API_AVAILABLE(ios(14.0), macos(12.0), watchos(7.0)) API_UNAVAILABLE(tvos)
@interface INOutgoingMessageTypeResolutionResult : INIntentResolutionResult
/// It is this outgoing message type.
+ (nonnull instancetype)successWithResolvedOutgoingMessageType:(INOutgoingMessageType)resolvedOutgoingMessageType __attribute__((swift_name("success(with:)")));
/// It may be this outgoing message type. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithOutgoingMessageTypeToConfirm:(INOutgoingMessageType)outgoingMessageTypeToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif

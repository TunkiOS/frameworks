#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

@class INTemporalEventTrigger;

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the temporal event trigger in a request.
API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos, tvos)
@interface INTemporalEventTriggerResolutionResult : INIntentResolutionResult
/// It is this temporal event trigger.
+ (nonnull instancetype)successWithResolvedTemporalEventTrigger:(nonnull INTemporalEventTrigger *)resolvedTemporalEventTrigger __attribute__((swift_name("success(with:)")));
/// It can be any of these temporal event triggers. The user is asked which.
+ (nonnull instancetype)disambiguationWithTemporalEventTriggersToDisambiguate:(nonnull NSArray<INTemporalEventTrigger *> *)temporalEventTriggersToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
/// It may be this temporal event trigger. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithTemporalEventTriggerToConfirm:(nullable INTemporalEventTrigger *)temporalEventTriggerToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif

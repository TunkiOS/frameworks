#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

@class INTemporalEventTrigger;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos, tvos)
@interface INTemporalEventTriggerResolutionResult : INIntentResolutionResult
+ (nonnull instancetype)successWithResolvedTemporalEventTrigger:(nonnull INTemporalEventTrigger *)resolvedTemporalEventTrigger __attribute__((swift_name("success(with:)")));
+ (nonnull instancetype)disambiguationWithTemporalEventTriggersToDisambiguate:(nonnull NSArray<INTemporalEventTrigger *> *)temporalEventTriggersToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
+ (nonnull instancetype)confirmationRequiredWithTemporalEventTriggerToConfirm:(nullable INTemporalEventTrigger *)temporalEventTriggerToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif

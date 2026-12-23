#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INTemporalEventTriggerTypeOptions.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the temporal event trigger type options in a request.
API_DEPRECATED("No longer supported.", ios(13.0, 27.0), watchos(6.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INTemporalEventTriggerTypeOptionsResolutionResult : INIntentResolutionResult
/// It is this temporal event trigger type options.
+ (nonnull instancetype)successWithResolvedTemporalEventTriggerTypeOptions:(INTemporalEventTriggerTypeOptions)resolvedTemporalEventTriggerTypeOptions __attribute__((swift_name("success(with:)")));
/// It may be this temporal event trigger type options. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithTemporalEventTriggerTypeOptionsToConfirm:(INTemporalEventTriggerTypeOptions)temporalEventTriggerTypeOptionsToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif

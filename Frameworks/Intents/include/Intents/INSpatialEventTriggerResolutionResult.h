#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

@class INSpatialEventTrigger;

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the spatial event trigger in a request.
API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos, tvos)
@interface INSpatialEventTriggerResolutionResult : INIntentResolutionResult
/// It is this spatial event trigger.
+ (nonnull instancetype)successWithResolvedSpatialEventTrigger:(nonnull INSpatialEventTrigger *)resolvedSpatialEventTrigger __attribute__((swift_name("success(with:)")));
/// It can be any of these spatial event triggers. The user is asked which.
+ (nonnull instancetype)disambiguationWithSpatialEventTriggersToDisambiguate:(nonnull NSArray<INSpatialEventTrigger *> *)spatialEventTriggersToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
/// It may be this spatial event trigger. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithSpatialEventTriggerToConfirm:(nullable INSpatialEventTrigger *)spatialEventTriggerToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif

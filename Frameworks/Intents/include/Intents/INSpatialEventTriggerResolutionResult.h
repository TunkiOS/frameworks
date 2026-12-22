#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

@class INSpatialEventTrigger;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos, tvos)
@interface INSpatialEventTriggerResolutionResult : INIntentResolutionResult
+ (nonnull instancetype)successWithResolvedSpatialEventTrigger:(nonnull INSpatialEventTrigger *)resolvedSpatialEventTrigger __attribute__((swift_name("success(with:)")));
+ (nonnull instancetype)disambiguationWithSpatialEventTriggersToDisambiguate:(nonnull NSArray<INSpatialEventTrigger *> *)spatialEventTriggersToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
+ (nonnull instancetype)confirmationRequiredWithSpatialEventTriggerToConfirm:(nullable INSpatialEventTrigger *)spatialEventTriggerToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif

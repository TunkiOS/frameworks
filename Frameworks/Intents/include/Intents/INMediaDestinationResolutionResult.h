#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

@class INMediaDestination;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos)
@interface INMediaDestinationResolutionResult : INIntentResolutionResult
+ (nonnull instancetype)successWithResolvedMediaDestination:(nonnull INMediaDestination *)resolvedMediaDestination __attribute__((swift_name("success(with:)")));
+ (nonnull instancetype)disambiguationWithMediaDestinationsToDisambiguate:(nonnull NSArray<INMediaDestination *> *)mediaDestinationsToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
+ (nonnull instancetype)confirmationRequiredWithMediaDestinationToConfirm:(nullable INMediaDestination *)mediaDestinationToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif

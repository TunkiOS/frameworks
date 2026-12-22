#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

@class INMediaDestination;

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the media destination in a request.
API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos)
@interface INMediaDestinationResolutionResult : INIntentResolutionResult
/// It is this media destination.
+ (nonnull instancetype)successWithResolvedMediaDestination:(nonnull INMediaDestination *)resolvedMediaDestination __attribute__((swift_name("success(with:)")));
/// It can be any of these media destinations. The user is asked which.
+ (nonnull instancetype)disambiguationWithMediaDestinationsToDisambiguate:(nonnull NSArray<INMediaDestination *> *)mediaDestinationsToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
/// It may be this media destination. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithMediaDestinationToConfirm:(nullable INMediaDestination *)mediaDestinationToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif

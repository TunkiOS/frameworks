#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

@class INRestaurantGuest;

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the restaurant guest in a request.
API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INRestaurantGuestResolutionResult : INIntentResolutionResult
/// It is this restaurant guest.
+ (nonnull instancetype)successWithResolvedRestaurantGuest:(nonnull INRestaurantGuest *)resolvedRestaurantGuest __attribute__((swift_name("success(with:)")));
/// It can be any of these restaurant guests. The user is asked which.
+ (nonnull instancetype)disambiguationWithRestaurantGuestsToDisambiguate:(nonnull NSArray<INRestaurantGuest *> *)restaurantGuestsToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
/// It may be this restaurant guest. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithRestaurantGuestToConfirm:(nullable INRestaurantGuest *)restaurantGuestToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif

#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

@class INRestaurantGuest;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INRestaurantGuestResolutionResult : INIntentResolutionResult
+ (nonnull instancetype)successWithResolvedRestaurantGuest:(nonnull INRestaurantGuest *)resolvedRestaurantGuest __attribute__((swift_name("success(with:)")));
+ (nonnull instancetype)disambiguationWithRestaurantGuestsToDisambiguate:(nonnull NSArray<INRestaurantGuest *> *)restaurantGuestsToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
+ (nonnull instancetype)confirmationRequiredWithRestaurantGuestToConfirm:(nullable INRestaurantGuest *)restaurantGuestToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif

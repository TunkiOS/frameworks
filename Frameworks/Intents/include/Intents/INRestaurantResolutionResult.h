#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

@class INRestaurant;

#ifdef __cplusplus
extern "C" {
#endif

/// What an app makes of the restaurant in a request.
API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INRestaurantResolutionResult : INIntentResolutionResult
/// It is this restaurant.
+ (nonnull instancetype)successWithResolvedRestaurant:(nonnull INRestaurant *)resolvedRestaurant __attribute__((swift_name("success(with:)")));
/// It can be any of these restaurants. The user is asked which.
+ (nonnull instancetype)disambiguationWithRestaurantsToDisambiguate:(nonnull NSArray<INRestaurant *> *)restaurantsToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
/// It may be this restaurant. The user is asked.
+ (nonnull instancetype)confirmationRequiredWithRestaurantToConfirm:(nullable INRestaurant *)restaurantToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif

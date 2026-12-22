#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

@class INRestaurant;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INRestaurantResolutionResult : INIntentResolutionResult
+ (nonnull instancetype)successWithResolvedRestaurant:(nonnull INRestaurant *)resolvedRestaurant __attribute__((swift_name("success(with:)")));
+ (nonnull instancetype)disambiguationWithRestaurantsToDisambiguate:(nonnull NSArray<INRestaurant *> *)restaurantsToDisambiguate __attribute__((swift_name("disambiguation(with:)")));
+ (nonnull instancetype)confirmationRequiredWithRestaurantToConfirm:(nullable INRestaurant *)restaurantToConfirm __attribute__((swift_name("confirmationRequired(with:)")));
@end

#ifdef __cplusplus
}
#endif

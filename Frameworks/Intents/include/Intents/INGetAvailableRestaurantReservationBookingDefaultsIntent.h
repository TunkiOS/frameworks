#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INRestaurant.h>
#import <Intents/INRestaurantResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A request to get available restaurant reservation booking defaults.
API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INGetAvailableRestaurantReservationBookingDefaultsIntent : INIntent
/// Makes one with its restaurant.
- (nonnull instancetype)initWithRestaurant:(nullable INRestaurant *)restaurant API_AVAILABLE(ios(11.0));
/// The restaurant.
@property (copy, atomic, nullable) INRestaurant *restaurant;
@end

@class INGetAvailableRestaurantReservationBookingDefaultsIntentResponse;

/// Something that can get available restaurant reservation booking defaults.
API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol INGetAvailableRestaurantReservationBookingDefaultsIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleGetAvailableRestaurantReservationBookingDefaults:(nonnull INGetAvailableRestaurantReservationBookingDefaultsIntent *)intent completion:(nonnull void (^)(INGetAvailableRestaurantReservationBookingDefaultsIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(getAvailableRestaurantReservationBookingDefaults:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmGetAvailableRestaurantReservationBookingDefaults:(nonnull INGetAvailableRestaurantReservationBookingDefaultsIntent *)intent completion:(nonnull void (^)(INGetAvailableRestaurantReservationBookingDefaultsIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(getAvailableRestaurantReservationBookingDefaults:completion:)")));
/// Looks at the restaurant, and calls the block with what the app makes of it.
- (void)resolveRestaurantForGetAvailableRestaurantReservationBookingDefaults:(nonnull INGetAvailableRestaurantReservationBookingDefaultsIntent *)intent withCompletion:(nonnull void (^)(INRestaurantResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveRestaurant(for:completion:)")));
@end

#ifdef __cplusplus
}
#endif

#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INRestaurant.h>
#import <Intents/INRestaurantResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INGetAvailableRestaurantReservationBookingDefaultsIntent : INIntent
- (nonnull instancetype)initWithRestaurant:(nullable INRestaurant *)restaurant API_AVAILABLE(ios(11.0));
@property (copy, atomic, nullable) INRestaurant *restaurant;
@end

@class INGetAvailableRestaurantReservationBookingDefaultsIntentResponse;

API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol INGetAvailableRestaurantReservationBookingDefaultsIntentHandling <NSObject>
- (void)handleGetAvailableRestaurantReservationBookingDefaults:(nonnull INGetAvailableRestaurantReservationBookingDefaultsIntent *)intent completion:(nonnull void (^)(INGetAvailableRestaurantReservationBookingDefaultsIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(getAvailableRestaurantReservationBookingDefaults:completion:)")));
@optional
- (void)confirmGetAvailableRestaurantReservationBookingDefaults:(nonnull INGetAvailableRestaurantReservationBookingDefaultsIntent *)intent completion:(nonnull void (^)(INGetAvailableRestaurantReservationBookingDefaultsIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(getAvailableRestaurantReservationBookingDefaults:completion:)")));
- (void)resolveRestaurantForGetAvailableRestaurantReservationBookingDefaults:(nonnull INGetAvailableRestaurantReservationBookingDefaultsIntent *)intent withCompletion:(nonnull void (^)(INRestaurantResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveRestaurant(for:completion:)")));
@end

#ifdef __cplusplus
}
#endif

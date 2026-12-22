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
@interface INGetUserCurrentRestaurantReservationBookingsIntent : INIntent <NSCopying>
- (nonnull instancetype)initWithRestaurant:(nullable INRestaurant *)restaurant reservationIdentifier:(nullable NSString *)reservationIdentifier maximumNumberOfResults:(nullable NSNumber *)maximumNumberOfResults earliestBookingDateForResults:(nullable NSDate *)earliestBookingDateForResults API_AVAILABLE(ios(11.0));
@property (copy, atomic, nullable) INRestaurant *restaurant;
@property (copy, atomic, nullable) NSString *reservationIdentifier;
@property (copy, atomic, nullable) NSNumber *maximumNumberOfResults;
@property (copy, atomic, nullable) NSDate *earliestBookingDateForResults;
@end

@class INGetUserCurrentRestaurantReservationBookingsIntentResponse;

API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol INGetUserCurrentRestaurantReservationBookingsIntentHandling <NSObject>
- (void)handleGetUserCurrentRestaurantReservationBookings:(nonnull INGetUserCurrentRestaurantReservationBookingsIntent *)intent completion:(nonnull void (^)(INGetUserCurrentRestaurantReservationBookingsIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(getUserCurrentRestaurantReservationBookings:completion:)")));
@optional
- (void)confirmGetUserCurrentRestaurantReservationBookings:(nonnull INGetUserCurrentRestaurantReservationBookingsIntent *)intent completion:(nonnull void (^)(INGetUserCurrentRestaurantReservationBookingsIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(getUserCurrentRestaurantReservationBookings:completion:)")));
- (void)resolveRestaurantForGetUserCurrentRestaurantReservationBookings:(nonnull INGetUserCurrentRestaurantReservationBookingsIntent *)intent withCompletion:(nonnull void (^)(INRestaurantResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveRestaurant(for:completion:)")));
@end

#ifdef __cplusplus
}
#endif

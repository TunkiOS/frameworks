#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INRestaurant.h>
#import <Intents/INRestaurantResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A request to get user current restaurant reservation bookings.
API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INGetUserCurrentRestaurantReservationBookingsIntent : INIntent <NSCopying>
/// Makes one from the given parts.
- (nonnull instancetype)initWithRestaurant:(nullable INRestaurant *)restaurant reservationIdentifier:(nullable NSString *)reservationIdentifier maximumNumberOfResults:(nullable NSNumber *)maximumNumberOfResults earliestBookingDateForResults:(nullable NSDate *)earliestBookingDateForResults API_AVAILABLE(ios(11.0));
/// The restaurant.
@property (copy, atomic, nullable) INRestaurant *restaurant;
/// The reservation identifier.
@property (copy, atomic, nullable) NSString *reservationIdentifier;
/// How many to find at most.
@property (copy, atomic, nullable) NSNumber *maximumNumberOfResults;
/// The earliest booking date for results.
@property (copy, atomic, nullable) NSDate *earliestBookingDateForResults;
@end

@class INGetUserCurrentRestaurantReservationBookingsIntentResponse;

/// Something that can get user current restaurant reservation bookings.
API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol INGetUserCurrentRestaurantReservationBookingsIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleGetUserCurrentRestaurantReservationBookings:(nonnull INGetUserCurrentRestaurantReservationBookingsIntent *)intent completion:(nonnull void (^)(INGetUserCurrentRestaurantReservationBookingsIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(getUserCurrentRestaurantReservationBookings:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmGetUserCurrentRestaurantReservationBookings:(nonnull INGetUserCurrentRestaurantReservationBookingsIntent *)intent completion:(nonnull void (^)(INGetUserCurrentRestaurantReservationBookingsIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(getUserCurrentRestaurantReservationBookings:completion:)")));
/// Looks at the restaurant, and calls the block with what the app makes of it.
- (void)resolveRestaurantForGetUserCurrentRestaurantReservationBookings:(nonnull INGetUserCurrentRestaurantReservationBookingsIntent *)intent withCompletion:(nonnull void (^)(INRestaurantResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveRestaurant(for:completion:)")));
@end

#ifdef __cplusplus
}
#endif

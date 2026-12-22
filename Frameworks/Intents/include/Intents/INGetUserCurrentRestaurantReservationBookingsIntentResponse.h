#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>
#import <Intents/INRestaurantReservationUserBooking.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INGetUserCurrentRestaurantReservationBookingsIntentResponseCode : NSInteger;
typedef enum INGetUserCurrentRestaurantReservationBookingsIntentResponseCode INGetUserCurrentRestaurantReservationBookingsIntentResponseCode;

/// What can become of a request to get user current restaurant reservation bookings.
enum INGetUserCurrentRestaurantReservationBookingsIntentResponseCode : NSInteger {
    /// It was done.
    INGetUserCurrentRestaurantReservationBookingsIntentResponseCodeSuccess,
    /// It failed.
    INGetUserCurrentRestaurantReservationBookingsIntentResponseCodeFailure,
    /// It failed: request unsatisfiable.
    INGetUserCurrentRestaurantReservationBookingsIntentResponseCodeFailureRequestUnsatisfiable,
    /// Nothing was said.
    INGetUserCurrentRestaurantReservationBookingsIntentResponseCodeUnspecified
};

/// The answer to a request to get user current restaurant reservation bookings.
API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INGetUserCurrentRestaurantReservationBookingsIntentResponse : INIntentResponse
/// Makes one from the given parts.
- (nonnull instancetype)initWithUserCurrentBookings:(nonnull NSArray<INRestaurantReservationUserBooking *> *)userCurrentBookings code:(INGetUserCurrentRestaurantReservationBookingsIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INGetUserCurrentRestaurantReservationBookingsIntentResponseCode code;
/// The user current bookings.
@property (copy, atomic) NSArray<INRestaurantReservationUserBooking *> * _Nonnull userCurrentBookings;
@end

#ifdef __cplusplus
}
#endif

#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>
#import <Intents/INRestaurantReservationUserBooking.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INGetUserCurrentRestaurantReservationBookingsIntentResponseCode : NSInteger;
typedef enum INGetUserCurrentRestaurantReservationBookingsIntentResponseCode INGetUserCurrentRestaurantReservationBookingsIntentResponseCode;

enum INGetUserCurrentRestaurantReservationBookingsIntentResponseCode : NSInteger {
    INGetUserCurrentRestaurantReservationBookingsIntentResponseCodeSuccess,
    INGetUserCurrentRestaurantReservationBookingsIntentResponseCodeFailure,
    INGetUserCurrentRestaurantReservationBookingsIntentResponseCodeFailureRequestUnsatisfiable,
    INGetUserCurrentRestaurantReservationBookingsIntentResponseCodeUnspecified
};

API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INGetUserCurrentRestaurantReservationBookingsIntentResponse : INIntentResponse
- (nonnull instancetype)initWithUserCurrentBookings:(nonnull NSArray<INRestaurantReservationUserBooking *> *)userCurrentBookings code:(INGetUserCurrentRestaurantReservationBookingsIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
@property (readonly, atomic) INGetUserCurrentRestaurantReservationBookingsIntentResponseCode code;
@property (copy, atomic) NSArray<INRestaurantReservationUserBooking *> * _Nonnull userCurrentBookings;
@end

#ifdef __cplusplus
}
#endif

#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>
#import <Intents/INRestaurantReservationBooking.h>
#import <Intents/INTermsAndConditions.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INGetAvailableRestaurantReservationBookingsIntentCode : NSInteger;
typedef enum INGetAvailableRestaurantReservationBookingsIntentCode INGetAvailableRestaurantReservationBookingsIntentCode;

enum INGetAvailableRestaurantReservationBookingsIntentCode : NSInteger {
    INGetAvailableRestaurantReservationBookingsIntentCodeSuccess,
    INGetAvailableRestaurantReservationBookingsIntentCodeFailure,
    INGetAvailableRestaurantReservationBookingsIntentCodeFailureRequestUnsatisfiable,
    INGetAvailableRestaurantReservationBookingsIntentCodeFailureRequestUnspecified
};

API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INGetAvailableRestaurantReservationBookingsIntentResponse : INIntentResponse
- (nonnull instancetype)initWithAvailableBookings:(nonnull NSArray<INRestaurantReservationBooking *> *)availableBookings code:(INGetAvailableRestaurantReservationBookingsIntentCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
@property (readonly, atomic) INGetAvailableRestaurantReservationBookingsIntentCode code;
@property (copy, atomic, nullable) NSString *localizedRestaurantDescriptionText;
@property (copy, atomic, nullable) NSString *localizedBookingAdvisementText;
@property (copy, atomic, nullable) INTermsAndConditions *termsAndConditions;
@property (readonly, atomic) NSArray<INRestaurantReservationBooking *> * _Nonnull availableBookings;
@end

#ifdef __cplusplus
}
#endif

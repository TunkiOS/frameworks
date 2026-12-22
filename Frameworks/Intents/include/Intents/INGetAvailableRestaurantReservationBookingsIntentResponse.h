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

/// What can become of a request to get available restaurant reservation bookings.
enum INGetAvailableRestaurantReservationBookingsIntentCode : NSInteger {
    /// It was done.
    INGetAvailableRestaurantReservationBookingsIntentCodeSuccess,
    /// It failed.
    INGetAvailableRestaurantReservationBookingsIntentCodeFailure,
    /// It failed: request unsatisfiable.
    INGetAvailableRestaurantReservationBookingsIntentCodeFailureRequestUnsatisfiable,
    /// It failed: request unspecified.
    INGetAvailableRestaurantReservationBookingsIntentCodeFailureRequestUnspecified
};

/// The answer to a request to get available restaurant reservation bookings.
API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INGetAvailableRestaurantReservationBookingsIntentResponse : INIntentResponse
/// Makes one from the given parts.
- (nonnull instancetype)initWithAvailableBookings:(nonnull NSArray<INRestaurantReservationBooking *> *)availableBookings code:(INGetAvailableRestaurantReservationBookingsIntentCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INGetAvailableRestaurantReservationBookingsIntentCode code;
/// The localized restaurant description text.
@property (copy, atomic, nullable) NSString *localizedRestaurantDescriptionText;
/// The localized booking advisement text.
@property (copy, atomic, nullable) NSString *localizedBookingAdvisementText;
/// The terms and conditions.
@property (copy, atomic, nullable) INTermsAndConditions *termsAndConditions;
/// The available bookings.
@property (readonly, atomic) NSArray<INRestaurantReservationBooking *> * _Nonnull availableBookings;
@end

#ifdef __cplusplus
}
#endif

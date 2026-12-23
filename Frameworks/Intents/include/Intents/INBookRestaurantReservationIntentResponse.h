#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>
#import <Intents/INRestaurantReservationUserBooking.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INBookRestaurantReservationIntentCode : NSInteger;
typedef enum INBookRestaurantReservationIntentCode INBookRestaurantReservationIntentCode;

/// What can become of a request to book restaurant reservation.
enum INBookRestaurantReservationIntentCode : NSInteger {
    /// It was done.
    INBookRestaurantReservationIntentCodeSuccess = 0,
    /// No.
    INBookRestaurantReservationIntentCodeDenied,
    /// It failed.
    INBookRestaurantReservationIntentCodeFailure,
    /// It failed, and the app has to be opened.
    INBookRestaurantReservationIntentCodeFailureRequiringAppLaunch,
    /// It failed, and the app has to be opened: must verify credentials.
    INBookRestaurantReservationIntentCodeFailureRequiringAppLaunchMustVerifyCredentials,
    /// It failed, and the app has to be opened: service temporarily unavailable.
    INBookRestaurantReservationIntentCodeFailureRequiringAppLaunchServiceTemporarilyUnavailable
};

/// The answer to a request to book restaurant reservation.
API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INBookRestaurantReservationIntentResponse : INIntentResponse
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INBookRestaurantReservationIntentCode)code userActivity:(nullable NSUserActivity *)userActivity;
/// What has become of the request.
@property (readonly, atomic) INBookRestaurantReservationIntentCode code;
/// The user booking.
@property (copy, atomic, nullable) INRestaurantReservationUserBooking *userBooking;
@end

#ifdef __cplusplus
}
#endif

#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>
#import <Intents/INRestaurantReservationUserBooking.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INBookRestaurantReservationIntentCode : NSInteger;
typedef enum INBookRestaurantReservationIntentCode INBookRestaurantReservationIntentCode;

enum INBookRestaurantReservationIntentCode : NSInteger {
    INBookRestaurantReservationIntentCodeSuccess = 0,
    INBookRestaurantReservationIntentCodeDenied,
    INBookRestaurantReservationIntentCodeFailure,
    INBookRestaurantReservationIntentCodeFailureRequiringAppLaunch,
    INBookRestaurantReservationIntentCodeFailureRequiringAppLaunchMustVerifyCredentials,
    INBookRestaurantReservationIntentCodeFailureRequiringAppLaunchServiceTemporarilyUnavailable
};

API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INBookRestaurantReservationIntentResponse : INIntentResponse
- (nonnull instancetype)initWithCode:(INBookRestaurantReservationIntentCode)code userActivity:(nullable NSUserActivity *)userActivity;
@property (readonly, atomic) INBookRestaurantReservationIntentCode code;
@property (copy, atomic, nullable) INRestaurantReservationUserBooking *userBooking;
@end

#ifdef __cplusplus
}
#endif

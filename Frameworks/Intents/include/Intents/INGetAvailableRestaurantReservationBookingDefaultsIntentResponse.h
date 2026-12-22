#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>
#import <Intents/INImage.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INGetAvailableRestaurantReservationBookingDefaultsIntentResponseCode : NSInteger;
typedef enum INGetAvailableRestaurantReservationBookingDefaultsIntentResponseCode INGetAvailableRestaurantReservationBookingDefaultsIntentResponseCode;

enum INGetAvailableRestaurantReservationBookingDefaultsIntentResponseCode : NSInteger {
    INGetAvailableRestaurantReservationBookingDefaultsIntentResponseCodeSuccess,
    INGetAvailableRestaurantReservationBookingDefaultsIntentResponseCodeFailure,
    INGetAvailableRestaurantReservationBookingDefaultsIntentResponseCodeUnspecified
};

API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INGetAvailableRestaurantReservationBookingDefaultsIntentResponse : INIntentResponse
@property (readonly, atomic) NSUInteger defaultPartySize;
@property (readonly, copy, atomic) NSDate * _Nonnull defaultBookingDate;
@property (copy, atomic, nullable) NSNumber *maximumPartySize;
@property (copy, atomic, nullable) NSNumber *minimumPartySize;
@property (copy, atomic) INImage * _Nonnull providerImage;
- (nonnull instancetype)initWithDefaultPartySize:(NSUInteger)defaultPartySize defaultBookingDate:(nonnull NSDate *)defaultBookingDate code:(INGetAvailableRestaurantReservationBookingDefaultsIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
@property (readonly, atomic) INGetAvailableRestaurantReservationBookingDefaultsIntentResponseCode code;
@end

#ifdef __cplusplus
}
#endif

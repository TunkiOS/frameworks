#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>
#import <Intents/INImage.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INGetAvailableRestaurantReservationBookingDefaultsIntentResponseCode : NSInteger;
typedef enum INGetAvailableRestaurantReservationBookingDefaultsIntentResponseCode INGetAvailableRestaurantReservationBookingDefaultsIntentResponseCode;

/// What can become of a request to get available restaurant reservation booking defaults.
enum INGetAvailableRestaurantReservationBookingDefaultsIntentResponseCode : NSInteger {
    /// It was done.
    INGetAvailableRestaurantReservationBookingDefaultsIntentResponseCodeSuccess,
    /// It failed.
    INGetAvailableRestaurantReservationBookingDefaultsIntentResponseCodeFailure,
    /// Nothing was said.
    INGetAvailableRestaurantReservationBookingDefaultsIntentResponseCodeUnspecified
};

/// The answer to a request to get available restaurant reservation booking defaults.
API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INGetAvailableRestaurantReservationBookingDefaultsIntentResponse : INIntentResponse
/// The default party size.
@property (readonly, atomic) NSUInteger defaultPartySize;
/// The default booking date.
@property (readonly, copy, atomic) NSDate * _Nonnull defaultBookingDate;
/// The maximum party size.
@property (copy, atomic, nullable) NSNumber *maximumPartySize;
/// The minimum party size.
@property (copy, atomic, nullable) NSNumber *minimumPartySize;
/// Who offers it, as an image.
@property (copy, atomic) INImage * _Nonnull providerImage;
/// Makes one from the given parts.
- (nonnull instancetype)initWithDefaultPartySize:(NSUInteger)defaultPartySize defaultBookingDate:(nonnull NSDate *)defaultBookingDate code:(INGetAvailableRestaurantReservationBookingDefaultsIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INGetAvailableRestaurantReservationBookingDefaultsIntentResponseCode code;
@end

#ifdef __cplusplus
}
#endif

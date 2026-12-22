#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>
#import <Intents/INRestaurantGuest.h>
#import <Intents/INRestaurantGuestDisplayPreferences.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INGetRestaurantGuestIntentResponseCode : NSInteger;
typedef enum INGetRestaurantGuestIntentResponseCode INGetRestaurantGuestIntentResponseCode;

/// What can become of a request to get restaurant guest.
enum INGetRestaurantGuestIntentResponseCode : NSInteger {
    /// It was done.
    INGetRestaurantGuestIntentResponseCodeSuccess,
    /// It failed.
    INGetRestaurantGuestIntentResponseCodeFailure
};

/// The answer to a request to get restaurant guest.
API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INGetRestaurantGuestIntentResponse : INIntentResponse
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INGetRestaurantGuestIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// The guest.
@property (copy, atomic, nullable) INRestaurantGuest *guest;
/// The guest display preferences.
@property (copy, atomic, nullable) INRestaurantGuestDisplayPreferences *guestDisplayPreferences;
/// What has become of the request.
@property (readonly, atomic) INGetRestaurantGuestIntentResponseCode code;
@end

#ifdef __cplusplus
}
#endif

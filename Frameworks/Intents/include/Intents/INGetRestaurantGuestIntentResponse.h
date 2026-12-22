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

enum INGetRestaurantGuestIntentResponseCode : NSInteger {
    INGetRestaurantGuestIntentResponseCodeSuccess,
    INGetRestaurantGuestIntentResponseCodeFailure
};

API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INGetRestaurantGuestIntentResponse : INIntentResponse
- (nonnull instancetype)initWithCode:(INGetRestaurantGuestIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
@property (copy, atomic, nullable) INRestaurantGuest *guest;
@property (copy, atomic, nullable) INRestaurantGuestDisplayPreferences *guestDisplayPreferences;
@property (readonly, atomic) INGetRestaurantGuestIntentResponseCode code;
@end

#ifdef __cplusplus
}
#endif

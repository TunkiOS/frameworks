#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A request to get restaurant guest.
API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INGetRestaurantGuestIntent : INIntent
@end

@class INGetRestaurantGuestIntentResponse;

/// Something that can get restaurant guest.
API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol INGetRestaurantGuestIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleGetRestaurantGuest:(nonnull INGetRestaurantGuestIntent *)intent completion:(nonnull void (^)(INGetRestaurantGuestIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(getRestaurantGuest:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmGetRestaurantGuest:(nonnull INGetRestaurantGuestIntent *)guestIntent completion:(nonnull void (^)(INGetRestaurantGuestIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(getRestaurantGuest:completion:)")));
@end

#ifdef __cplusplus
}
#endif

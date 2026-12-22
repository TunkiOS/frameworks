#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INGetRideStatusIntent : INIntent
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
@end

@class INGetRideStatusIntentResponse;
@protocol INGetRideStatusIntentResponseObserver;

API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@protocol INGetRideStatusIntentHandling <NSObject>
- (void)handleGetRideStatus:(nonnull INGetRideStatusIntent *)intent completion:(nonnull void (^)(INGetRideStatusIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
- (void)startSendingUpdatesForGetRideStatus:(nonnull INGetRideStatusIntent *)intent toObserver:(nonnull id<INGetRideStatusIntentResponseObserver>)observer __attribute__((swift_name("startSendingUpdates(for:to:)")));
- (void)stopSendingUpdatesForGetRideStatus:(nonnull INGetRideStatusIntent *)intent __attribute__((swift_name("stopSendingUpdates(for:)")));
@optional
- (void)confirmGetRideStatus:(nonnull INGetRideStatusIntent *)intent completion:(nonnull void (^)(INGetRideStatusIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
@end

API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@protocol INGetRideStatusIntentResponseObserver <NSObject>
- (void)getRideStatusResponseDidUpdate:(nonnull INGetRideStatusIntentResponse *)response __attribute__((swift_name("didUpdate(getRideStatus:)")));
@end

#ifdef __cplusplus
}
#endif

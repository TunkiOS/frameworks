#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A request to get ride status.
API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INGetRideStatusIntent : INIntent
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
@end

@class INGetRideStatusIntentResponse;
@protocol INGetRideStatusIntentResponseObserver;

/// Something that can get ride status.
API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@protocol INGetRideStatusIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleGetRideStatus:(nonnull INGetRideStatusIntent *)intent completion:(nonnull void (^)(INGetRideStatusIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
/// Starts to tell an observer when the answer changes.
- (void)startSendingUpdatesForGetRideStatus:(nonnull INGetRideStatusIntent *)intent toObserver:(nonnull id<INGetRideStatusIntentResponseObserver>)observer __attribute__((swift_name("startSendingUpdates(for:to:)")));
/// Stops telling when the answer changes.
- (void)stopSendingUpdatesForGetRideStatus:(nonnull INGetRideStatusIntent *)intent __attribute__((swift_name("stopSendingUpdates(for:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmGetRideStatus:(nonnull INGetRideStatusIntent *)intent completion:(nonnull void (^)(INGetRideStatusIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
@end

/// Is told when the answer to a request to get ride status has changed.
API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@protocol INGetRideStatusIntentResponseObserver <NSObject>
/// The answer has changed.
- (void)getRideStatusResponseDidUpdate:(nonnull INGetRideStatusIntentResponse *)response __attribute__((swift_name("didUpdate(getRideStatus:)")));
@end

#ifdef __cplusplus
}
#endif

#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, macos, tvos)
@interface INCancelRideIntent : INIntent
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithRideIdentifier:(nonnull NSString *)rideIdentifier __attribute__((objc_designated_initializer));
@property (readonly, copy, atomic) NSString * _Nonnull rideIdentifier;
@end

@class INCancelRideIntentResponse;

API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol INCancelRideIntentHandling <NSObject>
- (void)handleCancelRide:(nonnull INCancelRideIntent *)intent completion:(nonnull void (^)(INCancelRideIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(cancelRide:completion:)")));
@optional
- (void)confirmCancelRide:(nonnull INCancelRideIntent *)intent completion:(nonnull void (^)(INCancelRideIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(cancelRide:completion:)")));
@end

#ifdef __cplusplus
}
#endif

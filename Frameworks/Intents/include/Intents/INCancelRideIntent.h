#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A request to cancel ride.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, macos, tvos)
@interface INCancelRideIntent : INIntent
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes one with its ride identifier.
- (nonnull instancetype)initWithRideIdentifier:(nonnull NSString *)rideIdentifier __attribute__((objc_designated_initializer));
/// The ride identifier.
@property (readonly, copy, atomic) NSString * _Nonnull rideIdentifier;
@end

@class INCancelRideIntentResponse;

/// Something that can cancel ride.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol INCancelRideIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleCancelRide:(nonnull INCancelRideIntent *)intent completion:(nonnull void (^)(INCancelRideIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(cancelRide:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmCancelRide:(nonnull INCancelRideIntent *)intent completion:(nonnull void (^)(INCancelRideIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(cancelRide:completion:)")));
@end

#ifdef __cplusplus
}
#endif

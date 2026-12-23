#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>

@class CLPlacemark;
@class INDateComponentsRange;
@class INDateComponentsRangeResolutionResult;
@class INIntegerResolutionResult;
@class INPaymentMethod;
@class INPlacemarkResolutionResult;
@class INSpeakableString;
@class INSpeakableStringResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

/// A request to request ride.
API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INRequestRideIntent : INIntent
/// Makes one from the given parts.
- (nonnull instancetype)initWithPickupLocation:(nullable CLPlacemark *)pickupLocation dropOffLocation:(nullable CLPlacemark *)dropOffLocation rideOptionName:(nullable INSpeakableString *)rideOptionName partySize:(nullable NSNumber *)partySize paymentMethod:(nullable INPaymentMethod *)paymentMethod scheduledPickupTime:(nullable INDateComponentsRange *)scheduledPickupTime __attribute__((objc_designated_initializer)) __attribute__((swift_private)) API_AVAILABLE(ios(10.3), watchos(3.2));
/// The pickup location.
@property (readonly, copy, atomic, nullable) CLPlacemark *pickupLocation;
/// The drop off location.
@property (readonly, copy, atomic, nullable) CLPlacemark *dropOffLocation;
/// The ride option name.
@property (readonly, copy, atomic, nullable) INSpeakableString *rideOptionName;
/// How many people there are.
@property (readonly, copy, atomic, nullable) NSNumber *partySize __attribute__((swift_private));
/// The payment method.
@property (readonly, copy, atomic, nullable) INPaymentMethod *paymentMethod;
/// The scheduled pickup time.
@property (readonly, copy, atomic, nullable) INDateComponentsRange *scheduledPickupTime API_AVAILABLE(ios(10.3));
@end

@class INRequestRideIntentResponse;

/// Something that can request ride.
API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@protocol INRequestRideIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleRequestRide:(nonnull INRequestRideIntent *)intent completion:(nonnull void (^)(INRequestRideIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmRequestRide:(nonnull INRequestRideIntent *)intent completion:(nonnull void (^)(INRequestRideIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
/// Looks at the pickup location, and calls the block with what the app makes of it.
- (void)resolvePickupLocationForRequestRide:(nonnull INRequestRideIntent *)intent withCompletion:(nonnull void (^)(INPlacemarkResolutionResult * _Nonnull))completion __attribute__((swift_name("resolvePickupLocation(for:with:)")));
/// Looks at the drop off location, and calls the block with what the app makes of it.
- (void)resolveDropOffLocationForRequestRide:(nonnull INRequestRideIntent *)intent withCompletion:(nonnull void (^)(INPlacemarkResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveDropOffLocation(for:with:)")));
/// Looks at the ride option name, and calls the block with what the app makes of it.
- (void)resolveRideOptionNameForRequestRide:(nonnull INRequestRideIntent *)intent withCompletion:(nonnull void (^)(INSpeakableStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveRideOptionName(for:with:)")));
/// Looks at the party size, and calls the block with what the app makes of it.
- (void)resolvePartySizeForRequestRide:(nonnull INRequestRideIntent *)intent withCompletion:(nonnull void (^)(INIntegerResolutionResult * _Nonnull))completion __attribute__((swift_name("resolvePartySize(for:with:)")));
/// Looks at the scheduled pickup time, and calls the block with what the app makes of it.
- (void)resolveScheduledPickupTimeForRequestRide:(nonnull INRequestRideIntent *)intent withCompletion:(nonnull void (^)(INDateComponentsRangeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveScheduledPickupTime(for:with:)"))) API_AVAILABLE(ios(10.3));
@end

#ifdef __cplusplus
}
#endif

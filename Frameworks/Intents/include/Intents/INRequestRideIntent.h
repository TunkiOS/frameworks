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

API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INRequestRideIntent : INIntent
- (nonnull instancetype)initWithPickupLocation:(nullable CLPlacemark *)pickupLocation dropOffLocation:(nullable CLPlacemark *)dropOffLocation rideOptionName:(nullable INSpeakableString *)rideOptionName partySize:(nullable NSNumber *)partySize paymentMethod:(nullable INPaymentMethod *)paymentMethod scheduledPickupTime:(nullable INDateComponentsRange *)scheduledPickupTime __attribute__((objc_designated_initializer)) __attribute__((swift_private)) API_AVAILABLE(ios(10.3), watchos(3.2));
@property (readonly, copy, atomic, nullable) CLPlacemark *pickupLocation;
@property (readonly, copy, atomic, nullable) CLPlacemark *dropOffLocation;
@property (readonly, copy, atomic, nullable) INSpeakableString *rideOptionName;
@property (readonly, copy, atomic, nullable) NSNumber *partySize __attribute__((swift_private));
@property (readonly, copy, atomic, nullable) INPaymentMethod *paymentMethod;
@property (readonly, copy, atomic, nullable) INDateComponentsRange *scheduledPickupTime API_AVAILABLE(ios(10.3));
@end

@class INRequestRideIntentResponse;

API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@protocol INRequestRideIntentHandling <NSObject>
- (void)handleRequestRide:(nonnull INRequestRideIntent *)intent completion:(nonnull void (^)(INRequestRideIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
- (void)confirmRequestRide:(nonnull INRequestRideIntent *)intent completion:(nonnull void (^)(INRequestRideIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
- (void)resolvePickupLocationForRequestRide:(nonnull INRequestRideIntent *)intent withCompletion:(nonnull void (^)(INPlacemarkResolutionResult * _Nonnull))completion __attribute__((swift_name("resolvePickupLocation(for:with:)")));
- (void)resolveDropOffLocationForRequestRide:(nonnull INRequestRideIntent *)intent withCompletion:(nonnull void (^)(INPlacemarkResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveDropOffLocation(for:with:)")));
- (void)resolveRideOptionNameForRequestRide:(nonnull INRequestRideIntent *)intent withCompletion:(nonnull void (^)(INSpeakableStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveRideOptionName(for:with:)")));
- (void)resolvePartySizeForRequestRide:(nonnull INRequestRideIntent *)intent withCompletion:(nonnull void (^)(INIntegerResolutionResult * _Nonnull))completion __attribute__((swift_name("resolvePartySize(for:with:)")));
- (void)resolveScheduledPickupTimeForRequestRide:(nonnull INRequestRideIntent *)intent withCompletion:(nonnull void (^)(INDateComponentsRangeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveScheduledPickupTime(for:with:)"))) API_AVAILABLE(ios(10.3));
@end

#ifdef __cplusplus
}
#endif

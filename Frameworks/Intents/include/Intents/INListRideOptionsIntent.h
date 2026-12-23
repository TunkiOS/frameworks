#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>

@class CLPlacemark;
@class INPlacemarkResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

/// A request to list ride options.
API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INListRideOptionsIntent : INIntent
/// Makes one from the given parts.
- (nonnull instancetype)initWithPickupLocation:(nullable CLPlacemark *)pickupLocation dropOffLocation:(nullable CLPlacemark *)dropOffLocation __attribute__((objc_designated_initializer));
/// The pickup location.
@property (readonly, copy, atomic, nullable) CLPlacemark *pickupLocation;
/// The drop off location.
@property (readonly, copy, atomic, nullable) CLPlacemark *dropOffLocation;
@end

@class INListRideOptionsIntentResponse;

/// Something that can list ride options.
API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@protocol INListRideOptionsIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleListRideOptions:(nonnull INListRideOptionsIntent *)intent completion:(nonnull void (^)(INListRideOptionsIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmListRideOptions:(nonnull INListRideOptionsIntent *)intent completion:(nonnull void (^)(INListRideOptionsIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
/// Looks at the pickup location, and calls the block with what the app makes of it.
- (void)resolvePickupLocationForListRideOptions:(nonnull INListRideOptionsIntent *)intent withCompletion:(nonnull void (^)(INPlacemarkResolutionResult * _Nonnull))completion __attribute__((swift_name("resolvePickupLocation(for:with:)")));
/// Looks at the drop off location, and calls the block with what the app makes of it.
- (void)resolveDropOffLocationForListRideOptions:(nonnull INListRideOptionsIntent *)intent withCompletion:(nonnull void (^)(INPlacemarkResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveDropOffLocation(for:with:)")));
@end

#ifdef __cplusplus
}
#endif

#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>

@class CLPlacemark;
@class INPlacemarkResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INListRideOptionsIntent : INIntent
- (nonnull instancetype)initWithPickupLocation:(nullable CLPlacemark *)pickupLocation dropOffLocation:(nullable CLPlacemark *)dropOffLocation __attribute__((objc_designated_initializer));
@property (readonly, copy, atomic, nullable) CLPlacemark *pickupLocation;
@property (readonly, copy, atomic, nullable) CLPlacemark *dropOffLocation;
@end

@class INListRideOptionsIntentResponse;

API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@protocol INListRideOptionsIntentHandling <NSObject>
- (void)handleListRideOptions:(nonnull INListRideOptionsIntent *)intent completion:(nonnull void (^)(INListRideOptionsIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
- (void)confirmListRideOptions:(nonnull INListRideOptionsIntent *)intent completion:(nonnull void (^)(INListRideOptionsIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
- (void)resolvePickupLocationForListRideOptions:(nonnull INListRideOptionsIntent *)intent withCompletion:(nonnull void (^)(INPlacemarkResolutionResult * _Nonnull))completion __attribute__((swift_name("resolvePickupLocation(for:with:)")));
- (void)resolveDropOffLocationForListRideOptions:(nonnull INListRideOptionsIntent *)intent withCompletion:(nonnull void (^)(INPlacemarkResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveDropOffLocation(for:with:)")));
@end

#ifdef __cplusplus
}
#endif

#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A request to list cars.
API_AVAILABLE(ios(14.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos)
@interface INListCarsIntent : INIntent
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
@end

@class INListCarsIntentResponse;

/// Something that can list cars.
API_AVAILABLE(ios(14.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos)
@protocol INListCarsIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleListCars:(nonnull INListCarsIntent *)intent completion:(nonnull void (^)(INListCarsIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmListCars:(nonnull INListCarsIntent *)intent completion:(nonnull void (^)(INListCarsIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
@end

#ifdef __cplusplus
}
#endif

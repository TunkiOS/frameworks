#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(14.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos)
@interface INListCarsIntent : INIntent
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
@end

@class INListCarsIntentResponse;

API_AVAILABLE(ios(14.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos)
@protocol INListCarsIntentHandling <NSObject>
- (void)handleListCars:(nonnull INListCarsIntent *)intent completion:(nonnull void (^)(INListCarsIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
- (void)confirmListCars:(nonnull INListCarsIntent *)intent completion:(nonnull void (^)(INListCarsIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
@end

#ifdef __cplusplus
}
#endif

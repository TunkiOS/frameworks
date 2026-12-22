#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>

@class INSpeakableString;
@class INSpeakableStringResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.3), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INGetCarPowerLevelStatusIntent : INIntent
- (nonnull instancetype)initWithCarName:(nullable INSpeakableString *)carName __attribute__((objc_designated_initializer));
@property (readonly, copy, atomic, nullable) INSpeakableString *carName;
@end

@class INGetCarPowerLevelStatusIntentResponse;
@protocol INGetCarPowerLevelStatusIntentResponseObserver;

API_AVAILABLE(ios(10.3), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@protocol INGetCarPowerLevelStatusIntentHandling <NSObject>
- (void)handleGetCarPowerLevelStatus:(nonnull INGetCarPowerLevelStatusIntent *)intent completion:(nonnull void (^)(INGetCarPowerLevelStatusIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
- (void)startSendingUpdatesForGetCarPowerLevelStatus:(nonnull INGetCarPowerLevelStatusIntent *)intent toObserver:(nonnull id<INGetCarPowerLevelStatusIntentResponseObserver>)observer __attribute__((swift_name("startSendingUpdates(for:to:)"))) API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, macos, tvos);
- (void)stopSendingUpdatesForGetCarPowerLevelStatus:(nonnull INGetCarPowerLevelStatusIntent *)intent __attribute__((swift_name("stopSendingUpdates(for:)"))) API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, macos, tvos);
- (void)confirmGetCarPowerLevelStatus:(nonnull INGetCarPowerLevelStatusIntent *)intent completion:(nonnull void (^)(INGetCarPowerLevelStatusIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
- (void)resolveCarNameForGetCarPowerLevelStatus:(nonnull INGetCarPowerLevelStatusIntent *)intent withCompletion:(nonnull void (^)(INSpeakableStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveCarName(for:with:)")));
@end

API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol INGetCarPowerLevelStatusIntentResponseObserver <NSObject>
- (void)getCarPowerLevelStatusResponseDidUpdate:(nonnull INGetCarPowerLevelStatusIntentResponse *)response __attribute__((swift_name("didUpdate(getCarPowerLevelStatus:)")));
@end

#ifdef __cplusplus
}
#endif

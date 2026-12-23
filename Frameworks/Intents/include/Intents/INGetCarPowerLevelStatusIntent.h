#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>

@class INSpeakableString;
@class INSpeakableStringResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

/// A request to get car power level status.
API_AVAILABLE(ios(10.3), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INGetCarPowerLevelStatusIntent : INIntent
/// Makes one with its car name.
- (nonnull instancetype)initWithCarName:(nullable INSpeakableString *)carName __attribute__((objc_designated_initializer));
/// The car name.
@property (readonly, copy, atomic, nullable) INSpeakableString *carName;
@end

@class INGetCarPowerLevelStatusIntentResponse;
@protocol INGetCarPowerLevelStatusIntentResponseObserver;

/// Something that can get car power level status.
API_AVAILABLE(ios(10.3), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@protocol INGetCarPowerLevelStatusIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleGetCarPowerLevelStatus:(nonnull INGetCarPowerLevelStatusIntent *)intent completion:(nonnull void (^)(INGetCarPowerLevelStatusIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
/// Starts to tell an observer when the answer changes.
- (void)startSendingUpdatesForGetCarPowerLevelStatus:(nonnull INGetCarPowerLevelStatusIntent *)intent toObserver:(nonnull id<INGetCarPowerLevelStatusIntentResponseObserver>)observer __attribute__((swift_name("startSendingUpdates(for:to:)"))) API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, macos, tvos);
/// Stops telling when the answer changes.
- (void)stopSendingUpdatesForGetCarPowerLevelStatus:(nonnull INGetCarPowerLevelStatusIntent *)intent __attribute__((swift_name("stopSendingUpdates(for:)"))) API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, macos, tvos);
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmGetCarPowerLevelStatus:(nonnull INGetCarPowerLevelStatusIntent *)intent completion:(nonnull void (^)(INGetCarPowerLevelStatusIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
/// Looks at the car name, and calls the block with what the app makes of it.
- (void)resolveCarNameForGetCarPowerLevelStatus:(nonnull INGetCarPowerLevelStatusIntent *)intent withCompletion:(nonnull void (^)(INSpeakableStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveCarName(for:with:)")));
@end

/// Is told when the answer to a request to get car power level status has changed.
API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol INGetCarPowerLevelStatusIntentResponseObserver <NSObject>
/// The answer has changed.
- (void)getCarPowerLevelStatusResponseDidUpdate:(nonnull INGetCarPowerLevelStatusIntentResponse *)response __attribute__((swift_name("didUpdate(getCarPowerLevelStatus:)")));
@end

#ifdef __cplusplus
}
#endif

#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INCarSeat.h>
#import <Intents/INRelativeSetting.h>

@class INBooleanResolutionResult;
@class INCarSeatResolutionResult;
@class INIntegerResolutionResult;
@class INRelativeSettingResolutionResult;
@class INSpeakableString;
@class INSpeakableStringResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INSetSeatSettingsInCarIntent : INIntent
- (nonnull instancetype)initWithEnableHeating:(nullable NSNumber *)enableHeating enableCooling:(nullable NSNumber *)enableCooling enableMassage:(nullable NSNumber *)enableMassage seat:(INCarSeat)seat level:(nullable NSNumber *)level relativeLevelSetting:(INRelativeSetting)relativeLevelSetting carName:(nullable INSpeakableString *)carName __attribute__((objc_designated_initializer)) __attribute__((swift_private)) API_AVAILABLE(ios(12.0));
@property (readonly, copy, atomic, nullable) NSNumber *enableHeating __attribute__((swift_private));
@property (readonly, copy, atomic, nullable) NSNumber *enableCooling __attribute__((swift_private));
@property (readonly, copy, atomic, nullable) NSNumber *enableMassage __attribute__((swift_private));
@property (readonly, assign, atomic) INCarSeat seat;
@property (readonly, copy, atomic, nullable) NSNumber *level __attribute__((swift_private));
@property (readonly, assign, atomic) INRelativeSetting relativeLevelSetting;
@property (readonly, copy, atomic, nullable) INSpeakableString *carName API_AVAILABLE(ios(12.0));
@end

@class INSetSeatSettingsInCarIntentResponse;

API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol INSetSeatSettingsInCarIntentHandling <NSObject>
- (void)handleSetSeatSettingsInCar:(nonnull INSetSeatSettingsInCarIntent *)intent completion:(nonnull void (^)(INSetSeatSettingsInCarIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
- (void)confirmSetSeatSettingsInCar:(nonnull INSetSeatSettingsInCarIntent *)intent completion:(nonnull void (^)(INSetSeatSettingsInCarIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
- (void)resolveEnableHeatingForSetSeatSettingsInCar:(nonnull INSetSeatSettingsInCarIntent *)intent withCompletion:(nonnull void (^)(INBooleanResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveEnableHeating(for:with:)")));
- (void)resolveEnableCoolingForSetSeatSettingsInCar:(nonnull INSetSeatSettingsInCarIntent *)intent withCompletion:(nonnull void (^)(INBooleanResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveEnableCooling(for:with:)")));
- (void)resolveEnableMassageForSetSeatSettingsInCar:(nonnull INSetSeatSettingsInCarIntent *)intent withCompletion:(nonnull void (^)(INBooleanResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveEnableMassage(for:with:)")));
- (void)resolveSeatForSetSeatSettingsInCar:(nonnull INSetSeatSettingsInCarIntent *)intent withCompletion:(nonnull void (^)(INCarSeatResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveSeat(for:with:)")));
- (void)resolveLevelForSetSeatSettingsInCar:(nonnull INSetSeatSettingsInCarIntent *)intent withCompletion:(nonnull void (^)(INIntegerResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveLevel(for:with:)")));
- (void)resolveRelativeLevelSettingForSetSeatSettingsInCar:(nonnull INSetSeatSettingsInCarIntent *)intent withCompletion:(nonnull void (^)(INRelativeSettingResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveRelativeLevelSetting(for:with:)")));
- (void)resolveCarNameForSetSeatSettingsInCar:(nonnull INSetSeatSettingsInCarIntent *)intent withCompletion:(nonnull void (^)(INSpeakableStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveCarName(for:with:)"))) API_AVAILABLE(ios(12.0));
@end

#ifdef __cplusplus
}
#endif

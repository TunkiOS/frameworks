#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INCarAirCirculationMode.h>
#import <Intents/INCarSeat.h>
#import <Intents/INRelativeSetting.h>

@class INBooleanResolutionResult;
@class INCarAirCirculationModeResolutionResult;
@class INCarSeatResolutionResult;
@class INDoubleResolutionResult;
@class INIntegerResolutionResult;
@class INRelativeSettingResolutionResult;
@class INSpeakableString;
@class INSpeakableStringResolutionResult;
@class INTemperatureResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INSetClimateSettingsInCarIntent : INIntent
- (nonnull instancetype)initWithEnableFan:(nullable NSNumber *)enableFan enableAirConditioner:(nullable NSNumber *)enableAirConditioner enableClimateControl:(nullable NSNumber *)enableClimateControl enableAutoMode:(nullable NSNumber *)enableAutoMode airCirculationMode:(INCarAirCirculationMode)airCirculationMode fanSpeedIndex:(nullable NSNumber *)fanSpeedIndex fanSpeedPercentage:(nullable NSNumber *)fanSpeedPercentage relativeFanSpeedSetting:(INRelativeSetting)relativeFanSpeedSetting temperature:(nullable NSMeasurement<NSUnitTemperature *> *)temperature relativeTemperatureSetting:(INRelativeSetting)relativeTemperatureSetting climateZone:(INCarSeat)climateZone carName:(nullable INSpeakableString *)carName __attribute__((objc_designated_initializer)) __attribute__((swift_private)) API_AVAILABLE(ios(12.0));
@property (readonly, copy, atomic, nullable) NSNumber *enableFan __attribute__((swift_private));
@property (readonly, copy, atomic, nullable) NSNumber *enableAirConditioner __attribute__((swift_private));
@property (readonly, copy, atomic, nullable) NSNumber *enableClimateControl __attribute__((swift_private));
@property (readonly, copy, atomic, nullable) NSNumber *enableAutoMode __attribute__((swift_private));
@property (readonly, assign, atomic) INCarAirCirculationMode airCirculationMode;
@property (readonly, copy, atomic, nullable) NSNumber *fanSpeedIndex __attribute__((swift_private));
@property (readonly, copy, atomic, nullable) NSNumber *fanSpeedPercentage __attribute__((swift_private));
@property (readonly, assign, atomic) INRelativeSetting relativeFanSpeedSetting;
@property (readonly, copy, atomic, nullable) NSMeasurement<NSUnitTemperature *> *temperature;
@property (readonly, assign, atomic) INRelativeSetting relativeTemperatureSetting;
@property (readonly, assign, atomic) INCarSeat climateZone;
@property (readonly, copy, atomic, nullable) INSpeakableString *carName API_AVAILABLE(ios(12.0));
@end

@class INSetClimateSettingsInCarIntentResponse;

API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol INSetClimateSettingsInCarIntentHandling <NSObject>
- (void)handleSetClimateSettingsInCar:(nonnull INSetClimateSettingsInCarIntent *)intent completion:(nonnull void (^)(INSetClimateSettingsInCarIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
- (void)confirmSetClimateSettingsInCar:(nonnull INSetClimateSettingsInCarIntent *)intent completion:(nonnull void (^)(INSetClimateSettingsInCarIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
- (void)resolveEnableFanForSetClimateSettingsInCar:(nonnull INSetClimateSettingsInCarIntent *)intent withCompletion:(nonnull void (^)(INBooleanResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveEnableFan(for:with:)")));
- (void)resolveEnableAirConditionerForSetClimateSettingsInCar:(nonnull INSetClimateSettingsInCarIntent *)intent withCompletion:(nonnull void (^)(INBooleanResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveEnableAirConditioner(for:with:)")));
- (void)resolveEnableClimateControlForSetClimateSettingsInCar:(nonnull INSetClimateSettingsInCarIntent *)intent withCompletion:(nonnull void (^)(INBooleanResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveEnableClimateControl(for:with:)")));
- (void)resolveEnableAutoModeForSetClimateSettingsInCar:(nonnull INSetClimateSettingsInCarIntent *)intent withCompletion:(nonnull void (^)(INBooleanResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveEnableAutoMode(for:with:)")));
- (void)resolveAirCirculationModeForSetClimateSettingsInCar:(nonnull INSetClimateSettingsInCarIntent *)intent withCompletion:(nonnull void (^)(INCarAirCirculationModeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveAirCirculationMode(for:with:)")));
- (void)resolveFanSpeedIndexForSetClimateSettingsInCar:(nonnull INSetClimateSettingsInCarIntent *)intent withCompletion:(nonnull void (^)(INIntegerResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveFanSpeedIndex(for:with:)")));
- (void)resolveFanSpeedPercentageForSetClimateSettingsInCar:(nonnull INSetClimateSettingsInCarIntent *)intent withCompletion:(nonnull void (^)(INDoubleResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveFanSpeedPercentage(for:with:)")));
- (void)resolveRelativeFanSpeedSettingForSetClimateSettingsInCar:(nonnull INSetClimateSettingsInCarIntent *)intent withCompletion:(nonnull void (^)(INRelativeSettingResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveRelativeFanSpeedSetting(for:with:)")));
- (void)resolveTemperatureForSetClimateSettingsInCar:(nonnull INSetClimateSettingsInCarIntent *)intent withCompletion:(nonnull void (^)(INTemperatureResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveTemperature(for:with:)")));
- (void)resolveRelativeTemperatureSettingForSetClimateSettingsInCar:(nonnull INSetClimateSettingsInCarIntent *)intent withCompletion:(nonnull void (^)(INRelativeSettingResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveRelativeTemperatureSetting(for:with:)")));
- (void)resolveClimateZoneForSetClimateSettingsInCar:(nonnull INSetClimateSettingsInCarIntent *)intent withCompletion:(nonnull void (^)(INCarSeatResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveClimateZone(for:with:)")));
- (void)resolveCarNameForSetClimateSettingsInCar:(nonnull INSetClimateSettingsInCarIntent *)intent withCompletion:(nonnull void (^)(INSpeakableStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveCarName(for:with:)"))) API_AVAILABLE(ios(12.0));
@end

#ifdef __cplusplus
}
#endif

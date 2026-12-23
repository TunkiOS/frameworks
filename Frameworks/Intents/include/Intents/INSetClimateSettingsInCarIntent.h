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

/// A request to set climate settings in car.
API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INSetClimateSettingsInCarIntent : INIntent
/// Makes one from the given parts.
- (nonnull instancetype)initWithEnableFan:(nullable NSNumber *)enableFan enableAirConditioner:(nullable NSNumber *)enableAirConditioner enableClimateControl:(nullable NSNumber *)enableClimateControl enableAutoMode:(nullable NSNumber *)enableAutoMode airCirculationMode:(INCarAirCirculationMode)airCirculationMode fanSpeedIndex:(nullable NSNumber *)fanSpeedIndex fanSpeedPercentage:(nullable NSNumber *)fanSpeedPercentage relativeFanSpeedSetting:(INRelativeSetting)relativeFanSpeedSetting temperature:(nullable NSMeasurement<NSUnitTemperature *> *)temperature relativeTemperatureSetting:(INRelativeSetting)relativeTemperatureSetting climateZone:(INCarSeat)climateZone carName:(nullable INSpeakableString *)carName __attribute__((objc_designated_initializer)) __attribute__((swift_private)) API_AVAILABLE(ios(12.0));
/// Whether the fan is to be on.
@property (readonly, copy, atomic, nullable) NSNumber *enableFan __attribute__((swift_private));
/// Whether the air conditioner is to be on.
@property (readonly, copy, atomic, nullable) NSNumber *enableAirConditioner __attribute__((swift_private));
/// Whether the climate control is to be on.
@property (readonly, copy, atomic, nullable) NSNumber *enableClimateControl __attribute__((swift_private));
/// Whether the auto mode is to be on.
@property (readonly, copy, atomic, nullable) NSNumber *enableAutoMode __attribute__((swift_private));
/// The air circulation mode.
@property (readonly, assign, atomic) INCarAirCirculationMode airCirculationMode;
/// The fan speed index.
@property (readonly, copy, atomic, nullable) NSNumber *fanSpeedIndex __attribute__((swift_private));
/// The fan speed percentage.
@property (readonly, copy, atomic, nullable) NSNumber *fanSpeedPercentage __attribute__((swift_private));
/// The relative fan speed setting.
@property (readonly, assign, atomic) INRelativeSetting relativeFanSpeedSetting;
/// The temperature.
@property (readonly, copy, atomic, nullable) NSMeasurement<NSUnitTemperature *> *temperature;
/// The relative temperature setting.
@property (readonly, assign, atomic) INRelativeSetting relativeTemperatureSetting;
/// The climate zone.
@property (readonly, assign, atomic) INCarSeat climateZone;
/// The car name.
@property (readonly, copy, atomic, nullable) INSpeakableString *carName API_AVAILABLE(ios(12.0));
@end

@class INSetClimateSettingsInCarIntentResponse;

/// Something that can set climate settings in car.
API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol INSetClimateSettingsInCarIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleSetClimateSettingsInCar:(nonnull INSetClimateSettingsInCarIntent *)intent completion:(nonnull void (^)(INSetClimateSettingsInCarIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmSetClimateSettingsInCar:(nonnull INSetClimateSettingsInCarIntent *)intent completion:(nonnull void (^)(INSetClimateSettingsInCarIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
/// Looks at the enable fan, and calls the block with what the app makes of it.
- (void)resolveEnableFanForSetClimateSettingsInCar:(nonnull INSetClimateSettingsInCarIntent *)intent withCompletion:(nonnull void (^)(INBooleanResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveEnableFan(for:with:)")));
/// Looks at the enable air conditioner, and calls the block with what the app makes of it.
- (void)resolveEnableAirConditionerForSetClimateSettingsInCar:(nonnull INSetClimateSettingsInCarIntent *)intent withCompletion:(nonnull void (^)(INBooleanResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveEnableAirConditioner(for:with:)")));
/// Looks at the enable climate control, and calls the block with what the app makes of it.
- (void)resolveEnableClimateControlForSetClimateSettingsInCar:(nonnull INSetClimateSettingsInCarIntent *)intent withCompletion:(nonnull void (^)(INBooleanResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveEnableClimateControl(for:with:)")));
/// Looks at the enable auto mode, and calls the block with what the app makes of it.
- (void)resolveEnableAutoModeForSetClimateSettingsInCar:(nonnull INSetClimateSettingsInCarIntent *)intent withCompletion:(nonnull void (^)(INBooleanResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveEnableAutoMode(for:with:)")));
/// Looks at the air circulation mode, and calls the block with what the app makes of it.
- (void)resolveAirCirculationModeForSetClimateSettingsInCar:(nonnull INSetClimateSettingsInCarIntent *)intent withCompletion:(nonnull void (^)(INCarAirCirculationModeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveAirCirculationMode(for:with:)")));
/// Looks at the fan speed index, and calls the block with what the app makes of it.
- (void)resolveFanSpeedIndexForSetClimateSettingsInCar:(nonnull INSetClimateSettingsInCarIntent *)intent withCompletion:(nonnull void (^)(INIntegerResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveFanSpeedIndex(for:with:)")));
/// Looks at the fan speed percentage, and calls the block with what the app makes of it.
- (void)resolveFanSpeedPercentageForSetClimateSettingsInCar:(nonnull INSetClimateSettingsInCarIntent *)intent withCompletion:(nonnull void (^)(INDoubleResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveFanSpeedPercentage(for:with:)")));
/// Looks at the relative fan speed setting, and calls the block with what the app makes of it.
- (void)resolveRelativeFanSpeedSettingForSetClimateSettingsInCar:(nonnull INSetClimateSettingsInCarIntent *)intent withCompletion:(nonnull void (^)(INRelativeSettingResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveRelativeFanSpeedSetting(for:with:)")));
/// Looks at the temperature, and calls the block with what the app makes of it.
- (void)resolveTemperatureForSetClimateSettingsInCar:(nonnull INSetClimateSettingsInCarIntent *)intent withCompletion:(nonnull void (^)(INTemperatureResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveTemperature(for:with:)")));
/// Looks at the relative temperature setting, and calls the block with what the app makes of it.
- (void)resolveRelativeTemperatureSettingForSetClimateSettingsInCar:(nonnull INSetClimateSettingsInCarIntent *)intent withCompletion:(nonnull void (^)(INRelativeSettingResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveRelativeTemperatureSetting(for:with:)")));
/// Looks at the climate zone, and calls the block with what the app makes of it.
- (void)resolveClimateZoneForSetClimateSettingsInCar:(nonnull INSetClimateSettingsInCarIntent *)intent withCompletion:(nonnull void (^)(INCarSeatResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveClimateZone(for:with:)")));
/// Looks at the car name, and calls the block with what the app makes of it.
- (void)resolveCarNameForSetClimateSettingsInCar:(nonnull INSetClimateSettingsInCarIntent *)intent withCompletion:(nonnull void (^)(INSpeakableStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveCarName(for:with:)"))) API_AVAILABLE(ios(12.0));
@end

#ifdef __cplusplus
}
#endif

#pragma once
#include <os/availability.h>
#import <Intents/INSetClimateSettingsInCarIntent.h>

/// Older ways to make a request to set climate settings in car.
@interface INSetClimateSettingsInCarIntent(Deprecated)
/// Makes one from the given parts.
- (nonnull instancetype)initWithEnableFan:(nullable NSNumber *)enableFan enableAirConditioner:(nullable NSNumber *)enableAirConditioner enableClimateControl:(nullable NSNumber *)enableClimateControl enableAutoMode:(nullable NSNumber *)enableAutoMode airCirculationMode:(INCarAirCirculationMode)airCirculationMode fanSpeedIndex:(nullable NSNumber *)fanSpeedIndex fanSpeedPercentage:(nullable NSNumber *)fanSpeedPercentage relativeFanSpeedSetting:(INRelativeSetting)relativeFanSpeedSetting temperature:(nullable NSMeasurement<NSUnitTemperature *> *)temperature relativeTemperatureSetting:(INRelativeSetting)relativeTemperatureSetting climateZone:(INCarSeat)climateZone API_DEPRECATED("No longer supported.", ios(10.0, 12.0)) __attribute__((swift_private));
@end

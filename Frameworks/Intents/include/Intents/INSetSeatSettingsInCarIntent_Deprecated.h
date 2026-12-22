#pragma once
#include <os/availability.h>
#import <Intents/INSetSeatSettingsInCarIntent.h>

/// Older ways to make a request to set seat settings in car.
@interface INSetSeatSettingsInCarIntent(Deprecated)
/// Makes one from the given parts.
- (nonnull instancetype)initWithEnableHeating:(nullable NSNumber *)enableHeating enableCooling:(nullable NSNumber *)enableCooling enableMassage:(nullable NSNumber *)enableMassage seat:(INCarSeat)seat level:(nullable NSNumber *)level relativeLevelSetting:(INRelativeSetting)relativeLevelSetting API_DEPRECATED("No longer supported.", ios(10.0, 12.0)) __attribute__((swift_private));
@end

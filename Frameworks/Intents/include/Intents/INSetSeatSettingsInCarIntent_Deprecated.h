#pragma once
#include <os/availability.h>
#import <Intents/INSetSeatSettingsInCarIntent.h>

@interface INSetSeatSettingsInCarIntent(Deprecated)
- (nonnull instancetype)initWithEnableHeating:(nullable NSNumber *)enableHeating enableCooling:(nullable NSNumber *)enableCooling enableMassage:(nullable NSNumber *)enableMassage seat:(INCarSeat)seat level:(nullable NSNumber *)level relativeLevelSetting:(INRelativeSetting)relativeLevelSetting API_DEPRECATED("No longer supported.", ios(10.0, 12.0)) __attribute__((swift_private));
@end

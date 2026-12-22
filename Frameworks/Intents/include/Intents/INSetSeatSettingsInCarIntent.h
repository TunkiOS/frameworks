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

/// A request to set seat settings in car.
API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INSetSeatSettingsInCarIntent : INIntent
/// Makes one from the given parts.
- (nonnull instancetype)initWithEnableHeating:(nullable NSNumber *)enableHeating enableCooling:(nullable NSNumber *)enableCooling enableMassage:(nullable NSNumber *)enableMassage seat:(INCarSeat)seat level:(nullable NSNumber *)level relativeLevelSetting:(INRelativeSetting)relativeLevelSetting carName:(nullable INSpeakableString *)carName __attribute__((objc_designated_initializer)) __attribute__((swift_private)) API_AVAILABLE(ios(12.0));
/// Whether the heating is to be on.
@property (readonly, copy, atomic, nullable) NSNumber *enableHeating __attribute__((swift_private));
/// Whether the cooling is to be on.
@property (readonly, copy, atomic, nullable) NSNumber *enableCooling __attribute__((swift_private));
/// Whether the massage is to be on.
@property (readonly, copy, atomic, nullable) NSNumber *enableMassage __attribute__((swift_private));
/// The seat.
@property (readonly, assign, atomic) INCarSeat seat;
/// The level.
@property (readonly, copy, atomic, nullable) NSNumber *level __attribute__((swift_private));
/// The relative level setting.
@property (readonly, assign, atomic) INRelativeSetting relativeLevelSetting;
/// The car name.
@property (readonly, copy, atomic, nullable) INSpeakableString *carName API_AVAILABLE(ios(12.0));
@end

@class INSetSeatSettingsInCarIntentResponse;

/// Something that can set seat settings in car.
API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol INSetSeatSettingsInCarIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleSetSeatSettingsInCar:(nonnull INSetSeatSettingsInCarIntent *)intent completion:(nonnull void (^)(INSetSeatSettingsInCarIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmSetSeatSettingsInCar:(nonnull INSetSeatSettingsInCarIntent *)intent completion:(nonnull void (^)(INSetSeatSettingsInCarIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
/// Looks at the enable heating, and calls the block with what the app makes of it.
- (void)resolveEnableHeatingForSetSeatSettingsInCar:(nonnull INSetSeatSettingsInCarIntent *)intent withCompletion:(nonnull void (^)(INBooleanResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveEnableHeating(for:with:)")));
/// Looks at the enable cooling, and calls the block with what the app makes of it.
- (void)resolveEnableCoolingForSetSeatSettingsInCar:(nonnull INSetSeatSettingsInCarIntent *)intent withCompletion:(nonnull void (^)(INBooleanResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveEnableCooling(for:with:)")));
/// Looks at the enable massage, and calls the block with what the app makes of it.
- (void)resolveEnableMassageForSetSeatSettingsInCar:(nonnull INSetSeatSettingsInCarIntent *)intent withCompletion:(nonnull void (^)(INBooleanResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveEnableMassage(for:with:)")));
/// Looks at the seat, and calls the block with what the app makes of it.
- (void)resolveSeatForSetSeatSettingsInCar:(nonnull INSetSeatSettingsInCarIntent *)intent withCompletion:(nonnull void (^)(INCarSeatResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveSeat(for:with:)")));
/// Looks at the level, and calls the block with what the app makes of it.
- (void)resolveLevelForSetSeatSettingsInCar:(nonnull INSetSeatSettingsInCarIntent *)intent withCompletion:(nonnull void (^)(INIntegerResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveLevel(for:with:)")));
/// Looks at the relative level setting, and calls the block with what the app makes of it.
- (void)resolveRelativeLevelSettingForSetSeatSettingsInCar:(nonnull INSetSeatSettingsInCarIntent *)intent withCompletion:(nonnull void (^)(INRelativeSettingResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveRelativeLevelSetting(for:with:)")));
/// Looks at the car name, and calls the block with what the app makes of it.
- (void)resolveCarNameForSetSeatSettingsInCar:(nonnull INSetSeatSettingsInCarIntent *)intent withCompletion:(nonnull void (^)(INSpeakableStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveCarName(for:with:)"))) API_AVAILABLE(ios(12.0));
@end

#ifdef __cplusplus
}
#endif

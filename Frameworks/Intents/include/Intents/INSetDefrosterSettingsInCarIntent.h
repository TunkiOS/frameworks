#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INCarDefroster.h>

@class INBooleanResolutionResult;
@class INCarDefrosterResolutionResult;
@class INSpeakableString;
@class INSpeakableStringResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

/// A request to set defroster settings in car.
API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INSetDefrosterSettingsInCarIntent : INIntent
/// Makes one from the given parts.
- (nonnull instancetype)initWithEnable:(nullable NSNumber *)enable defroster:(INCarDefroster)defroster carName:(nullable INSpeakableString *)carName __attribute__((objc_designated_initializer)) __attribute__((swift_private)) API_AVAILABLE(ios(12.0));
/// Whether it is to be on.
@property (readonly, copy, atomic, nullable) NSNumber *enable __attribute__((swift_private));
/// The defroster.
@property (readonly, assign, atomic) INCarDefroster defroster;
/// The car name.
@property (readonly, copy, atomic, nullable) INSpeakableString *carName API_AVAILABLE(ios(12.0));
@end

@class INSetDefrosterSettingsInCarIntentResponse;

/// Something that can set defroster settings in car.
API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol INSetDefrosterSettingsInCarIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleSetDefrosterSettingsInCar:(nonnull INSetDefrosterSettingsInCarIntent *)intent completion:(nonnull void (^)(INSetDefrosterSettingsInCarIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmSetDefrosterSettingsInCar:(nonnull INSetDefrosterSettingsInCarIntent *)intent completion:(nonnull void (^)(INSetDefrosterSettingsInCarIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
/// Looks at the enable, and calls the block with what the app makes of it.
- (void)resolveEnableForSetDefrosterSettingsInCar:(nonnull INSetDefrosterSettingsInCarIntent *)intent withCompletion:(nonnull void (^)(INBooleanResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveEnable(for:with:)")));
/// Looks at the defroster, and calls the block with what the app makes of it.
- (void)resolveDefrosterForSetDefrosterSettingsInCar:(nonnull INSetDefrosterSettingsInCarIntent *)intent withCompletion:(nonnull void (^)(INCarDefrosterResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveDefroster(for:with:)")));
/// Looks at the car name, and calls the block with what the app makes of it.
- (void)resolveCarNameForSetDefrosterSettingsInCar:(nonnull INSetDefrosterSettingsInCarIntent *)intent withCompletion:(nonnull void (^)(INSpeakableStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveCarName(for:with:)"))) API_AVAILABLE(ios(12.0));
@end

#ifdef __cplusplus
}
#endif

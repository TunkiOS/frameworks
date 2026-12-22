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

API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INSetDefrosterSettingsInCarIntent : INIntent
- (nonnull instancetype)initWithEnable:(nullable NSNumber *)enable defroster:(INCarDefroster)defroster carName:(nullable INSpeakableString *)carName __attribute__((objc_designated_initializer)) __attribute__((swift_private)) API_AVAILABLE(ios(12.0));
@property (readonly, copy, atomic, nullable) NSNumber *enable __attribute__((swift_private));
@property (readonly, assign, atomic) INCarDefroster defroster;
@property (readonly, copy, atomic, nullable) INSpeakableString *carName API_AVAILABLE(ios(12.0));
@end

@class INSetDefrosterSettingsInCarIntentResponse;

API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol INSetDefrosterSettingsInCarIntentHandling <NSObject>
- (void)handleSetDefrosterSettingsInCar:(nonnull INSetDefrosterSettingsInCarIntent *)intent completion:(nonnull void (^)(INSetDefrosterSettingsInCarIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
- (void)confirmSetDefrosterSettingsInCar:(nonnull INSetDefrosterSettingsInCarIntent *)intent completion:(nonnull void (^)(INSetDefrosterSettingsInCarIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
- (void)resolveEnableForSetDefrosterSettingsInCar:(nonnull INSetDefrosterSettingsInCarIntent *)intent withCompletion:(nonnull void (^)(INBooleanResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveEnable(for:with:)")));
- (void)resolveDefrosterForSetDefrosterSettingsInCar:(nonnull INSetDefrosterSettingsInCarIntent *)intent withCompletion:(nonnull void (^)(INCarDefrosterResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveDefroster(for:with:)")));
- (void)resolveCarNameForSetDefrosterSettingsInCar:(nonnull INSetDefrosterSettingsInCarIntent *)intent withCompletion:(nonnull void (^)(INSpeakableStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveCarName(for:with:)"))) API_AVAILABLE(ios(12.0));
@end

#ifdef __cplusplus
}
#endif

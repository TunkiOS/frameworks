#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>

@class INIntegerResolutionResult;
@class INStringResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

/// A request to save profile in car.
API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INSaveProfileInCarIntent : INIntent
/// Makes one from the given parts.
- (nonnull instancetype)initWithProfileNumber:(nullable NSNumber *)profileNumber profileName:(nullable NSString *)profileName __attribute__((objc_designated_initializer)) __attribute__((swift_private)) API_AVAILABLE(ios(10.2));
/// The profile number.
@property (readonly, copy, atomic, nullable) NSNumber *profileNumber __attribute__((swift_private));
/// The profile name.
@property (readonly, copy, atomic, nullable) NSString *profileName API_AVAILABLE(ios(10.2));
@end

@class INSaveProfileInCarIntentResponse;

/// Something that can save profile in car.
API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol INSaveProfileInCarIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleSaveProfileInCar:(nonnull INSaveProfileInCarIntent *)intent completion:(nonnull void (^)(INSaveProfileInCarIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmSaveProfileInCar:(nonnull INSaveProfileInCarIntent *)intent completion:(nonnull void (^)(INSaveProfileInCarIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
/// Looks at the profile number, and calls the block with what the app makes of it.
- (void)resolveProfileNumberForSaveProfileInCar:(nonnull INSaveProfileInCarIntent *)intent withCompletion:(nonnull void (^)(INIntegerResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveProfileNumber(for:with:)")));
/// Looks at the profile name, and calls the block with what the app makes of it.
- (void)resolveProfileNameForSaveProfileInCar:(nonnull INSaveProfileInCarIntent *)intent withCompletion:(nonnull void (^)(INStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveProfileName(for:with:)"))) API_AVAILABLE(ios(10.2));
@end

#ifdef __cplusplus
}
#endif

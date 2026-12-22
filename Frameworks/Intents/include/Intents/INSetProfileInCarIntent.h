#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>

@class INIntegerResolutionResult;
@class INSpeakableString;
@class INSpeakableStringResolutionResult;
@class INStringResolutionResult;
@class INBooleanResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

/// A request to set profile in car.
API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INSetProfileInCarIntent : INIntent
/// Makes one from the given parts.
- (nonnull instancetype)initWithProfileNumber:(nullable NSNumber *)profileNumber profileName:(nullable NSString *)profileName defaultProfile:(nullable NSNumber *)defaultProfile carName:(nullable INSpeakableString *)carName __attribute__((objc_designated_initializer)) __attribute__((swift_private)) API_AVAILABLE(ios(12.0));
/// The profile number.
@property (readonly, copy, atomic, nullable) NSNumber *profileNumber __attribute__((swift_private));
/// The profile name.
@property (readonly, copy, atomic, nullable) NSString *profileName API_AVAILABLE(ios(10.2));
/// Whether it is the usual one.
@property (readonly, copy, atomic, nullable) NSNumber *defaultProfile __attribute__((swift_private));
/// The car name.
@property (readonly, copy, atomic, nullable) INSpeakableString *carName API_AVAILABLE(ios(12.0));
@end

@class INSetProfileInCarIntentResponse;

/// Something that can set profile in car.
API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol INSetProfileInCarIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleSetProfileInCar:(nonnull INSetProfileInCarIntent *)intent completion:(nonnull void (^)(INSetProfileInCarIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmSetProfileInCar:(nonnull INSetProfileInCarIntent *)intent completion:(nonnull void (^)(INSetProfileInCarIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
/// Looks at the profile number, and calls the block with what the app makes of it.
- (void)resolveProfileNumberForSetProfileInCar:(nonnull INSetProfileInCarIntent *)intent withCompletion:(nonnull void (^)(INIntegerResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveProfileNumber(for:with:)")));
/// Looks at the profile name, and calls the block with what the app makes of it.
- (void)resolveProfileNameForSetProfileInCar:(nonnull INSetProfileInCarIntent *)intent withCompletion:(nonnull void (^)(INStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveProfileName(for:with:)"))) API_AVAILABLE(ios(10.2));
/// Looks at the car name, and calls the block with what the app makes of it.
- (void)resolveCarNameForSetProfileInCar:(nonnull INSetProfileInCarIntent *)intent withCompletion:(nonnull void (^)(INSpeakableStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveCarName(for:with:)"))) API_AVAILABLE(ios(12.0));
/// Looks at the default profile, and calls the block with what the app makes of it.
- (void)resolveDefaultProfileForSetProfileInCar:(nonnull INSetProfileInCarIntent *)intent withCompletion:(nonnull void (^)(INBooleanResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveDefaultProfile(forSetProfileInCar:with:)"))) API_DEPRECATED("No longer supported.", ios(10.0, 11.0));
@end

#ifdef __cplusplus
}
#endif

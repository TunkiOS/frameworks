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

API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INSetProfileInCarIntent : INIntent
- (nonnull instancetype)initWithProfileNumber:(nullable NSNumber *)profileNumber profileName:(nullable NSString *)profileName defaultProfile:(nullable NSNumber *)defaultProfile carName:(nullable INSpeakableString *)carName __attribute__((objc_designated_initializer)) __attribute__((swift_private)) API_AVAILABLE(ios(12.0));
@property (readonly, copy, atomic, nullable) NSNumber *profileNumber __attribute__((swift_private));
@property (readonly, copy, atomic, nullable) NSString *profileName API_AVAILABLE(ios(10.2));
@property (readonly, copy, atomic, nullable) NSNumber *defaultProfile __attribute__((swift_private));
@property (readonly, copy, atomic, nullable) INSpeakableString *carName API_AVAILABLE(ios(12.0));
@end

@class INSetProfileInCarIntentResponse;

API_DEPRECATED("No longer supported.", ios(10.0, 15.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol INSetProfileInCarIntentHandling <NSObject>
- (void)handleSetProfileInCar:(nonnull INSetProfileInCarIntent *)intent completion:(nonnull void (^)(INSetProfileInCarIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
- (void)confirmSetProfileInCar:(nonnull INSetProfileInCarIntent *)intent completion:(nonnull void (^)(INSetProfileInCarIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
- (void)resolveProfileNumberForSetProfileInCar:(nonnull INSetProfileInCarIntent *)intent withCompletion:(nonnull void (^)(INIntegerResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveProfileNumber(for:with:)")));
- (void)resolveProfileNameForSetProfileInCar:(nonnull INSetProfileInCarIntent *)intent withCompletion:(nonnull void (^)(INStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveProfileName(for:with:)"))) API_AVAILABLE(ios(10.2));
- (void)resolveCarNameForSetProfileInCar:(nonnull INSetProfileInCarIntent *)intent withCompletion:(nonnull void (^)(INSpeakableStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveCarName(for:with:)"))) API_AVAILABLE(ios(12.0));
- (void)resolveDefaultProfileForSetProfileInCar:(nonnull INSetProfileInCarIntent *)intent withCompletion:(nonnull void (^)(INBooleanResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveDefaultProfile(forSetProfileInCar:with:)"))) API_DEPRECATED("No longer supported.", ios(10.0, 11.0));
@end

#ifdef __cplusplus
}
#endif

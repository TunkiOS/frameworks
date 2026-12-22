#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>

@class INSpeakableString;
@class INSpeakableStringResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.3), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INGetCarLockStatusIntent : INIntent
- (nonnull instancetype)initWithCarName:(nullable INSpeakableString *)carName __attribute__((objc_designated_initializer));
@property (readonly, copy, atomic, nullable) INSpeakableString *carName;
@end

@class INGetCarLockStatusIntentResponse;

API_AVAILABLE(ios(10.3), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@protocol INGetCarLockStatusIntentHandling <NSObject>
- (void)handleGetCarLockStatus:(nonnull INGetCarLockStatusIntent *)intent completion:(nonnull void (^)(INGetCarLockStatusIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
- (void)confirmGetCarLockStatus:(nonnull INGetCarLockStatusIntent *)intent completion:(nonnull void (^)(INGetCarLockStatusIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
- (void)resolveCarNameForGetCarLockStatus:(nonnull INGetCarLockStatusIntent *)intent withCompletion:(nonnull void (^)(INSpeakableStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveCarName(for:with:)")));
@end

#ifdef __cplusplus
}
#endif

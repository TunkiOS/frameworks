#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>

@class INBooleanResolutionResult;
@class INSpeakableString;
@class INSpeakableStringResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.3), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INSetCarLockStatusIntent : INIntent
- (nonnull instancetype)initWithLocked:(nullable NSNumber *)locked carName:(nullable INSpeakableString *)carName __attribute__((objc_designated_initializer)) __attribute__((swift_private));
@property (readonly, copy, atomic, nullable) NSNumber *locked __attribute__((swift_private));
@property (readonly, copy, atomic, nullable) INSpeakableString *carName;
@end

@class INSetCarLockStatusIntentResponse;

API_AVAILABLE(ios(10.3), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@protocol INSetCarLockStatusIntentHandling <NSObject>
- (void)handleSetCarLockStatus:(nonnull INSetCarLockStatusIntent *)intent completion:(nonnull void (^)(INSetCarLockStatusIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
- (void)confirmSetCarLockStatus:(nonnull INSetCarLockStatusIntent *)intent completion:(nonnull void (^)(INSetCarLockStatusIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
- (void)resolveLockedForSetCarLockStatus:(nonnull INSetCarLockStatusIntent *)intent withCompletion:(nonnull void (^)(INBooleanResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveLocked(for:with:)")));
- (void)resolveCarNameForSetCarLockStatus:(nonnull INSetCarLockStatusIntent *)intent withCompletion:(nonnull void (^)(INSpeakableStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveCarName(for:with:)")));
@end

#ifdef __cplusplus
}
#endif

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

/// A request to set car lock status.
API_AVAILABLE(ios(10.3), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INSetCarLockStatusIntent : INIntent
/// Makes one from the given parts.
- (nonnull instancetype)initWithLocked:(nullable NSNumber *)locked carName:(nullable INSpeakableString *)carName __attribute__((objc_designated_initializer)) __attribute__((swift_private));
/// Whether it is locked.
@property (readonly, copy, atomic, nullable) NSNumber *locked __attribute__((swift_private));
/// The car name.
@property (readonly, copy, atomic, nullable) INSpeakableString *carName;
@end

@class INSetCarLockStatusIntentResponse;

/// Something that can set car lock status.
API_AVAILABLE(ios(10.3), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@protocol INSetCarLockStatusIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleSetCarLockStatus:(nonnull INSetCarLockStatusIntent *)intent completion:(nonnull void (^)(INSetCarLockStatusIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmSetCarLockStatus:(nonnull INSetCarLockStatusIntent *)intent completion:(nonnull void (^)(INSetCarLockStatusIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
/// Looks at the locked, and calls the block with what the app makes of it.
- (void)resolveLockedForSetCarLockStatus:(nonnull INSetCarLockStatusIntent *)intent withCompletion:(nonnull void (^)(INBooleanResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveLocked(for:with:)")));
/// Looks at the car name, and calls the block with what the app makes of it.
- (void)resolveCarNameForSetCarLockStatus:(nonnull INSetCarLockStatusIntent *)intent withCompletion:(nonnull void (^)(INSpeakableStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveCarName(for:with:)")));
@end

#ifdef __cplusplus
}
#endif

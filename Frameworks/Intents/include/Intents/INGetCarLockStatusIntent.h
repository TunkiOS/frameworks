#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>

@class INSpeakableString;
@class INSpeakableStringResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

/// A request to get car lock status.
API_AVAILABLE(ios(10.3), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INGetCarLockStatusIntent : INIntent
/// Makes one with its car name.
- (nonnull instancetype)initWithCarName:(nullable INSpeakableString *)carName __attribute__((objc_designated_initializer));
/// The car name.
@property (readonly, copy, atomic, nullable) INSpeakableString *carName;
@end

@class INGetCarLockStatusIntentResponse;

/// Something that can get car lock status.
API_AVAILABLE(ios(10.3), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@protocol INGetCarLockStatusIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleGetCarLockStatus:(nonnull INGetCarLockStatusIntent *)intent completion:(nonnull void (^)(INGetCarLockStatusIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmGetCarLockStatus:(nonnull INGetCarLockStatusIntent *)intent completion:(nonnull void (^)(INGetCarLockStatusIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
/// Looks at the car name, and calls the block with what the app makes of it.
- (void)resolveCarNameForGetCarLockStatus:(nonnull INGetCarLockStatusIntent *)intent withCompletion:(nonnull void (^)(INSpeakableStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveCarName(for:with:)")));
@end

#ifdef __cplusplus
}
#endif

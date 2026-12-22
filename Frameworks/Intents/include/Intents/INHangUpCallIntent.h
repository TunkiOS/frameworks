#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A request to hang up call.
API_AVAILABLE(ios(16.2), macos(13.1), watchos(9.2)) API_UNAVAILABLE(tvos)
@interface INHangUpCallIntent : INIntent
/// Makes one with its call identifier.
- (nonnull instancetype)initWithCallIdentifier:(nullable NSString *)callIdentifier __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(16.2), watchos(9.2), macos(13.1));
/// The call identifier.
@property (readonly, copy, atomic, nullable) NSString *callIdentifier;
@end

@class INHangUpCallIntentResponse;

/// Something that can hang up call.
API_AVAILABLE(ios(16.2), macos(13.1), watchos(9.2)) API_UNAVAILABLE(tvos)
@protocol INHangUpCallIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleHangUpCall:(nonnull INHangUpCallIntent *)intent completion:(nonnull void (^)(INHangUpCallIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmHangUpCall:(nonnull INHangUpCallIntent *)intent completion:(nonnull void (^)(INHangUpCallIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
@end

#ifdef __cplusplus
}
#endif

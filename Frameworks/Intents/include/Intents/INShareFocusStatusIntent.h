#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>

@class INFocusStatus;

#ifdef __cplusplus
extern "C" {
#endif

/// A request to share focus status.
API_AVAILABLE(ios(15.0), macos(12.0), watchos(8.0)) API_UNAVAILABLE(tvos)
@interface INShareFocusStatusIntent : INIntent
/// Makes one with its focus status.
- (nonnull instancetype)initWithFocusStatus:(nullable INFocusStatus *)focusStatus __attribute__((objc_designated_initializer));
/// The focus status.
@property (readonly, copy, atomic, nullable) INFocusStatus *focusStatus;
@end

@class INShareFocusStatusIntentResponse;

/// Something that can share focus status.
API_AVAILABLE(ios(15.0), macos(12.0), watchos(8.0)) API_UNAVAILABLE(tvos)
@protocol INShareFocusStatusIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleShareFocusStatus:(nonnull INShareFocusStatusIntent *)intent completion:(nonnull void (^)(INShareFocusStatusIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmShareFocusStatus:(nonnull INShareFocusStatusIntent *)intent completion:(nonnull void (^)(INShareFocusStatusIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
@end

#ifdef __cplusplus
}
#endif

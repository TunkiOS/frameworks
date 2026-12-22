#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>

@class INFocusStatus;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(15.0), macos(12.0), watchos(8.0)) API_UNAVAILABLE(tvos)
@interface INShareFocusStatusIntent : INIntent
- (nonnull instancetype)initWithFocusStatus:(nullable INFocusStatus *)focusStatus __attribute__((objc_designated_initializer));
@property (readonly, copy, atomic, nullable) INFocusStatus *focusStatus;
@end

@class INShareFocusStatusIntentResponse;

API_AVAILABLE(ios(15.0), macos(12.0), watchos(8.0)) API_UNAVAILABLE(tvos)
@protocol INShareFocusStatusIntentHandling <NSObject>
- (void)handleShareFocusStatus:(nonnull INShareFocusStatusIntent *)intent completion:(nonnull void (^)(INShareFocusStatusIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
- (void)confirmShareFocusStatus:(nonnull INShareFocusStatusIntent *)intent completion:(nonnull void (^)(INShareFocusStatusIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
@end

#ifdef __cplusplus
}
#endif

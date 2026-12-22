#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>

@class INStringResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0)) API_UNAVAILABLE(tvos)
@interface INEditMessageIntent : INIntent
- (nonnull instancetype)initWithMessageIdentifier:(nullable NSString *)messageIdentifier editedContent:(nullable NSString *)editedContent __attribute__((objc_designated_initializer));
@property (readonly, copy, atomic, nullable) NSString *messageIdentifier;
@property (readonly, copy, atomic, nullable) NSString *editedContent;
@end

@class INEditMessageIntentResponse;

API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0)) API_UNAVAILABLE(tvos)
@protocol INEditMessageIntentHandling <NSObject>
- (void)handleEditMessage:(nonnull INEditMessageIntent *)intent completion:(nonnull void (^)(INEditMessageIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
- (void)confirmEditMessage:(nonnull INEditMessageIntent *)intent completion:(nonnull void (^)(INEditMessageIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
- (void)resolveEditedContentForEditMessage:(nonnull INEditMessageIntent *)intent withCompletion:(nonnull void (^)(INStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveEditedContent(for:with:)")));
@end

#ifdef __cplusplus
}
#endif

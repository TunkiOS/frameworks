#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>

@class INStringResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

/// A request to edit message.
API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0)) API_UNAVAILABLE(tvos)
@interface INEditMessageIntent : INIntent
/// Makes one from the given parts.
- (nonnull instancetype)initWithMessageIdentifier:(nullable NSString *)messageIdentifier editedContent:(nullable NSString *)editedContent __attribute__((objc_designated_initializer));
/// The message identifier.
@property (readonly, copy, atomic, nullable) NSString *messageIdentifier;
/// The edited content.
@property (readonly, copy, atomic, nullable) NSString *editedContent;
@end

@class INEditMessageIntentResponse;

/// Something that can edit message.
API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0)) API_UNAVAILABLE(tvos)
@protocol INEditMessageIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleEditMessage:(nonnull INEditMessageIntent *)intent completion:(nonnull void (^)(INEditMessageIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmEditMessage:(nonnull INEditMessageIntent *)intent completion:(nonnull void (^)(INEditMessageIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
/// Looks at the edited content, and calls the block with what the app makes of it.
- (void)resolveEditedContentForEditMessage:(nonnull INEditMessageIntent *)intent withCompletion:(nonnull void (^)(INStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveEditedContent(for:with:)")));
@end

#ifdef __cplusplus
}
#endif

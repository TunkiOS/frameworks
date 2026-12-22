#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INOutgoingMessageType.h>

@class INOutgoingMessageTypeResolutionResult;
@class INPerson;
@class INPersonResolutionResult;
@class INSendMessageAttachment;
@class INSendMessageRecipientResolutionResult;
@class INSpeakableString;
@class INSpeakableStringResolutionResult;
@class INStringResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.0), macos(12.0), watchos(3.2)) API_UNAVAILABLE(tvos)
@interface INSendMessageIntent : INIntent
- (nonnull instancetype)initWithRecipients:(nullable NSArray<INPerson *> *)recipients outgoingMessageType:(INOutgoingMessageType)outgoingMessageType content:(nullable NSString *)content speakableGroupName:(nullable INSpeakableString *)speakableGroupName conversationIdentifier:(nullable NSString *)conversationIdentifier serviceName:(nullable NSString *)serviceName sender:(nullable INPerson *)sender attachments:(nullable NSArray<INSendMessageAttachment *> *)attachments __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(14.0), watchos(7.0));
@property (readonly, copy, atomic, nullable) NSArray<INPerson *> *recipients;
@property (readonly, assign, atomic) INOutgoingMessageType outgoingMessageType API_AVAILABLE(ios(14.0), watchos(7.0));
@property (readonly, copy, atomic, nullable) NSString *content;
@property (readonly, copy, atomic, nullable) INSpeakableString *speakableGroupName API_AVAILABLE(ios(11.0), watchos(4.0));
@property (readonly, copy, atomic, nullable) NSString *conversationIdentifier API_AVAILABLE(ios(11.0), watchos(4.0));
@property (readonly, copy, atomic, nullable) NSString *serviceName;
@property (readonly, copy, atomic, nullable) INPerson *sender;
@property (readonly, copy, atomic, nullable) NSArray<INSendMessageAttachment *> *attachments API_AVAILABLE(ios(14.0), watchos(7.0));
@end

@class INSendMessageIntentResponse;

API_AVAILABLE(ios(10.0), macos(12.0), watchos(3.2)) API_UNAVAILABLE(tvos)
@protocol INSendMessageIntentHandling <NSObject>
- (void)handleSendMessage:(nonnull INSendMessageIntent *)intent completion:(nonnull void (^)(INSendMessageIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
- (void)confirmSendMessage:(nonnull INSendMessageIntent *)intent completion:(nonnull void (^)(INSendMessageIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
- (void)resolveRecipientsForSendMessage:(nonnull INSendMessageIntent *)intent withCompletion:(nonnull void (^)(NSArray<INPersonResolutionResult *> * _Nonnull))completion __attribute__((swift_name("resolveRecipients(for:with:)"))) API_DEPRECATED("No longer supported.", ios(10.0, 11.0), watchos(3.2, 4.0));
- (void)resolveRecipientsForSendMessage:(nonnull INSendMessageIntent *)intent completion:(nonnull void (^)(NSArray<INSendMessageRecipientResolutionResult *> * _Nonnull))completion __attribute__((swift_name("resolveRecipients(for:with:)"))) API_AVAILABLE(ios(11.0), watchos(4.0));
- (void)resolveGroupNameForSendMessage:(nonnull INSendMessageIntent *)intent withCompletion:(nonnull void (^)(INStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveGroupName(for:with:)"))) API_DEPRECATED("No longer supported.", ios(10.0, 11.0), macos(12.0, 12.0), watchos(3.2, 4.0));
- (void)resolveOutgoingMessageTypeForSendMessage:(nonnull INSendMessageIntent *)intent withCompletion:(nonnull void (^)(INOutgoingMessageTypeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveOutgoingMessageType(for:with:)"))) API_AVAILABLE(ios(14.0), watchos(7.0));
- (void)resolveContentForSendMessage:(nonnull INSendMessageIntent *)intent withCompletion:(nonnull void (^)(INStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveContent(for:with:)")));
- (void)resolveSpeakableGroupNameForSendMessage:(nonnull INSendMessageIntent *)intent withCompletion:(nonnull void (^)(INSpeakableStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveSpeakableGroupName(for:with:)"))) API_AVAILABLE(ios(11.0), watchos(4.0));
@end

#ifdef __cplusplus
}
#endif

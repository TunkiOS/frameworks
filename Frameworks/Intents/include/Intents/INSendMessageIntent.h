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

/// A request to send message.
API_AVAILABLE(ios(10.0), macos(12.0), watchos(3.2)) API_UNAVAILABLE(tvos)
@interface INSendMessageIntent : INIntent
/// Makes one from the given parts.
- (nonnull instancetype)initWithRecipients:(nullable NSArray<INPerson *> *)recipients outgoingMessageType:(INOutgoingMessageType)outgoingMessageType content:(nullable NSString *)content speakableGroupName:(nullable INSpeakableString *)speakableGroupName conversationIdentifier:(nullable NSString *)conversationIdentifier serviceName:(nullable NSString *)serviceName sender:(nullable INPerson *)sender attachments:(nullable NSArray<INSendMessageAttachment *> *)attachments __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(14.0), watchos(7.0));
/// The recipients.
@property (readonly, copy, atomic, nullable) NSArray<INPerson *> *recipients;
/// The outgoing message type.
@property (readonly, assign, atomic) INOutgoingMessageType outgoingMessageType API_AVAILABLE(ios(14.0), watchos(7.0));
/// The content.
@property (readonly, copy, atomic, nullable) NSString *content;
/// The speakable group name.
@property (readonly, copy, atomic, nullable) INSpeakableString *speakableGroupName API_AVAILABLE(ios(11.0), watchos(4.0));
/// The conversation identifier.
@property (readonly, copy, atomic, nullable) NSString *conversationIdentifier API_AVAILABLE(ios(11.0), watchos(4.0));
/// The service name.
@property (readonly, copy, atomic, nullable) NSString *serviceName;
/// The sender.
@property (readonly, copy, atomic, nullable) INPerson *sender;
/// The attachments.
@property (readonly, copy, atomic, nullable) NSArray<INSendMessageAttachment *> *attachments API_AVAILABLE(ios(14.0), watchos(7.0));
@end

@class INSendMessageIntentResponse;

/// Something that can send message.
API_AVAILABLE(ios(10.0), macos(12.0), watchos(3.2)) API_UNAVAILABLE(tvos)
@protocol INSendMessageIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleSendMessage:(nonnull INSendMessageIntent *)intent completion:(nonnull void (^)(INSendMessageIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmSendMessage:(nonnull INSendMessageIntent *)intent completion:(nonnull void (^)(INSendMessageIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
/// Looks at the recipients, and calls the block with what the app makes of it.
- (void)resolveRecipientsForSendMessage:(nonnull INSendMessageIntent *)intent withCompletion:(nonnull void (^)(NSArray<INPersonResolutionResult *> * _Nonnull))completion __attribute__((swift_name("resolveRecipients(for:with:)"))) API_DEPRECATED("No longer supported.", ios(10.0, 11.0), watchos(3.2, 4.0));
/// Looks at the recipients, and calls the block with what the app makes of it.
- (void)resolveRecipientsForSendMessage:(nonnull INSendMessageIntent *)intent completion:(nonnull void (^)(NSArray<INSendMessageRecipientResolutionResult *> * _Nonnull))completion __attribute__((swift_name("resolveRecipients(for:with:)"))) API_AVAILABLE(ios(11.0), watchos(4.0));
/// Looks at the group name, and calls the block with what the app makes of it.
- (void)resolveGroupNameForSendMessage:(nonnull INSendMessageIntent *)intent withCompletion:(nonnull void (^)(INStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveGroupName(for:with:)"))) API_DEPRECATED("No longer supported.", ios(10.0, 11.0), macos(12.0, 12.0), watchos(3.2, 4.0));
/// Looks at the outgoing message type, and calls the block with what the app makes of it.
- (void)resolveOutgoingMessageTypeForSendMessage:(nonnull INSendMessageIntent *)intent withCompletion:(nonnull void (^)(INOutgoingMessageTypeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveOutgoingMessageType(for:with:)"))) API_AVAILABLE(ios(14.0), watchos(7.0));
/// Looks at the content, and calls the block with what the app makes of it.
- (void)resolveContentForSendMessage:(nonnull INSendMessageIntent *)intent withCompletion:(nonnull void (^)(INStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveContent(for:with:)")));
/// Looks at the speakable group name, and calls the block with what the app makes of it.
- (void)resolveSpeakableGroupNameForSendMessage:(nonnull INSendMessageIntent *)intent withCompletion:(nonnull void (^)(INSpeakableStringResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveSpeakableGroupName(for:with:)"))) API_AVAILABLE(ios(11.0), watchos(4.0));
@end

#ifdef __cplusplus
}
#endif

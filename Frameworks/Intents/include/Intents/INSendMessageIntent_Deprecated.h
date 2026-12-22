#pragma once
#include <os/availability.h>
#import <Intents/INSendMessageIntent.h>

@interface INSendMessageIntent(Deprecated)
- (nonnull instancetype)initWithRecipients:(nullable NSArray<INPerson *> *)recipients content:(nullable NSString *)content groupName:(nullable NSString *)groupName serviceName:(nullable NSString *)serviceName sender:(nullable INPerson *)sender API_DEPRECATED("No longer supported.", ios(10.0, 11.0), watchos(3.2, 4.0));
- (nonnull instancetype)initWithRecipients:(nullable NSArray<INPerson *> *)recipients content:(nullable NSString *)content speakableGroupName:(nullable INSpeakableString *)speakableGroupName conversationIdentifier:(nullable NSString *)conversationIdentifier serviceName:(nullable NSString *)serviceName sender:(nullable INPerson *)sender API_DEPRECATED("No longer supported.", ios(11.0, 14.0), watchos(4.0, 7.0), macos(10.13, 11.0));
- (nonnull instancetype)initWithRecipients:(nullable NSArray<INPerson *> *)recipients outgoingMessageType:(INOutgoingMessageType)outgoingMessageType content:(nullable NSString *)content speakableGroupName:(nullable INSpeakableString *)speakableGroupName conversationIdentifier:(nullable NSString *)conversationIdentifier serviceName:(nullable NSString *)serviceName sender:(nullable INPerson *)sender API_DEPRECATED("No longer supported.", ios(14.0, 14.0), watchos(7.0, 7.0), macos(11.0, 11.0));
@property (readonly, copy, atomic, nullable) NSString *groupName API_DEPRECATED("No longer supported.", ios(10.0, 11.0), watchos(3.2, 4.0));
@end

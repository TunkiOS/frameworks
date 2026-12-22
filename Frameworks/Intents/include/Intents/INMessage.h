#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class INPerson;
@class INSpeakableString;
@class INFile;
@class INMessageLinkMetadata;
@class INMessageReaction;
@class INSticker;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INMessageType : NSInteger;
typedef enum INMessageType INMessageType;

enum API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos, tvos) INMessageType : NSInteger {
    INMessageTypeUnspecified = 0,
    INMessageTypeText,
    INMessageTypeAudio,
    INMessageTypeDigitalTouch,
    INMessageTypeHandwriting,
    INMessageTypeSticker,
    INMessageTypeTapbackLiked API_DEPRECATED("No longer supported.", ios(11.0, 18.1), watchos(4.0, 11.1)) API_UNAVAILABLE(macos, tvos),
    INMessageTypeTapbackDisliked API_DEPRECATED("No longer supported.", ios(11.0, 18.1), watchos(4.0, 11.1)) API_UNAVAILABLE(macos, tvos),
    INMessageTypeTapbackEmphasized API_DEPRECATED("No longer supported.", ios(11.0, 18.1), watchos(4.0, 11.1)) API_UNAVAILABLE(macos, tvos),
    INMessageTypeTapbackLoved API_DEPRECATED("No longer supported.", ios(11.0, 18.1), watchos(4.0, 11.1)) API_UNAVAILABLE(macos, tvos),
    INMessageTypeTapbackQuestioned API_DEPRECATED("No longer supported.", ios(11.0, 18.1), watchos(4.0, 11.1)) API_UNAVAILABLE(macos, tvos),
    INMessageTypeTapbackLaughed API_DEPRECATED("No longer supported.", ios(11.0, 18.1), watchos(4.0, 11.1)) API_UNAVAILABLE(macos, tvos),
    INMessageTypeMediaCalendar,
    INMessageTypeMediaLocation,
    INMessageTypeMediaAddressCard,
    INMessageTypeMediaImage,
    INMessageTypeMediaVideo,
    INMessageTypeMediaPass,
    INMessageTypeMediaAudio,
    INMessageTypePaymentSent API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos),
    INMessageTypePaymentRequest API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos),
    INMessageTypePaymentNote API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos),
    INMessageTypeAnimoji API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos),
    INMessageTypeActivitySnippet API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos),
    INMessageTypeFile API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos),
    INMessageTypeLink API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos),
    INMessageTypeReaction API_AVAILABLE(ios(17.0), watchos(10.0)) API_UNAVAILABLE(macos),
    INMessageTypeMediaAnimatedImage API_AVAILABLE(ios(18.0), watchos(11.0)) API_UNAVAILABLE(macos),
    INMessageTypeThirdPartyAttachment API_AVAILABLE(ios(18.0), watchos(11.0)) API_UNAVAILABLE(macos)
};

API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INMessage : NSObject <NSCopying, NSSecureCoding>
- (nonnull id)init __attribute__((unavailable));
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier conversationIdentifier:(nullable NSString *)conversationIdentifier content:(nullable NSString *)content dateSent:(nullable NSDate *)dateSent sender:(nullable INPerson *)sender recipients:(nullable NSArray<INPerson *> *)recipients groupName:(nullable INSpeakableString *)groupName messageType:(INMessageType)messageType serviceName:(nullable NSString *)serviceName attachmentFiles:(nullable NSArray<INFile *> *)attachmentFiles API_AVAILABLE(ios(17.0), watchos(10.0)) API_UNAVAILABLE(macos);
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier conversationIdentifier:(nullable NSString *)conversationIdentifier content:(nullable NSString *)content dateSent:(nullable NSDate *)dateSent sender:(nullable INPerson *)sender recipients:(nullable NSArray<INPerson *> *)recipients groupName:(nullable INSpeakableString *)groupName messageType:(INMessageType)messageType serviceName:(nullable NSString *)serviceName audioMessageFile:(nullable INFile *)audioMessageFile;
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier conversationIdentifier:(nullable NSString *)conversationIdentifier content:(nullable NSString *)content dateSent:(nullable NSDate *)dateSent sender:(nullable INPerson *)sender recipients:(nullable NSArray<INPerson *> *)recipients groupName:(nullable INSpeakableString *)groupName messageType:(INMessageType)messageType serviceName:(nullable NSString *)serviceName __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(13.2), watchos(6.1)) API_UNAVAILABLE(macos);
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier conversationIdentifier:(nullable NSString *)conversationIdentifier content:(nullable NSString *)content dateSent:(nullable NSDate *)dateSent sender:(nullable INPerson *)sender recipients:(nullable NSArray<INPerson *> *)recipients groupName:(nullable INSpeakableString *)groupName messageType:(INMessageType)messageType;
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier conversationIdentifier:(nullable NSString *)conversationIdentifier content:(nullable NSString *)content dateSent:(nullable NSDate *)dateSent sender:(nullable INPerson *)sender recipients:(nullable NSArray<INPerson *> *)recipients messageType:(INMessageType)messageType;
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier content:(nullable NSString *)content dateSent:(nullable NSDate *)dateSent sender:(nullable INPerson *)sender recipients:(nullable NSArray<INPerson *> *)recipients;
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier conversationIdentifier:(nullable NSString *)conversationIdentifier content:(nullable NSString *)content dateSent:(nullable NSDate *)dateSent sender:(nullable INPerson *)sender recipients:(nullable NSArray<INPerson *> *)recipients groupName:(nullable INSpeakableString *)groupName serviceName:(nullable NSString *)serviceName linkMetadata:(nullable INMessageLinkMetadata *)linkMetadata API_AVAILABLE(ios(17.0), watchos(10.0)) API_UNAVAILABLE(macos);
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier conversationIdentifier:(nullable NSString *)conversationIdentifier content:(nullable NSString *)content dateSent:(nullable NSDate *)dateSent sender:(nullable INPerson *)sender recipients:(nullable NSArray<INPerson *> *)recipients groupName:(nullable INSpeakableString *)groupName serviceName:(nullable NSString *)serviceName messageType:(INMessageType)messageType numberOfAttachments:(nullable NSNumber *)numberOfAttachments API_AVAILABLE(ios(17.0), watchos(10.0)) API_UNAVAILABLE(macos);
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier conversationIdentifier:(nullable NSString *)conversationIdentifier content:(nullable NSString *)content dateSent:(nullable NSDate *)dateSent sender:(nullable INPerson *)sender recipients:(nullable NSArray<INPerson *> *)recipients groupName:(nullable INSpeakableString *)groupName serviceName:(nullable NSString *)serviceName messageType:(INMessageType)messageType referencedMessage:(nullable INMessage *)referencedMessage reaction:(nullable INMessageReaction *)reaction API_AVAILABLE(ios(18.0), watchos(11.0)) API_UNAVAILABLE(macos);
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier conversationIdentifier:(nullable NSString *)conversationIdentifier content:(nullable NSString *)content dateSent:(nullable NSDate *)dateSent sender:(nullable INPerson *)sender recipients:(nullable NSArray<INPerson *> *)recipients groupName:(nullable INSpeakableString *)groupName serviceName:(nullable NSString *)serviceName messageType:(INMessageType)messageType referencedMessage:(nullable INMessage *)referencedMessage sticker:(nullable INSticker *)sticker reaction:(nullable INMessageReaction *)reaction __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(18.0), watchos(11.0)) API_UNAVAILABLE(macos);
@property (readonly, copy, atomic) NSString * _Nonnull identifier;
@property (readonly, copy, atomic, nullable) NSString *conversationIdentifier API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos);
@property (readonly, copy, atomic, nullable) NSString *content;
@property (readonly, copy, atomic, nullable) NSDate *dateSent;
@property (readonly, copy, atomic, nullable) INPerson *sender;
@property (readonly, copy, atomic, nullable) NSArray<INPerson *> *recipients;
@property (readonly, copy, atomic, nullable) INSpeakableString *groupName API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos);
@property (readonly, atomic) INMessageType messageType API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos);
@property (readonly, copy, atomic, nullable) NSString *serviceName API_AVAILABLE(ios(13.2), watchos(6.1)) API_UNAVAILABLE(macos);
@property (readonly, copy, atomic, nullable) NSArray<INFile *> *attachmentFiles API_AVAILABLE(ios(17.0), watchos(10.0)) API_UNAVAILABLE(macos);
@property (readonly, copy, atomic, nullable) NSNumber *numberOfAttachments API_AVAILABLE(ios(17.0), watchos(10.0)) API_UNAVAILABLE(macos);
@property (readonly, copy, atomic, nullable) INFile *audioMessageFile API_DEPRECATED("No longer supported.", ios(16.0, 17.0), macos(13.0, 14.0), watchos(9.0, 10.0));
@property (readonly, copy, atomic, nullable) INMessageLinkMetadata *linkMetadata API_AVAILABLE(ios(17.0), watchos(10.0)) API_UNAVAILABLE(macos);
@property (readwrite, copy, atomic, nullable) INSticker *sticker API_AVAILABLE(ios(18.0), macos(15.0), watchos(11.0));
@property (readwrite, copy, atomic, nullable) INMessageReaction *reaction API_AVAILABLE(ios(18.0), watchos(11.0)) API_UNAVAILABLE(macos);
@end

#ifdef __cplusplus
}
#endif

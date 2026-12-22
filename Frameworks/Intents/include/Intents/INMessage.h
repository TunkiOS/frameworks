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

/// The kinds of messages.
enum API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos, tvos) INMessageType : NSInteger {
    /// Nothing was said.
    INMessageTypeUnspecified = 0,
    /// Text.
    INMessageTypeText,
    /// Audio.
    INMessageTypeAudio,
    /// Digital touch.
    INMessageTypeDigitalTouch,
    /// Handwriting.
    INMessageTypeHandwriting,
    /// Sticker.
    INMessageTypeSticker,
    /// Tapback liked.
    INMessageTypeTapbackLiked API_DEPRECATED("No longer supported.", ios(11.0, 18.1), watchos(4.0, 11.1)) API_UNAVAILABLE(macos, tvos),
    /// Tapback disliked.
    INMessageTypeTapbackDisliked API_DEPRECATED("No longer supported.", ios(11.0, 18.1), watchos(4.0, 11.1)) API_UNAVAILABLE(macos, tvos),
    /// Tapback emphasized.
    INMessageTypeTapbackEmphasized API_DEPRECATED("No longer supported.", ios(11.0, 18.1), watchos(4.0, 11.1)) API_UNAVAILABLE(macos, tvos),
    /// Tapback loved.
    INMessageTypeTapbackLoved API_DEPRECATED("No longer supported.", ios(11.0, 18.1), watchos(4.0, 11.1)) API_UNAVAILABLE(macos, tvos),
    /// Tapback questioned.
    INMessageTypeTapbackQuestioned API_DEPRECATED("No longer supported.", ios(11.0, 18.1), watchos(4.0, 11.1)) API_UNAVAILABLE(macos, tvos),
    /// Tapback laughed.
    INMessageTypeTapbackLaughed API_DEPRECATED("No longer supported.", ios(11.0, 18.1), watchos(4.0, 11.1)) API_UNAVAILABLE(macos, tvos),
    /// Media calendar.
    INMessageTypeMediaCalendar,
    /// Media location.
    INMessageTypeMediaLocation,
    /// Media address card.
    INMessageTypeMediaAddressCard,
    /// Media image.
    INMessageTypeMediaImage,
    /// Media video.
    INMessageTypeMediaVideo,
    /// Media pass.
    INMessageTypeMediaPass,
    /// Media audio.
    INMessageTypeMediaAudio,
    /// Payment sent.
    INMessageTypePaymentSent API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos),
    /// Payment request.
    INMessageTypePaymentRequest API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos),
    /// Payment note.
    INMessageTypePaymentNote API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos),
    /// Animoji.
    INMessageTypeAnimoji API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos),
    /// Activity snippet.
    INMessageTypeActivitySnippet API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos),
    /// File.
    INMessageTypeFile API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos),
    /// Link.
    INMessageTypeLink API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos),
    /// Reaction.
    INMessageTypeReaction API_AVAILABLE(ios(17.0), watchos(10.0)) API_UNAVAILABLE(macos),
    /// Media animated image.
    INMessageTypeMediaAnimatedImage API_AVAILABLE(ios(18.0), watchos(11.0)) API_UNAVAILABLE(macos),
    /// Third party attachment.
    INMessageTypeThirdPartyAttachment API_AVAILABLE(ios(18.0), watchos(11.0)) API_UNAVAILABLE(macos)
};

/// A message.
API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INMessage : NSObject <NSCopying, NSSecureCoding>
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one from the given parts.
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier conversationIdentifier:(nullable NSString *)conversationIdentifier content:(nullable NSString *)content dateSent:(nullable NSDate *)dateSent sender:(nullable INPerson *)sender recipients:(nullable NSArray<INPerson *> *)recipients groupName:(nullable INSpeakableString *)groupName messageType:(INMessageType)messageType serviceName:(nullable NSString *)serviceName attachmentFiles:(nullable NSArray<INFile *> *)attachmentFiles API_AVAILABLE(ios(17.0), watchos(10.0)) API_UNAVAILABLE(macos);
/// Makes one from the given parts.
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier conversationIdentifier:(nullable NSString *)conversationIdentifier content:(nullable NSString *)content dateSent:(nullable NSDate *)dateSent sender:(nullable INPerson *)sender recipients:(nullable NSArray<INPerson *> *)recipients groupName:(nullable INSpeakableString *)groupName messageType:(INMessageType)messageType serviceName:(nullable NSString *)serviceName audioMessageFile:(nullable INFile *)audioMessageFile;
/// Makes one from the given parts.
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier conversationIdentifier:(nullable NSString *)conversationIdentifier content:(nullable NSString *)content dateSent:(nullable NSDate *)dateSent sender:(nullable INPerson *)sender recipients:(nullable NSArray<INPerson *> *)recipients groupName:(nullable INSpeakableString *)groupName messageType:(INMessageType)messageType serviceName:(nullable NSString *)serviceName __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(13.2), watchos(6.1)) API_UNAVAILABLE(macos);
/// Makes one from the given parts.
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier conversationIdentifier:(nullable NSString *)conversationIdentifier content:(nullable NSString *)content dateSent:(nullable NSDate *)dateSent sender:(nullable INPerson *)sender recipients:(nullable NSArray<INPerson *> *)recipients groupName:(nullable INSpeakableString *)groupName messageType:(INMessageType)messageType;
/// Makes one from the given parts.
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier conversationIdentifier:(nullable NSString *)conversationIdentifier content:(nullable NSString *)content dateSent:(nullable NSDate *)dateSent sender:(nullable INPerson *)sender recipients:(nullable NSArray<INPerson *> *)recipients messageType:(INMessageType)messageType;
/// Makes one from the given parts.
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier content:(nullable NSString *)content dateSent:(nullable NSDate *)dateSent sender:(nullable INPerson *)sender recipients:(nullable NSArray<INPerson *> *)recipients;
/// Makes one from the given parts.
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier conversationIdentifier:(nullable NSString *)conversationIdentifier content:(nullable NSString *)content dateSent:(nullable NSDate *)dateSent sender:(nullable INPerson *)sender recipients:(nullable NSArray<INPerson *> *)recipients groupName:(nullable INSpeakableString *)groupName serviceName:(nullable NSString *)serviceName linkMetadata:(nullable INMessageLinkMetadata *)linkMetadata API_AVAILABLE(ios(17.0), watchos(10.0)) API_UNAVAILABLE(macos);
/// Makes one from the given parts.
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier conversationIdentifier:(nullable NSString *)conversationIdentifier content:(nullable NSString *)content dateSent:(nullable NSDate *)dateSent sender:(nullable INPerson *)sender recipients:(nullable NSArray<INPerson *> *)recipients groupName:(nullable INSpeakableString *)groupName serviceName:(nullable NSString *)serviceName messageType:(INMessageType)messageType numberOfAttachments:(nullable NSNumber *)numberOfAttachments API_AVAILABLE(ios(17.0), watchos(10.0)) API_UNAVAILABLE(macos);
/// Makes one from the given parts.
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier conversationIdentifier:(nullable NSString *)conversationIdentifier content:(nullable NSString *)content dateSent:(nullable NSDate *)dateSent sender:(nullable INPerson *)sender recipients:(nullable NSArray<INPerson *> *)recipients groupName:(nullable INSpeakableString *)groupName serviceName:(nullable NSString *)serviceName messageType:(INMessageType)messageType referencedMessage:(nullable INMessage *)referencedMessage reaction:(nullable INMessageReaction *)reaction API_AVAILABLE(ios(18.0), watchos(11.0)) API_UNAVAILABLE(macos);
/// Makes one from the given parts.
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier conversationIdentifier:(nullable NSString *)conversationIdentifier content:(nullable NSString *)content dateSent:(nullable NSDate *)dateSent sender:(nullable INPerson *)sender recipients:(nullable NSArray<INPerson *> *)recipients groupName:(nullable INSpeakableString *)groupName serviceName:(nullable NSString *)serviceName messageType:(INMessageType)messageType referencedMessage:(nullable INMessage *)referencedMessage sticker:(nullable INSticker *)sticker reaction:(nullable INMessageReaction *)reaction __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(18.0), watchos(11.0)) API_UNAVAILABLE(macos);
/// What tells it from others.
@property (readonly, copy, atomic) NSString * _Nonnull identifier;
/// The conversation identifier.
@property (readonly, copy, atomic, nullable) NSString *conversationIdentifier API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos);
/// The content.
@property (readonly, copy, atomic, nullable) NSString *content;
/// When it was sent.
@property (readonly, copy, atomic, nullable) NSDate *dateSent;
/// The sender.
@property (readonly, copy, atomic, nullable) INPerson *sender;
/// The recipients.
@property (readonly, copy, atomic, nullable) NSArray<INPerson *> *recipients;
/// The group name.
@property (readonly, copy, atomic, nullable) INSpeakableString *groupName API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos);
/// The message type.
@property (readonly, atomic) INMessageType messageType API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos);
/// The service name.
@property (readonly, copy, atomic, nullable) NSString *serviceName API_AVAILABLE(ios(13.2), watchos(6.1)) API_UNAVAILABLE(macos);
/// The attachment files.
@property (readonly, copy, atomic, nullable) NSArray<INFile *> *attachmentFiles API_AVAILABLE(ios(17.0), watchos(10.0)) API_UNAVAILABLE(macos);
/// How many files are with it.
@property (readonly, copy, atomic, nullable) NSNumber *numberOfAttachments API_AVAILABLE(ios(17.0), watchos(10.0)) API_UNAVAILABLE(macos);
/// The audio message file.
@property (readonly, copy, atomic, nullable) INFile *audioMessageFile API_DEPRECATED("No longer supported.", ios(16.0, 17.0), macos(13.0, 14.0), watchos(9.0, 10.0));
/// The link metadata.
@property (readonly, copy, atomic, nullable) INMessageLinkMetadata *linkMetadata API_AVAILABLE(ios(17.0), watchos(10.0)) API_UNAVAILABLE(macos);
/// The sticker.
@property (readwrite, copy, atomic, nullable) INSticker *sticker API_AVAILABLE(ios(18.0), macos(15.0), watchos(11.0));
/// The reaction.
@property (readwrite, copy, atomic, nullable) INMessageReaction *reaction API_AVAILABLE(ios(18.0), watchos(11.0)) API_UNAVAILABLE(macos);
@end

#ifdef __cplusplus
}
#endif

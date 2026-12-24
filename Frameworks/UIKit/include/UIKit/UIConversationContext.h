#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class UIConversationEntry;

/// The messages of a conversation a text input is replying in, so the keyboard can suggest replies. Every
/// object property is nil until it is set, though none is declared nullable.
API_AVAILABLE(ios(18.4)) API_UNAVAILABLE(tvos, watchos, visionos, macCatalyst)
@interface UIConversationContext : NSObject
/// The conversation's identifier.
@property (copy, nonatomic, readwrite) NSString *threadIdentifier;
/// The messages, oldest first.
@property (copy, nonatomic, readwrite) NSArray<UIConversationEntry *> *entries;
/// The identifiers the person replying goes by.
@property (copy, nonatomic, readwrite) NSSet<NSString *> *selfIdentifiers;
/// Whom the reply goes to.
@property (copy, nonatomic, readwrite) NSSet<NSString *> *responsePrimaryRecipientIdentifiers;
/// The names of the participants, by identifier.
@property (copy, nonatomic, readwrite) NSDictionary<NSString *, NSPersonNameComponents *> *participantNameByIdentifier;
@end

/// One message of a conversation.
API_AVAILABLE(ios(18.4)) API_UNAVAILABLE(tvos, watchos, visionos, macCatalyst) NS_SWIFT_NAME(UIConversationContext.Entry)
@interface UIConversationEntry : NSObject
/// The message's text.
@property (nonatomic, copy, readwrite) NSString *text;
/// Who sent it.
@property (nonatomic, copy, readwrite) NSString *senderIdentifier;
/// When it was sent.
@property (nonatomic, copy, readwrite) NSDate *sentDate;
/// The message's identifier.
@property (nonatomic, copy, readwrite) NSString *entryIdentifier;
/// The thread it replies in, if any.
@property (nonatomic, copy, readwrite, nullable) NSString *replyThreadIdentifier;
/// Whom it was sent to.
@property (nonatomic, copy, readwrite) NSSet<NSString *> *primaryRecipientIdentifiers;
@end

/// The kind of mail a message is.
typedef NS_ENUM(NSInteger, UIMailConversationEntryKind) {
    /// Not sorted.
    UIMailConversationEntryKindNone = 0,
    /// Mail from a person.
    UIMailConversationEntryKindPersonal = 1,
    /// An advertisement.
    UIMailConversationEntryKindPromotion = 2,
    /// From a social network.
    UIMailConversationEntryKindSocial = 3,
    /// A receipt, order or other transaction.
    UIMailConversationEntryKindTransaction = 4,
    /// News or a newsletter.
    UIMailConversationEntryKindNews = 5,
} API_AVAILABLE(ios(18.4)) API_UNAVAILABLE(tvos, watchos, visionos, macCatalyst) NS_SWIFT_NAME(UIMailConversationEntry.Kind);

/// A mail thread being replied to.
API_AVAILABLE(ios(18.4)) API_UNAVAILABLE(tvos, watchos, visionos, macCatalyst)
@interface UIMailConversationContext : UIConversationContext
/// The reply's subject.
@property (copy, nonatomic, readwrite) NSString *responseSubject;
/// Whether the reply has a signature of the person's own.
@property (nonatomic, assign, readwrite) BOOL responseHasCustomSignature;
/// Who gets a copy of the reply.
@property (copy, nonatomic, readwrite) NSSet<NSString *> *responseSecondaryRecipientIdentifiers;
@end

/// One mail message.
API_AVAILABLE(ios(18.4)) API_UNAVAILABLE(tvos, watchos, visionos, macCatalyst) NS_SWIFT_NAME(UIMailConversationContext.MailEntry)
@interface UIMailConversationEntry : UIConversationEntry
/// The kind of mail.
@property (nonatomic, assign, readwrite) UIMailConversationEntryKind kind;
/// Who got a copy of it.
@property (copy, nonatomic, readwrite) NSSet<NSString *> *responseSecondaryRecipientIdentifiers;
@end

/// What a message holds.
typedef NS_ENUM(NSInteger, UIMessageConversationEntryDataKind) {
    /// Text.
    UIMessageConversationEntryDataKindText = 0,
    /// An attachment.
    UIMessageConversationEntryDataKindAttachment = 1,
    /// Something else.
    UIMessageConversationEntryDataKindOther = 2,
} API_AVAILABLE(ios(18.4)) API_UNAVAILABLE(tvos, watchos, visionos, macCatalyst) NS_SWIFT_NAME(UIMessageConversationEntry.DataKind);

/// A message thread being replied to.
API_AVAILABLE(ios(18.4)) API_UNAVAILABLE(tvos, watchos, visionos, macCatalyst)
@interface UIMessageConversationContext : UIConversationContext
/// Whether the thread was marked as junk.
@property (nonatomic, readwrite, assign) BOOL isJunk;
@end

/// One message of a message thread.
API_AVAILABLE(ios(18.4)) API_UNAVAILABLE(tvos, watchos, visionos, macCatalyst) NS_SWIFT_NAME(UIMessageConversationContext.MessageEntry)
@interface UIMessageConversationEntry : UIConversationEntry
/// What the message holds.
@property (nonatomic, assign, readwrite) UIMessageConversationEntryDataKind dataKind;
/// Whether the person replying sent it.
@property (nonatomic, assign, readwrite) BOOL wasSentBySelf;
@end

NS_ASSUME_NONNULL_END

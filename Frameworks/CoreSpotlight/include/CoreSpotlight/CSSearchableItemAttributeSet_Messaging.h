#pragma once
#include <os/availability.h>
#import <CoreSpotlight/CSSearchableItemAttributeSet.h>
#import <CoreSpotlight/CSPerson.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Mail that has come in.
extern NSString *const _Nonnull CSMailboxInbox API_AVAILABLE(macos(10.11), ios(9.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
/// Mail that wasn't sent yet.
extern NSString *const _Nonnull CSMailboxDrafts API_AVAILABLE(macos(10.11), ios(9.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
/// Mail that was sent.
extern NSString *const _Nonnull CSMailboxSent API_AVAILABLE(macos(10.11), ios(9.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
/// Mail that nobody wants.
extern NSString *const _Nonnull CSMailboxJunk API_AVAILABLE(macos(10.11), ios(9.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
/// Mail that was deleted.
extern NSString *const _Nonnull CSMailboxTrash API_AVAILABLE(macos(10.11), ios(9.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
/// Mail that was put aside.
extern NSString *const _Nonnull CSMailboxArchive API_AVAILABLE(macos(10.11), ios(9.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);

/// Mail and messages.
API_AVAILABLE(ios(9.0), macos(10.11), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSSearchableItemAttributeSet(CSMessaging)
/// The account it belongs to.
@property (copy, nullable) NSString *accountIdentifier;
/// The account's addresses.
@property (copy, nullable) NSArray<NSString *> *accountHandles;
/// The text as HTML.
@property (copy, nullable) NSData *HTMLContentData;
/// The text.
@property (copy, nullable) NSString *textContent;
/// Who wrote it.
@property (copy, nullable) NSArray<CSPerson *> *authors;
/// Who it is to.
@property (copy, nullable) NSArray<CSPerson *> *primaryRecipients;
/// Who got a copy.
@property (copy, nullable) NSArray<CSPerson *> *additionalRecipients;
/// Who got a copy without the others knowing.
@property (copy, nullable) NSArray<CSPerson *> *hiddenAdditionalRecipients;
/// The headers of the mail, each with its values.
@property (copy, nullable) NSDictionary<NSString *,NSArray *> *emailHeaders;
/// The mailboxes that it is in.
@property (copy, nullable) NSArray<NSString *> *mailboxIdentifiers;
/// The names of who wrote it.
@property (copy, nullable) NSArray<NSString *> *authorNames;
/// The names of who got it.
@property (copy, nullable) NSArray<NSString *> *recipientNames;
/// The email addresses of who wrote it.
@property (copy, nullable) NSArray<NSString *> *authorEmailAddresses;
/// The email addresses of who got it.
@property (copy, nullable) NSArray<NSString *> *recipientEmailAddresses;
/// The other addresses of who wrote it.
@property (copy, nullable) NSArray<NSString *> *authorAddresses;
/// The other addresses of who got it.
@property (copy, nullable) NSArray<NSString *> *recipientAddresses;
/// Phone numbers that go with it.
@property (copy, nullable) NSArray<NSString *> *phoneNumbers;
/// Email addresses that go with it.
@property (copy, nullable) NSArray<NSString *> *emailAddresses;
/// Addresses for messages that go with it.
@property (copy, nullable) NSArray<NSString *> *instantMessageAddresses;
/// Whether nobody is likely to want it.
@property (getter=isLikelyJunk, nonatomic, strong) NSNumber * _Nonnull likelyJunk;
/// Whether the system finds it important.
@property (readonly, nonatomic, strong, nullable) NSNumber *isPriority API_AVAILABLE(ios(18.4), macos(15.4), visionos(2.4)) API_UNAVAILABLE(tvos, watchos);
@end

#ifdef __cplusplus
}
#endif

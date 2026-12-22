#pragma once
#include <os/availability.h>
#import <CoreSpotlight/CSSearchableItemAttributeSet.h>
#import <CoreSpotlight/CSPerson.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const _Nonnull CSMailboxInbox API_AVAILABLE(macos(10.11), ios(9.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
extern NSString *const _Nonnull CSMailboxDrafts API_AVAILABLE(macos(10.11), ios(9.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
extern NSString *const _Nonnull CSMailboxSent API_AVAILABLE(macos(10.11), ios(9.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
extern NSString *const _Nonnull CSMailboxJunk API_AVAILABLE(macos(10.11), ios(9.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
extern NSString *const _Nonnull CSMailboxTrash API_AVAILABLE(macos(10.11), ios(9.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);
extern NSString *const _Nonnull CSMailboxArchive API_AVAILABLE(macos(10.11), ios(9.0), visionos(1.0)) API_UNAVAILABLE(tvos, watchos);

API_AVAILABLE(ios(9.0), macos(10.11), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSSearchableItemAttributeSet(CSMessaging)
@property (copy, nullable) NSString *accountIdentifier;
@property (copy, nullable) NSArray<NSString *> *accountHandles;
@property (copy, nullable) NSData *HTMLContentData;
@property (copy, nullable) NSString *textContent;
@property (copy, nullable) NSArray<CSPerson *> *authors;
@property (copy, nullable) NSArray<CSPerson *> *primaryRecipients;
@property (copy, nullable) NSArray<CSPerson *> *additionalRecipients;
@property (copy, nullable) NSArray<CSPerson *> *hiddenAdditionalRecipients;
@property (copy, nullable) NSDictionary<NSString *,NSArray *> *emailHeaders;
@property (copy, nullable) NSArray<NSString *> *mailboxIdentifiers;
@property (copy, nullable) NSArray<NSString *> *authorNames;
@property (copy, nullable) NSArray<NSString *> *recipientNames;
@property (copy, nullable) NSArray<NSString *> *authorEmailAddresses;
@property (copy, nullable) NSArray<NSString *> *recipientEmailAddresses;
@property (copy, nullable) NSArray<NSString *> *authorAddresses;
@property (copy, nullable) NSArray<NSString *> *recipientAddresses;
@property (copy, nullable) NSArray<NSString *> *phoneNumbers;
@property (copy, nullable) NSArray<NSString *> *emailAddresses;
@property (copy, nullable) NSArray<NSString *> *instantMessageAddresses;
@property (getter=isLikelyJunk, nonatomic, strong) NSNumber * _Nonnull likelyJunk;
@property (readonly, nonatomic, strong, nullable) NSNumber *isPriority API_AVAILABLE(ios(18.4), macos(15.4), visionos(2.4)) API_UNAVAILABLE(tvos, watchos);
@end

#ifdef __cplusplus
}
#endif

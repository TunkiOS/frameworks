#pragma once
#include <os/availability.h>
#import <Intents/INIntentDonationMetadata.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What else is known of a request to send message when it is remembered.
API_AVAILABLE(ios(15.0), macos(12.0), watchos(8.0)) API_UNAVAILABLE(tvos)
@interface INSendMessageIntentDonationMetadata : INIntentDonationMetadata
/// Whether the user is named in it.
@property (atomic) BOOL mentionsCurrentUser;
/// Whether it answers the user.
@property (getter=isReplyToCurrentUser, atomic) BOOL replyToCurrentUser;
/// Whether to tell them even if they want to be left alone.
@property (atomic) BOOL notifyRecipientAnyway;
/// How many get it.
@property (atomic) NSUInteger recipientCount;
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif

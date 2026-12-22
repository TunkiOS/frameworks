#pragma once
#include <os/availability.h>
#import <Intents/INIntentDonationMetadata.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(15.0), macos(12.0), watchos(8.0)) API_UNAVAILABLE(tvos)
@interface INSendMessageIntentDonationMetadata : INIntentDonationMetadata
@property (atomic) BOOL mentionsCurrentUser;
@property (getter=isReplyToCurrentUser, atomic) BOOL replyToCurrentUser;
@property (atomic) BOOL notifyRecipientAnyway;
@property (atomic) NSUInteger recipientCount;
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif

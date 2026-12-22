#pragma once
#include <os/availability.h>
#import <Intents/INPersonResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INSendMessageRecipientUnsupportedReason : NSInteger;
typedef enum INSendMessageRecipientUnsupportedReason INSendMessageRecipientUnsupportedReason;

/// Why the recipient in a request can't be used.
enum API_AVAILABLE(ios(11.0), macos(12.0), watchos(4.0)) API_UNAVAILABLE(tvos) INSendMessageRecipientUnsupportedReason : NSInteger {
    /// They have no account.
    INSendMessageRecipientUnsupportedReasonNoAccount = 1,
    /// Offline.
    INSendMessageRecipientUnsupportedReasonOffline,
    /// Messaging service not enabled for recipient.
    INSendMessageRecipientUnsupportedReasonMessagingServiceNotEnabledForRecipient,
    /// They have no address that can be used.
    INSendMessageRecipientUnsupportedReasonNoValidHandle API_AVAILABLE(ios(12.0), watchos(5.0)),
    /// Requested handle invalid.
    INSendMessageRecipientUnsupportedReasonRequestedHandleInvalid API_AVAILABLE(ios(12.0), watchos(5.0)),
    /// They have no address of that kind.
    INSendMessageRecipientUnsupportedReasonNoHandleForLabel API_AVAILABLE(ios(12.0), watchos(5.0)),
    /// The user has to sign in in the app.
    INSendMessageRecipientUnsupportedReasonRequiringInAppAuthentication API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0)) API_UNAVAILABLE(tvos)
};

/// What an app makes of the recipient in a request of one kind.
API_AVAILABLE(ios(11.0), macos(12.0), watchos(4.0)) API_UNAVAILABLE(tvos)
@interface INSendMessageRecipientResolutionResult : INPersonResolutionResult
/// It can't be used, for a reason.
+ (nonnull instancetype)unsupportedForReason:(INSendMessageRecipientUnsupportedReason)reason __attribute__((swift_name("unsupported(forReason:)")));
/// Makes one of a more general one.
- (nonnull instancetype)initWithPersonResolutionResult:(nonnull INPersonResolutionResult *)personResolutionResult;
@end

#ifdef __cplusplus
}
#endif

#pragma once
#include <os/availability.h>
#import <Intents/INPersonResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INSendPaymentPayeeUnsupportedReason : NSInteger;
typedef enum INSendPaymentPayeeUnsupportedReason INSendPaymentPayeeUnsupportedReason;

/// Why the payee in a request can't be used.
enum API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos, tvos) INSendPaymentPayeeUnsupportedReason : NSInteger {
    /// The user hasn't proved who they are.
    INSendPaymentPayeeUnsupportedReasonCredentialsUnverified = 1,
    /// There isn't enough money.
    INSendPaymentPayeeUnsupportedReasonInsufficientFunds,
    /// They have no account.
    INSendPaymentPayeeUnsupportedReasonNoAccount,
    /// They have no address that can be used.
    INSendPaymentPayeeUnsupportedReasonNoValidHandle API_AVAILABLE(ios(11.1), watchos(4.1))
};

/// What an app makes of the payee in a request of one kind.
API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos, tvos)
@interface INSendPaymentPayeeResolutionResult : INPersonResolutionResult
/// It can't be used, for a reason.
+ (nonnull instancetype)unsupportedForReason:(INSendPaymentPayeeUnsupportedReason)reason __attribute__((swift_name("unsupported(forReason:)")));
/// Makes one of a more general one.
- (nonnull instancetype)initWithPersonResolutionResult:(nonnull INPersonResolutionResult *)personResolutionResult;
@end

#ifdef __cplusplus
}
#endif

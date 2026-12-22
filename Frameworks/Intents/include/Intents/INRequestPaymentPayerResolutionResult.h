#pragma once
#include <os/availability.h>
#import <Intents/INPersonResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INRequestPaymentPayerUnsupportedReason : NSInteger;
typedef enum INRequestPaymentPayerUnsupportedReason INRequestPaymentPayerUnsupportedReason;

/// Why the payer in a request can't be used.
enum API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos, tvos) INRequestPaymentPayerUnsupportedReason : NSInteger {
    /// The user hasn't proved who they are.
    INRequestPaymentPayerUnsupportedReasonCredentialsUnverified = 1,
    /// They have no account.
    INRequestPaymentPayerUnsupportedReasonNoAccount,
    /// They have no address that can be used.
    INRequestPaymentPayerUnsupportedReasonNoValidHandle API_AVAILABLE(ios(11.1), watchos(4.1))
};

/// What an app makes of the payer in a request of one kind.
API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos, tvos)
@interface INRequestPaymentPayerResolutionResult : INPersonResolutionResult
/// It can't be used, for a reason.
+ (nonnull instancetype)unsupportedForReason:(INRequestPaymentPayerUnsupportedReason)reason __attribute__((swift_name("unsupported(forReason:)")));
/// Makes one of a more general one.
- (nonnull instancetype)initWithPersonResolutionResult:(nonnull INPersonResolutionResult *)personResolutionResult;
@end

#ifdef __cplusplus
}
#endif

#pragma once
#include <os/availability.h>
#import <Intents/INCurrencyAmountResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INSendPaymentCurrencyAmountUnsupportedReason : NSInteger;
typedef enum INSendPaymentCurrencyAmountUnsupportedReason INSendPaymentCurrencyAmountUnsupportedReason;

/// Why the currency amount in a request can't be used.
enum API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos, tvos) INSendPaymentCurrencyAmountUnsupportedReason : NSInteger {
    /// The amount is too small.
    INSendPaymentCurrencyAmountUnsupportedReasonPaymentsAmountBelowMinimum = 1,
    /// The amount is too large.
    INSendPaymentCurrencyAmountUnsupportedReasonPaymentsAmountAboveMaximum,
    /// The currency isn't accepted.
    INSendPaymentCurrencyAmountUnsupportedReasonPaymentsCurrencyUnsupported
};

/// What an app makes of the currency amount in a request of one kind.
API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos, tvos)
@interface INSendPaymentCurrencyAmountResolutionResult : INCurrencyAmountResolutionResult
/// It can't be used, for a reason.
+ (nonnull instancetype)unsupportedForReason:(INSendPaymentCurrencyAmountUnsupportedReason)reason __attribute__((swift_name("unsupported(forReason:)")));
/// Makes one of a more general one.
- (nonnull instancetype)initWithCurrencyAmountResolutionResult:(nonnull INCurrencyAmountResolutionResult *)currencyAmountResolutionResult;
@end

#ifdef __cplusplus
}
#endif

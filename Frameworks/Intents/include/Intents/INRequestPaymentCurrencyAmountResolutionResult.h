#pragma once
#include <os/availability.h>
#import <Intents/INCurrencyAmountResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INRequestPaymentCurrencyAmountUnsupportedReason : NSInteger;
typedef enum INRequestPaymentCurrencyAmountUnsupportedReason INRequestPaymentCurrencyAmountUnsupportedReason;

/// Why the currency amount in a request can't be used.
enum API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos, tvos) INRequestPaymentCurrencyAmountUnsupportedReason : NSInteger {
    /// The amount is too small.
    INRequestPaymentCurrencyAmountUnsupportedReasonPaymentsAmountBelowMinimum = 1,
    /// The amount is too large.
    INRequestPaymentCurrencyAmountUnsupportedReasonPaymentsAmountAboveMaximum,
    /// The currency isn't accepted.
    INRequestPaymentCurrencyAmountUnsupportedReasonPaymentsCurrencyUnsupported
};

/// What an app makes of the currency amount in a request of one kind.
API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos, tvos)
@interface INRequestPaymentCurrencyAmountResolutionResult : INCurrencyAmountResolutionResult
/// It can't be used, for a reason.
+ (nonnull instancetype)unsupportedForReason:(INRequestPaymentCurrencyAmountUnsupportedReason)reason __attribute__((swift_name("unsupported(forReason:)")));
/// Makes one of a more general one.
- (nonnull instancetype)initWithCurrencyAmountResolutionResult:(nonnull INCurrencyAmountResolutionResult *)currencyAmountResolutionResult;
@end

#ifdef __cplusplus
}
#endif

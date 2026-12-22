#pragma once
#include <os/availability.h>
#import <Intents/INCurrencyAmountResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INSendPaymentCurrencyAmountUnsupportedReason : NSInteger;
typedef enum INSendPaymentCurrencyAmountUnsupportedReason INSendPaymentCurrencyAmountUnsupportedReason;

enum API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos, tvos) INSendPaymentCurrencyAmountUnsupportedReason : NSInteger {
    INSendPaymentCurrencyAmountUnsupportedReasonPaymentsAmountBelowMinimum = 1,
    INSendPaymentCurrencyAmountUnsupportedReasonPaymentsAmountAboveMaximum,
    INSendPaymentCurrencyAmountUnsupportedReasonPaymentsCurrencyUnsupported
};

API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos, tvos)
@interface INSendPaymentCurrencyAmountResolutionResult : INCurrencyAmountResolutionResult
+ (nonnull instancetype)unsupportedForReason:(INSendPaymentCurrencyAmountUnsupportedReason)reason __attribute__((swift_name("unsupported(forReason:)")));
- (nonnull instancetype)initWithCurrencyAmountResolutionResult:(nonnull INCurrencyAmountResolutionResult *)currencyAmountResolutionResult;
@end

#ifdef __cplusplus
}
#endif

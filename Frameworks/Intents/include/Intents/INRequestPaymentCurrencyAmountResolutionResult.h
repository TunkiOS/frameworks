#pragma once
#include <os/availability.h>
#import <Intents/INCurrencyAmountResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INRequestPaymentCurrencyAmountUnsupportedReason : NSInteger;
typedef enum INRequestPaymentCurrencyAmountUnsupportedReason INRequestPaymentCurrencyAmountUnsupportedReason;

enum API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos, tvos) INRequestPaymentCurrencyAmountUnsupportedReason : NSInteger {
    INRequestPaymentCurrencyAmountUnsupportedReasonPaymentsAmountBelowMinimum = 1,
    INRequestPaymentCurrencyAmountUnsupportedReasonPaymentsAmountAboveMaximum,
    INRequestPaymentCurrencyAmountUnsupportedReasonPaymentsCurrencyUnsupported
};

API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos, tvos)
@interface INRequestPaymentCurrencyAmountResolutionResult : INCurrencyAmountResolutionResult
+ (nonnull instancetype)unsupportedForReason:(INRequestPaymentCurrencyAmountUnsupportedReason)reason __attribute__((swift_name("unsupported(forReason:)")));
- (nonnull instancetype)initWithCurrencyAmountResolutionResult:(nonnull INCurrencyAmountResolutionResult *)currencyAmountResolutionResult;
@end

#ifdef __cplusplus
}
#endif

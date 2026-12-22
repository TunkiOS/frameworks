#pragma once
#include <os/availability.h>
#import <Intents/INPersonResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INRequestPaymentPayerUnsupportedReason : NSInteger;
typedef enum INRequestPaymentPayerUnsupportedReason INRequestPaymentPayerUnsupportedReason;

enum API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos, tvos) INRequestPaymentPayerUnsupportedReason : NSInteger {
    INRequestPaymentPayerUnsupportedReasonCredentialsUnverified = 1,
    INRequestPaymentPayerUnsupportedReasonNoAccount,
    INRequestPaymentPayerUnsupportedReasonNoValidHandle API_AVAILABLE(ios(11.1), watchos(4.1))
};

API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos, tvos)
@interface INRequestPaymentPayerResolutionResult : INPersonResolutionResult
+ (nonnull instancetype)unsupportedForReason:(INRequestPaymentPayerUnsupportedReason)reason __attribute__((swift_name("unsupported(forReason:)")));
- (nonnull instancetype)initWithPersonResolutionResult:(nonnull INPersonResolutionResult *)personResolutionResult;
@end

#ifdef __cplusplus
}
#endif

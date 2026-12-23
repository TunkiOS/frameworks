#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

@class INPaymentRecord;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INRequestPaymentIntentResponseCode : NSInteger;
typedef enum INRequestPaymentIntentResponseCode INRequestPaymentIntentResponseCode;

/// What can become of a request to request payment.
enum API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos) INRequestPaymentIntentResponseCode : NSInteger {
    /// Nothing was said.
    INRequestPaymentIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INRequestPaymentIntentResponseCodeReady,
    /// It is being done.
    INRequestPaymentIntentResponseCodeInProgress,
    /// It was done.
    INRequestPaymentIntentResponseCodeSuccess,
    /// It failed.
    INRequestPaymentIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INRequestPaymentIntentResponseCodeFailureRequiringAppLaunch,
    /// It failed: credentials unverified.
    INRequestPaymentIntentResponseCodeFailureCredentialsUnverified,
    /// It failed: payments amount below minimum.
    INRequestPaymentIntentResponseCodeFailurePaymentsAmountBelowMinimum,
    /// It failed: payments amount above maximum.
    INRequestPaymentIntentResponseCodeFailurePaymentsAmountAboveMaximum,
    /// It failed: payments currency unsupported.
    INRequestPaymentIntentResponseCodeFailurePaymentsCurrencyUnsupported,
    /// It failed: no bank account.
    INRequestPaymentIntentResponseCodeFailureNoBankAccount,
    /// It failed: not eligible.
    INRequestPaymentIntentResponseCodeFailureNotEligible API_AVAILABLE(ios(11.0), watchos(4.0)),
    /// It failed: terms and conditions acceptance required.
    INRequestPaymentIntentResponseCodeFailureTermsAndConditionsAcceptanceRequired API_AVAILABLE(ios(11.1), watchos(4.1))
};

/// The answer to a request to request payment.
API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INRequestPaymentIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INRequestPaymentIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INRequestPaymentIntentResponseCode code;
/// The payment record.
@property (readwrite, copy, atomic, nullable) INPaymentRecord *paymentRecord;
@end

#ifdef __cplusplus
}
#endif

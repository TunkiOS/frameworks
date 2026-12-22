#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

@class INPaymentRecord;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INSendPaymentIntentResponseCode : NSInteger;
typedef enum INSendPaymentIntentResponseCode INSendPaymentIntentResponseCode;

/// What can become of a request to send payment.
enum API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos) INSendPaymentIntentResponseCode : NSInteger {
    /// Nothing was said.
    INSendPaymentIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INSendPaymentIntentResponseCodeReady,
    /// It is being done.
    INSendPaymentIntentResponseCodeInProgress,
    /// It was done.
    INSendPaymentIntentResponseCodeSuccess,
    /// It failed.
    INSendPaymentIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INSendPaymentIntentResponseCodeFailureRequiringAppLaunch,
    /// It failed: credentials unverified.
    INSendPaymentIntentResponseCodeFailureCredentialsUnverified,
    /// It failed: payments amount below minimum.
    INSendPaymentIntentResponseCodeFailurePaymentsAmountBelowMinimum,
    /// It failed: payments amount above maximum.
    INSendPaymentIntentResponseCodeFailurePaymentsAmountAboveMaximum,
    /// It failed: payments currency unsupported.
    INSendPaymentIntentResponseCodeFailurePaymentsCurrencyUnsupported,
    /// It failed: insufficient funds.
    INSendPaymentIntentResponseCodeFailureInsufficientFunds,
    /// It failed: no bank account.
    INSendPaymentIntentResponseCodeFailureNoBankAccount,
    /// It failed: not eligible.
    INSendPaymentIntentResponseCodeFailureNotEligible API_AVAILABLE(ios(11.0), watchos(4.0)),
    /// It failed: terms and conditions acceptance required.
    INSendPaymentIntentResponseCodeFailureTermsAndConditionsAcceptanceRequired API_AVAILABLE(ios(11.1), watchos(4.1))
};

/// The answer to a request to send payment.
API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INSendPaymentIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INSendPaymentIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INSendPaymentIntentResponseCode code;
/// The payment record.
@property (readwrite, copy, atomic, nullable) INPaymentRecord *paymentRecord;
@end

#ifdef __cplusplus
}
#endif

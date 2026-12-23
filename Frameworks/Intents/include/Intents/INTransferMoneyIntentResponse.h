#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

@class INCurrencyAmount;
@class INDateComponentsRange;
@class INPaymentAccount;
@class INPaymentAmount;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INTransferMoneyIntentResponseCode : NSInteger;
typedef enum INTransferMoneyIntentResponseCode INTransferMoneyIntentResponseCode;

/// What can become of a request to transfer money.
enum API_DEPRECATED("No longer supported.", ios(11.0, 15.0), watchos(4.0, 8.0)) API_UNAVAILABLE(macos, tvos) INTransferMoneyIntentResponseCode : NSInteger {
    /// Nothing was said.
    INTransferMoneyIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INTransferMoneyIntentResponseCodeReady,
    /// It is being done.
    INTransferMoneyIntentResponseCodeInProgress,
    /// It was done.
    INTransferMoneyIntentResponseCodeSuccess,
    /// It failed.
    INTransferMoneyIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INTransferMoneyIntentResponseCodeFailureRequiringAppLaunch,
    /// It failed: credentials unverified.
    INTransferMoneyIntentResponseCodeFailureCredentialsUnverified,
    /// It failed: insufficient funds.
    INTransferMoneyIntentResponseCodeFailureInsufficientFunds
};

/// The answer to a request to transfer money.
API_DEPRECATED("No longer supported.", ios(11.0, 15.0), watchos(4.0, 8.0)) API_UNAVAILABLE(macos, tvos)
@interface INTransferMoneyIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INTransferMoneyIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INTransferMoneyIntentResponseCode code;
/// The from account.
@property (readwrite, copy, atomic, nullable) INPaymentAccount *fromAccount;
/// The to account.
@property (readwrite, copy, atomic, nullable) INPaymentAccount *toAccount;
/// The transaction amount.
@property (readwrite, copy, atomic, nullable) INPaymentAmount *transactionAmount;
/// The transaction scheduled date.
@property (readwrite, copy, atomic, nullable) INDateComponentsRange *transactionScheduledDate;
/// The transaction note.
@property (readwrite, copy, atomic, nullable) NSString *transactionNote;
/// The transfer fee.
@property (readwrite, copy, atomic, nullable) INCurrencyAmount *transferFee;
@end

#ifdef __cplusplus
}
#endif

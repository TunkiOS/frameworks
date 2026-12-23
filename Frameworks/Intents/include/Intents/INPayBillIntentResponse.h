#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

@class INBillDetails;
@class INDateComponentsRange;
@class INPaymentAccount;
@class INPaymentAmount;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INPayBillIntentResponseCode : NSInteger;
typedef enum INPayBillIntentResponseCode INPayBillIntentResponseCode;

/// What can become of a request to pay bill.
enum API_DEPRECATED("No longer supported.", ios(10.3, 15.0), watchos(3.2, 8.0)) API_UNAVAILABLE(macos, tvos) INPayBillIntentResponseCode : NSInteger {
    /// Nothing was said.
    INPayBillIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INPayBillIntentResponseCodeReady,
    /// It is being done.
    INPayBillIntentResponseCodeInProgress,
    /// It was done.
    INPayBillIntentResponseCodeSuccess,
    /// It failed.
    INPayBillIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INPayBillIntentResponseCodeFailureRequiringAppLaunch,
    /// It failed: credentials unverified.
    INPayBillIntentResponseCodeFailureCredentialsUnverified,
    /// It failed: insufficient funds.
    INPayBillIntentResponseCodeFailureInsufficientFunds
};

/// The answer to a request to pay bill.
API_DEPRECATED("No longer supported.", ios(10.3, 15.0), watchos(3.2, 8.0)) API_UNAVAILABLE(macos, tvos)
@interface INPayBillIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INPayBillIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INPayBillIntentResponseCode code;
/// The from account.
@property (readwrite, copy, atomic, nullable) INPaymentAccount *fromAccount;
/// The bill details.
@property (readwrite, copy, atomic, nullable) INBillDetails *billDetails;
/// The transaction amount.
@property (readwrite, copy, atomic, nullable) INPaymentAmount *transactionAmount;
/// The transaction scheduled date.
@property (readwrite, copy, atomic, nullable) INDateComponentsRange *transactionScheduledDate;
/// The transaction note.
@property (readwrite, copy, atomic, nullable) NSString *transactionNote;
@end

#ifdef __cplusplus
}
#endif

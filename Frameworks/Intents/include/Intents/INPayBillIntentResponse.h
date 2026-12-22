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

enum API_DEPRECATED("No longer supported.", ios(10.3, 15.0), watchos(3.2, 8.0)) API_UNAVAILABLE(macos, tvos) INPayBillIntentResponseCode : NSInteger {
    INPayBillIntentResponseCodeUnspecified = 0,
    INPayBillIntentResponseCodeReady,
    INPayBillIntentResponseCodeInProgress,
    INPayBillIntentResponseCodeSuccess,
    INPayBillIntentResponseCodeFailure,
    INPayBillIntentResponseCodeFailureRequiringAppLaunch,
    INPayBillIntentResponseCodeFailureCredentialsUnverified,
    INPayBillIntentResponseCodeFailureInsufficientFunds
};

API_DEPRECATED("No longer supported.", ios(10.3, 15.0), watchos(3.2, 8.0)) API_UNAVAILABLE(macos, tvos)
@interface INPayBillIntentResponse : INIntentResponse
- (nonnull id)init __attribute__((unavailable));
- (nonnull instancetype)initWithCode:(INPayBillIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
@property (readonly, atomic) INPayBillIntentResponseCode code;
@property (readwrite, copy, atomic, nullable) INPaymentAccount *fromAccount;
@property (readwrite, copy, atomic, nullable) INBillDetails *billDetails;
@property (readwrite, copy, atomic, nullable) INPaymentAmount *transactionAmount;
@property (readwrite, copy, atomic, nullable) INDateComponentsRange *transactionScheduledDate;
@property (readwrite, copy, atomic, nullable) NSString *transactionNote;
@end

#ifdef __cplusplus
}
#endif

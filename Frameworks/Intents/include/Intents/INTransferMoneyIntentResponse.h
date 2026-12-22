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

enum API_DEPRECATED("No longer supported.", ios(11.0, 15.0), watchos(4.0, 8.0)) API_UNAVAILABLE(macos, tvos) INTransferMoneyIntentResponseCode : NSInteger {
    INTransferMoneyIntentResponseCodeUnspecified = 0,
    INTransferMoneyIntentResponseCodeReady,
    INTransferMoneyIntentResponseCodeInProgress,
    INTransferMoneyIntentResponseCodeSuccess,
    INTransferMoneyIntentResponseCodeFailure,
    INTransferMoneyIntentResponseCodeFailureRequiringAppLaunch,
    INTransferMoneyIntentResponseCodeFailureCredentialsUnverified,
    INTransferMoneyIntentResponseCodeFailureInsufficientFunds
};

API_DEPRECATED("No longer supported.", ios(11.0, 15.0), watchos(4.0, 8.0)) API_UNAVAILABLE(macos, tvos)
@interface INTransferMoneyIntentResponse : INIntentResponse
- (nonnull id)init __attribute__((unavailable));
- (nonnull instancetype)initWithCode:(INTransferMoneyIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
@property (readonly, atomic) INTransferMoneyIntentResponseCode code;
@property (readwrite, copy, atomic, nullable) INPaymentAccount *fromAccount;
@property (readwrite, copy, atomic, nullable) INPaymentAccount *toAccount;
@property (readwrite, copy, atomic, nullable) INPaymentAmount *transactionAmount;
@property (readwrite, copy, atomic, nullable) INDateComponentsRange *transactionScheduledDate;
@property (readwrite, copy, atomic, nullable) NSString *transactionNote;
@property (readwrite, copy, atomic, nullable) INCurrencyAmount *transferFee;
@end

#ifdef __cplusplus
}
#endif

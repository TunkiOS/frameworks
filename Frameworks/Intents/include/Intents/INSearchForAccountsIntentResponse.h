#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

@class INPaymentAccount;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INSearchForAccountsIntentResponseCode : NSInteger;
typedef enum INSearchForAccountsIntentResponseCode INSearchForAccountsIntentResponseCode;

/// What can become of a request to search for accounts.
enum API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos, tvos) INSearchForAccountsIntentResponseCode : NSInteger {
    /// Nothing was said.
    INSearchForAccountsIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INSearchForAccountsIntentResponseCodeReady,
    /// It is being done.
    INSearchForAccountsIntentResponseCodeInProgress,
    /// It was done.
    INSearchForAccountsIntentResponseCodeSuccess,
    /// It failed.
    INSearchForAccountsIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INSearchForAccountsIntentResponseCodeFailureRequiringAppLaunch,
    /// It failed: credentials unverified.
    INSearchForAccountsIntentResponseCodeFailureCredentialsUnverified,
    /// It failed: account not found.
    INSearchForAccountsIntentResponseCodeFailureAccountNotFound,
    /// It failed: terms and conditions acceptance required.
    INSearchForAccountsIntentResponseCodeFailureTermsAndConditionsAcceptanceRequired API_AVAILABLE(ios(12.0), watchos(5.0)),
    /// It failed: not eligible.
    INSearchForAccountsIntentResponseCodeFailureNotEligible API_AVAILABLE(ios(12.0), watchos(5.0))
};

/// The answer to a request to search for accounts.
API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos, tvos)
@interface INSearchForAccountsIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INSearchForAccountsIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INSearchForAccountsIntentResponseCode code;
/// The accounts.
@property (readwrite, copy, atomic, nullable) NSArray<INPaymentAccount *> *accounts;
@end

#ifdef __cplusplus
}
#endif

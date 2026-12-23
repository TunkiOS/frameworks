#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

@class INBillDetails;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INSearchForBillsIntentResponseCode : NSInteger;
typedef enum INSearchForBillsIntentResponseCode INSearchForBillsIntentResponseCode;

/// What can become of a request to search for bills.
enum API_DEPRECATED("No longer supported.", ios(10.3, 15.0), watchos(3.2, 8.0)) API_UNAVAILABLE(macos, tvos) INSearchForBillsIntentResponseCode : NSInteger {
    /// Nothing was said.
    INSearchForBillsIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INSearchForBillsIntentResponseCodeReady,
    /// It is being done.
    INSearchForBillsIntentResponseCodeInProgress,
    /// It was done.
    INSearchForBillsIntentResponseCodeSuccess,
    /// It failed.
    INSearchForBillsIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INSearchForBillsIntentResponseCodeFailureRequiringAppLaunch,
    /// It failed: credentials unverified.
    INSearchForBillsIntentResponseCodeFailureCredentialsUnverified,
    /// It failed: bill not found.
    INSearchForBillsIntentResponseCodeFailureBillNotFound
};

/// The answer to a request to search for bills.
API_DEPRECATED("No longer supported.", ios(10.3, 15.0), watchos(3.2, 8.0)) API_UNAVAILABLE(macos, tvos)
@interface INSearchForBillsIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INSearchForBillsIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INSearchForBillsIntentResponseCode code;
/// The bills.
@property (readwrite, copy, atomic, nullable) NSArray<INBillDetails *> *bills;
@end

#ifdef __cplusplus
}
#endif

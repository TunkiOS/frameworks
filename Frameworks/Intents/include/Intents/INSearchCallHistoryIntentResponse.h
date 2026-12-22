#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

@class INCallRecord;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INSearchCallHistoryIntentResponseCode : NSInteger;
typedef enum INSearchCallHistoryIntentResponseCode INSearchCallHistoryIntentResponseCode;

/// What can become of a request to search call history.
enum API_DEPRECATED("No longer supported.", ios(10.0, 15.0), watchos(3.2, 8.0)) API_UNAVAILABLE(macos, tvos) INSearchCallHistoryIntentResponseCode : NSInteger {
    /// Nothing was said.
    INSearchCallHistoryIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INSearchCallHistoryIntentResponseCodeReady,
    /// The app does the rest.
    INSearchCallHistoryIntentResponseCodeContinueInApp,
    /// It failed.
    INSearchCallHistoryIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INSearchCallHistoryIntentResponseCodeFailureRequiringAppLaunch,
    /// It failed: app configuration required.
    INSearchCallHistoryIntentResponseCodeFailureAppConfigurationRequired,
    /// It is being done.
    INSearchCallHistoryIntentResponseCodeInProgress API_AVAILABLE(ios(11.0), watchos(4.0), macos(10.13)),
    /// It was done.
    INSearchCallHistoryIntentResponseCodeSuccess API_AVAILABLE(ios(11.0), watchos(4.0), macos(10.13))
};

/// The answer to a request to search call history.
API_DEPRECATED("No longer supported.", ios(10.0, 15.0), watchos(3.2, 8.0)) API_UNAVAILABLE(macos, tvos)
@interface INSearchCallHistoryIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INSearchCallHistoryIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INSearchCallHistoryIntentResponseCode code;
/// The call records.
@property (readwrite, copy, atomic, nullable) NSArray<INCallRecord *> *callRecords API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos);
@end

#ifdef __cplusplus
}
#endif

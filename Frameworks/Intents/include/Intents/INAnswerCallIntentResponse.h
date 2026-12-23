#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

@class INCallRecord;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INAnswerCallIntentResponseCode : NSInteger;
typedef enum INAnswerCallIntentResponseCode INAnswerCallIntentResponseCode;

/// What can become of a request to answer call.
enum API_AVAILABLE(ios(16.2), macos(13.1), watchos(9.2)) API_UNAVAILABLE(tvos) INAnswerCallIntentResponseCode : NSInteger {
    /// Nothing was said.
    INAnswerCallIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INAnswerCallIntentResponseCodeReady,
    /// The app does the rest.
    INAnswerCallIntentResponseCodeContinueInApp,
    /// It is being done.
    INAnswerCallIntentResponseCodeInProgress,
    /// It was done.
    INAnswerCallIntentResponseCodeSuccess,
    /// It failed.
    INAnswerCallIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INAnswerCallIntentResponseCodeFailureRequiringAppLaunch
};

/// The answer to a request to answer call.
API_AVAILABLE(ios(16.2), macos(13.1), watchos(9.2)) API_UNAVAILABLE(tvos)
@interface INAnswerCallIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INAnswerCallIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INAnswerCallIntentResponseCode code;
/// The call records.
@property (readwrite, copy, atomic, nullable) NSArray<INCallRecord *> *callRecords;
@end

#ifdef __cplusplus
}
#endif

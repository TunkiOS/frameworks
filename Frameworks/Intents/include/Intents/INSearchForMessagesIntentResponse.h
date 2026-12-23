#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

@class INMessage;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INSearchForMessagesIntentResponseCode : NSInteger;
typedef enum INSearchForMessagesIntentResponseCode INSearchForMessagesIntentResponseCode;

/// What can become of a request to search for messages.
enum API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos) INSearchForMessagesIntentResponseCode : NSInteger {
    /// Nothing was said.
    INSearchForMessagesIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INSearchForMessagesIntentResponseCodeReady,
    /// It is being done.
    INSearchForMessagesIntentResponseCodeInProgress,
    /// It was done.
    INSearchForMessagesIntentResponseCodeSuccess,
    /// It failed.
    INSearchForMessagesIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INSearchForMessagesIntentResponseCodeFailureRequiringAppLaunch,
    /// It failed: message service not available.
    INSearchForMessagesIntentResponseCodeFailureMessageServiceNotAvailable,
    /// It failed: message too many results.
    INSearchForMessagesIntentResponseCodeFailureMessageTooManyResults,
    /// It failed, because the user has to sign in in the app.
    INSearchForMessagesIntentResponseCodeFailureRequiringInAppAuthentication API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0)) API_UNAVAILABLE(tvos)
};

/// The answer to a request to search for messages.
API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INSearchForMessagesIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INSearchForMessagesIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INSearchForMessagesIntentResponseCode code;
/// The messages.
@property (readwrite, copy, atomic, nullable) NSArray<INMessage *> *messages;
@end

#ifdef __cplusplus
}
#endif

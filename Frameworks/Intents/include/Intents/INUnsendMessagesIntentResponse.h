#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INUnsendMessagesIntentResponseCode : NSInteger;
typedef enum INUnsendMessagesIntentResponseCode INUnsendMessagesIntentResponseCode;

/// What can become of a request to unsend messages.
enum API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0)) API_UNAVAILABLE(tvos) INUnsendMessagesIntentResponseCode : NSInteger {
    /// Nothing was said.
    INUnsendMessagesIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INUnsendMessagesIntentResponseCodeReady,
    /// It is being done.
    INUnsendMessagesIntentResponseCodeInProgress,
    /// It was done.
    INUnsendMessagesIntentResponseCodeSuccess,
    /// It failed.
    INUnsendMessagesIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INUnsendMessagesIntentResponseCodeFailureRequiringAppLaunch,
    /// It failed: message not found.
    INUnsendMessagesIntentResponseCodeFailureMessageNotFound,
    /// It failed: past unsend time limit.
    INUnsendMessagesIntentResponseCodeFailurePastUnsendTimeLimit,
    /// It failed: message type unsupported.
    INUnsendMessagesIntentResponseCodeFailureMessageTypeUnsupported,
    /// It failed: unsupported on service.
    INUnsendMessagesIntentResponseCodeFailureUnsupportedOnService,
    /// It failed: message service not available.
    INUnsendMessagesIntentResponseCodeFailureMessageServiceNotAvailable,
    /// It failed, because the user has to sign in in the app.
    INUnsendMessagesIntentResponseCodeFailureRequiringInAppAuthentication API_UNAVAILABLE(tvos)
};

/// The answer to a request to unsend messages.
API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0)) API_UNAVAILABLE(tvos)
@interface INUnsendMessagesIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INUnsendMessagesIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INUnsendMessagesIntentResponseCode code;
@end

#ifdef __cplusplus
}
#endif

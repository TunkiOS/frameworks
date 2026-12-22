#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INEditMessageIntentResponseCode : NSInteger;
typedef enum INEditMessageIntentResponseCode INEditMessageIntentResponseCode;

/// What can become of a request to edit message.
enum API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0)) API_UNAVAILABLE(tvos) INEditMessageIntentResponseCode : NSInteger {
    /// Nothing was said.
    INEditMessageIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INEditMessageIntentResponseCodeReady,
    /// It is being done.
    INEditMessageIntentResponseCodeInProgress,
    /// It was done.
    INEditMessageIntentResponseCodeSuccess,
    /// It failed.
    INEditMessageIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INEditMessageIntentResponseCodeFailureRequiringAppLaunch,
    /// It failed: message not found.
    INEditMessageIntentResponseCodeFailureMessageNotFound,
    /// It failed: past edit time limit.
    INEditMessageIntentResponseCodeFailurePastEditTimeLimit,
    /// It failed: message type unsupported.
    INEditMessageIntentResponseCodeFailureMessageTypeUnsupported,
    /// It failed: unsupported on service.
    INEditMessageIntentResponseCodeFailureUnsupportedOnService,
    /// It failed: message service not available.
    INEditMessageIntentResponseCodeFailureMessageServiceNotAvailable,
    /// It failed, because the user has to sign in in the app.
    INEditMessageIntentResponseCodeFailureRequiringInAppAuthentication API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(tvos)
};

/// The answer to a request to edit message.
API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0)) API_UNAVAILABLE(tvos)
@interface INEditMessageIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INEditMessageIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INEditMessageIntentResponseCode code;
@end

#ifdef __cplusplus
}
#endif

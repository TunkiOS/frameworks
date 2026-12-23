#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INStartCallIntentResponseCode : NSInteger;
typedef enum INStartCallIntentResponseCode INStartCallIntentResponseCode;

/// What can become of a request to start call.
enum API_AVAILABLE(ios(13.0), watchos(6.0)) API_UNAVAILABLE(macos, tvos) INStartCallIntentResponseCode : NSInteger {
    /// Nothing was said.
    INStartCallIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INStartCallIntentResponseCodeReady,
    /// The app does the rest.
    INStartCallIntentResponseCodeContinueInApp,
    /// The user has to say yes first.
    INStartCallIntentResponseCodeUserConfirmationRequired,
    /// It failed.
    INStartCallIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INStartCallIntentResponseCodeFailureRequiringAppLaunch,
    /// It failed: calling service not available.
    INStartCallIntentResponseCodeFailureCallingServiceNotAvailable,
    /// It failed: contact not supported by app.
    INStartCallIntentResponseCodeFailureContactNotSupportedByApp,
    /// It failed: airplane mode enabled.
    INStartCallIntentResponseCodeFailureAirplaneModeEnabled,
    /// It failed: unable to hand off.
    INStartCallIntentResponseCodeFailureUnableToHandOff,
    /// It failed: app configuration required.
    INStartCallIntentResponseCodeFailureAppConfigurationRequired,
    /// It failed: call in progress.
    INStartCallIntentResponseCodeFailureCallInProgress,
    /// It failed: call ringing.
    INStartCallIntentResponseCodeFailureCallRinging API_UNAVAILABLE(ios, macos, watchos),
    /// It failed, because the user has to sign in in the app.
    INStartCallIntentResponseCodeFailureRequiringInAppAuthentication API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0)) API_UNAVAILABLE(tvos)
};

/// The answer to a request to start call.
API_AVAILABLE(ios(13.0), watchos(6.0)) API_UNAVAILABLE(macos, tvos)
@interface INStartCallIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INStartCallIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INStartCallIntentResponseCode code;
@end

#ifdef __cplusplus
}
#endif

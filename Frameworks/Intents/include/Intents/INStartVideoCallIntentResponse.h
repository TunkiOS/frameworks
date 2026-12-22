#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>
#import <Intents/INCallAudioRoute.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INStartVideoCallIntentResponseCode : NSInteger;
typedef enum INStartVideoCallIntentResponseCode INStartVideoCallIntentResponseCode;

/// What can become of a request to start video call.
enum API_DEPRECATED("No longer supported.", ios(10.0, 13.0)) API_UNAVAILABLE(macos, tvos, watchos) INStartVideoCallIntentResponseCode : NSInteger {
    /// Nothing was said.
    INStartVideoCallIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INStartVideoCallIntentResponseCodeReady,
    /// The app does the rest.
    INStartVideoCallIntentResponseCodeContinueInApp,
    /// It failed.
    INStartVideoCallIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INStartVideoCallIntentResponseCodeFailureRequiringAppLaunch,
    /// It failed: app configuration required.
    INStartVideoCallIntentResponseCodeFailureAppConfigurationRequired,
    /// It failed: calling service not available.
    INStartVideoCallIntentResponseCodeFailureCallingServiceNotAvailable,
    /// It failed: contact not supported by app.
    INStartVideoCallIntentResponseCodeFailureContactNotSupportedByApp,
    /// It failed: invalid number.
    INStartVideoCallIntentResponseCodeFailureInvalidNumber API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos)
};

/// The answer to a request to start video call.
API_DEPRECATED("No longer supported.", ios(10.0, 13.0)) API_UNAVAILABLE(macos, tvos, watchos)
@interface INStartVideoCallIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INStartVideoCallIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INStartVideoCallIntentResponseCode code;
@end

#ifdef __cplusplus
}
#endif

#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>
#import <Intents/INCallAudioRoute.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INStartAudioCallIntentResponseCode : NSInteger;
typedef enum INStartAudioCallIntentResponseCode INStartAudioCallIntentResponseCode;

/// What can become of a request to start audio call.
enum API_DEPRECATED("No longer supported.", ios(10.0, 13.0), watchos(3.2, 6.0)) API_UNAVAILABLE(macos, tvos) INStartAudioCallIntentResponseCode : NSInteger {
    /// Nothing was said.
    INStartAudioCallIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INStartAudioCallIntentResponseCodeReady,
    /// The app does the rest.
    INStartAudioCallIntentResponseCodeContinueInApp,
    /// It failed.
    INStartAudioCallIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INStartAudioCallIntentResponseCodeFailureRequiringAppLaunch,
    /// It failed: app configuration required.
    INStartAudioCallIntentResponseCodeFailureAppConfigurationRequired,
    /// It failed: calling service not available.
    INStartAudioCallIntentResponseCodeFailureCallingServiceNotAvailable,
    /// It failed: contact not supported by app.
    INStartAudioCallIntentResponseCodeFailureContactNotSupportedByApp,
    /// It failed: no valid number.
    INStartAudioCallIntentResponseCodeFailureNoValidNumber API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos)
};

/// The answer to a request to start audio call.
API_DEPRECATED("No longer supported.", ios(10.0, 13.0), watchos(3.2, 6.0)) API_UNAVAILABLE(macos, tvos)
@interface INStartAudioCallIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INStartAudioCallIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INStartAudioCallIntentResponseCode code;
@end

#ifdef __cplusplus
}
#endif
